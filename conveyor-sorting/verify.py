"""Independent offline execution of the small ST subset used in this package.
Windows: py -3 verify.py. No third-party modules, network or PLC required.
Uses Python arithmetic and a millisecond test clock, not the CODESYS runtime.
Only use the bundled, trusted sources. This harness translates their expressions.
"""
import re, hashlib
if not __debug__: raise RuntimeError("Run without -O to enable assertions")
from pathlib import Path
from types import SimpleNamespace as NS
folder=Path(__file__).resolve().parent/'ST'
class Edge:
    def __init__(self): self.Q=self.prev=False
    def __call__(self,CLK):
        self.Q=CLK and not self.prev
        self.prev=CLK
def expr(s):
    s=s.replace('<>','!=')
    s=re.sub(r'(?<![!<>:])=', '==',s).replace(':=','=')
    for a,b in dict(AND='and',OR='or',NOT='not',XOR='^',TRUE='True',FALSE='False',MAX='max',TIME_TO_UDINT='int',UDINT_TO_REAL='float',DINT_TO_INT='int',INT_TO_DINT='int',DINT_TO_LINT='int',LINT_TO_REAL='float',DINT_TO_REAL='float').items():
        s=re.sub(r'\b'+a+r'\b',b,s)
    return s
def translate(src,n):
    out=[];depth=0
    for s in src.splitlines():
        s=s.strip()
        if not s or s.startswith('(*'):continue
        if s.startswith(('END_IF','END_FOR','ELSIF','ELSE')):depth-=1
        if s.startswith('END_'):continue
        if s.startswith('FOR '):
            i,num=re.fullmatch(r'FOR (\w+) := 1 TO (\d+) DO',s).groups()
            q='for %s in range(1,%s+1):'%(i,num)
        elif s.startswith(('IF ','ELSIF ')):
            q=('if ' if s.startswith('IF ') else 'elif ')+expr(s.split(' ',1)[1][:-5])+':'
        elif s=='ELSE':q='else:'
        else:
            assert s.endswith(';'),s
            q=expr(s[:-1])
        out.append('    '*depth+q)
        if q.endswith(':'):depth+=1
    assert not depth
    return compile('\n'.join(out),n,'exec')
parsed={}
trusted = {'FB_SortingFlow.st': 'd26a12abe72f144afc9b54db2f956515736c30a7b8fc6ac2d593f897add915f2',
           'FB_SortingStats.st': '28ed6cc949332736efc419288a7d54e7d1c6f7bab3d9868bfbb0b4b4f5eae0fd',
           'GVL.st': 'daeeccabf8bfd84a038183b31356aae66b90145318c6fbc1dae13e8ca1704110',
           'GVL_SCADA.st': '3fdc87469bb8330f4d5d4588e90b5a2ca7772f2976778593d2b10e473bce5f63',
           'PLC_PRG_ST.st': '5e3a6915b84df05da4c2bce950bf733f45ff377787477c6aed37acb2adf0166e',
           'SCADA_Post.st': '25a27c75013ce1ac3125305782d6508fafbc7dbad81d45baa720ea44b4d8d989',
           'SCADA_Pre.st': '12845031fd57fcc377c5337d8fdc058a42b76fa1c5dd3dbfdea9248bafe1651c'}
for filename, digest in trusted.items():
    path=folder/filename
    name=path.stem
    source=path.read_text(encoding='utf8')
    if hashlib.sha256(source.encode()).hexdigest() != digest:
        raise ValueError(f"Review modified source before running: {name}")
    declared=re.findall(r'^\s*(\w+) : ([^\n;]+);',source,re.M)
    body=source.rsplit('END_VAR',1)[-1].strip()
    parsed[name]=(declared,translate(body,name) if body else None)
class Unit:
    def __init__(self,n,ctx):
        self.ctx=ctx;decl,self.code=parsed[n]
        for tag,tp in decl:
            if tp=='R_TRIG':v=Edge()
            elif tp in parsed:v=Unit(tp,ctx)
            elif tp.startswith('ARRAY'):v=[0]*(int(tp.split('..')[1].split(']')[0])+1)
            else:v=0
            setattr(self,tag,v)
    def __call__(self,**kw):
        self.__dict__.update(kw)
        exec(self.code,self.ctx,self.__dict__)
def setup(scale=1.0,manual=False):
    global G,S,P,clock
    clock=0
    c={'TIME':lambda:clock}
    G=c['GVL']=Unit('GVL',c);S=c['GVL_SCADA']=Unit('GVL_SCADA',c)
    for n in ('SCADA_Pre','SCADA_Post','PLC_PRG_ST'):c[n]=Unit(n,c)
    P=c['PLC_PRG_ST']
    G.autoMode=not manual;G.manualMode=manual
    G.stopBtn=G.emergencyStop=True;G.ioScale=scale
    scan();scan()
def scan(ms=10):
    global clock
    clock+=ms;P()
    assert G.runLight==S.isRunning==G.entryconv==G.exitconv
    assert G.stopLight!=G.runLight
