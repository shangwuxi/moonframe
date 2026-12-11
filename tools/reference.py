"""Standard-library-only, independent quadrature/Cholesky portal-frame oracle.
Original test tooling, MIT; not production code or counted MoonBit LOC.
Run python tools/reference.py --check to verify the checked-in reference fixture.
"""
import math, json, pathlib, sys

def reference(scale, horizontal, vertical):
    nodes = [(0.,0.),(0.,3.),(4.,3.),(4.,0.)]
    members = [(0,1),(1,2),(3,2)]
    n=12
    K=[[0.]*n for _ in range(n)]
    E,A,I=210000.*scale,20.,80.
    for a,b in members:
        dx=nodes[b][0]-nodes[a][0];dy=nodes[b][1]-nodes[a][1]
        L=math.hypot(dx,dy);c=dx/L;s=dy/L
        T=[[0.]*6 for _ in range(6)]
        for j in (0,3):
            T[j][j]=c;T[j][j+1]=s
            T[j+1][j]=-s;T[j+1][j+1]=c;T[j+2][j+2]=1.
        local=[[0.]*6 for _ in range(6)]
        for xi,w in ((-math.sqrt(3/5),5/9),(0.,8/9),(math.sqrt(3/5),5/9)):
            t=(xi+1)/2
            axial=[-1/L,0.,0.,1/L,0.,0.]
            curvature=[0.,(-6+12*t)/L**2,(-4+6*t)/L,0.,(6-12*t)/L**2,(-2+6*t)/L]
            for i in range(6):
                for j in range(6):
                    local[i][j]+=w*L/2*(E*A*axial[i]*axial[j]+E*I*curvature[i]*curvature[j])
        dofs=[3*a,3*a+1,3*a+2,3*b,3*b+1,3*b+2]
        for i in range(6):
            for j in range(6):
                K[dofs[i]][dofs[j]]+=sum(T[r][i]*local[r][q]*T[q][j] for r in range(6) for q in range(6))
    free=[3,4,5,6,7,8]
    f=[0.]*n;f[3]=horizontal;f[7]=vertical
    # Independent SPD Cholesky, rather than production pivoted/scaled LU.
    C=[[0.]*6 for _ in range(6)]
    for i in range(6):
        for j in range(i+1):
            v=K[free[i]][free[j]]-sum(C[i][k]*C[j][k] for k in range(j))
            C[i][j]=math.sqrt(v) if i==j else v/C[j][j]
    y=[0.]*6
    for i in range(6):y[i]=(f[free[i]]-sum(C[i][j]*y[j] for j in range(i)))/C[i][i]
    u=[0.]*n
    for i in range(5,-1,-1):u[free[i]]=(y[i]-sum(C[j][i]*u[free[j]] for j in range(i+1,6)))/C[i][i]
    reaction=[sum(K[i][j]*u[j] for j in range(n))-f[i] for i in range(n)]
    return dict(scale=scale,horizontal=horizontal,vertical=vertical,u=u,reactions=reaction)

records=[reference(s,h,v) for s,h,v in [(1.,10.,-20.),(0.01,-7.,-15.),(100.,21.,-3.),(1.,0.,-30.)]]
path=pathlib.Path(__file__).resolve().parent.parent/'tests'/'portal-reference.json'
if '--check' in sys.argv:
    existing=json.loads(path.read_text())
    assert len(existing)==len(records)
    for a,b in zip(existing,records):
        for key in ('u','reactions'):
            assert all(math.isclose(x,y,rel_tol=1e-11,abs_tol=1e-11) for x,y in zip(a[key],b[key]))
    print('Independent portal oracle: 4 fixtures verified')
else:
    path.parent.mkdir(exist_ok=True);path.write_text(json.dumps(records,indent=2)+'\n')
