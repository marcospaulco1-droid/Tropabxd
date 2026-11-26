//! End-to-end tests of descriptors that no instruction names alone: an image's or a buffer's
//! descriptor the code reads only the size of, and an immediate sampler each arm of a uniform
//! branch sets its own of. Synthetic GFX10 compute programs translated ([`super::emit`]),
//! validated by `dxil.dll` when present, and run on the host GPU and WARP.

use super::host::{Dispatch, Host, Root, View};
use super::{HostShader, validator};
use crate::native::{
    ComputeIo, HwStage, NativeProgram, ResourceType, RootParam, RootType, StageIo, UsedResource,
};
use crate::{Container, dxbc, io, ir, resource, structure};

const S_ENDPGM: u32 = 0xBF81_0000;

/// One-thread compute program loading the declared view and writing its count.
fn native_of(body: &[u32], dwords: u8, stride: u32) -> NativeProgram {
    let load = match dwords {
        8 => 0xF40C_0202, // s_load_dwordx8 s[8:15], s[4:5], null
        _ => 0xF408_0202, // s_load_dwordx4 s[8:11], s[4:5], null
    };
    let mut words = vec![
        0xBE85_0380, // s_mov_b32 s5, 0
        load,
        0xFA00_0000,
        0xF408_0402,
        0xFA00_0020, // s_load_dwordx4 s[16:19], s[4:5], 0x20
    ];
    words.extend_from_slice(body);
    words.push(S_ENDPGM);
    let range = |kind, table_offset_dwords, dwords, stride| UsedResource {
        kind,
        root: RootType::Table,
        table_offset_dwords,
        lower_bound: 0,
        stride,
        dwords,
        user_data: 4,
        slot: 1,
    };
    NativeProgram {
        stage: HwStage::Cs,
        wave64: false,
        vgprs: 16,
        layout: vec![
            RootParam {
                root: RootType::Constants,
                table_offset_dwords: 0,
                sgprs: 4,
                base_register: 0,
                user_data: 0,
                slot: 0,
            },
            RootParam {
                root: RootType::Table,
                table_offset_dwords: 0,
                sgprs: 1,
                base_register: 0,
                user_data: 4,
                slot: 1,
            },
        ],
        used: vec![
            range(ResourceType::Srv, 0, dwords, stride),
            range(ResourceType::Uav, 8, 4, 0),
        ],
        io: StageIo::Cs(ComputeIo {
            rsrc2: 5 << 1, // 5 user SGPRs: s0..s4
            threads: [1, 1, 1],
        }),
        code: words.iter().flat_map(|w| w.to_le_bytes()).collect(),
    }
}

/// `native` translated as the title's programs are, and validated.
fn translate(native: &NativeProgram) -> HostShader {
    let container = dxbc::build(&[]);
    let c = Container::parse(&container).expect("container");
    let p = ir::build(&native.code, native.wave64, native.vgprs).expect("ir::build");
    let st = structure::structure(&p).expect("structure");
    let res = resource::track(&p, &native.layout, native.stage, Some(&st)).expect("track");
    let io = io::raise(&p, native).expect("io::raise");
    let shader = super::emit(&c, native, &p, &st, &io, &res).expect("emit");
    if let Ok(mut v) = validator::Validator::load(validator::Validator::default_path().as_deref()) {
        v.validate(&mut shader.dxil.clone())
            .expect("DXIL validation failed");
    } else {
        eprintln!("no dxil.dll; validation skipped");
    }
    shader
}

/// Runs `shader` with root constant 0 at `s0`, the texture and a UAV of 4 dwords at heap
/// indices 0 and 1, on the hardware GPU and on WARP (each skipped without a device), and
/// returns per one that ran the UAV's dwords.
fn run(shader: &HostShader, s0: u32, texture: View) -> Vec<(&'static str, Vec<u32>)> {
    let views = [texture, View::RawUav(4)];
    let mut out = Vec::new();
    let _one = super::valu_tests::ONE_AT_A_TIME
        .lock()
        .unwrap_or_else(|e| e.into_inner());
    for (label, warp) in [("hardware", false), ("warp", true)] {
        let Ok(host) = Host::new(warp) else {
            eprintln!("no SM 6.6 {label} device; skipped");
            continue;
        };
        let (root, pso) = host
            .compute_pipeline(shader)
            .unwrap_or_else(|e| panic!("{label}: compute_pipeline failed: {e}"));
        // The constant is s0; the table starts at heap index 0.
        let mut ud = vec![0u32; shader.user_data_dwords().max(1) as usize];
        for u in &shader.user_data {
            ud[u.index as usize] = match (u.root, u.dword) {
                (RootType::Constants, 0) => s0,
                _ => 0,
            };
        }
        let words = host
            .dispatch(
                &root,
                &pso,
                &Dispatch {
                    roots: vec![(0, Root::Constants(ud))],
                    views: &views,
                    samplers: &[],
                    groups: [1, 1, 1],
                },
            )
            .unwrap_or_else(|e| panic!("{label}: dispatch failed: {e}"));
        out.push((label, words[0].clone()));
    }
    out
}

#[test]
fn a_buffer_read_only_for_its_size_gives_the_views_element_count() {
    // The title's water simulation: whether a structured buffer has any elements, from its
    // descriptor's record count, the buffer itself not read; stored to the UAV.
    let shader = translate(&native_of(
        &[
            0x7E02_020A, // v_mov_b32 v1, s10
            0xE070_0000,
            0x8004_0100, // buffer_store_dword v1, off, s[16:19], 0
        ],
        4,
        16,
    ));
    let data = [0u32; 4 * 9];
    let buffer = View::Buffer {
        data: &data,
        stride: super::host::Stride::Structured(16),
    };
    let results = run(&shader, 0, buffer);
    assert!(!results.is_empty(), "no GPU device exercised the fixture");
    for (label, words) in results {
        // nine elements of 16 bytes
        assert_eq!(words[0], 9, "{label}");
    }
}

