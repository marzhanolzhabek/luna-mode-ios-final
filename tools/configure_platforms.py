"""Run only on a newly created Flutter Android/iOS project."""
from pathlib import Path
import plistlib
import re
import xml.etree.ElementTree as ET

root = Path.cwd()
manifest = root / 'android/app/src/main/AndroidManifest.xml'
ns = 'http://schemas.android.com/apk/res/android'
ET.register_namespace('android', ns)
a = lambda name: f'{{{ns}}}{name}'
tree = ET.parse(manifest)
m = tree.getroot()
if not any(n.get(a('name')) == 'android.permission.INTERNET' for n in m.findall('uses-permission')):
    m.insert(0, ET.Element('uses-permission', {a('name'): 'android.permission.INTERNET'}))
app = m.find('application')
app.set(a('label'), 'LUNA MODE')
app.set(a('allowBackup'), 'false')
activity = next(x for x in app.findall('activity') if x.get(a('name'), '').endswith('MainActivity'))
flag = next((x for x in activity.findall('meta-data') if x.get(a('name')) == 'flutter_deeplinking_enabled'), None)
if flag is None:
    flag = ET.SubElement(activity, 'meta-data', {a('name'): 'flutter_deeplinking_enabled'})
flag.set(a('value'), 'false')
if not any(d.get(a('scheme')) == 'narxoz' for d in activity.findall('intent-filter/data')):
    f = ET.SubElement(activity, 'intent-filter')
    ET.SubElement(f, 'action', {a('name'): 'android.intent.action.VIEW'})
    ET.SubElement(f, 'category', {a('name'): 'android.intent.category.DEFAULT'})
    ET.SubElement(f, 'category', {a('name'): 'android.intent.category.BROWSABLE'})
    ET.SubElement(f, 'data', {a('scheme'): 'narxoz', a('host'): 'store', a('pathPrefix'): '/product/'})
ET.indent(tree, space='    ')
tree.write(manifest, encoding='unicode', xml_declaration=True)
for gradle in [root / 'android/app/build.gradle.kts', root / 'android/app/build.gradle']:
    if gradle.exists():
        s = gradle.read_text()
        s = re.sub(r'(minSdk\s*=\s*)flutter\.minSdkVersion', r'\g<1>24', s)
        s = re.sub(r'(minSdkVersion\s+)flutter\.minSdkVersion', r'\g<1>24', s)
        gradle.write_text(s)
plist = root / 'ios/Runner/Info.plist'
with plist.open('rb') as f: data = plistlib.load(f)
data['CFBundleDisplayName'] = 'LUNA MODE'
data['FlutterDeepLinkingEnabled'] = False
urls = data.setdefault('CFBundleURLTypes', [])
if not any('narxoz' in u.get('CFBundleURLSchemes', []) for u in urls):
    urls.append({'CFBundleTypeRole': 'Editor', 'CFBundleURLName': 'kz.narxoz.luna_mode_final', 'CFBundleURLSchemes': ['narxoz']})
with plist.open('wb') as f: plistlib.dump(data, f, sort_keys=False)
# Secure storage uses the app's default Keychain access group; explicitly configure it.
ent = root / 'ios/Runner/Runner.entitlements'
with ent.open('wb') as f: plistlib.dump({'keychain-access-groups': ['$(AppIdentifierPrefix)$(CFBundleIdentifier)']}, f)
project = root / 'ios/Runner.xcodeproj/project.pbxproj'
s = project.read_text()
if 'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;' not in s:
    s = re.sub(r'(PRODUCT_BUNDLE_IDENTIFIER = kz\.narxoz\.lunaModeFinal;)', r'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n\t\t\t\t\g<1>', s)
    # Template bundle identifiers may differ between Flutter releases. Match Runner target Info.plist instead.
    if 'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;' not in s:
        s = re.sub(r'(INFOPLIST_FILE = Runner/Info\.plist;)', r'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n\t\t\t\t\g<1>', s)
    project.write_text(s)
print('Android/iOS configuration complete.')
