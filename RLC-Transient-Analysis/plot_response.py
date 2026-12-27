"""Generate the annotated RLC response with NumPy and Matplotlib."""
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
from verify import poles, steady, weights, vectors

alpha = -poles[0].real
tau = 1 / alpha
amplitude = 2 * np.abs(vectors[:, 0] * weights[0])
t = np.linspace(0, .030, 30001)


def response(time):
    modes = np.exp(np.outer(poles, time)) * weights[:, None]
    return steady[:, None] + (vectors @ modes).real


def settling(index):
    """Refine the last ±2% crossing and check the envelope beyond 30 ms."""
    tol = .02 * abs(steady[index])
    assert amplitude[index] * np.exp(-alpha * t[-1]) < tol
    k = np.flatnonzero(abs(response(t)[index] - steady[index]) > tol)[-1]
    lo, hi = t[k:k+2]
    for _ in range(45):
        mid = (lo + hi) / 2
        if abs(response(mid)[index, 0] - steady[index]) > tol:
            lo = mid
        else:
            hi = mid
    return hi


if __name__ == '__main__':
    ink, teal, gold, blue = '#142f48', '#00786d', '#b74b12', '#3659aa'
    plt.rcParams.update({'font.size': 12, 'text.color': ink, 'axes.labelcolor': ink,
                         'xtick.color': ink, 'ytick.color': ink})
    fig, axes = plt.subplots(2, 2, figsize=(11, 7.7), width_ratios=[1.65, 1])
    fig.subplots_adjust(left=.085, right=.97, top=.79, bottom=.115, hspace=.63, wspace=.27)
    fig.text(.035,.939,'RLC switching response',weight='bold',fontsize=21)
    fig.text(.035,.884,f'Decay constant  τ = {tau*1000:.3f} ms     •     Envelope remaining at τ = {100/np.e:.1f}%',color=gold,weight='bold')
    fig.text(.035,.84,'Dashed curves bound the oscillation. The shaded region at right is the ±2% band.')
    for i,(a,b) in enumerate(axes):
        y = response(t)[i]
        target = steady[i]
        delta = amplitude[i] * np.exp(-alpha*t)
        ts = settling(i)*1000
        unit = ['V','A'][i]
        name = ['Capacitor voltage','Inductor current'][i]
        print(name, target, ts, y[-1])
        for ax in (a,b):
            ax.spines[['top','right']].set_visible(False)
            ax.spines[['bottom','left']].set_color('#b6c5cf')
            ax.grid(axis='y',color='#e4ebf1')
            ax.axhline(target,color=blue,ls=':',lw=1.8)
            ax.plot(1000*t,y,color=teal,lw=2.7)
            ax.set_xlabel('Time (ms)')
        a.set_title(f'{name}  •  {target:.3f} {unit} steady',loc='left',fontsize=13,weight='bold',color=blue,pad=10)
        a.set_ylabel(unit,rotation=0,labelpad=10)
        for sign in (-1,1):
            a.plot(1000*t,target+sign*delta,'--',lw=1.4,color=gold,alpha=.85)
        a.axvline(tau*1000,ls=':',color=gold,lw=1.8)
        a.text(tau*1000+.35,.92,'τ',transform=a.get_xaxis_transform(),color=gold,weight='bold',size=15)
        a.set_xlim(0,30)
        b.axhspan(.98*target,1.02*target,color='#d9e5fc',zorder=0)
        b.set_xlim(ts-2.5,ts+4.5)
        b.set_ylim(.935*target,1.065*target)
        b.set_yticks(target*np.array([.98,1,1.02]),['−2%','0%','+2%'])
        b.axvline(ts,ls='--',color=ink,lw=1.25)
        b.scatter(ts,response(ts/1000)[i,0],s=54,color=ink,zorder=5)
        b.set_title(f'Settled at {ts:.3f} ms',fontsize=13,weight='bold',loc='left',pad=10)
    fig.savefig(Path(__file__).with_name('response.png'),dpi=160)
