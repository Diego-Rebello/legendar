#!/bin/zsh
# Gera Legendar.app na raiz do projeto. O app guarda o caminho do projeto: se a pasta mudar, rode de novo.
set -eu
root=${0:A:h:h}
app=$root/Legendar.app
# Monta fora e só troca no fim: um erro de compilação não pode destruir o app que funciona.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
new=$tmp/Legendar.app
mkdir -p "$new/Contents/MacOS" "$new/Contents/Resources"
swiftc -O -swift-version 5 -parse-as-library "$root/gui/Legendar.swift" -o "$new/Contents/MacOS/Legendar"
# O ícone é desenhado por gui/Icon.swift: sem imagem binária no git.
swiftc -O -swift-version 5 "$root/gui/Icon.swift" -o "$tmp/icon"
"$tmp/icon" "$tmp/Legendar.iconset"
iconutil -c icns "$tmp/Legendar.iconset" -o "$new/Contents/Resources/Legendar.icns"
cp "$root/gui/Info.plist" "$new/Contents/Info.plist"
plutil -replace LegendarRoot -string "$root" "$new/Contents/Info.plist"
plutil -lint -s "$new/Contents/Info.plist"
codesign --force --sign - "$new"
rm -rf "$app"
mv "$new" "$app"
# Sem isso, o Dock e o Finder podem seguir mostrando o ícone em branco que guardaram.
touch "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
echo "Gerado $app"
