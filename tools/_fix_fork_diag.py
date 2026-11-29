""" Conserta os 9 erros do build de diagnostico do fork (829188e969) no nosso ramo local/nvidia-rt.
 Ancoras conferidas por contagem; grava so' no fim. """
ROOT = r"D:\VIctoryWorkspace\wt-nvidia-fork\crates\victory-gpu\src"


def edit(name, pairs):
    path = ROOT + "\\" + name
    src = open(path, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in src else "\n"
    for old, new in pairs:
        old = old.replace("\n", nl)
        new = new.replace("\n", nl)
        n = src.count(old)
        assert n == 1, (name, old[:80], n)
        src = src.replace(old, new)
    return path, src


done = []
# host.rs: a varia'vel local `timing` escondia a fn timing() (VICTORY_GPU_TIMING) no mesmo escopo
done.append(edit("host.rs", [
    (
        "        let mut timing = (late && submission_timing()).then(|| SubmissionTiming::new(called, runs.len(), parts.len() + 1));\n"
        "        let mut next = |name| {\n"
        "            stage.next(name);\n"
        "            if let Some(timing) = &mut timing {\n"
        "                timing.next(name);\n"
        "            }\n"
        "        };\n",
        "        // (Not `timing`: the function of that name ([`timing`]) is called below in\n"
        "        // diagnostics builds, and a binding hid it.)\n"
        "        let mut submission_stamps =\n"
        "            (late && submission_timing()).then(|| SubmissionTiming::new(called, runs.len(), parts.len() + 1));\n"
        "        let mut next = |name| {\n"
        "            stage.next(name);\n"
        "            if let Some(stamps) = &mut submission_stamps {\n"
        "                stamps.next(name);\n"
        "            }\n"
        "        };\n",
    ),
    (
        "                for (ms, op) in runs[i].slowest(frequency, usize::MAX) {\n"
        "                    crate::copystat::command_took(&op, ms);\n"
        "                }\n",
        "                for (ms, op) in &runs[i].slowest(frequency, usize::MAX) {\n"
        "                    crate::copystat::command_took(op, *ms);\n"
        "                }\n",
    ),
]))
# copystat.rs: o helper mb na'o existia nessa func,a'o
done.append(edit("copystat.rs", [
    (
        "    let [taken, not_made, below, below_unsized, above] = crate::shadow::window_trim();\n"
        "    tracing::info!(\n"
        '        "memory, windows cut nearer:',
        "    let [taken, not_made, below, below_unsized, above] = crate::shadow::window_trim();\n"
        "    let mb = |v: u64| v as f64 / (1 << 20) as f64;\n"
        "    tracing::info!(\n"
        '        "memory, windows cut nearer:',
    ),
]))
for path, src in done:
    open(path, "w", encoding="utf-8", newline="").write(src)
print("consertado:", ", ".join(p.split("\\")[-1] for p, _ in done))
