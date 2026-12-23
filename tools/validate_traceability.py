import json, pathlib, sys
if len(sys.argv)!=2: raise SystemExit('Usage: python tools/validate_traceability.py assets/data/traceability.json')
p=pathlib.Path(sys.argv[1]); rows=json.loads(p.read_text(encoding='utf-8'))
if not isinstance(rows,list): raise SystemExit('Expected JSON array')
required={'baseline','subset','version','requirement_id','clause','title','summary','source_url','review_evidence','verification_status'}
seen=set()
for i,r in enumerate(rows,1):
    if not isinstance(r,dict) or any(not isinstance(r.get(k),str) or not r[k].strip() for k in required): raise SystemExit(f'Row {i}: missing required nonempty text fields')
    if r['baseline'] not in ('Baseline 3 R2','Baseline 4 R1'): raise SystemExit(f'Row {i}: invalid baseline')
    if r['subset']!='SUBSET-026': raise SystemExit(f'Row {i}: invalid subset')
    if r['version']!=('3.6.0' if r['baseline']=='Baseline 3 R2' else '4.0.0'): raise SystemExit(f'Row {i}: wrong edition')
    if r['verification_status']!='verified': raise SystemExit(f'Row {i}: unverified record must not be published')
    if not r['source_url'].startswith('https://www.era.europa.eu/'): raise SystemExit(f'Row {i}: official ERA URL required')
    key=(r['baseline'],r['requirement_id'])
    if key in seen: raise SystemExit(f'Row {i}: duplicate requirement')
    seen.add(key)
print(f'Validated {len(rows)} traceability records; validation checks structure, not substantive correctness.')
