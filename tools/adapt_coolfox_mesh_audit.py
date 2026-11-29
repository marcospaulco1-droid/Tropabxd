from pathlib import Path
p=Path('wt-coolfox-rtx/crates/victory-shader/src/emit/mod.rs');s=p.read_text();r=Path('runs/state/mesh-tests-reference.rs').read_text(encoding='utf-8-sig');a=r.index('    /// A program of `stage` with the signature');b=r.index('    fn packed(',a);c=r.index('    /// A pixel program with TEXCOORD0..2');s=s[:s.rfind('\n}')]+ '\n'+r[a:b]+r[c:r.rfind('\n}')]+s[s.rfind('\n}'):];p.write_text(s)
p=Path('wt-coolfox-rtx/apps/victory/src/translate.rs');s=p.read_text();s=s.replace('    gs_programs: usize,','    ms_linked: usize,\n    geometry_exports: usize,\n    gs_programs: usize,',1);s=s.replace('        self.gs_programs += other.gs_programs;','        self.ms_linked += other.ms_linked;\n        self.geometry_exports += other.geometry_exports;\n        self.gs_programs += other.gs_programs;',1)
s=s.replace('    if !pairs.is_empty() {\n        let host', '    println!("linked-mesh  {} checked for depth-only; material pairs require separate validation", t.ms_linked);\n    println!("auxiliary    {} geometry export programs (validated with their geometry stage)", t.geometry_exports);\n    if !pairs.is_empty() {\n        let host',1)
s=s.replace('translate_programs(&container, programs,','translate_programs(&container, &bytes, programs,',1)
s=s.replace('fn translate_programs(container: &Container, programs:', 'fn translate_programs(container: &Container, bytes: &[u8], programs:',1)
s=s.replace('    for p in programs {\n        t.programs += 1;', '    let has_geometry = programs.iter().any(|p| p.stage == HwStage::Gs);\n    for p in programs {\n        t.programs += 1;\n        if p.stage == HwStage::Es && has_geometry { t.geometry_exports += 1; }',1)
s=s.replace('check(shader, t, checks, label);','check(shader, bytes, t, checks, label);',1)
s=s.replace('    mut shader: emit::HostShader,\n    t:', '    mut shader: emit::HostShader,\n    container: &[u8],\n    t:',1)
needle='    if let Some((h, stub_ps)) = &checks.host {';assert s.count(needle)==1
s=s.replace(needle,'''    if shader.stage == HwStage::Ms && !emit::mesh_fits(&shader.dxil).unwrap_or(true) {
        match emit::link_mesh_alone(container, &shader) {
            Ok(Some(linked)) => { t.ms_linked += 1; shader = linked; }
            other => t.fail(format!("mesh depth-only linking failed: {other:?}"), &label),
        }
    }
'''+needle,1);p.write_text(s)
