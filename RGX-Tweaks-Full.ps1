# RGX-Tweaks-Full.ps1
# PowerShell 7+ WPF GUI — Purple/Black Theme
# Run as Administrator recommended

# --- Elevation ---
function Ensure-Elevated {
    $current = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($current)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = (Get-Process -Id $PID).Path
        $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        $psi.Verb = "runas"
        try { [Diagnostics.Process]::Start($psi) | Out-Null; exit } catch { Write-Warning "Admin required." }
    }
}
Ensure-Elevated

# --- Load WPF ---
Add-Type -AssemblyName PresentationFramework

# --- XAML GUI ---
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="RGX Tweaks" Height="720" Width="920" WindowStartupLocation="CenterScreen" ResizeMode="NoResize" Background="#0F0710">
  <Grid Margin="12">
    <Grid.RowDefinitions>
      <RowDefinition Height="72"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="44"/>
    </Grid.RowDefinitions>
    <Border Grid.Row="0" Background="#1A0D1E" CornerRadius="8" Padding="12">
      <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
        <TextBlock Text="RGX Tweaks Full" Foreground="#C8B8FF" FontSize="24" VerticalAlignment="Center"/>
      </StackPanel>
    </Border>
    <Border Grid.Row="1" Background="#190914" CornerRadius="8" Padding="12" Margin="0,12,0,12">
      <ScrollViewer VerticalScrollBarVisibility="Auto">
        <StackPanel>
          <!-- Row 1 -->
          <WrapPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="0 Delay"/>
              <ToggleButton x:Name="tg0Delay" Content="OFF"/>
            </StackPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="FPS Boost"/>
              <ToggleButton x:Name="tgFPS" Content="OFF"/>
            </StackPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Ping Optimizer"/>
              <ToggleButton x:Name="tgPing" Content="OFF"/>
            </StackPanel>
          </WrapPanel>

          <!-- Row 2 -->
          <WrapPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="GPU Optimizer"/>
              <ComboBox x:Name="cbGPU" Width="200" Height="28">
                <ComboBoxItem IsSelected="True">Detect (recommended)</ComboBoxItem>
                <ComboBoxItem>NVIDIA Optimizer</ComboBoxItem>
                <ComboBoxItem>AMD Optimizer</ComboBoxItem>
              </ComboBox>
              <Button x:Name="btnGPU" Content="Apply GPU Optimizer"/>
            </StackPanel>

            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Aim Tweaks"/>
              <ToggleButton x:Name="tgAim" Content="OFF"/>
            </StackPanel>

            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Clear Temp & Cache"/>
              <ToggleButton x:Name="tgClear" Content="OFF"/>
            </StackPanel>
          </WrapPanel>

          <!-- Row 3 -->
          <WrapPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Debloat Windows"/>
              <ToggleButton x:Name="tgDebloat" Content="OFF"/>
            </StackPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Disable Xbox Services"/>
              <ToggleButton x:Name="tgXbox" Content="OFF"/>
            </StackPanel>
            <StackPanel Width="320" Margin="6">
              <TextBlock Text="Reduce Input Lag"/>
              <ToggleButton x:Name="tgInput" Content="OFF"/>
            </StackPanel>
          </WrapPanel>

          <!-- Quick Buttons -->
          <WrapPanel Margin="6">
            <Button x:Name="btnFlushDNS" Content="Flush DNS"/>
            <Button x:Name="btnHighPerf" Content="Set High Performance"/>
            <Button x:Name="btnFortnite" Content="Fortnite Priority Boost"/>
            <Button x:Name="btnNetReset" Content="Network Flush & Reset"/>
          </WrapPanel>

          <!-- Status -->
          <Border Background="#140611" CornerRadius="6" Padding="10" Margin="6">
            <TextBlock x:Name="txtStatus" Text="Ready." Foreground="#D0D0D0" TextWrapping="Wrap"/>
          </Border>

        </StackPanel>
      </ScrollViewer>
    </Border>
    <Border Grid.Row="2" Background="#12060E" CornerRadius="6" Padding="8">
      <TextBlock Text="RGX Tweaks — Use responsibly." Foreground="#9D9D9D" VerticalAlignment="Center" HorizontalAlignment="Center"/>
    </Border>
  </Grid>
</Window>
"@

# --- Load XAML ---
$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

# --- Controls ---
$tg0 = $window.FindName("tg0Delay")
$tgFPS = $window.FindName("tgFPS")
$tgPing = $window.FindName("tgPing")
$tgAim = $window.FindName("tgAim")
$tgClear = $window.FindName("tgClear")
$tgDebloat = $window.FindName("tgDebloat")
$tgXbox = $window.FindName("tgXbox")
$tgInput = $window.FindName("tgInput")
$cbGPU = $window.FindName("cbGPU")
$btnGPU = $window.FindName("btnGPU")
$btnFlushDNS = $window.FindName("btnFlushDNS")
$btnHighPerf = $window.FindName("btnHighPerf")
$btnFortnite = $window.FindName("btnFortnite")
$btnNetReset = $window.FindName("btnNetReset")
$txtStatus = $window.FindName("txtStatus")

# --- Helpers ---
$SetStatus = { param($msg) ; $txtStatus.Text = $msg }
$SetToggle = { param($tg) ; $tg.Content = if ($tg.IsChecked) {"ON"} else {"OFF"} }

