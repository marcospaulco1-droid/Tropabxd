from pathlib import Path
p=Path('wt-coolfox-rtx/crates/victory-gpu/src/pipeline/host.rs');s=p.read_text();start=s.index('        if mesh.is_some() {',s.index('        let state = g.describe();'));end=s.index('            let pso = match mesh_pipeline',start)
s=s[:start]+'''        if let Some(ms) = mesh {
            let tm = &ms.translated()?.host;
            let pair = if victory_shader::emit::mesh_fits(&tm.dxil).ok()? {
                None
            } else {
                let result = match find("pixel") {
                    Some(ps) => victory_shader::emit::link_mesh(&ms.container, tm, &ps.container, &ps.translated()?.host)
                        .map(|p| p.map(|(m, p)| (m, Some(p)))),
                    None => victory_shader::emit::link_mesh_alone(&ms.container, tm).map(|m| m.map(|m| (m, None))),
                };
                match result {
                    Ok(Some(pair)) => Some(pair),
                    other => {
                        tracing::warn!(?other, ?shaders, "mesh outputs over 32 KiB: linking failed");
                        return None;
                    }
                }
            };
            let bytecode = |dxil: &[u8]| D3D12_SHADER_BYTECODE {
                pShaderBytecode: dxil.as_ptr().cast(), BytecodeLength: dxil.len(),
            };
            let (ms_code, ps_code) = match &pair {
                Some((m, p)) => (bytecode(&m.dxil), p.as_ref().map_or(code(1), |p| bytecode(&p.dxil))),
                None => (code(0), code(1)),
            };
            let name = super::library::name(
                "mesh triangles", &root_blob,
                &[&code_bytes(&ms_code), &code_bytes(&ps_code)], &state,
            );
''' +s[end:]
s=s.replace('mesh_pipeline(&host.device, &root, code(0), code(1), g, depth_bounds, &name)','mesh_pipeline(&host.device, &root, ms_code, ps_code, g, depth_bounds, &name)',1);p.write_text(s)
