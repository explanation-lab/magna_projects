"""Check the native Pilot 2 production export and create anonymous case rows."""
import csv
import hashlib
import io
import json
import sys
from collections import Counter
from pathlib import Path
from zipfile import ZipFile

archive, out = Path(sys.argv[1]), Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
with ZipFile(archive) as z:
    assert z.testzip() is None
    manifest = json.loads(z.read('manifest.json'))
    raw = json.loads(z.read('raw-submissions.json'))
    def table(name):
        return list(csv.DictReader(io.StringIO(z.read(name).decode('utf-8-sig'))))
    export, demographics = table('responses.csv'), table('demographics.csv')
assert manifest['mode'] == 'production' and manifest['submissionCount'] == len(raw)
assert manifest['responseRowCount'] == len(export) and len(raw) == len(demographics)
study = 'MAGNA-PILOT-2-NXV5'
version = 'magna-pilot2-1.1.3'
codes = {s['id'] for s in raw}
assert len(codes) == len(raw) == len({s['participant']['prolificPid'] for s in raw})
assert codes == {r['submission_id'] for r in demographics}
assert all(r['study_key'] == study and r['mode']=='production' for r in export+demographics)
raw_ratings, records, people, retry_counts = {}, [], [], Counter()
types = ['person_contribution','company_contribution','compensatory','punitive']
for idx, s in enumerate(sorted(raw, key=lambda s:s['id']), 1):
    assert s['mode']=='production' and s['studyId']==study and s['id']==s['submissionId']
    m = s['metadata']
    assert m['experimentVersion']==version and m['expected_rating_count']==16
    assert m['care_condition'] in ('careless','not_careless')
    assert s['condition']==m['launch_condition']==m['case_set']+('_c' if m['care_condition']=='careless' else '_nc')
    ts=s['trials']
    assert sum(t['stage']=='read' for t in ts)==4
    assert len([t for t in ts if t['stage']=='consent' and t['consent']])==1
    alerts=[t for t in ts if t['stage']=='attention_check']
    assert len(alerts)==1
    for check in ('compensatory_check','punitive_check'):
        checks=[t for t in ts if t['stage']==check]
        assert checks and checks[-1]['correct']
    retry_counts[sum(t.get('correct') is False for t in ts if t['stage'] in ('compensatory_check','punitive_check'))]+=1
    p=dict(person=idx,care=m['care_condition'],set=m['case_set'],order=m['block_order'],attention=int(alerts[0]['correct']))
    people.append(p)
    saved=[t for t in ts if t['trial_role']=='response']
    assert len(saved)==16 and len(set(t['liability_category'] for t in saved))==4
    order = (['compensatory','punitive','company_contribution','person_contribution'] if p['order']=='damages_first' else
             ['company_contribution','person_contribution','compensatory','punitive'])
    assert p['order'] in ('damages_first','causation_first') and len(set(m['case_order']))==4
    case_rows=[]
    for pos,case_id in enumerate(m['case_order'],1):
        trials=sorted([t for t in saved if t['case_id']==case_id],key=lambda t:t['question_position'])
        assert [t['stage'] for t in trials]==order
        t=trials[0]
        d=dict(**p,case=case_id,position=pos,liability=t['liability_category'],injury=t['outcome_code'],context=t['context'])
        for t in trials:
            assert t['condition']==s['condition'] and t['block_order']==p['order'] and t['care_condition']==p['care']
            assert t['case_position']==pos and t['valid_participant_data'] and not t['review_mode']
            assert t['stage']==t['question_type'] and 1<=t['rating']<=7 and int(t['rating'])==t['rating']
            if t['stage']=='person_contribution':
                n=t['injured_person']
                assert t['question']==f'How much did {n}’s conduct contribute to the harm {n} himself suffered?'
            d[t['stage']]=t['rating']
            raw_ratings[(s['id'],case_id,t['stage'])]=t['rating']
        case_rows.append(d)
    assert len({d['context'] for d in case_rows})==4 and len({d['injury'] for d in case_rows})==3
    records.extend(case_rows)
csv_ratings={(r['submission_id'],r['case_id'],r['stage']):int(r['rating']) for r in export if r['trial_role']=='response'}
assert csv_ratings==raw_ratings and len(csv_ratings)==16*len(raw)==sum(r['trial_role']=='response' for r in export)
for d in records:
    assert len({r['case'] for r in records if r['set']==d['set'] and r['liability']==d['liability']})==1
with (out/'cases-anonymous.csv').open('w') as f:
    w=csv.DictWriter(f,fieldnames=list(records[0]));w.writeheader();w.writerows(records)
summary={'study':study,'version':version,'exported_utc':manifest['exportedAt'],'source_zip_sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),
         'people':len(people),'cases':len(records),'ratings':len(raw_ratings),'care':dict(Counter(p['care'] for p in people)),
         'orders':dict(Counter(p['order'] for p in people)),'attention_failures':sum(not p['attention'] for p in people),
         'failures_by_arm':dict(Counter(p['care'] for p in people if not p['attention'])),'comprehension_retries':dict(retry_counts)}
(out/'audit.json').write_text(json.dumps(summary,indent=2)+'\n')
print(json.dumps(summary))