# --- Action functions (alle originele tweaks geïntegreerd) ---
function Apply-0Delay {
    $SetStatus.Invoke("Applying 0 Delay tweaks...")
    Start-Process powershell "-Command Set-NetTCPSetting -SettingName Internet -AutoTuningLevelLocal Disabled" -Verb RunAs -WindowStyle Hidden
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /t REG_DWORD /d 1 /f | Out-Null
    $SetStatus.Invoke("0 Delay applied (best-effort). Reboot recommended.")
}
function Revert-0Delay {
    Set-NetTCPSetting -SettingName Internet -AutoTuningLevelLocal Normal -ErrorAction SilentlyContinue
    reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /f | Out-Null
    $SetStatus.Invoke("0 Delay reverted.")
}
function Apply-FPSBoost {
    $SetStatus.Invoke("Applying FPS Boost...")
    $hp = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
    powercfg /S $hp | Out-Null
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f | Out-Null
    $SetStatus.Invoke("FPS Boost applied.")
}
function Revert-FPSBoost {
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 1 /f | Out-Null
    $SetStatus.Invoke("FPS Boost reverted.")
}
function Apply-PingOptimizer {
    $SetStatus.Invoke("Applying Ping Optimizer...")
    ipconfig /flushdns | Out-Null
    Get-NetAdapter -Physical | Where-Object {$_.Status -eq "Up"} | ForEach-Object { netsh interface ipv4 set subinterface $_.Name metric=5 store=persistent | Out-Null }
    $SetStatus.Invoke("Ping Optimizer applied.")
}
function Revert-PingOptimizer {
    Get-NetAdapter -Physical | Where-Object {$_.Status -eq "Up"} | ForEach-Object { netsh interface ipv4 set subinterface $_.Name metric=25 store=persistent | Out-Null }
    $SetStatus.Invoke("Ping Optimizer reverted.")
}
function Apply-AimTweaks {
    reg add "HKCU\Control Panel\Mouse" /v MouseSensitivity /t REG_SZ /d 10 /f | Out-Null
    reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 0 /f | Out-Null
    $SetStatus.Invoke("Aim Tweaks applied.")
}
function Revert-AimTweaks {
    reg add "HKCU\Control Panel\Mouse" /v MouseSensitivity /t REG_SZ /d 6 /f | Out-Null
    reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 1 /f | Out-Null
    $SetStatus.Invoke("Aim Tweaks reverted.")
}
function Clear-TempFiles {
    $temp = [IO.Path]::GetTempPath()
    Get-ChildItem $temp -Recurse -Force | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
    cmd /c "del /q /f %systemroot%\prefetch\*.*" | Out-Null
    $SetStatus.Invoke("Temp & Prefetch cleared.")
}
function Apply-Debloat {
    $services=@("SysMain","DiagTrack","XblAuthManager","XblGameSave","XboxGipSvc","WaaSMedicSvc")
    foreach($s in $services){ Stop-Service -Name $s -Force -ErrorAction SilentlyContinue }
    $SetStatus.Invoke("Debloat applied.")
}
function Restore-Debloat {
    $services=@("SysMain","DiagTrack","XblAuthManager","XblGameSave","XboxGipSvc","WaaSMedicSvc")
    foreach($s in $services){ Start-Service -Name $s -ErrorAction SilentlyContinue }
    $SetStatus.Invoke("Debloat reverted.")
}
function Apply-DisableXbox {
    $xsv=@("XboxGipSvc","XblAuthManager","XblGameSave","GamingServices")
    foreach($s in $xsv){ Stop-Service $s -Force -ErrorAction SilentlyContinue; Set-Service $s -StartupType Disabled -ErrorAction SilentlyContinue }
    $SetStatus.Invoke("Xbox services disabled.")
}
function Restore-DisableXbox {
    $xsv=@("XboxGipSvc","XblAuthManager","XblGameSave","GamingServices")
    foreach($s in $xsv){ Set-Service $s -StartupType Manual -ErrorAction SilentlyContinue; Start-Service $s -ErrorAction SilentlyContinue }
    $SetStatus.Invoke("Xbox services re-enabled.")
}
function Apply-ReduceInputLag {
    powercfg /S 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 26 /f | Out-Null
    $SetStatus.Invoke("Reduce Input Lag applied.")
}
function Revert-ReduceInputLag {
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 2 /f | Out-Null
    $SetStatus.Invoke("Reduce Input Lag reverted.")
}
function Apply-GPUOptimizer {
    $selected = $cbGPU.SelectedItem.Content
    if ($selected -match "NVIDIA"){ & nvidia-smi -pm 1 2>$null; $SetStatus.Invoke("NVIDIA GPU optimizer applied.") }
    elseif ($selected -match "AMD"){ $SetStatus.Invoke("AMD GPU optimizer: open Adrenalin and set Performance mode.") }
    else { $SetStatus.Invoke("GPU detect unknown. Open vendor control panel.") }
}
function FlushDNS { ipconfig /flushdns | Out-Null; $SetStatus.Invoke("DNS flushed.") }
function Set-HighPerformance { powercfg /S 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null; $SetStatus.Invoke("High Performance set.") }
function Fortnite-Priority { $proc=Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match "Fortnite" }; if($proc){$proc|%{$_.PriorityClass="High"};$SetStatus.Invoke("Fortnite priority set.")} else{$SetStatus.Invoke("Fortnite not running.")} }
function Network-FlushReset { ipconfig /flushdns | Out-Null; netsh winsock reset | Out-Null; netsh int ip reset | Out-Null; $SetStatus.Invoke("Network reset executed. Reboot recommended.") }

# --- Event wiring ---
$tg0.add_Checked({ $SetToggle.Invoke($tg0); Apply
