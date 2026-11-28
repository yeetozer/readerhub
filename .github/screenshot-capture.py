"""Reader Hub App Store screenshot capture (runs on GitHub macOS runners only).

ipad: boots an iPad Pro 13-inch simulator (App Store 13-inch class, 2064x2752 / 2752x2064)
      and captures the launch/home state in portrait and landscape.
mac:  launches the ad-hoc signed Mac Catalyst build and captures the main window plus
      a full-screen frame; App Store Mac sizes are 1280x800, 1440x900, 2560x1600, 2880x1800,
      so window captures are resized/letterboxed to 2880x1800 with sips when needed.

The 2.1.5 source no longer contains the in-app SCREENSHOT_ROUTE hooks used by the old
ComicPort pipeline, so only the first screen (bundled classics library) is automated.
"""
import json, os, pathlib, subprocess, sys, time

BUNDLE_ID = 'com.yeetozer.readerhub'
OUT = pathlib.Path('screenshots'); OUT.mkdir(exist_ok=True)

def run(*args, **kw):
    return subprocess.check_output(args, text=True, **kw).strip()

def ipad():
    groups = json.loads(run('xcrun', 'simctl', 'list', 'devices', 'available', '--json'))['devices']
    ipads = [d for g in groups.values() for d in g if 'iPad' in d['name']]
    device = next((d for d in ipads if '13-inch' in d['name'] and 'Pro' in d['name']), None) \
        or next((d for d in ipads if '13-inch' in d['name']), None)
    if not device:
        raise SystemExit('No 13-inch iPad simulator available: ' + ', '.join(d['name'] for d in ipads))
    udid = device['udid']
    run('xcrun', 'simctl', 'boot', udid)
    run('xcrun', 'simctl', 'bootstatus', udid, '-b')
    run('xcrun', 'simctl', 'status_bar', udid, 'override', '--time', '9:41', '--batteryLevel', '100',
        '--batteryState', 'charged', '--wifiMode', 'active', '--wifiBars', '3')
    apps = list(pathlib.Path('build/Build/Products/Debug-iphonesimulator').glob('*.app'))
    if len(apps) != 1: raise RuntimeError(f'Expected one app product, got {apps}')
    run('xcrun', 'simctl', 'install', udid, str(apps[0]))
    folder = OUT / device['name'].replace(' ', '_').replace('/', '-').replace('(', '').replace(')', '')
    folder.mkdir(exist_ok=True)
    manifest = []
    for orientation in ('portrait', 'landscape'):
        subprocess.run(['xcrun', 'simctl', 'terminate', udid, BUNDLE_ID], capture_output=True)
        if orientation == 'landscape':
            # Rotate via Simulator UI is not scriptable headlessly; use the device's rotate menu.
            subprocess.run(['osascript', '-e', 'tell application "Simulator" to activate', '-e',
                            'tell application "System Events" to keystroke (ASCII character 29) using command down'],
                           capture_output=True)
            time.sleep(3)
        lang = os.environ.get('SCREENSHOT_LANG', '').strip()
        lang_args = ['-AppleLanguages', f'({lang})', '-AppleLocale', lang] if lang else []
        run('xcrun', 'simctl', 'launch', udid, BUNDLE_ID, *lang_args)
        time.sleep(25)  # first launch imports bundled classics
        path = folder / (f'01_home_{orientation}' + (f'_{lang}' if lang else '') + '.png')
        run('xcrun', 'simctl', 'io', udid, 'screenshot', str(path))
        size = run('sips', '-g', 'pixelWidth', '-g', 'pixelHeight', str(path))
        manifest.append(dict(path=str(path), simulator=device['name'], orientation=orientation, size=size))
    (OUT / 'manifest-ipad.json').write_text(json.dumps(manifest, indent=2))
    subprocess.run(['xcrun', 'simctl', 'spawn', udid, 'log', 'show', '--last', '15m', '--style', 'compact',
                    '--predicate', 'process == "PanelReader"'], stdout=(folder / 'runtime.log').open('w'),
                   stderr=subprocess.DEVNULL)
    run('xcrun', 'simctl', 'shutdown', udid)

def mac():
    apps = list(pathlib.Path('build/Build/Products/Debug-maccatalyst').glob('*.app'))
    if len(apps) != 1: raise RuntimeError(f'Expected one app product, got {apps}')
    subprocess.run(['open', str(apps[0])], check=True)
    time.sleep(25)
    folder = OUT / 'Mac'; folder.mkdir(exist_ok=True)
    full = folder / '00_fullscreen_raw.png'
    subprocess.run(['screencapture', '-x', str(full)], check=True)
    window = folder / '01_home_window_raw.png'
    # Window id via CoreGraphics; falls back to full screen capture.
    wid = subprocess.run(['python3', '-c', (
        'import Quartz,sys\n'
        'ws=Quartz.CGWindowListCopyWindowInfo(Quartz.kCGWindowListOptionOnScreenOnly,Quartz.kCGNullWindowID)\n'
        'c=[w for w in ws if w.get("kCGWindowOwnerName")=="PanelReader" and w.get("kCGWindowLayer")==0]\n'
        'print(c[0]["kCGWindowNumber"] if c else "")')], capture_output=True, text=True).stdout.strip()
    if wid:
        subprocess.run(['screencapture', '-x', '-o', '-l', wid, str(window)], check=False)
    manifest = []
    for raw in (full, window):
        if not raw.exists(): continue
        final = folder / raw.name.replace('_raw', '_2880x1800')
        subprocess.run(['sips', '--resampleHeightWidthMax', '1800', str(raw), '--out', str(final)], check=False)
        subprocess.run(['sips', '--padToHeightWidth', '1800', '2880', '--padColor', 'FFFFFF', str(final)], check=False)
        manifest.append(dict(raw=str(raw), final=str(final), size=run('sips', '-g', 'pixelWidth', '-g', 'pixelHeight', str(final))))
    (OUT / 'manifest-mac.json').write_text(json.dumps(manifest, indent=2))
    subprocess.run(['osascript', '-e', 'quit app "PanelReader"'], capture_output=True)

if __name__ == '__main__':
    {'ipad': ipad, 'mac': mac}[sys.argv[1] if len(sys.argv) > 1 else 'ipad']()
