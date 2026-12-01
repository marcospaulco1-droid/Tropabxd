# Acha a aba "NEXUS" do Chrome pela automacao de interface e a fecha (so' ela). Sem -Fechar: so' lista as abas.
param([switch]$Fechar, [string]$Aba = 'NEXUS')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$root = [System.Windows.Automation.AutomationElement]::RootElement
$cond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ClassNameProperty, 'Chrome_WidgetWin_1')
$janelas = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $cond)
$achou = $false
foreach ($j in $janelas) {
  $abas = $j.FindAll([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::TabItem)))
  foreach ($aba in $abas) {
    $nome = $aba.Current.Name
    if ($nome -like "$Aba*") {
      $achou = $true
      Write-Output "aba: $nome | janela: $($j.Current.Name)"
      if ($Fechar) {
        $botao = $aba.FindFirst([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))
        if ($botao) {
          $padrao = $botao.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
          $padrao.Invoke()
          Write-Output "  fechada (botao: $($botao.Current.Name))"
        } else { Write-Output "  botao de fechar nao achado" }
      }
    }
  }
}
if (-not $achou) { Write-Output "nenhuma aba comecando por '$Aba' nas janelas do Chrome ($($janelas.Count) janelas)" }
