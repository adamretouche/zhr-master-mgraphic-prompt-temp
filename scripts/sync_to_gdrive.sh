#!/usr/bin/env bash
# ==============================================================================
# ZHR Master-MGraphic-Prompt-Temp — Google Drive Backup & Multi-Version Sync
# نظام المزامنة والنسخ الاحتياطي لماستر تمبلت وبرومبتات الموشن إلى قوقل درايف
# ==============================================================================

set -e

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GDRIVE_ROOT="/Users/zhr/Library/CloudStorage/GoogleDrive-photography.studioss@gmail.com/My Drive"
DEST_ROOT="$GDRIVE_ROOT/ZHR-Master-MGraphic-Prompt-Temp"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
HUMAN_DATE=$(date +"%Y-%m-%d %H:%M:%S")

echo "=================================================================="
echo " 🚀 جاري مزامنة ونسخ ZHR Master MGraphic Prompt Temp إلى Google Drive..."
echo "=================================================================="

if [ ! -d "$GDRIVE_ROOT" ]; then
    echo "❌ خطأ: لم يتم العثور على مسار Google Drive المثبت محلياً:"
    echo "   $GDRIVE_ROOT"
    exit 1
fi

mkdir -p "$DEST_ROOT/Source"
mkdir -p "$DEST_ROOT/Backups"
mkdir -p "$DEST_ROOT/Versions"
mkdir -p "$DEST_ROOT/Documentation"
mkdir -p "$DEST_ROOT/Templates"

# 1. مزامنة السورس كود الحي
echo "▶ جاري مزامنة ملفات البلاجن المباشرة..."
rsync -av --delete \
    --exclude=".git" \
    --exclude=".DS_Store" \
    --exclude="__pycache__" \
    "$PLUGIN_DIR/" "$DEST_ROOT/Source/" > /dev/null
echo "✔ تم تحديث مجلد السورس كود Source بنجاح."

# 2. حفظ نسخة الإصدار المستقل
VER="v1.0.0"
TARGET_VER_DIR="$DEST_ROOT/Versions/$VER"
mkdir -p "$TARGET_VER_DIR"
rsync -av --delete \
    --exclude=".git" \
    --exclude=".DS_Store" \
    --exclude="__pycache__" \
    "$PLUGIN_DIR/" "$TARGET_VER_DIR/" > /dev/null
echo "✔ تم حفظ الإصدار $VER في Versions/$VER."

# 3. نسخ التمبلتات والوثائق
if [ -d "$PLUGIN_DIR/templates" ]; then
    rsync -av "$PLUGIN_DIR/templates/" "$DEST_ROOT/Templates/" > /dev/null
fi
if [ -f "$PLUGIN_DIR/rules/MOTION_RULES.md" ]; then
    cp "$PLUGIN_DIR/rules/MOTION_RULES.md" "$DEST_ROOT/Documentation/MOTION_RULES.md"
fi
if [ -f "$PLUGIN_DIR/README.md" ]; then
    cp "$PLUGIN_DIR/README.md" "$DEST_ROOT/Documentation/README.md"
fi

# 4. حساب رقم التسلسل للأرشيف
SEQ_FILE="$DEST_ROOT/Backups/.sequence"
if [ ! -f "$SEQ_FILE" ]; then
    SEQ=1
else
    PREV_SEQ=$(cat "$SEQ_FILE")
    SEQ=$((PREV_SEQ + 1))
fi
echo "$SEQ" > "$SEQ_FILE"

SEQ_PADDED=$(printf "%03d" "$SEQ")
ZIP_NAME="zhr-master-prompts-backup-${SEQ_PADDED}-${VER}-${TIMESTAMP}.zip"
ZIP_PATH="$DEST_ROOT/Backups/$ZIP_NAME"

# 5. ضغط المشروع
echo "▶ جاري إنشاء الأرشيف المضغوط للنسخة ($SEQ_PADDED)..."
(
    cd "$PLUGIN_DIR"
    zip -q -r "$ZIP_PATH" . \
        -x ".git/*" \
        -x "*.DS_Store" \
        -x "*/__pycache__/*"
)

ZIP_SIZE=$(ls -lh "$ZIP_PATH" | awk '{print $5}')
echo "✔ تم إنشاء الأرشيف: $ZIP_NAME بحجم ($ZIP_SIZE)."

# 6. تحديث الفهرس
MANIFEST="$DEST_ROOT/BACKUP_MANIFEST.md"
if [ ! -f "$MANIFEST" ]; then
    cat << 'EOF' > "$MANIFEST"
# 📦 فهرس النسخ الاحتياطية — ZHR Master MGraphic Prompt Temp
يوثق هذا السجل كافة النسخ المرفوعة والمزامنة إلى Google Drive بتسلسل زمني دقيق.

| التسلسل | التاريخ والوقت | اسم ملف الأرشيف | الحجم | الحالة |
| :---: | :--- | :--- | :---: | :---: |
EOF
fi

echo "| **#$SEQ_PADDED** ($VER) | $HUMAN_DATE | \`$ZIP_NAME\` | $ZIP_SIZE | مكتمل وموثق ✓ (الإصدار الأساسي المعتمد للأنماط الأربعة) |" >> "$MANIFEST"

# 7. ملف الدليل
cat << EOF > "$DEST_ROOT/README.md"
# 🎨 ZHR Master MGraphic Prompt Temp — Google Drive Cloud Repository
تم إنشاء هذا المجلد التلقائي لمزامنة وحفظ ماستر تمبلت وسكلات المخرج الإبداعي للموشن جرافيك (ZHR Master MGraphic Prompt Temp).

### المحتويات:
* **\`Versions/\`**: أرشيف الإصدارات المستقلة المجمدة.
* **\`Source/\`**: أحدث نسخة حية ومباشرة من السورس كود، السكلات الخمسة والقواعد.
* **\`Templates/\`**: ملفات قوالب الوورد والـ JSON التأسيسية.
* **\`Backups/\`**: أرشيفات مضغوطة مرقمة زمنياً.
* **\`BACKUP_MANIFEST.md\`**: سجل التتبع الزمني لكافة النسخ المرفوعة.

آخر تحديث تمت مزامنته: $HUMAN_DATE (النسخة #$SEQ_PADDED — $VER).
EOF

echo "=================================================================="
echo " 🎉 اكتملت المزامنة والرفع إلى Google Drive بنجاح تام 100%!"
echo " 📁 المسار في قوقل درايف: My Drive/ZHR-Master-MGraphic-Prompt-Temp"
echo " 📦 رقم النسخة التسلسلي: #$SEQ_PADDED (الإصدار $VER)"
echo "=================================================================="
