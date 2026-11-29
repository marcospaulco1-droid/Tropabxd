from pathlib import Path
import subprocess
root=Path('wt-coolfox-rtx/crates/victory-shader/src/emit')
p=root/'lower.rs';s=p.read_text();start=s.index('            if kind == 5 && (*unorm || op == 81)');at=s.index('            for (k, slot) in cs.iter_mut().enumerate().take(coords) {', start)
s=s[:at]+s[at:].replace('            for (k, slot) in cs.iter_mut().enumerate().take(coords) {','            // CalculateLOD accepts spatial coordinates, never the array slice.\n            let read = if op == 81 { spatial } else { coords };\n            for (k, slot) in cs.iter_mut().enumerate().take(read) {',1);p.write_text(s)
p=root/'mod.rs';s=p.read_text();r=subprocess.check_output(['git','-C','VIctory','show','41d3184e:crates/victory-shader/src/emit/mod.rs'],text=True,encoding='utf-8');start=r.index('    /// A level query (`image_get_lod`)');end=r.index('    /// A pixel program with an ordered section',start);needle='    /// A pixel program with an ordered section';assert needle in s;s=s.replace(needle,r[start:end]+needle,1);p.write_text(s)
