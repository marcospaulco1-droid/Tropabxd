from pathlib import Path
import subprocess,re
root=Path('wt-coolfox-rtx/crates/victory-shader/src/emit')
def ref(commit,file):
 return subprocess.check_output(['git','-C','VIctory','show',f'{commit}:crates/victory-shader/src/emit/{file}'],text=True,encoding='utf-8')
p=root/'container.rs'; s=p.read_text(); r=ref('0dc5d1be486a','container.rs')
start=r.index('/// Gives the elements of a row'); end=r.index('/// `ISG1`/`OSG1`',start)
assert 'fn same_mode_per_row' not in s
s=s.replace('/// `ISG1`/`OSG1`',r[start:end]+'/// `ISG1`/`OSG1`',1)
t=r[r.index('    fn el(name: &str, kind: u8, comp: u8, interp:'):r.rfind('\n}')]
s=s[:s.rfind('\n}')]+ '\n'+t+s[s.rfind('\n}'):]; p.write_text(s)
p=root/'shader.rs';s=p.read_text();needle='        let sigs = if graphics {';assert s.count(needle)==1
s=s.replace(needle,'        if self.pixel {\n            container::same_mode_per_row(&mut self.inputs, true);\n        } else {\n            container::same_mode_per_row(&mut self.outputs, false);\n        }\n'+needle);p.write_text(s)
p=root/'lower.rs';s=p.read_text();needle='            for (k, slot) in cs.iter_mut().enumerate().take(coords) {';assert s.count(needle)==1
s=s.replace(needle,'            // CalculateLOD accepts spatial coordinates, never the array slice.\n            let read = if op == 81 { spatial } else { coords };\n            for (k, slot) in cs.iter_mut().enumerate().take(read) {');p.write_text(s)
p=root/'mod.rs';s=p.read_text();r=ref('41d3184e','mod.rs');start=r.index('    /// A level query (`image_get_lod`)');end=r.index('    /// A pixel program with an ordered section',start)
needle='    /// A pixel program with an ordered section';assert needle in s
s=s.replace(needle,r[start:end]+needle,1);p.write_text(s)
