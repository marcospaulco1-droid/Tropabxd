""" Le o rastro que o fail() imprime (VICTORY_LIST_TAIL): as chamadas, por nome e argumentos.

    python tools\\tail.py <arquivo com o texto do rastro> [--ultimos N] [--raras]

    Sem opcoes: a contagem por chamada e os marcadores de inicio de fluxo. `--raras`: todas as
    chamadas que nao sao as de estado mais comuns. `--ultimos N`: as N ultimas.
"""
import re
import sys
from collections import Counter

PLAIN = [
    "IASetPrimitiveTopology", "OMSetStencilRef", "OMSetDepthBounds", "SetComputeRootDescriptorTable",
    "SetGraphicsRootDescriptorTable", "SetComputeRoot32BitConstant", "SetGraphicsRoot32BitConstant",
    "SetComputeRootShaderResourceView", "SetGraphicsRootShaderResourceView", "SetPipelineState",
    "DrawInstanced", "DrawIndexedInstanced", "Dispatch", "DispatchX", "DispatchMesh", "DispatchMeshX",
    "CopyBufferRegion", "CopyResource", "CopyResourceX", "CopyMemory", "ResolveSubresource",
    "ResolveQueryData", "ExecuteIndirect", "Write32", "Write64", "WaitValue", "WaitValue64", "Sync",
    "SetSampleMask", "Reset", "Close", "(an upload)", "ResourceBarrier", "(barrier groups)", "RSSetViewports",
    "RSSetScissorRects", "OMSetBlendFactor", "SetDescriptorHeaps", "SetComputeRoot32BitConstants",
    "SetGraphicsRoot32BitConstants", "IASetIndexBuffer", "IASetVertexBuffers", "OMSetRenderTargets",
    "ClearRenderTargetView", "ClearDepthStencilView", "CopyTextureRegion", "(work of ours)",
    "a stream begins",
]
NAMES = "|".join(re.escape(n) for n in sorted(PLAIN, key=len, reverse=True))
CALL = re.compile(r" (" + NAMES + r")\[((?:0x[0-9a-f]+(?: |(?=\])))+|)\]")
COMMON = {
    "SetPipelineState", "SetGraphicsRootDescriptorTable", "SetGraphicsRootShaderResourceView",
    "SetGraphicsRoot32BitConstants", "ExecuteIndirect", "IASetIndexBuffer", "SetComputeRootDescriptorTable",
    "SetComputeRoot32BitConstants", "SetComputeRootShaderResourceView",
}


def main():
    text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
    calls = [(m.group(1), m.group(2).split()) for m in CALL.finditer(text)]
    left = [a for a in sys.argv[2:] if not a.startswith("--")]
    flags = [a for a in sys.argv[2:] if a.startswith("--")]
    if "--ultimos" in flags:
        n = int(sys.argv[sys.argv.index("--ultimos") + 1])
        for name, args in calls[-n:]:
            print(f"{name} [{' '.join(args)}]")
        return
    if "--raras" in flags:
        for i, (name, args) in enumerate(calls):
            if name not in COMMON:
                print(f"{i:4d} {name} [{' '.join(args)}]")
        return
    print("calls parsed:", len(calls))
    for name, k in Counter(n for n, _ in calls).most_common():
        print(f"{k:4d} {name}")
    marks = [i for i, (n, _) in enumerate(calls) if n == "a stream begins"]
    print("stream markers at:", marks, "of", len(calls))


if __name__ == "__main__":
    main()
