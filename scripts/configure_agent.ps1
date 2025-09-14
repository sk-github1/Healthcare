\
        # Run on Windows host. Installs and configures a small Windows agent that forwards local files/serial to cloud endpoint.
        param(
          [string]$Endpoint = "https://your-alb.example.com:8080/ingest"
        )

        Write-Host "Installing Windows agent to forward device data to $Endpoint"
        # Example: use socat-like functionality with ncat or a small Python service
        # Here we'll create a simple Python script and register it as a scheduled task
        $script = @"
        import serial, requests, time
        ser = serial.Serial('COM3', 9600, timeout=1)
        while True:
            line = ser.readline().decode(errors='ignore').strip()
            if line:
                requests.post('$Endpoint', data={'payload': line}, verify=True)
            time.sleep(0.1)
        "@

        $pythonPath = "C:\\Python39\\python.exe"
        $scriptPath = "C:\\agents\\forwarder.py"
        New-Item -ItemType Directory -Path (Split-Path $scriptPath) -Force
        Set-Content -Path $scriptPath -Value $script -Encoding UTF8

        # Create scheduled task to run at startup
        $action = New-ScheduledTaskAction -Execute $pythonPath -Argument $scriptPath
        $trigger = New-ScheduledTaskTrigger -AtStartup
        Register-ScheduledTask -Action $action -Trigger $trigger -TaskName "DeviceForwarder" -RunLevel Highest -Force

        Write-Host "Agent installed and scheduled. Edit $scriptPath to match your COM port and endpoint."
