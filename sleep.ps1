Write-Output "=== Prevent Sleep Mode Script Started ==="

# Set power plan to never sleep (both AC and battery modes)
powercfg -change -standby-timeout-ac 0
powercfg -change -standby-timeout-dc 0

# Also disable hibernate
powercfg -hibernate off

Write-Output "✅ Sleep and hibernate disabled. Machine will stay awake."
Write-Output "=== Script Completed ==="
