"""Assemble le fichier autonome et la page embarquée par le binaire PC."""
from pathlib import Path
import base64, re, json
folder=Path(__file__).resolve().parent
load=lambda f:(folder/f).read_text(encoding="utf-8")
icon='data:image/png;base64,'+base64.b64encode((folder/'raccord.png').read_bytes()).decode('ascii')
kit=folder.parent/'Exemples/Bibliotheque'
assets=[[f.relative_to(kit).as_posix(),base64.b64encode(f.read_bytes()).decode('ascii')] for f in sorted(kit.rglob('*')) if f.suffix in ('.wav','.rpp','.als')]
assert len(assets)==19
cartedir=folder.parent/'Exemples/Carte/Projets'
carte=[[f.relative_to(cartedir.parent).as_posix(),base64.b64encode(f.read_bytes()).decode('ascii')] for f in sorted(cartedir.rglob('*')) if f.suffix in ('.rpp','.rpp-bak','.als')]
assert len(carte)==5
view=load('vue-bibliotheque.js').replace('__RACCORD_KIT__',json.dumps(assets,ensure_ascii=True))
view=view.replace('__RACCORD_CARTE__',json.dumps(carte,ensure_ascii=True))
assert '</script' not in view.lower()
template=load('interface.html').replace('</style>',load('bibliotheque.css')+load('lampe.css')+load('carte.css')+'</style>',1)
template=template.replace('<!--RACCORD_CORE-->',load('bibliotheque.html').replace('<!--CARTE-->',load('carte.html')).replace('<!--INSTRUMENT-->',load('lampe.html'))+'<!--RACCORD_CORE-->')
template=template.replace('</body>','<script>'+view+'</script></body>')
assert '<!--RACCORD_CORE-->' in template and '__RACCORD_ICON__' in template
for pc,name in [(True,folder/'fenetre.html'),(False,folder.parent/'Raccord-1.4.0-Portable.html')]:
    scripts='\n'.join(load(x) for x in ('moteur.js','empreintes.js','bibliotheque.js','lampe.js','graphe.js','carte.js')) + ('\n'+load('local.js') if pc else '')
    assert '</script' not in scripts.lower()
    policy="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src "+("'self'" if pc else "'none'")+"; base-uri 'none'; form-action 'none'; object-src 'none'"
    meta=f'<meta http-equiv="Content-Security-Policy" content="{policy}"><meta name="referrer" content="no-referrer"><link rel="icon" href="{icon}">'
    html=template.replace('__RACCORD_ICON__',icon).replace('<!--RACCORD_CORE-->','<script>'+scripts+'</script>')
    html=re.sub(r'(<meta charset=[^>]+>)',lambda m:m.group(1)+meta,html,count=1,flags=re.I)
    assert 'Content-Security-Policy' in html and '__RACCORD_' not in html
    name.write_bytes(html.encode('utf-8'))
    print(name.name,len(html.encode('utf-8')),'octets')

# Petit affichage du projet unique, sans pont applicatif ni sélection de fichiers.
mini="""<!doctype html><html lang="fr"><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'none'; base-uri 'none'; form-action 'none'; object-src 'none'">
<style>html,body,#singleTube{background:#121c1a;margin:0;padding:0;width:100%;height:100%;overflow:hidden;position:relative}</style>
</head><body><div id="singleTube"></div><script>
"""+load('lampe.js')+"""
const tube=RaccordValve.mount(document.getElementById('singleTube'));
window.signal=(running,quiet=false)=>{RaccordValve.freeze(quiet);if(running)tube.start();else tube.end()};
</script></body></html>"""
(folder/'tube.html').write_bytes(mini.encode('utf-8'))
