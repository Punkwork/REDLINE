import random, sys
ROWS=16; OTHER=["SAFEHOUSE","UPLINK","DEAD DROP","CONSOLE LAB","SIGNAL"]
def gen(seed):
    r=random.Random(seed)
    # node: dict(type, ice=count of ICE passed in rows 2-8,10-15 incl. this node, links)
    rows=[[{"t":"ICE","c":0}]]
    for row in range(2,ROWS):
        n=r.randint(3,4)
        if row==9:
            cur=[{"t":"ICE","c":p["c"]} for p in rows[-1]] # placeholder, counts carried
        prev=rows[-1]
        counts=sorted({p["c"] for p in prev})
        remaining_after=  sum(1 for x in range(row+1,ROWS) if x!=9)
        nodes=[]
        for k in range(n):
            c=counts[k%len(counts)] if k<len(counts) else r.choice(counts)
            if row==9:
                nodes.append({"t":"MINIBOSS" if k==0 else "ICE","c":c}); continue
            need=6-c   # ICE still needed in rows 2-8,10-15
            can_ice = need>=1
            can_other = (need<=remaining_after)
            if can_ice and can_other: t="ICE" if r.random()<need/(need+ (remaining_after+1-need)) else "OTHER"
            else: t="ICE" if can_ice else "OTHER"
            nodes.append({"t":t,"c":c+(1 if t=="ICE" else 0)})
        r.shuffle(nodes)
        # links: a node links to next-row nodes whose incoming count matches its own count
        rows.append(nodes)
    rows.append([{"t":"BOSS","c":6}])
    # build edges: prev node p -> next node q allowed iff q's count before itself == p.c
    def before(q,row): return q["c"]-(1 if q["t"]=="ICE" and row not in (1,9,16) else 0)
    edges=[]
    for ri in range(len(rows)-1):
        nxt=rows[ri+1]; e=[]
        for p in rows[ri]:
            opts=[j for j,q in enumerate(nxt) if before(q,ri+2)==p["c"]]
            r.shuffle(opts); e.append(sorted(opts[:r.randint(2,3)] if len(opts)>1 else opts))
        # every next node needs an incoming link
        for j,q in enumerate(nxt):
            if not any(j in x for x in e):
                cand=[i for i,p in enumerate(rows[ri]) if p["c"]==before(q,ri+2)]
                if not cand: return None
                e[r.choice(cand)].append(j)
        edges.append(e)
    # assign OTHER types evenly at random
    others=[q for row in rows for q in row if q["t"]=="OTHER"]
    pool=(OTHER*20)[:len(others)]; r.shuffle(pool)
    for q,t in zip(others,pool): q["t"]=t
    return rows,edges
def paths(rows,edges):
    out=[]
    def walk(ri,i,acc):
        acc=acc+[rows[ri][i]["t"]]
        if ri==len(rows)-1: out.append(acc); return
        for j in edges[ri][i]: walk(ri+1,j,acc)
    walk(0,0,[]); return out
