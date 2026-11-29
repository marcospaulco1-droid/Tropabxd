# Arquivo de paginac,a~o so' em D: (pedido do jogador, 29/11/2026): 32 GB iniciais, 48 GB no ma'ximo; nada em C:.
# Precisa de elevac,a~o e de REBOOT para valer. Regra 9: mudanc,a de registro e' decisao do jogador (autorizada).
$ErrorActionPreference = 'Stop'
$log = 'D:\VIctoryWorkspace\runs\state\pagefile-change.txt'
try {
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    $before = (Get-ItemProperty $key).PagingFiles -join ' | '
    # So' D: com tamanho fixo (inicial 32768 MB, ma'ximo 49152 MB); a entrada do C: sai.
    Set-ItemProperty -Path $key -Name PagingFiles -Value @('D:\pagefile.sys 32768 49152') -Type MultiString
    $after = (Get-ItemProperty $key).PagingFiles -join ' | '
    "antes: $before" | Out-File $log -Encoding utf8
    "depois: $after" | Out-File $log -Encoding utf8 -Append
    "quando: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" | Out-File $log -Encoding utf8 -Append
    "vale depois do reboot; C: fica sem pagefile (sem dump de memoria do kernel)." | Out-File $log -Encoding utf8 -Append
    exit 0
} catch {
    "ERRO: $($_.Exception.Message)" | Out-File $log -Encoding utf8 -Append
    exit 1
}
