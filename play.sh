#!/bin/bash

# --- CONFIGURATION ---
ROUND=$1
PASSPHRASE=$2
USER_NAME=$(whoami)
SUBMIT_BIN="/usr/local/bin/submit_result"
SUBMIT_BIN="sudo /home/ost/submit_result"
# Calculate milliseconds for Vim (120 seconds * 1000)
TIMEOUT=10
VIM_TIMEOUT=$((${TIMEOUT} * 1000))

# Validation
if [ -z "$ROUND" ] || [ -z "$PASSPHRASE" ]; then
    echo "Usage: ./play.sh [round_name] [passphrase]"
    echo "Example: ./play.sh round1 secret123"
    exit 1
fi

#if [ ! -f "$SUBMIT_BIN" ]; then
#    echo "❌ Error: Submission binary not found at $SUBMIT_BIN"
#    echo "Please ensure the host has compiled and installed the C wrapper."
#    exit 1
#fi

# Cleanup & Setup
rm -f "${ROUND}.txt" "${ROUND}_sol.txt" "${ROUND}_sanitized.txt" "${ROUND}_sol_sanitized.txt"

# Decrypt/Copy files (Replace 'cp' with your 'openssl' command if using encryption)
cp "challenges/${ROUND}.txt" "${ROUND}.txt" 2>/dev/null
cp "solutions/${ROUND}_sol.txt" "${ROUND}_sol.txt" 2>/dev/null

if [ ! -f "${ROUND}.txt" ]; then
    echo "❌ Round '$ROUND' not found!"
    exit 1
fi

# Create the "Live Check" helper script
# This allows users to press F5 in Vim to see their errors without quitting.
cat <<EOF > .check_progress.sh
#!/bin/bash
sed '/^[[:space:]]*#/d' "\$1" > .tmp_u
sed '/^[[:space:]]*#/d' "\$2" > .tmp_s
echo -e "\n--- CURRENT MISMATCHES (Your file vs Solution) ---"
sdiff -s -w 80 .tmp_u .tmp_s
echo "--------------------------------------------------------"
read -p "Press Enter to return to Vim..."
rm .tmp_u .tmp_s
EOF
chmod +x .check_progress.sh

echo "🚀 Challenge: $ROUND"
echo "💡 TIP: Press F5 inside Vim to check progress!"
echo "⏰ You have ${TIMEOUT} seconds. Work will be AUTO-SAVED when time is up."
sleep 2

# Launch Vim with internal timer
# 1. We map F5 for checking progress
# 2. We start a timer that executes 'wa' (write all) and 'qall' (quit all)
vim -n -c "map <F5> :w <bar> !./.check_progress.sh % ${ROUND}_sol.txt<CR>" \
    -c "let timer = timer_start($VIM_TIMEOUT, {-> execute('wa | qall!')})" \
    "${ROUND}.txt"

clear
# Restore terminal settings just in case
stty sane

echo -e "\n💾 Freezing file and submitting results..."

# Final Grading Logic
sed '/^[[:space:]]*#/d' "${ROUND}.txt" > "${ROUND}_sanitized.txt"
sed '/^[[:space:]]*#/d' "${ROUND}_sol.txt" > "${ROUND}_sol_sanitized.txt"

DIFF_COUNT=$(diff -y --suppress-common-lines "${ROUND}_sanitized.txt" "${ROUND}_sol_sanitized.txt" | wc -l)
TMP_DIFF_FILE=".final_diff_${USER_NAME}"
#diff -u "${ROUND}_sanitized.txt" "${ROUND}_sol_sanitized.txt" > "$TMP_DIFF_FILE"
sdiff "${ROUND}_sanitized.txt" "${ROUND}_sol_sanitized.txt" > "$TMP_DIFF_FILE"

# Secure Submission via SUID Binary
$SUBMIT_BIN "$ROUND" "$DIFF_COUNT" "$TMP_DIFF_FILE"


# Final Results Display
echo "======================= RESULTS ======================="
if [ "$DIFF_COUNT" -eq 0 ]; then
    echo "🎉 PERFECT SCORE! 100% Correct."
else
    echo "❌ Finished with $DIFF_COUNT mismatched lines."
    echo "Here the differences compared to the solution:"
    cat "$TMP_DIFF_FILE"  
fi
echo "======================================================="

# Final Cleanup
rm -f "$TMP_DIFF_FILE" .check_progress.sh "${ROUND}_sol.txt" "${ROUND}_sanitized.txt" "${ROUND}_sol_sanitized.txt"
