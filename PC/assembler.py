"""Assemble le fichier autonome et la page embarquée par le binaire PC."""
from pathlib import Path
import base64, re
folder=Path(__file__).resolve().parent
load=lambda f:(folder/f).read_text(encoding="utf-8")
icon='data:image/png;base64,'+base64.b64encode((folder/'raccord.png').read_bytes()).decode('ascii')
template=load('interface.html')
assert '<!--RACCORD_CORE-->' in template and '__RACCORD_ICON__' in template
for pc,name in [(True,folder/'fenetre.html'),(False,folder.parent/'Raccord-1.3.2-Portable.html')]:
    scripts=load('moteur.js') + ('\n'+load('local.js') if pc else '')
    assert '</script' not in scripts.lower()
    policy="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src "+("'self'" if pc else "'none'")+"; base-uri 'none'; form-action 'none'; object-src 'none'"
    meta=f'<meta http-equiv="Content-Security-Policy" content="{policy}"><meta name="referrer" content="no-referrer"><link rel="icon" href="{icon}">'
    html=template.replace('__RACCORD_ICON__',icon).replace('<!--RACCORD_CORE-->','<script>'+scripts+'</script>')
    html=re.sub(r'(<meta charset=[^>]+>)',lambda m:m.group(1)+meta,html,count=1,flags=re.I)
    assert 'Content-Security-Policy' in html and '__RACCORD_' not in html
    name.write_bytes(html.encode('utf-8'))
    print(name.name,len(html.encode('utf-8')),'octets')
