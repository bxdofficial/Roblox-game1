#!/bin/bash
# check_luau.sh — فحص syntax لملفات Luau باستخدام luac 5.4
# يحوّل صيغ Luau الخاصة (+=, -=, *=, /=, ..=, continue) لصيغ Lua 5.4 قبل الفحص.
# الاستخدام: ./scripts/check_luau.sh [dir]

DIR="${1:-roblox/src}"
FAIL=0

for f in $(find "$DIR" -name "*.lua" | sort); do
  tmp=$(mktemp /tmp/luau_check_XXXX.lua)
  # حوّل المعاملات المركبة a += b  →  a = a + (b)  (تقريب كافي لفحص الـ syntax)
  perl -pe '
    s/^(\s*)([\w\.\[\]"'"'"']+)\s*\+=\s*(.+)$/$1$2 = $2 + ($3)/;
    s/^(\s*)([\w\.\[\]"'"'"']+)\s*-=\s*(.+)$/$1$2 = $2 - ($3)/;
    s/^(\s*)([\w\.\[\]"'"'"']+)\s*\*=\s*(.+)$/$1$2 = $2 * ($3)/;
    s/^(\s*)([\w\.\[\]"'"'"']+)\s*\/=\s*(.+)$/$1$2 = $2 \/ ($3)/;
    s/^(\s*)([\w\.\[\]"'"'"']+)\s*\.\.=\s*(.+)$/$1$2 = $2 .. ($3)/;
    s/^(\s*)continue\s*$/$1goto __luau_continue__/;
  ' "$f" > "$tmp"
  out=$(luac -p "$tmp" 2>&1)
  if [ -n "$out" ]; then
    # تجاهل أخطاء goto الناتجة عن تحويل continue فقط
    if ! echo "$out" | grep -q "__luau_continue__"; then
      echo "❌ $f"
      echo "$out" | sed "s|$tmp|$f|g"
      FAIL=1
    fi
  fi
  rm -f "$tmp"
done

if [ $FAIL -eq 0 ]; then
  echo "✅ All Luau files passed syntax check ($DIR)"
fi
exit $FAIL