results=[]
def ok(what):
    results.append(what);print('PASS',len(results),what)
setup();assert S.ready and not S.isRunning and S.per1==0
ok('Idle with no output and no division by zero')
G.start=True;scan();assert S.isRunning and S.lastStart==1
S.stop_from_scada=True;scan();assert not S.isRunning and S.blockCode==3
S.stop_from_scada=False;scan();assert not S.isRunning
ok('Factory start -> SCADA stop -> release without restart')
S.start_from_scada=True;scan();assert S.isRunning and S.lastStart==2
G.stopBtn=False;scan();assert not S.isRunning and S.blockCode==2
G.stopBtn=True;scan();assert not S.isRunning
ok('SCADA start -> Factory stop -> release without restart')
G.start=False;scan();G.start=True;scan();assert S.isRunning and S.lastStart==1
ok('New Factory start with other start held')
G.emergencyStop=False;scan();assert not S.isRunning and S.blockCode==1
G.emergencyStop=True;scan();assert not S.isRunning
ok('Emergency input blocks restart until a new edge')
setup();G.start=True;S.stop_from_scada=True;scan();assert not S.isRunning
S.stop_from_scada=False;scan();assert not S.isRunning
ok('Simultaneous start and stop: stop priority')
setup();G.manualMode=True;scan();assert S.blockCode==4
G.autoMode=False;scan();assert S.ready and not S.isRunning
G.start=True;scan();assert G.emitterEnable
scan(800);assert not G.emitterEnable
G.straightVision=5;scan();assert not S.isRunning and G.count4==1
ok('Invalid selector, manual feed limit and manual completion')
setup();G.start=True;scan();G.chute1=1;scan();scan();assert G.count1==1
G.chute2=2;G.chute3=3;G.straightVision=4;scan()
assert S.total==4 and S.per1==S.per2==S.per3==S.per4==25
ok('Four confirmed outlets, held signal counted once, denominator includes straight')
G.straightVision=6;scan();assert G.count4==2
G.chute1=2;scan();assert S.wrongExit==1 and S.total==5
ok('Changed code without zero interval and wrong lane accounting')
G.resetBtn=True;scan();assert S.total==0 and S.isRunning
G.chute2=0;scan();G.chute2=2;scan();assert S.total==1
S.res=True;scan();assert S.total==0 and S.isRunning
ok('Separate reset edges; held reset cannot repeatedly clear counters')
for scale in (1,3):
    for lane,delay in enumerate((1875,4167,6459),1):
        setup(scale);G.start=True;G.visionsen=lane;scan();G.visionsen=0
        v='sorter%dturn'%lane
        scan(delay//scale-1);assert not getattr(G,v)
        scan(1);assert getattr(G,v)
        scan((1600+scale-1)//scale);assert not getattr(G,v)
        ok('Lane %s at %sx: threshold %s ms and release'%(lane,scale,delay//scale))
setup();G.start=True;G.visionsen=1;scan();G.visionsen=0;scan(750)
S.res=True;scan(125);S.res=False;scan(1000);assert G.sorter1turn
ok('Statistic reset keeps in-flight tracking')
setup();G.start=True;G.visionsen=1;scan();G.visionsen=0;scan(375)
G.ioScale=3;scan(500);assert G.sorter1turn
ok('Change from 1x to 3x during travel')
setup();G.start=True;scan();G.ioScale=0;scan();assert not S.isRunning and S.blockCode==5
G.ioScale=1;scan();assert not S.isRunning
ok('Zero after linked scale blocks motion and resume needs new start')
setup(0);G.start=True;scan();assert not S.ready and not S.isRunning and S.scaleUsed==0 and not S.scaleLinked and S.blockCode==5
ok('Missing speed link prevents startup')
setup();G.start=True;G.visionsen=1;scan();G.visionsen=0;scan(1000)
G.ioPaused=True;scan();scan(4000);G.ioPaused=False;G.start=False;scan()
G.start=True;scan();scan(875);assert G.sorter1turn
ok('Pause freezes travel; explicit restart resumes remaining distance')
setup();G.start=True
for i in range(65):G.visionsen=1+i%2;scan(1)
assert S.queueFault and not S.isRunning and S.blockCode==6
G.resetBtn=True;scan();scan();assert not S.queueFault and not S.isRunning
ok('Full queue blocks operation until acknowledged at rest')
setup();G.start=True;G.chute3=3;scan();G.ioReset=True;scan()
assert S.total==0 and not S.isRunning and S.blockCode==5
ok('Scene reset clears counts and stops')
print(len(results),'passed; offline subset only, not a native compiler or OPC test.')


import csv
with (folder.parent/'counts.csv').open() as stream:
    rows = list(csv.DictReader(stream))
assert len(rows) == 43
for row in rows:
    counts = [int(row[f'outlet{i}']) for i in range(1,5)]
    assert sum(counts) == int(row['total'])
print('Log agrees across all 43 records. Last counts:', counts)
