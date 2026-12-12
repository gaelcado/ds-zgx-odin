// node scripts/import-zeron.cjs /path/to/zeron /path/to/design/icons
const fs = require('node:fs'), path = require('node:path');
const [repo, atelier] = process.argv.slice(2).map(p=>path.resolve(p));
const read = p => fs.readFileSync(p,'utf8');
const root = '/Applications/Zeron.app/Contents/Resources';
const version = require('node:child_process').execFileSync('/usr/bin/plutil',
 ['-extract','CFBundleShortVersionString','raw',root+'/../Info.plist'], {encoding:'utf8'}).trim();
if(version !== '0.3.30') throw Error('Review Zeron '+version+' before updating the reference version');
const ui = root+'/ui', icons = ui+'/assets/icons';
const write = (p,s)=>fs.writeFileSync(p,s);
const copy = (a,b)=>fs.copyFileSync(a,'assets/zeron/'+b);
const svg = p => read(p).replace(/\s+/g,' ').trim();
const raw = s => {
 if (s.includes('`')) throw Error('Backtick in source');
 return '`'+s+'`';
};
const q = JSON.stringify;
const lines=['// Generated from Zeron 0.3.30 and Zeron Icon Atelier Study 02. See scripts/import-zeron.cjs.', 'package kit', ''];
const array=(name,type,rows)=>lines.push(name+' := [?]'+type+'{',...rows.map(r=>'\t'+r+','),'}','');
const geometry = require(atelier+'/motion-geometry.js');
const drawings = JSON.parse(read(atelier+'/catalog.json'));
const paths = new Map(drawings.map(g=>[g.name,g.paths]));
const morphs = JSON.parse(read(atelier+'/morphs.json'));
const files = p => fs.readdirSync(p).filter(n=>n.endsWith('.svg')).sort();
const scope = files(icons+'/ui');
if(scope.length!==131 || drawings.length!==135 || morphs.length!==36) throw Error('Review updated library before importing');
copy(root+'/zeron.icns','Zeron.icns');
copy(icons+'/antigravity-mark.png','antigravity.png');
copy(repo+'/LICENSE','LICENSE');
for(const face of ['Geist','Geist-Medium','Geist-SemiBold','GeistMono'])
 copy(repo+'/assets/fonts/'+face+'.ttf',face+'.ttf');
copy(repo+'/assets/fonts/licenses/Geist-OFL.txt','Geist-OFL.txt');
for(const mode of ['dark','light']) copy(ui+'/ds/themes/zeron-'+mode+'.json',mode+'.jsonc');
copy(ui+'/assets/art/plate-1-night.jpg','night.jpg');
array('library','Symbol',scope.map(file=>'{'+q(file.slice(0,-4))+','+raw(svg(icons+'/ui/'+file))+',""}'));
array('atelier','Symbol',drawings.map(({name})=>'{'+q(name)+','+raw(svg(atelier+'/svg/'+name+'.svg'))+','+raw(svg(atelier+'/svg-small/'+name+'.svg'))+'}'));
const marks = [
 ['claude-code','Claude Code','claude'],['codex','Codex','openai'],['cursor','Cursor','cursor'],
 ['devin','Devin','devin'],['grok','Grok','grok'],['hermes','Hermes','hermes'],['fx','Fx','fx'],
 ['pi','Pi','pi'],['opencode','OpenCode','opencode'],['antigravity','Antigravity','antigravity'],['muse','Muse','muse']
];
const registry=[...read(ui+'/agent_marks_fixture.luau').matchAll(/registry\("([^"]+)", "([^"]+)",/g)];
if (registry.length!==files(icons+'/registry').length) throw Error('Check registry');
const builtin=marks.map(([id,label,key])=>{
 const file=key==='fx'?repo+'/assets/icons/fx-mark.svg':icons+'/'+key+'-mark'+(key==='opencode'?'-dark':'')+'.svg';
 return '{'+[q(id),q(label),raw(svg(file)),false,['openai','grok','cursor','devin','hermes','fx'].includes(key)].join(',')+'}';
});
array('harnesses','Harness',builtin.concat(registry.map(([,id,label])=>'{'+q('acp.'+id)+','+q(label)+','+raw(svg(icons+'/registry/'+id+'.svg'))+',true,true}')));
lines.push('registry_fallback :: '+raw(svg(icons+'/acp-registry.svg')));
// Expand the exact WGSL template from the v3 loader. All shader compilation happens in zgx.
const source=read(ui+'/ds/agent_loader.luau');
const template=source.match(/ui.shader\(string.format\(\[\[([\s\S]*?)\]\]/)[1].trim();
const shaders=[];
for(const [,name,body,cycle] of source.matchAll(/(\w+) = \{ rows = \{ ([^}]+) \}, cycle = ([\d.]+)/g)){
 const rows=JSON.parse('['+body+']'), R=rows.length,N=rows[0].length;
 const gap=1/Math.pow((1+Math.sqrt(5))/2,4),w=N+(N-1)*gap,h=R+(R-1)*gap;
 const tiles=[], num=n=>n.toFixed(6);
 rows.forEach((row,r)=>[...row].forEach((ch,i)=>{
  if(ch!=='#')return;
  const x=Math.sin((r+7)*127.1+(i+13)*311.7)*43758.5453;
  const phase=(i+r)/(N+R-1)+(x-Math.floor(x)-0.5)*0.03;
  tiles.push(' a=max(a,zr_tile(q,vec2('+num(i*(1+gap)+0.5-w/2)+','+num(r*(1+gap)+0.5-h/2)+'),'+num(phase)+',t,s,k,&tone));');
 }));
 const subs=[num(.62),num(.2),num(Math.max(w,h)),num(+cycle),tiles.join('\n')];
 shaders.push(raw(template.replace(/%s/g,()=>subs.shift())));
}
if(shaders.length!==2)throw Error('Missing agent shaders');
array('loader_sources','string',shaders);
// Sample original Bezier plans at 60 Hz. Runtime chooses the pose by elapsed time.
const poses=[];
array('animations','Transition',morphs.map(m=>{
 const plan=geometry.plan(paths.get(m.fromIcon),paths.get(m.toIcon),m.mode);
 const count=Math.ceil(m.duration*0.06),start=poses.length;
 for(let i=0;i<=count;i++){
  const t=1-(1-i/count)**3;
  const g=geometry.frame(plan,t).map(p=>'<path d="'+p.d+'" fill-opacity="'+(p.fill||0)+'" opacity="'+(p.opacity??1)+'"'+(p.stroke===0?' stroke="none"':'')+'/>').join('');
  poses.push(raw('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">'+g+'</svg>'));
 }
 return '{'+[q(m.fromIcon),q(m.toIcon),m.duration,start,count].join(',')+'}';
}));
array('poses','string',poses);
write('kit/zeron_data.odin',lines.join('\n'));
