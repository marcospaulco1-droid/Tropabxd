from pathlib import Path
p=Path('wt-coolfox-rtx/crates/victory-shader/src/emit/mod.rs');s=p.read_text();needle='    fn triangle_mesh_to(prim: u32, reach: f32) -> Result<HostShader, ShaderError> {';s=s.replace(needle,needle+'\n        triangle_mesh_extra(prim, reach, false)\n    }\n\n    fn triangle_mesh_extra(prim: u32, reach: f32, extra: bool) -> Result<HostShader, ShaderError> {',1)
a=s.index('    fn triangle_mesh_extra');b=s.index('    /// A primitive export',a);part=s[a:b];part=part.replace('threads: 32,','threads: if extra { 128 } else { 32 },').replace('max_vertices: 32,','max_vertices: if extra { 128 } else { 32 },').replace('max_primitives: 32,','max_primitives: if extra { 128 } else { 32 },');part=part.replace('let osg1 = container::signature(&[position], false);','''let mut outputs = vec![position.clone()];
        if extra {
            for i in 0..16 { outputs.push(SigElement {
                name: "TEXCOORD".into(), index: i, kind: 0, row: Some(i + 1),
                ..position.clone()
            }); }
        }
        let osg1 = container::signature(&outputs, false);''');s=s[:a]+part+s[b:]
a=s.index('    /// A primitive export');test='''    #[test]
    #[cfg(windows)]
    fn linked_oversized_mesh_preserves_triangle_pixels() {
        use super::host::{Draw, Host, Root};
        use windows::Win32::Graphics::Direct3D12::D3D12_SHADER_VISIBILITY_MESH;
        let _one = super::valu_tests::ONE_AT_A_TIME.lock().unwrap_or_else(|e| e.into_inner());
        let original = triangle_mesh_extra(TRIANGLE, 4.0, true).unwrap();
        assert!(!mesh_fits(&original.dxil).unwrap());
        let linked = link::with_linked(link::Linked {
            inputs: vec![], outputs: (0..16).map(|i| ("TEXCOORD".into(), i)).collect(),
        }, || triangle_mesh_extra(TRIANGLE, 4.0, true)).unwrap();
        assert!(mesh_fits(&linked.dxil).unwrap());
        let mut validator = super::validator::Validator::load(super::validator::Validator::default_path().as_deref()).unwrap();
        validator.validate(&mut linked.dxil.clone()).unwrap();
        let host = Host::new(false).unwrap();
        let ps = constant_color();
        let draw = |ms: &HostShader| {
            let root = host.root_signature_for(&[(ms, D3D12_SHADER_VISIBILITY_MESH)]).unwrap();
            let pso = host.mesh_pipeline_with(&root, &ms.dxil, &ps).unwrap();
            host.draw(&root, &pso, &Draw {
                roots: vec![(0, Root::Constants(vec![0]))], textures: &[], samplers: &[],
                vertices: &[], stride: 0, size: (16,16), mesh_groups: 1,
            }).unwrap()
        };
        let expected = draw(&triangle_mesh(TRIANGLE).unwrap());
        assert_eq!(draw(&linked), expected);
        assert!(expected.iter().all(|p| *p == [1.0,0.5,0.25,1.0]));
    }

''';s=s[:a]+test+s[a:];p.write_text(s)
