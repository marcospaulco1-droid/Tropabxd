from pathlib import Path
p=Path('wt-coolfox-rtx/crates/victory-shader/src/emit/mod.rs');s=p.read_text();a=s.index('    /// A program of `stage` with the signature');block=s[a:s.rfind('\n}')];s=s[:a]+s[s.rfind('\n}'):];needle='\n}\n\nfn paired(';assert needle in s;s=s.replace(needle,'\n'+block+needle,1);p.write_text(s)
