from pathlib import Path
import subprocess
root=Path('wt-coolfox-rtx/crates/victory-shader/src/emit')
def ref(f): return subprocess.check_output(['git','-C','VIctory','show','26600c61:crates/victory-shader/src/emit/'+f],text=True,encoding='utf-8')
p=root/'bitcode.rs';s=p.read_text();r=ref('bitcode.rs');a=r.index('    /// `x` where `v` is the integer negation');b=r.index('    /// Gives constant `old`',a);needle='    /// Gives constant `old`';assert needle in s;s=s.replace(needle,r[a:b]+needle,1);p.write_text(s)
p=root/'lower.rs';s=p.read_text();r=ref('lower.rs');a=r.index('        // A subtraction of a value that is no constant');b=r.index('            Some(op) => self.s.m.atomic',a);needle='        let r = match rmw {\n            Some(op) => self.s.m.atomic';assert s.count(needle)==1;s=s.replace(needle,r[a:b]+'            Some(op) => self.s.m.atomic',1)
a=s.index('    fn lds_float_min_max(');b=s.index('    /// What `ds_max_f32`',a);ra=r.index('    fn lds_float_min_max(');rb=r.index('    /// What `ds_max_f32`',ra);s=s[:a]+r[ra:rb]+s[b:];p.write_text(s)
p=root/'valu_tests.rs';s=p.read_text();r=ref('valu_tests.rs');a=r.index('/// One console wave of 32 threads takes slots');b=r.index('#[test]\nfn v_cmp_class_f16_matches_rdna2',a);needle='#[test]\nfn v_cmp_class_f16_matches_rdna2';assert needle in s;s=s.replace(needle,r[a:b]+needle,1);p.write_text(s)
