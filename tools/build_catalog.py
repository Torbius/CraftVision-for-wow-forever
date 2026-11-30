#!/usr/bin/env python3
"""Convert verified ForeverDB JSON snapshot into offline Lua data. No game or API credentials."""
import argparse, json, pathlib, re, shutil
IDS={'alchemy':171,'blacksmithing':164,'enchanting':333,'engineering':202,'leatherworking':165,'tailoring':197,'herbalism':182,'mining':186,'skinning':393,'cooking':185,'first-aid':129,'fishing':356}
def lua(v):
    if v is None: return 'nil'
    if isinstance(v,bool): return 'true' if v else 'false'
    if isinstance(v,(int,float)): return json.dumps(v,allow_nan=False)
    if isinstance(v,str):
        # Lua 5.1 accepts decimal escapes, not JSON unicode escapes.
        return '"'+''.join('\\%03d'%ord(c) if ord(c)<32 or ord(c)==127 else '\\'+c if c in '\\"' else c for c in v)+'"'
    if isinstance(v,list):
        return '{'+','.join(lua(x) for x in v)+'}'
    if isinstance(v,dict):
        return '{'+','.join('['+lua(k)+']='+lua(x) for k,x in v.items() if x is not None)+'}'
    raise TypeError(type(v))
def build(source, addon):
    def read(n): return json.loads((source/(n+'.json')).read_text(encoding='utf-8'))
    meta=read('meta'); version=meta['meta']['build']; index=read('professions')['data']; expected={x['slug']:x['recipeCount'] for x in index}
    assert set(expected)==set(IDS)
    data=addon/'Data'; data.mkdir(exist_ok=True)
    header='local _, F = ...\n-- Data by ForeverDB.net: https://foreverdb.net — see DATA-CREDITS.txt and GPL-3.0.txt.\n'
    (data/'ForeverDB.lua').write_text(header+'F.foreverDB = '+lua({'build':version,'meta':meta['data'],'professions':{},'gathering':{}})+'\n',encoding='utf-8')
    total=0
    for slug,pid in IDS.items():
        obj=read(slug); d=obj['data']; assert obj['meta']['build']==version and d['slug']==slug
        recipes=d.pop('recipes'); assert len(recipes)==obj['meta']['total']==expected[slug]
        ids=[r['spellId'] for r in recipes]; assert all(type(i)==int and i>0 for i in ids) and len(ids)==len(set(ids))
        # Keep every source field; emit one record per assignment to avoid Lua 5.1 constant limits.
        with (data/(slug+'.lua')).open('w',encoding='utf-8',newline='\n') as f:
            f.write(header+'local p = '+lua(d)+'\np.recipes = {}\nF.foreverDB.professions['+str(pid)+'] = p\n')
            for r in recipes: f.write('p.recipes['+str(r['spellId'])+'] = '+lua(r)+'\n')
        total+=len(ids)
    for slug in ('herbalism','mining','skinning','fishing'):
        obj=read('gathering-'+slug); assert obj['meta']['build']==version
        (data/('gathering-'+slug+'.lua')).write_text(header+'F.foreverDB.gathering['+str(IDS[slug])+'] = '+lua(obj['data'])+'\n',encoding='utf-8')
    print(f'{total} recipes; {len(IDS)} professions; build {version}')
    (data/'DATA-CREDITS.txt').write_text('Data by ForeverDB.net — https://foreverdb.net\n'+meta['data']['licence']+'\n'+meta['data']['attribution']+'\n'+meta['data']['notAffiliated']+'\nSource build: '+version+'\n\n'+ '\n'.join(f"{x['label']} — {x['licence']} — {x.get('url') or ''}" for x in meta['data']['sourceList'])+'\n\nCC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/\nFull source notices: https://foreverdb.net/about#data-sources-and-licences\nConverted from API JSON to Lua without changing recipe records; the catalog UI may translate labels.\n',encoding='utf-8')
    # Include the GPL text with the data. This does not select a licence for the separate application code.
    license_path=pathlib.Path('/usr/share/common-licenses/GPL-3')
    if not license_path.is_file(): license_path=pathlib.Path(__file__).with_name('GPL-3.0.txt')
    shutil.copyfile(license_path,data/'GPL-3.0.txt')
    toc=addon/'CraftVision.toc'; s=toc.read_text(encoding='utf-8')
    s=re.sub(r'(?m)^Data/(?!ForeverDB\.lua$).*\.lua\n','',s)
    files=[slug+'.lua' for slug in IDS]+['gathering-'+slug+'.lua' for slug in ('herbalism','mining','skinning','fishing')]
    s=s.replace('Data/ForeverDB.lua\n','Data/ForeverDB.lua\n'+''.join('Data/'+x+'\n' for x in files));toc.write_text(s,encoding='utf-8')
if __name__=='__main__':
    a=argparse.ArgumentParser();a.add_argument('source',type=pathlib.Path);a.add_argument('addon',type=pathlib.Path);args=a.parse_args();build(args.source,args.addon)
