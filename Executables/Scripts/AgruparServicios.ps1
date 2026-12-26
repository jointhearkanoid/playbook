# Agrupa servicios en menos procesos svchost. Derivado del SvcGroup.ps1 de ReviOS (Revision Project).
$base = 'HKLM:\SYSTEM\CurrentControlSet\Services'
$servicios = @(
    'DisplayEnhancementService', 'PcaSvc', 'WdiSystemHost', 'AudioEndpointBuilder', 'DeviceAssociationService', 'NcbService',
    'StorSvc', 'SysMain', 'TextInputManagementService', 'TrkWks', 'hidserv', 'Appinfo',
    'BITS', 'LanmanServer', 'SENS', 'Schedule', 'ShellHWDetection', 'Themes',
    'TokenBroker', 'UserManager', 'ProfSvc', 'UsoSvc', 'Winmgmt', 'WpnService',
    'gpsvc', 'iphlpsvc', 'wuauserv', 'WinHttpAutoProxySvc', 'EventLog', 'TimeBrokerSvc',
    'lmhosts', 'Dhcp', 'FontCache', 'nsi', 'netprofm', 'SstpSvc',
    'DispBrokerDesktopSvc', 'CDPSvc', 'EventSystem', 'LicenseManager', 'SystemEventsBroker', 'Power',
    'LSM', 'DcomLaunch', 'BrokerInfrastructure', 'CoreMessagingRegistrar', 'DPS', 'NcdAutoSetup',
    'AppXSvc', 'ClipSVC', 'camsvc', 'StateRepository', 'FDResPub', 'SSDPSRV',
    'CryptSvc', 'Dnscache', 'NlaSvc', 'LanmanWorkstation', 'KeyIso', 'VaultSvc',
    'SamSs'
)
# Servicios por usuario: el nombre real lleva un sufijo aleatorio
$servicios += Get-ChildItem $base | Where-Object { $_.PSChildName -match '^(CDPUserSvc|OneSyncSvc|WpnUserService)_' } | ForEach-Object { $_.PSChildName }
foreach ($servicio in $servicios) {
    if (Test-Path "$base\$servicio") {
        New-ItemProperty -Path "$base\$servicio" -Name SvcHostSplitDisable -Value 1 -PropertyType DWord -Force | Out-Null
    }
}
