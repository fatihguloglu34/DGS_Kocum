#!/bin/bash

echo "🚀 Değişiklikler GitHub'a yükleniyor..."

# Tüm değişiklikleri ekle
git add .

# Tarih ve saat ile commit mesajı oluştur
COMMIT_MESSAGE="Güncelleme: $(date '+%Y-%m-%d %H:%M:%S')"
git commit -m "$COMMIT_MESSAGE"

# GitHub'a push
git push origin main

echo "✅ İşlem tamamlandı!" 