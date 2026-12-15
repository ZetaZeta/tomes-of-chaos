import json,collections,math
rows=[]
for s in (9501,9502): rows+=json.load(open(f'balance_mix_use_{s}.json'))
key=lambda r:(r['arch'],min(int(r['diff']*2),6),r['obj'])
b=collections.defaultdict(list)
for r in rows:b[key(r)].append(r['win'])
ex={k:sum(v)/len(v) for k,v in b.items()}
st=collections.defaultdict(lambda:{'n':0,'cast':0,'d_all':0,'d_cast':0,'d_no':0,'nc':0})
for r in rows:
    d=r['win']-ex[key(r)]; used=set(r['used'])
    for s in set(r['load']):
        x=st[s]; x['n']+=1; x['d_all']+=d
        if s in used: x['cast']+=1; x['d_cast']+=d
        else: x['nc']+=1; x['d_no']+=d
dump={r['id']:r for r in json.load(open('spells_dump.json'))}
out=[]
for s,x in st.items():
    if x['n']>=12:
        out.append((s,dump.get(s,{}).get('lvl',0),x['n'],x['cast']/x['n'],100*x['d_all']/x['n'],100*x['d_cast']/x['cast'] if x['cast'] else None,100*x['d_no']/x['nc'] if x['nc'] else None))
json.dump(out,open('usage.json','w'))
print(len(rows),len(st),len(out))
low=[o for o in out if o[3]<0.15]
print('cast<15%:',len(low),' of ',len(out))
print('never cast (n>=12):',len([o for o in out if o[3]==0]))
import statistics
print('median cast rate',statistics.median(o[3] for o in out))
