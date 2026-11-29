from pathlib import Path
p=Path('wt-coolfox-rtx/apps/victory/src/translate.rs');s=p.read_text();s=s.replace('Vec<(String, emit::HostShader)>','Vec<(String, emit::HostShader, Vec<u8>)>',1);s=s.replace('lock(keep).push((label(), shader.clone()));','lock(keep).push((label(), shader.clone(), container.to_vec()));',1);s=s.replace('kept.iter().find(|(l, _)| l.contains(name))','kept.iter().find(|(l, _, _)| l.contains(name))',1)
a=s.index('            let made = match (find(v), find(p))');b=s.index('            println!("pair {v}',a)
s=s[:a]+'''            let made: Result<(), String> = (|| {
                let (Some((_, vs, vc)), Some((_, ps, pc))) = (find(v), find(p)) else {
                    return Err("not emitted".into());
                };
                let pair = if vs.stage == HwStage::Ms && !emit::mesh_fits(&vs.dxil).map_err(|e| e.to_string())? {
                    Some(emit::link_mesh(vc, vs, pc, ps).map_err(|e| e.to_string())?
                        .ok_or("oversized mesh pair did not link")?)
                } else { None };
                let (vs, ps) = pair.as_ref().map_or((vs, ps), |(v,p)| (v,p));
                if validate {
                    let mut validator = Validator::load(dll.as_deref())?;
                    validator.validate(&mut vs.dxil.clone())?;
                    validator.validate(&mut ps.dxil.clone())?;
                }
                if vs.stage == HwStage::Ms { host.mesh_pipeline(vs, ps).map(drop) }
                else { host.pipeline(vs, ps).map(drop) }
            })();
            let made = made.map(|_| "validated; pipeline created".to_owned()).unwrap_or_else(|e| e);
''' +s[b:];p.write_text(s)
