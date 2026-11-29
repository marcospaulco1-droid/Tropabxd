# notice.ps1 - faixa sempre visivel no topo da tela enquanto uma run do pipeline esta em andamento.
# Uma run fechada pela janela e' INCONCLUSIVA (AGENTS.md, regra 13); a faixa diz ate quando esperar.
# Some sozinha quando o processo do jogo acaba. Nao rouba o foco.
param([Parameter(Mandatory)][int]$ProcId, [Parameter(Mandatory)][string]$Until, [string]$What = '')
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Windows.Forms;
public class NoFocusForm : Form {
  protected override bool ShowWithoutActivation { get { return true; } }
  protected override CreateParams CreateParams {
    get { CreateParams p = base.CreateParams; p.ExStyle |= 0x08000000 | 0x00000080 | 0x00000008; return p; } // NOACTIVATE | TOOLWINDOW | TOPMOST
  }
}
"@ -ReferencedAssemblies System.Windows.Forms
$f = New-Object NoFocusForm
$f.FormBorderStyle = 'None'
$f.StartPosition = 'Manual'
$f.TopMost = $true
$f.ShowInTaskbar = $false
$f.BackColor = [System.Drawing.Color]::FromArgb(180, 40, 0)
$scr = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$f.Width = [Math]::Min(1100, $scr.Width - 40)
$f.Height = 54
$f.Left = $scr.Left + [int](($scr.Width - $f.Width) / 2)
$f.Top = $scr.Top
$l = New-Object System.Windows.Forms.Label
$l.Dock = 'Fill'
$l.ForeColor = [System.Drawing.Color]::White
$l.Font = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$l.TextAlign = 'MiddleCenter'
$f.Controls.Add($l)
$t = New-Object System.Windows.Forms.Timer
$t.Interval = 1000
$t.Add_Tick({
  if (-not (Get-Process -Id $ProcId -ErrorAction SilentlyContinue)) { $t.Stop(); $f.Close(); return }
  $l.Text = "TESTE DO VICTORY ATE $Until  -  NAO FECHE A JANELA DO JOGO (ela fecha sozinha)`nA imagem e o fps desta passagem sao o que esta sendo medido. $What"
  $f.TopMost = $true
})
$l.Text = "TESTE DO VICTORY ATE $Until  -  NAO FECHE A JANELA DO JOGO (ela fecha sozinha)"
$t.Start()
[System.Windows.Forms.Application]::Run($f)
