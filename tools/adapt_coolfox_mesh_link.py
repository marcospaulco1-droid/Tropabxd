from pathlib import Path
root=Path('wt-coolfox-rtx/crates/victory-shader/src/emit')
(root/'link.rs').write_text(Path('runs/state/mesh-link-reference.rs').read_text(encoding='utf-8-sig'))
p=root/'mod.rs';s=p.read_text();s=s.replace('mod lower;','mod lower;\nmod link;\npub use link::{link_mesh, link_mesh_alone, mesh_fits};',1);p.write_text(s)
p=root/'lower.rs';s=p.read_text()
def swap(old,new):
 global s
 assert s.count(old)==1,(old[:90],s.count(old))
 s=s.replace(old,new,1)
swap('    twin: Option<Box<LaneState>>,','    drop_in: Vec<bool>,\n    drop_out: Vec<bool>,\n    twin: Option<Box<LaneState>>,')
swap('        s.outputs = x.outputs.clone();','        s.outputs = x.outputs.clone();\n        let (drop_in, drop_out) = super::link::left_out(&x.inputs, &x.outputs);')
swap('            twin: paired.then(Box::default),','            drop_in,\n            drop_out,\n            twin: paired.then(Box::default),')
swap('    fn load_any_input(&mut self, id: usize, col: u8) -> Val {','    fn sig_id(&self, input: bool, id: usize) -> u32 {\n        let drop = if input { &self.drop_in } else { &self.drop_out };\n        (id - drop.iter().take(id).filter(|&&d| d).count()) as u32\n    }\n\n    fn load_any_input(&mut self, id: usize, col: u8) -> Val {')
needle='        let args = [\n            self.s.m.i32(id as u32),';assert s.count(needle)==2
s=s.replace(needle,'        let sig = self.sig_id(true, id);\n        let args = [\n            self.s.m.i32(sig),')
swap('        for (id, col, value, half) in stores {','        for (id, col, value, half) in stores {\n            if !primitive && self.drop_out.get(id).copied().unwrap_or(false) { continue; }')
swap('            let mut args = vec![\n                self.s.m.i32(id as u32),','            let sig = if primitive { id as u32 } else { self.sig_id(false, id) };\n            let mut args = vec![\n                self.s.m.i32(sig),')
swap('        let (outputs, prims) = (&self.s.outputs, &self.s.prims);','        let kept: Vec<SigElement>;\n        let outputs = if self.drop_out.is_empty() { &self.s.outputs } else {\n            kept = self.s.outputs.iter().zip(&self.drop_out).filter(|(_, d)| !**d).map(|(e, _)| e.clone()).collect();\n            &kept\n        };\n        let prims = &self.s.prims;')
swap('        let user_data = self.user_reads.values().copied().collect();','''        if !self.drop_in.is_empty() || !self.drop_out.is_empty() {
            if self.s.inputs.iter().zip(&self.drop_in).any(|(e, &d)| d && e.usage != 0) {
                return Err(unsupported(0, "an input left out of a linked pipeline read"));
            }
            let keep = |els: &mut Vec<SigElement>, drop: &[bool]| {
                let mut d = drop.iter();
                els.retain(|_| !d.next().copied().unwrap_or(false));
            };
            keep(&mut self.s.inputs, &self.drop_in);
            keep(&mut self.s.outputs, &self.drop_out);
        }
        let user_data = self.user_reads.values().copied().collect();''')
p.write_text(s)