ok=bad=0
_V1_RUN = __name__=="__main__" and "--v5" not in sys.argv and "--v6" not in sys.argv   # MAP-003f: import-safe; v1-v4 output unchanged
for s in (range(1000) if "--v2" not in sys.argv and _V1_RUN else []):
    g=gen(s)
    if not g: bad+=1; continue
    rows,edges=g
    good=all(len(p)==16 and p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS") and p.count("ICE")+ (p[8]=="MINIBOSS")==8 and sum(t not in("ICE","MINIBOSS","BOSS") for t in p)==7 for p in paths(rows,edges)) and all(3<=len(x)<=4 for x in rows[1:15])
    ok+=good; bad+= not good
if _V1_RUN:
    print("valid maps", ok, "of 1000 (rejected", bad, ")")
    rows,edges=gen(int(sys.argv[1]) if len(sys.argv)>1 and sys.argv[1].isdigit() else 3)
ab={"ICE":"ICE","MINIBOSS":"MINI","BOSS":"BOSS","SAFEHOUSE":"SAFE","UPLINK":"UPLK","DEAD DROP":"DROP","CONSOLE LAB":"LAB","SIGNAL":"SIG?"}
if _V1_RUN:
    for i,row in enumerate(rows): print("%2d  "%(i+1)+"  ".join("%-5s"%ab[q["t"]] for q in row))
    print("paths:",len(paths(rows,edges)))

# --- MAP-003c v2: guarantees and loose spacing (designer, 2026-11-22) ---
# Every path: at least 3 SAFEHOUSE + UPLINK combined, with at least 1 of each.
# Loose spacing: no more than 4 ICE Nodes in a row and no more than 4 non-ICE Nodes in a row on any path.
SU=("SAFEHOUSE","UPLINK")
def path_stats(rows,edges):
    best=None
    for p in paths(rows,edges):
        s=p.count("SAFEHOUSE"); u=p.count("UPLINK")
        if s+u<3 or s<1 or u<1: return p
    return None
def runs_ok(p):
    run=0; last=None
    for t in p[1:15]:
        k="ICE" if t in("ICE","MINIBOSS") else "OTHER"
        run=run+1 if k==last else 1; last=k
        if run>4: return False
    return True
def gen2(seed):
    r=random.Random(seed+100000)
    g=gen(seed)
    if not g: return None
    rows,edges=g
    for _ in range(200):   # repair: turn other Nodes on a failing path into SAFEHOUSE / UPLINK
        bad=None
        def walk(ri,i,acc):
            nonlocal bad
            if bad: return
            acc=acc+[(ri,i)]
            if ri==len(rows)-1:
                ts=[rows[a][b]["t"] for a,b in acc]; s=ts.count("SAFEHOUSE"); u=ts.count("UPLINK")
                if s+u<3 or s<1 or u<1: bad=(acc,s,u)
                return
            for j in edges[ri][i]: walk(ri+1,j,acc)
        walk(0,0,[])
        if not bad: break
        acc,s,u=bad
        cand=[(a,b) for a,b in acc if rows[a][b]["t"] not in("ICE","MINIBOSS","BOSS")+SU]
        if not cand: return None
        a,b=r.choice(cand); rows[a][b]["t"]="SAFEHOUSE" if s<=u else "UPLINK"
    else: return None
    if not all(runs_ok(p) for p in paths(rows,edges)): return None
    return rows,edges
if __name__=="__main__" and "--v2" in sys.argv:
    ok=0; tries=0; seed=0; made=[]
    while ok<200:
        g=gen2(seed); seed+=1; tries+=1
        if g:
            ok+=1; made.append(g)
            for p in paths(*g):
                s=p.count("SAFEHOUSE"); u=p.count("UPLINK")
                assert p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS") and p.count("ICE")+(p[8]=="MINIBOSS")==8 and s+u>=3 and s>=1 and u>=1 and runs_ok(p)
    print("v2: 200 valid maps from %d seeds (%.0f%% accepted); every path checked" % (tries, 100*200/tries))
    rows,edges=made[3]
    for i,row in enumerate(rows): print("%2d  "%(i+1)+"  ".join("%-5s"%ab[q["t"]] for q in row))
    print("paths:",len(paths(rows,edges)))

# --- MAP-003d v3: every path has at least 1 of each non-ICE Node type 3–8 (designer, 2026-11-22) ---
# Types: Black Market Uplink, Uplink with Clinic, DEAD DROP, Console Lab, SAFEHOUSE, SIGNAL UNCLEAR.
# 7 other Nodes per path: one of each type, plus one free slot. The Clinic counts as an Uplink, so the
# MAP-003c rule (3+ SAFEHOUSE + Uplink, 1+ each) holds automatically.
SIX=["UPLINK","CLINIC","DEAD DROP","CONSOLE LAB","SAFEHOUSE","SIGNAL"]
ab["CLINIC"]="CLNC"
def gen3(seed):
    r=random.Random(seed+200000)
    g=gen(seed)
    if not g: return None
    rows,edges=g
    others=[q for row in rows for q in row if q["t"] not in("ICE","MINIBOSS","BOSS")]
    pool=(SIX*10)[:len(others)]; r.shuffle(pool)
    for q,t in zip(others,pool): q["t"]=t
    for _ in range(400):
        bad=None
        def walk(ri,i,acc):
            nonlocal bad
            if bad: return
            acc=acc+[(ri,i)]
            if ri==len(rows)-1:
                ts=[rows[a][b]["t"] for a,b in acc]
                miss=[t for t in SIX if t not in ts]
                if miss: bad=(acc,ts,miss)
                return
            for j in edges[ri][i]: walk(ri+1,j,acc)
        walk(0,0,[])
        if not bad: break
        acc,ts,miss=bad
        cand=[(a,b) for a,b in acc if rows[a][b]["t"] in SIX and ts.count(rows[a][b]["t"])>1]
        if not cand: return None
        a,b=r.choice(cand); rows[a][b]["t"]=r.choice(miss)
    else: return None
    if not all(runs_ok(p) for p in paths(rows,edges)): return None
    return rows,edges
if __name__=="__main__" and "--v3" in sys.argv:
    ok=0; seed=0; made=[]
    while ok<200 and seed<20000:
        g=gen3(seed); seed+=1
        if g:
            ok+=1; made.append(g)
            for p in paths(*g):
                assert p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS") and p.count("ICE")+(p[8]=="MINIBOSS")==8
                assert all(t in p for t in SIX) and runs_ok(p)
                s=p.count("SAFEHOUSE"); u=p.count("UPLINK")+p.count("CLINIC")
                assert s+u>=3 and s>=1 and u>=1
    print("v3: %d valid maps from %d seeds (%.0f%% accepted); every path checked" % (ok, seed, 100*ok/seed))
    rows,edges=made[0]
    for i,row in enumerate(rows): print("%2d  "%(i+1)+"  ".join("%-5s"%ab[q["t"]] for q in row))
    print("paths:",len(paths(rows,edges)))

# --- MAP-003e v4: Uplink and Clinic merged (designer, 2026-11-22) ---
# Five other Node types; every path has 1+ of each and 3+ SAFEHOUSE + UPLINK combined (2 free slots).
FIVE=["UPLINK","DEAD DROP","CONSOLE LAB","SAFEHOUSE","SIGNAL"]
def gen4(seed):
    r=random.Random(seed+300000)
    g=gen(seed)
    if not g: return None
    rows,edges=g
    others=[q for row in rows for q in row if q["t"] not in("ICE","MINIBOSS","BOSS")]
    pool=(FIVE*10)[:len(others)]; r.shuffle(pool)
    for q,t in zip(others,pool): q["t"]=t
    for _ in range(500):
        bad=None
        def walk(ri,i,acc):
            nonlocal bad
            if bad: return
            acc=acc+[(ri,i)]
            if ri==len(rows)-1:
                ts=[rows[a][b]["t"] for a,b in acc]
                miss=[t for t in FIVE if t not in ts]
                if not miss and ts.count("SAFEHOUSE")+ts.count("UPLINK")<3: miss=["SAFEHOUSE","UPLINK"]
                if miss: bad=(acc,ts,miss)
                return
            for j in edges[ri][i]: walk(ri+1,j,acc)
        walk(0,0,[])
        if not bad: break
        acc,ts,miss=bad
        su=ts.count("SAFEHOUSE")+ts.count("UPLINK")
        cand=[(a,b) for a,b in acc if rows[a][b]["t"] in FIVE and ts.count(rows[a][b]["t"])>1
              and not (rows[a][b]["t"] in("SAFEHOUSE","UPLINK") and su<=3)]
        if not cand: return None
        a,b=r.choice(cand); rows[a][b]["t"]=r.choice(miss)
    else: return None
    if not all(runs_ok(p) for p in paths(rows,edges)): return None
    return rows,edges
if __name__=="__main__" and "--v4" in sys.argv:
    ok=0; seed=0; made=[]
    while ok<200 and seed<20000:
        g=gen4(seed); seed+=1
        if g:
            ok+=1; made.append(g)
            for p in paths(*g):
                assert p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS") and p.count("ICE")+(p[8]=="MINIBOSS")==8
                assert all(t in p for t in FIVE) and runs_ok(p) and p.count("SAFEHOUSE")+p.count("UPLINK")>=3
    print("v4: %d valid maps from %d seeds (%.0f%% accepted); every path checked" % (ok, seed, 100*ok/seed))
    rows,edges=made[0]
    for i,row in enumerate(rows): print("%2d  "%(i+1)+"  ".join("%-5s"%ab[q["t"]] for q in row))
    print("paths:",len(paths(rows,edges)))

# --- MAP-003f v5: Uplink distribution (designer, 2026-11-27) ---
# Every complete route: 16 Nodes; row 1 ICE; row 9 one MINIBOSS + standard ICE; row 16 BOSS; 3-4 Nodes per
# row 2-15; exactly 8 ICE (MINIBOSS counts) and 7 non-combat Nodes whose (UPLINK, SAFEHOUSE, DEAD DROP,
# CONSOLE LAB, SIGNAL) counts are one of V5_DISTRIBUTIONS; MAP-003c spacing (at most 4 ICE or 4 non-ICE Nodes
# in a row, rows 1-15). V4's repair-and-reject was replaced by construction (report: MAP003F_V5_REPORT.md):
#   1. skeleton: ICE/non-ICE layout built row by row. Each Node carries its ICE count (as v1-v4) and the
#      longest ICE / non-ICE run of any route reaching it; a link is made only if the merged state can still
#      be completed (_v5_feasible, an exact table), so no route can break the counts or the spacing and no
#      Node is left without a way forward;
#   2. types: exact backtracking search over non-combat Nodes in row order. Each Node keeps, over every route
#      reaching it, the minimum of each type count and the maximum Uplink count; a type is placed only if some
#      completion still satisfies every one of those routes (_v5_types_ok). Bounded by V5_LIMITS.
# Deterministic: one random.Random per seed, seeded with a string (independent of PYTHONHASHSEED).
# Failures are reported (status "failed" + reason + counters); constraints are never relaxed.
V5_TYPES=("UPLINK","SAFEHOUSE","DEAD DROP","CONSOLE LAB","SIGNAL")
V5_DISTRIBUTIONS=((3,1,1,1,1),(2,2,1,1,1),(2,1,2,1,1),(2,1,1,2,1),(2,1,1,1,2))
V5_ROWS=16; V5_MINI=8; V5_LAST=14      # row indices: row 9 = index 8, row 15 = index 14
V5_ICE_FREE=6; V5_OTHER=7; V5_MAX_RUN=4  # ICE in rows 2-8 and 10-15; non-combat per route; spacing
V5_WEIGHTS=(2.2,1.2,1.2,1.2,1.2)  # mean count per route over the five distributions
V5_LIMITS={"skeleton_attempts":40,"row_attempts":30,"type_attempts":4,"type_steps":5000}
_V5_FREE=[i for i in range(1,V5_LAST+1) if i!=V5_MINI]
def _v5_free_after(idx): return sum(1 for i in _V5_FREE if i>idx)
def _v5_kinds(idx): return ("ICE",) if idx==V5_MINI else ("ICE","OTHER")
def _v5_inc(idx,kind): return 1 if kind=="ICE" and idx!=V5_MINI else 0
def _v5_adv(mi,mo,kind): return (mi+1 if mi else 1,0) if kind=="ICE" else (0,mo+1 if mo else 1)
_v5_memo={}
def _v5_feasible(idx,c,mi,mo):
    """Can a Node at row index idx (ICE count c, longest ICE run mi / non-ICE run mo over its routes) be completed?"""
    key=(idx,c,mi,mo)
    if key in _v5_memo: return _v5_memo[key]
    if mi>V5_MAX_RUN or mo>V5_MAX_RUN or c>V5_ICE_FREE or V5_ICE_FREE-c>_v5_free_after(idx): ok=False
    elif idx==V5_LAST: ok=(c==V5_ICE_FREE)
    else: ok=any(_v5_feasible(idx+1,c+_v5_inc(idx+1,k),*_v5_adv(mi,mo,k)) for k in _v5_kinds(idx+1))
    _v5_memo[key]=ok; return ok
def _v5_row(r,prev,idx):
    kids=[]; links=[[] for _ in prev]
    def merged(p,q):
        mi,mo=_v5_adv(p["mi"],p["mo"],q["k"]); return max(q["mi"],mi),max(q["mo"],mo)
    def can_link(i,j):
        p,q=prev[i],kids[j]
        return j not in links[i] and q["c"]==p["c"]+_v5_inc(idx,q["k"]) and _v5_feasible(idx,q["c"],*merged(p,q))
    def link(i,j):
        q=kids[j]; q["mi"],q["mo"]=merged(prev[i],q); links[i].append(j)
    def new(i,k):
        p=prev[i]; kids.append({"k":k,"c":p["c"]+_v5_inc(idx,k),"mi":0,"mo":0}); link(i,len(kids)-1)
    def opts(i):
        p=prev[i]; return [k for k in _v5_kinds(idx) if _v5_feasible(idx,p["c"]+_v5_inc(idx,k),*_v5_adv(p["mi"],p["mo"],k))]
    order=list(range(len(prev))); r.shuffle(order)
    for i in order:                                  # every parent gets a child it can legally continue into
        ks=opts(i)
        if not ks: return None
        if len(ks)==2:                               # spread ICE like v1: P(ICE) = ICE still needed / rows left
            need=V5_ICE_FREE-prev[i]["c"]; left=_v5_free_after(idx-1)
            ks=["ICE","OTHER"] if r.random()<need/left else ["OTHER","ICE"]
        done=False
        for k in ks:
            ex=[j for j,q in enumerate(kids) if q["k"]==k and can_link(i,j)]
            if ex and (len(kids)>=4 or r.random()<0.5): link(i,r.choice(ex)); done=True; break
            if len(kids)<4: new(i,k); done=True; break
            if ex: link(i,r.choice(ex)); done=True; break
        if not done: return None
    target=r.randint(3,4)
    while len(kids)<target:                          # 3-4 Nodes per row
        i=r.randrange(len(prev)); new(i,r.choice(opts(i)))
    for i in order:                                  # branching: 2-3 choices where the rules allow
        want=r.randint(2,3); cand=list(range(len(kids))); r.shuffle(cand)
        for j in cand:
            if len(links[i])>=want: break
            if can_link(i,j): link(i,j)
    if idx==V5_MINI:                                 # one MINIBOSS; every route into it has an ICE alternative
        cand=list(range(len(kids))); r.shuffle(cand)
        for j in cand:
            ps=[i for i in range(len(prev)) if j in links[i]]
            for i in ps:
                if len(links[i])<2:
                    alt=[x for x in range(len(kids)) if x!=j and can_link(i,x)]
                    if alt: link(i,r.choice(alt))
            if all(len(links[i])>=2 for i in ps): kids[j]["mini"]=True; break
        else: return None
    for l in links: l.sort()
    return kids,links
def _v5_skeleton(r,limits,stats):
    rows=[[{"k":"ICE","c":0,"mi":1,"mo":0}]]; edges=[]
    for idx in range(1,V5_LAST+1):
        for _ in range(limits["row_attempts"]):
            res=_v5_row(r,rows[-1],idx)
            if res: break
            stats["row_retries"]+=1
        else: return None
        kids,links=res; rows.append(kids); edges.append(links)
    if any(q["c"]!=V5_ICE_FREE for q in rows[-1]): return None
    rows.append([{"k":"BOSS","c":V5_ICE_FREE,"mi":0,"mo":0}]); edges.append([[0] for _ in rows[-2]])
    return rows,edges
def _v5_types_ok(s,left):
    """s = (min UPLINK, max UPLINK, min SAFEHOUSE, min DEAD DROP, min CONSOLE LAB, min SIGNAL) over every route
    reaching the Node; left = non-combat Nodes still to come. True if one completion suits every such route."""
    lo_u=max(0,2-s[0]); hi_u=3-s[1]
    return lo_u<=hi_u and lo_u+sum(max(0,1-x) for x in s[2:])<=left
def _v5_types(r,rows,edges,limits,stats):
    par={(ri+1,j):[i for i in range(len(rows[ri])) if j in edges[ri][i]] for ri in range(len(rows)-1) for j in range(len(rows[ri+1]))}
    flat=[(ri,j) for ri in range(1,len(rows)) for j in range(len(rows[ri]))]
    S={(0,0):(0,0,0,0,0,0)}; NC={(0,0):0}; T={}; steps=[0]
    def base(ri,j):
        ps=[S[(ri-1,i)] for i in par[(ri,j)]]
        ncs={NC[(ri-1,i)] for i in par[(ri,j)]}
        assert len(ncs)==1, "skeleton invariant broken: parents disagree on non-combat count"
        return (min(p[0] for p in ps),max(p[1] for p in ps))+tuple(min(p[k] for p in ps) for k in range(2,6)),ncs.pop()
    def dfs(n):
        if n==len(flat): return True
        steps[0]+=1
        if steps[0]>limits["type_steps"]: return False
        ri,j=flat[n]; b,nc=base(ri,j); k=rows[ri][j]["k"]
        if k!="OTHER":
            if not _v5_types_ok(b,V5_OTHER-nc): return False
            S[(ri,j)]=b; NC[(ri,j)]=nc; return dfs(n+1)
        order=[]; pool=list(range(5))                 # weighted order: no positional bias (see report)
        while pool:
            x=r.random()*sum(V5_WEIGHTS[t] for t in pool)
            for t in pool:
                x-=V5_WEIGHTS[t]
                if x<0: break
            order.append(t); pool.remove(t)
        for t in order:
            s=list(b)
            if t==0: s[0]+=1; s[1]+=1
            else: s[t+1]+=1
            s=tuple(s)
            if _v5_types_ok(s,V5_OTHER-nc-1):
                S[(ri,j)]=s; NC[(ri,j)]=nc+1; T[(ri,j)]=V5_TYPES[t]
                if dfs(n+1): return True
                if steps[0]>limits["type_steps"]: return False   # hard stop: no further tries once over budget
        return False
    ok=dfs(0); stats["type_steps"]+=steps[0]
    if ok:
        for (ri,j),t in T.items(): rows[ri][j]["t"]=t
    return ok
def gen5(seed,limits=V5_LIMITS):
    """MAP-003f map for an integer seed. Returns dict(status "ok"|"failed", seed, rows, edges, stats, reason).
    rows/edges use the v1-v4 layout: rows[ri][i]["t"] is the Node type, edges[ri][i] the next-row indices."""
    r=random.Random("MAP-003f/V5/%d"%seed)
    stats={"skeleton_attempts":0,"row_retries":0,"type_attempts":0,"type_steps":0}
    for _ in range(limits["skeleton_attempts"]):
        stats["skeleton_attempts"]+=1
        sk=_v5_skeleton(r,limits,stats)
        if sk is None: continue
        rows,edges=sk
        for _ in range(limits["type_attempts"]):
            stats["type_attempts"]+=1
            if _v5_types(r,rows,edges,limits,stats):
                out=[]
                for ri,row in enumerate(rows):
                    out.append([])
                    for q in row:
                        t=q.get("t") or ("BOSS" if q["k"]=="BOSS" else "MINIBOSS" if q.get("mini") else "ICE")
                        out[-1].append({"t":t,"c":q["c"]})
                return {"status":"ok","seed":seed,"rows":out,"edges":edges,"stats":stats,"reason":None}
    return {"status":"failed","seed":seed,"rows":None,"edges":None,"stats":stats,
            "reason":"no valid map within limits %r (constraints not relaxed)"%(limits,)}
def v5_json(m):
    """Map as JSON-ready data. The MINIBOSS is a category only: identity and ability are chosen on entry (MINIBOSS-003)."""
    return {"version":"V5","decision":"MAP-003f","seed":m["seed"],
            "rows":[[{"id":"r%dn%d"%(ri+1,i),"type":q["t"],"next":["r%dn%d"%(ri+2,j) for j in (m["edges"][ri][i] if ri<len(m["edges"]) else [])]}
                     for i,q in enumerate(row)] for ri,row in enumerate(m["rows"])]}
def v5_render(m):
    a=dict(ab,SIGNAL="SIG?")
    lines=[]
    for ri,row in enumerate(m["rows"]):
        cells=["%d:%-5s"%(i,a[q["t"]]) for i,q in enumerate(row)]
        nxt="" if ri>=len(m["edges"]) else "   -> "+" ".join("%d>%s"%(i,",".join(map(str,e))) for i,e in enumerate(m["edges"][ri]))
        lines.append(("%2d  %s%s"%(ri+1,"  ".join(cells),nxt)).rstrip())
    return "\n".join(lines)
if __name__=="__main__" and "--v5" in sys.argv:
    import time
    t0=time.time(); ok=0; seed=0; made=[]
    while ok<200 and seed<20000:
        m=gen5(seed); seed+=1
        if m["status"]=="ok":
            ok+=1; made.append(m)
            for p in paths(m["rows"],m["edges"]):
                assert len(p)==16 and p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS")
                assert p.count("ICE")+p.count("MINIBOSS")==8 and tuple(p.count(t) for t in V5_TYPES) in V5_DISTRIBUTIONS
                ks=["I" if t in("ICE","MINIBOSS") else "O" for t in p[:15]]   # spacing, rows 1-15
                assert all(len(set(ks[i:i+V5_MAX_RUN+1]))>1 for i in range(15-V5_MAX_RUN))
    print("v5: %d valid maps from %d seeds (%.0f%% accepted) in %.1fs; every path checked; full validation: validate_map003_v5.py"%(ok,seed,100*ok/seed,time.time()-t0))
    s=[int(x) for x in sys.argv[1:] if x.isdigit()]
    m=gen5(s[0]) if s else made[0]
    print("seed",m["seed"]); print(v5_render(m)); print("paths:",len(paths(m["rows"],m["edges"])))

# --- MAP-004 v6: Slay the Spire-style paths, EASTER EGG, fewer Uplinks (designer, 2026-11-29) ---
# Designer (Playtest 15): paths mustn't cross all over the place, so choosing a path limits your options (Slay the
# Spire's map generator as reference); only ICE may follow a Node of the same type; at most 2 Uplinks up to the Sentry
# (the Mini-Boss); an EASTER EGG Node mandatorily at row 10, just after the Sentry (EASTER-EGG-001).
# Construction:
#   1. paths: a 7-column grid. Rows 2-9 grow from the Opening Node, rows 11-15 from the EASTER EGG. As in Slay the
#      Spire, V6_PATHS walks start in random columns (the first two apart) and step to column -1, 0 or +1, never
#      across a link already drawn; the Nodes are the cells walked. Each row keeps 3-4 Nodes (MAP-003); row 9's
#      Nodes all lead to the EASTER EGG (row 10), row 15's to the boss (row 16).
#   2. types: exact backtracking search in row order. Every route: 8 encounters before the boss (row 1, 6 ICE in
#      rows 2-8 and 11-15, row 9), 6 other Nodes in those rows with 1-2 UPLINKS and at least 1 each of SAFEHOUSE,
#      DEAD DROP, CONSOLE LAB and SIGNAL, plus the EASTER EGG; at most 4 ICE or 4 non-ICE Nodes in a row (MAP-003c;
#      the EASTER EGG counts as non-ICE); no link joins two Nodes of the same type unless both are ICE. Map-wide: at
#      most V6_UPLINK_EARLY Uplinks in rows 2-8 and V6_UPLINK_MAX in all.
#   3. the Sentry: one row-9 Node each of whose parents also leads to another row-9 (ICE) Node.
# Output adds each Node's grid column ("col") so the map is drawn as built. Deterministic per seed.
V6_COLS=7; V6_PATHS=5
V6_EE=9; V6_LAST=14; V6_ROWS_LAST=15                     # row indices: row 10 = 9, row 15 = 14, row 16 = 15
V6_FREE=[i for i in range(1,V6_LAST+1) if i not in (V5_MINI,V6_EE)]   # rows 2-8 and 11-15
V6_ICE=6; V6_OTHER=6
V6_UPLINK_EARLY=2; V6_UPLINK_MAX=5
V6_OTHER_TYPES=("UPLINK","SAFEHOUSE","DEAD DROP","CONSOLE LAB","SIGNAL")
V6_WEIGHTS=(0.6,1.2,1.2,1.2,1.2)
V6_LIMITS={"attempts":400,"segment_attempts":400,"type_steps":20000}
def _v6_cross(links,a,b):
    return any((a-x)*(b-y)<0 for x,y in links)
def _v6_segment(r,first,last):
    """Rows first..last (indices) walked Slay the Spire style. Returns ({row: sorted cols}, {(row,col): set(next cols)})."""
    for _ in range(V6_LIMITS["segment_attempts"]):
        cells={i:set() for i in range(first,last+1)}; nxt={}; ok=True
        starts=[]
        for p in range(V6_PATHS):
            c=r.randrange(V6_COLS)
            while p==1 and c==starts[0]: c=r.randrange(V6_COLS)
            starts.append(c)
        for c in starts:
            cells[first].add(c)
            for row in range(first,last):
                used=[(a,b) for (rr,a),bs in nxt.items() if rr==row for b in bs]
                opts=[d for d in (c-1,c,c+1) if 0<=d<V6_COLS and not _v6_cross(used,c,d)]
                if not opts: ok=False; break
                d=r.choice(opts); nxt.setdefault((row,c),set()).add(d); cells[row+1].add(d); c=d
            if not ok: break
        if ok and all(3<=len(cells[i])<=4 for i in cells):
            return {i:sorted(v) for i,v in cells.items()},nxt
    return None
def _v6_layout(r):
    a=_v6_segment(r,1,V5_MINI); b=_v6_segment(r,V6_EE+1,V6_LAST)
    if not a or not b: return None
    cols={0:[3],V6_EE:[3],V6_ROWS_LAST:[3]}; cols.update(a[0]); cols.update(b[0])
    nxt={(0,3):set(cols[1]),(V6_EE,3):set(cols[V6_EE+1])}
    nxt.update(a[1]); nxt.update(b[1])
    for c in cols[V5_MINI]: nxt[(V5_MINI,c)]={3}
    for c in cols[V6_LAST]: nxt[(V6_LAST,c)]={3}
    rows=[[{"col":c} for c in cols[i]] for i in range(V6_ROWS_LAST+1)]
    edges=[[sorted(cols[i+1].index(d) for d in nxt[(i,q["col"])]) for q in rows[i]] for i in range(V6_ROWS_LAST)]
    return rows,edges
def _v6_types(r,rows,edges,stats):
    par={(ri+1,j):[i for i in range(len(rows[ri])) if j in edges[ri][i]] for ri in range(len(rows)-1) for j in range(len(rows[ri+1]))}
    # Per Node, over every route reaching it: ICE count c (all routes must agree), (min UPLINK, max UPLINK, min
    # SAFEHOUSE, min DEAD DROP, min CONSOLE LAB, min SIGNAL), longest ICE run mi / non-ICE run mo ending here.
    S={}; T={}; ups={"early":0,"all":0}; steps=[0]
    flat=[(ri,j) for ri in range(len(rows)) for j in range(len(rows[ri]))]
    def fixed(ri):
        if ri==0 or ri==V5_MINI: return "ICE"
        if ri==V6_EE: return "EASTER EGG"
        if ri==V6_ROWS_LAST: return "BOSS"
        return None
    def state(ri,j,t):
        if ri==0: return {"c":0,"lo":(0,0,0,0,0,0),"mi":1,"mo":0}
        ps=[S[(ri-1,i)] for i in par[(ri,j)]]
        if len({p["c"] for p in ps})!=1: return None
        if t!="ICE" and any(T[(ri-1,i)]==t for i in par[(ri,j)]): return None   # MAP-004: only ICE follows its own type
        c=ps[0]["c"]
        lo=[min(p["lo"][0] for p in ps),max(p["lo"][1] for p in ps)]+[min(p["lo"][k] for p in ps) for k in range(2,6)]
        mi=max(p["mi"] for p in ps); mo=max(p["mo"] for p in ps)
        if t=="BOSS": return {"c":c,"lo":tuple(lo),"mi":0,"mo":0} if c==V6_ICE else None
        if t=="ICE":
            c+=1 if ri in V6_FREE else 0; mi+=1; mo=0
        else:
            mo+=1; mi=0
            if t in V6_OTHER_TYPES:
                k=V6_OTHER_TYPES.index(t)
                if k==0: lo[0]+=1; lo[1]+=1
                else: lo[k+1]+=1
        if mi>V5_MAX_RUN or mo>V5_MAX_RUN: return None
        left=sum(1 for x in V6_FREE if x>ri); nc=sum(1 for x in V6_FREE if x<=ri)-c
        if c>V6_ICE or nc>V6_OTHER or V6_ICE-c>left or V6_OTHER-nc>left: return None
        lo_u=max(0,1-lo[0]); hi_u=2-lo[1]
        if lo_u>hi_u or lo_u+sum(max(0,1-x) for x in lo[2:])>V6_OTHER-nc: return None
        return {"c":c,"lo":tuple(lo),"mi":mi,"mo":mo}
    def dfs(n):
        if n==len(flat): return True
        steps[0]+=1
        if steps[0]>V6_LIMITS["type_steps"]: return False
        ri,j=flat[n]; f=fixed(ri)
        if f: opts=[f]
        else:
            need=V6_ICE-S[(ri-1,par[(ri,j)][0])]["c"]; left=sum(1 for x in V6_FREE if x>=ri)
            pool=list(range(5)); others=[]
            while pool:                                  # weighted order of the other types (Uplinks rarer)
                x=r.random()*sum(V6_WEIGHTS[t] for t in pool)
                for t in pool:
                    x-=V6_WEIGHTS[t]
                    if x<0: break
                others.append(V6_OTHER_TYPES[t]); pool.remove(t)
            opts=(["ICE"]+others) if r.random()<need/max(1,left) else (others[:2]+["ICE"]+others[2:])
        for t in opts:
            early=1 if ri<V5_MINI else 0
            if t=="UPLINK" and (ups["all"]>=V6_UPLINK_MAX or (early and ups["early"]>=V6_UPLINK_EARLY)): continue
            s=state(ri,j,t)
            if s is None: continue
            S[(ri,j)]=s; T[(ri,j)]=t
            if t=="UPLINK": ups["all"]+=1; ups["early"]+=early
            if dfs(n+1): return True
            if t=="UPLINK": ups["all"]-=1; ups["early"]-=early
            del S[(ri,j)]; del T[(ri,j)]
            if steps[0]>V6_LIMITS["type_steps"]: return False
        return False
    ok=dfs(0); stats["type_steps"]+=steps[0]
    return T if ok else None
def gen6(seed):
    """MAP-004 map for an integer seed: dict(status "ok"|"failed", seed, rows (each Node {"t","col"}), edges, stats, reason)."""
    r=random.Random("MAP-004/V6/%d"%seed)
    stats={"attempts":0,"type_steps":0}
    for _ in range(V6_LIMITS["attempts"]):
        stats["attempts"]+=1
        lay=_v6_layout(r)
        if lay is None: continue
        rows,edges=lay
        prev=V5_MINI-1
        cand=[j for j in range(len(rows[V5_MINI])) if all(len(edges[prev][i])>=2 for i in range(len(rows[prev])) if j in edges[prev][i])]
        if not cand: continue
        T=_v6_types(r,rows,edges,stats)
        if T is None: continue
        mini=r.choice(cand)
        out=[[{"t":("MINIBOSS" if ri==V5_MINI and j==mini else T[(ri,j)]),"col":q["col"]} for j,q in enumerate(row)] for ri,row in enumerate(rows)]
        return {"status":"ok","seed":seed,"rows":out,"edges":edges,"stats":stats,"reason":None}
    return {"status":"failed","seed":seed,"rows":None,"edges":None,"stats":stats,"reason":"no valid map within limits (constraints not relaxed)"}
def v6_json(m):
    """Map as JSON-ready data, with each Node's grid column. MINIBOSS is the Sentry, BOSS the Central Intelligence."""
    return {"version":"V6","decision":"MAP-004","seed":m["seed"],
            "rows":[[{"id":"r%dn%d"%(ri+1,i),"type":q["t"],"col":q["col"],"next":["r%dn%d"%(ri+2,j) for j in (m["edges"][ri][i] if ri<len(m["edges"]) else [])]}
                     for i,q in enumerate(row)] for ri,row in enumerate(m["rows"])]}
def v6_check(m,sentry_all=False,starts=False):
    """Every rule MAP-004 promises, on every route and map-wide. Returns a list of problems (empty = valid).
    sentry_all (MAP-005): row 9 is the Sentry alone, so every route passes through it.
    starts (OPEN-003): row 1 has 2 or 3 starting points (else the one Opening Node)."""
    bad=[]; rows,edges=m["rows"],m["edges"]
    if starts and not 2<=len(rows[0])<=3: bad.append("row 1 has %d starting points"%len(rows[0]))
    single=(V6_EE,V5_MINI) if sentry_all else (V6_EE,)
    for ri in range(1,V6_LAST+1):
        if ri not in single and not 3<=len(rows[ri])<=4: bad.append("row %d has %d Nodes"%(ri+1,len(rows[ri])))
    if sentry_all and (len(rows[V5_MINI])!=1 or rows[V5_MINI][0]["t"]!="MINIBOSS"): bad.append("row 9 is not the Sentry alone")
    if len(rows[V6_EE])!=1 or rows[V6_EE][0]["t"]!="EASTER EGG": bad.append("row 10 is not one EASTER EGG")
    if sum(q["t"]=="MINIBOSS" for q in rows[V5_MINI])!=1: bad.append("row 9 needs exactly one Sentry")
    for ri in range(len(edges)):
        e=[(rows[ri][i]["col"],rows[ri+1][j]["col"]) for i in range(len(rows[ri])) for j in edges[ri][i]]
        if any((a-x)*(b-y)<0 for a,b in e for x,y in e): bad.append("links cross between rows %d and %d"%(ri+1,ri+2))
        for i in range(len(rows[ri])):
            for j in edges[ri][i]:
                t=rows[ri][i]["t"]
                if t==rows[ri+1][j]["t"] and t!="ICE": bad.append("%s follows %s (row %d)"%(t,t,ri+2))
    early=sum(q["t"]=="UPLINK" for ri in range(1,V5_MINI) for q in rows[ri])
    if early>V6_UPLINK_EARLY: bad.append("%d Uplinks before the Sentry"%early)
    if sum(q["t"]=="UPLINK" for row in rows for q in row)>V6_UPLINK_MAX: bad.append("too many Uplinks")
    for p in paths(rows,edges):
        if not(len(p)==16 and p[0]=="ICE" and p[15]=="BOSS" and p[8] in("ICE","MINIBOSS") and p[9]=="EASTER EGG"): bad.append("route shape"); break
        if sentry_all and p[8]!="MINIBOSS": bad.append("a route misses the Sentry"); break
        if p.count("ICE")+p.count("MINIBOSS")!=8: bad.append("route with %d encounters"%(p.count("ICE")+p.count("MINIBOSS"))); break
        if not 1<=p.count("UPLINK")<=2 or any(p.count(t)<1 for t in V6_OTHER_TYPES[1:]) or sum(p.count(t) for t in V6_OTHER_TYPES)!=V6_OTHER:
            bad.append("route mix %s"%[p.count(t) for t in V6_OTHER_TYPES]); break
        ks=["I" if t in("ICE","MINIBOSS") else "O" for t in p[:15]]
        if not all(len(set(ks[i:i+V5_MAX_RUN+1]))>1 for i in range(15-V5_MAX_RUN)): bad.append("spacing"); break
    return bad
# --- MAP-005 v7: every route passes through the Sentry (designer, 2026-12-01) ---
# Designer: "let's ensure that all paths route through the sentry". As v6, but row 9 is one Node, the Sentry (column 3),
# like row 10's EASTER EGG: rows 2-8 grow from the Opening Node and every row-8 Node leads to the Sentry, which leads
# to the EASTER EGG. Links converging on one Node never cross. Every route still has 8 encounters (row 1, 6 ICE in
# rows 2-8 and 11-15, the Sentry) and the same 7 other Nodes; v6_check(sentry_all=True) checks it all.
def _v7_layout(r):
    a=_v6_segment(r,1,V5_MINI-1); b=_v6_segment(r,V6_EE+1,V6_LAST)
    if not a or not b: return None
    cols={0:[3],V5_MINI:[3],V6_EE:[3],V6_ROWS_LAST:[3]}; cols.update(a[0]); cols.update(b[0])
    nxt={(0,3):set(cols[1]),(V5_MINI,3):{3},(V6_EE,3):set(cols[V6_EE+1])}
    nxt.update(a[1]); nxt.update(b[1])
    for c in cols[V5_MINI-1]: nxt[(V5_MINI-1,c)]={3}
    for c in cols[V6_LAST]: nxt[(V6_LAST,c)]={3}
    rows=[[{"col":c} for c in cols[i]] for i in range(V6_ROWS_LAST+1)]
    edges=[[sorted(cols[i+1].index(d) for d in nxt[(i,q["col"])]) for q in rows[i]] for i in range(V6_ROWS_LAST)]
    return rows,edges
def gen7(seed):
    """MAP-005 map for an integer seed: as gen6, with the Sentry alone on row 9."""
    r=random.Random("MAP-005/V7/%d"%seed)
    stats={"attempts":0,"type_steps":0}
    for _ in range(V6_LIMITS["attempts"]):
        stats["attempts"]+=1
        lay=_v7_layout(r)
        if lay is None: continue
        rows,edges=lay
        T=_v6_types(r,rows,edges,stats)
        if T is None: continue
        out=[[{"t":("MINIBOSS" if ri==V5_MINI else T[(ri,j)]),"col":q["col"]} for j,q in enumerate(row)] for ri,row in enumerate(rows)]
        return {"status":"ok","seed":seed,"rows":out,"edges":edges,"stats":stats,"reason":None}
    return {"status":"failed","seed":seed,"rows":None,"edges":None,"stats":stats,"reason":"no valid map within limits (constraints not relaxed)"}
def v7_json(m):
    """MAP-005 map as JSON-ready data (v6 format, version V7)."""
    d=v6_json(m); d["version"]="V7"; d["decision"]="MAP-005"
    return d
# --- OPEN-003 v8: two or three starting points (designer, 2026-12-01) ---
# Designer: the Rustler chooses from 2 or 3 starting points. As v7, but row 1 has 2 or 3 Nodes (random per map) in
# distinct columns, the first two apart; the V6_PATHS walks start from them (each used at least once) and grow rows
# 2-8 as before. Every route still starts with an encounter (each start is an ICE Node) and meets the Sentry.
def _v8_segment(r,last,k):
    """Rows 0..last walked from k starting columns. As _v6_segment, with row 0 holding exactly the k starts."""
    for _ in range(V6_LIMITS["segment_attempts"]):
        starts=[]
        while len(starts)<k:
            c=r.randrange(V6_COLS)
            if c in starts or (len(starts)==1 and abs(c-starts[0])<2): continue
            starts.append(c)
        cells={i:set() for i in range(0,last+1)}; nxt={}; ok=True
        for p in range(V6_PATHS):
            c=starts[p%k]
            cells[0].add(c)
            for row in range(0,last):
                used=[(a,b) for (rr,a),bs in nxt.items() if rr==row for b in bs]
                opts=[d for d in (c-1,c,c+1) if 0<=d<V6_COLS and not _v6_cross(used,c,d)]
                if not opts: ok=False; break
                d=r.choice(opts); nxt.setdefault((row,c),set()).add(d); cells[row+1].add(d); c=d
            if not ok: break
        if ok and len(cells[0])==k and all(3<=len(cells[i])<=4 for i in range(1,last+1)):
            return {i:sorted(v) for i,v in cells.items()},nxt
    return None
def _v8_layout(r):
    k=r.choice((2,3))
    a=_v8_segment(r,V5_MINI-1,k); b=_v6_segment(r,V6_EE+1,V6_LAST)
    if not a or not b: return None
    cols={V5_MINI:[3],V6_EE:[3],V6_ROWS_LAST:[3]}; cols.update(a[0]); cols.update(b[0])
    nxt={(V5_MINI,3):{3},(V6_EE,3):set(cols[V6_EE+1])}
    nxt.update(a[1]); nxt.update(b[1])
    for c in cols[V5_MINI-1]: nxt[(V5_MINI-1,c)]={3}
    for c in cols[V6_LAST]: nxt[(V6_LAST,c)]={3}
    rows=[[{"col":c} for c in cols[i]] for i in range(V6_ROWS_LAST+1)]
    edges=[[sorted(cols[i+1].index(d) for d in nxt[(i,q["col"])]) for q in rows[i]] for i in range(V6_ROWS_LAST)]
    return rows,edges
def gen8(seed):
    """OPEN-003 map for an integer seed: as gen7, with 2 or 3 starting points on row 1."""
    r=random.Random("OPEN-003/V8/%d"%seed)
    stats={"attempts":0,"type_steps":0}
    for _ in range(V6_LIMITS["attempts"]):
        stats["attempts"]+=1
        lay=_v8_layout(r)
        if lay is None: continue
        rows,edges=lay
        T=_v6_types(r,rows,edges,stats)
        if T is None: continue
        out=[[{"t":("MINIBOSS" if ri==V5_MINI else T[(ri,j)]),"col":q["col"]} for j,q in enumerate(row)] for ri,row in enumerate(rows)]
        return {"status":"ok","seed":seed,"rows":out,"edges":edges,"stats":stats,"reason":None}
    return {"status":"failed","seed":seed,"rows":None,"edges":None,"stats":stats,"reason":"no valid map within limits (constraints not relaxed)"}
def v8_json(m):
    """OPEN-003 map as JSON-ready data (v6 format, version V8)."""
    d=v6_json(m); d["version"]="V8"; d["decision"]="OPEN-003"
    return d
def v6_render(m):
    a=dict(ab,SIGNAL="SIG?"); a["EASTER EGG"]="EGG"
    lines=[]
    for ri,row in enumerate(m["rows"]):
        cells=["      "]*V6_COLS
        for q in row: cells[q["col"]]="%-6s"%a[q["t"]]
        lines.append(("%2d  %s"%(ri+1,"".join(cells))).rstrip())
    return "\n".join(lines)
if __name__=="__main__" and "--v6" in sys.argv:
    import time
    t0=time.time(); ok=0; seed=0; made=[]
    while ok<50 and seed<2000:
        m=gen6(seed); seed+=1
        if m["status"]=="ok":
            probs=v6_check(m); assert not probs, (m["seed"],probs)
            ok+=1; made.append(m)
    print("v6: %d valid maps from %d seeds in %.1fs; every route checked (v6_check)"%(ok,seed,time.time()-t0))
    print(v6_render(made[0])); print("routes:",len(paths(made[0]["rows"],made[0]["edges"])))
