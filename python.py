import subprocess
# فحص صياغة كل الملفات
for f in ['server.js', 'net/net-client.js', 'net/input-bridge.js', 'ui/touch-controls.js']:
    r = subprocess.run(['node', '--check', f'{f}'], capture_output=True, text=True)
    print(f, '→', 'OK' if r.returncode == 0 else r.stderr)

# تثبيت ws
r = subprocess.run(['npm', 'install', 'ws'], cwd='.', capture_output=True, text=True)
print(r.stdout[-500:], r.stderr[-500:])