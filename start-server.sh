# code-server --bind-addr=0.0.0.0:8080 --auth=none --disable-telemetry --cert
# switch to user-mode
code-server --bind-addr=0.0.0.0:$PORT --auth=password --disable-telemetry --cert --disable-workspace-trust --disable-workspace-trust --disable-getting-started-override
