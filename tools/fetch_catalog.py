#!/usr/bin/env python3
"""Centralized ForeverDB download. Uses only the developer's private environment secret."""
import argparse, json, os, pathlib, sys, time, urllib.request, urllib.error
from build_catalog import IDS
BASE='https://api.foreverdb.net/api/v1/'
class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs): return None

def fetch(out):
    key=os.environ.get('FOREVERDB_API_KEY')
    if not key: raise SystemExit('FOREVERDB_API_KEY is missing')
    opener=urllib.request.build_opener(NoRedirect())
    headers={'X-API-Key':key,'Accept':'application/json','User-Agent':'CraftVision DataBuilder/0.6 (+https://github.com/Torbius/CraftVision-for-wow-forever)'}
    calls=0
    def get(path):
        nonlocal calls
        for attempt in range(4):
            time.sleep(2.2)  # <= 27 requests/minute even if responses are instantaneous
            calls+=1
            try:
                with opener.open(urllib.request.Request(BASE+path,headers=headers),timeout=45) as r:
                    raw=r.read(25_000_001)
                    if len(raw)>25_000_000: raise RuntimeError('Response too large')
                    obj=json.loads(raw)
                    if not isinstance(obj.get('meta'),dict) or 'data' not in obj: raise RuntimeError('Invalid envelope')
                    return obj
            except urllib.error.HTTPError as e:
                if e.code not in (429,500,502,503,504) or attempt==3: raise SystemExit(f'{path}: HTTP {e.code}') from None
                try: delay=float(e.headers.get('Retry-After','5'))
                except ValueError: delay=10
                if delay>120: raise SystemExit('API requests a long retry; previous database remains unchanged')
                time.sleep(max(3,delay))
            except (urllib.error.URLError,TimeoutError):
                if attempt==3: raise SystemExit('Transport error') from None
                time.sleep(5)
    out.mkdir(parents=True,exist_ok=False)
    start=get('meta'); build=start['meta']['build']; index=get('professions?lang=ru')
    expected={x['slug']:x['recipeCount'] for x in index['data']}
    if set(expected)!=set(IDS) or index['meta']['build']!=build: raise RuntimeError('Profession index inconsistent')
    def save(n,o): (out/(n+'.json')).write_text(json.dumps(o,ensure_ascii=False),encoding='utf-8')
    save('meta',start);save('professions',index)
    for slug in IDS:
        recipes=[];seen=set();offset=0;total=None;first=None
        while True:
            page=get(f'professions/{slug}?lang=ru&limit=100&offset={offset}')
            m,d=page['meta'],page['data']
            if m['build']!=build or d['slug']!=slug or m['offset']!=offset: raise RuntimeError('Inconsistent page')
            if total is None: total=m['total'];first=page
            if m['total']!=total or total!=expected[slug] or not 0<=total<=10000: raise RuntimeError('Inconsistent recipe count')
            batch=d['recipes']
            for r in batch:
                i=r['spellId']
                if type(i)!=int or i<=0 or i in seen: raise RuntimeError('Duplicate or invalid recipe')
                seen.add(i);recipes.append(r)
            offset+=len(batch)
            if offset==total: break
            if not batch or offset>total: raise RuntimeError('Incomplete pagination')
        first['data']['recipes']=recipes;first['meta']['offset']=0;first['meta']['limit']=total;first['meta']['next']=None
        save(slug,first);print(f'{slug}: {total}',flush=True)
    for slug in ('herbalism','mining','skinning','fishing'):
        obj=get('gathering/'+slug+'?lang=ru')
        if obj['meta']['build']!=build: raise RuntimeError('Gathering build changed')
        save('gathering-'+slug,obj)
    if get('meta')['meta']['build']!=build: raise RuntimeError('Build changed during download')
    print(f'Completed: {build}, {sum(expected.values())} recipes, {calls} requests. Data by ForeverDB.net — https://foreverdb.net',flush=True)
if __name__=='__main__':
    a=argparse.ArgumentParser();a.add_argument('output',type=pathlib.Path);args=a.parse_args();fetch(args.output)
