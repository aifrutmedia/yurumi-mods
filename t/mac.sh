say() { echo "RES mac-$1 ${*:2}"; }; F=$1
mkdir x && ditto -xk t/Yurumi-Cut-macOS-$F.zip x && cp -R "x/Yurumi Cut.app" /Applications/
codesign --verify --deep --strict "/Applications/Yurumi Cut.app" && say $F "sign ok"
sudo xattr -dr com.apple.quarantine "/Applications/Google Chrome.app"
export YURUMI_CUT_DEBUG=1 YURUMI_CUT_ARGS="--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader --use-mock-keychain"
"/Applications/Yurumi Cut.app/Contents/MacOS/YurumiCut" 2> log.txt &
node t/cdp.js run 9333 short; say $F "requests $(wc -l < log.txt)"; ls -l ~/Movies/Yurumi\ Cut | while read l; do say $F "$l"; done
pkill -f 'MacOS/Google Chrome .*YurumiCut'; sleep 14; say $F "server after close $(pgrep -x YurumiCut | wc -l)"; exit 0
