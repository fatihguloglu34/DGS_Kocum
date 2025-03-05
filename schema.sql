-- Veritabanını oluştur
CREATE DATABASE dgs_kocluk;

-- Veritabanına bağlan
\c dgs_kocluk

-- Önce bağımlılığı olmayan tabloları oluştur
-- Kullanicilar tablosu
CREATE TABLE kullanicilar (
    id SERIAL PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    sifre VARCHAR(255) NOT NULL,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    telefon VARCHAR(15),
    kayit_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    son_giris TIMESTAMP,
    aktif BOOLEAN DEFAULT true
);

-- Paketler tablosu
CREATE TABLE paketler (
    id SERIAL PRIMARY KEY,
    paket_adi VARCHAR(50) NOT NULL,
    fiyat DECIMAL(10,2) NOT NULL,
    gorusme_sayisi INTEGER NOT NULL,
    destek_suresi VARCHAR(50),
    ozellikler TEXT[],
    aktif BOOLEAN DEFAULT true
);

-- Sonra bağımlı tabloları oluştur
-- Ogrenciler tablosu
CREATE TABLE ogrenciler (
    id SERIAL PRIMARY KEY,
    kullanici_id INTEGER REFERENCES kullanicilar(id),
    ogrenci_no VARCHAR(20),
    bolum VARCHAR(100),
    sinif INTEGER,
    hedef_bolum VARCHAR(100),
    hedef_universite VARCHAR(100),
    baslangic_puani DECIMAL(5,2),
    hedef_puan DECIMAL(5,2),
    kayit_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Koclar tablosu
CREATE TABLE koclar (
    id SERIAL PRIMARY KEY,
    kullanici_id INTEGER REFERENCES kullanicilar(id),
    uzmanlik_alani VARCHAR(100),
    deneyim_yili INTEGER,
    ogrenci_sayisi INTEGER DEFAULT 0,
    puan DECIMAL(3,2) DEFAULT 0,
    aktif BOOLEAN DEFAULT true,
    kayit_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Ogrenci_Koc_Eslesme tablosu
CREATE TABLE ogrenci_koc_eslesme (
    id SERIAL PRIMARY KEY,
    ogrenci_id INTEGER REFERENCES ogrenciler(id),
    koc_id INTEGER REFERENCES koclar(id),
    paket_id INTEGER REFERENCES paketler(id),
    baslangic_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bitis_tarihi TIMESTAMP,
    aktif BOOLEAN DEFAULT true,
    UNIQUE(ogrenci_id, koc_id)
);

-- Gorusmeler tablosu
CREATE TABLE gorusmeler (
    id SERIAL PRIMARY KEY,
    eslesme_id INTEGER REFERENCES ogrenci_koc_eslesme(id),
    tarih TIMESTAMP NOT NULL,
    sure INTEGER, -- dakika cinsinden
    konu TEXT,
    notlar TEXT,
    durum VARCHAR(20) DEFAULT 'bekliyor' -- bekliyor, tamamlandi, iptal
);

-- Ilerleme_Raporlari tablosu
CREATE TABLE ilerleme_raporlari (
    id SERIAL PRIMARY KEY,
    eslesme_id INTEGER REFERENCES ogrenci_koc_eslesme(id),
    tarih TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    matematik_puani DECIMAL(5,2),
    turkce_puani DECIMAL(5,2),
    genel_puan DECIMAL(5,2),
    calisilan_konular TEXT[],
    notlar TEXT
);

-- Mesajlar tablosu
CREATE TABLE mesajlar (
    id SERIAL PRIMARY KEY,
    gonderen_id INTEGER REFERENCES kullanicilar(id),
    alici_id INTEGER REFERENCES kullanicilar(id),
    mesaj TEXT NOT NULL,
    okundu BOOLEAN DEFAULT false,
    tarih TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Odemeler tablosu
CREATE TABLE odemeler (
    id SERIAL PRIMARY KEY,
    eslesme_id INTEGER REFERENCES ogrenci_koc_eslesme(id),
    tutar DECIMAL(10,2) NOT NULL,
    odeme_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    odeme_durumu VARCHAR(20) DEFAULT 'bekliyor', -- bekliyor, tamamlandi, iptal
    odeme_yontemi VARCHAR(50)
);

-- Koçlar tablosu
CREATE TABLE coaches (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    title VARCHAR(100) NOT NULL,
    image_url TEXT NOT NULL,
    rating DECIMAL(2,1) NOT NULL,
    student_count INTEGER NOT NULL,
    education TEXT NOT NULL,
    dgs_ranking INTEGER NOT NULL,
    experience_years INTEGER NOT NULL,
    success_rate INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Koç hizmetleri tablosu
CREATE TABLE coach_services (
    id SERIAL PRIMARY KEY,
    coach_id INTEGER REFERENCES coaches(id),
    service_name VARCHAR(200) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Hizmet paketleri tablosu
CREATE TABLE service_packages (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    is_featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Paket özellikleri tablosu
CREATE TABLE package_features (
    id SERIAL PRIMARY KEY,
    package_id INTEGER REFERENCES service_packages(id),
    feature_description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- İletişim formları tablosu
CREATE TABLE contact_forms (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    selected_package VARCHAR(50),
    message TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- İndeksler
CREATE INDEX idx_kullanicilar_email ON kullanicilar(email);
CREATE INDEX idx_ogrenciler_kullanici_id ON ogrenciler(kullanici_id);
CREATE INDEX idx_koclar_kullanici_id ON koclar(kullanici_id);
CREATE INDEX idx_ogrenci_koc_eslesme_ogrenci_id ON ogrenci_koc_eslesme(ogrenci_id);
CREATE INDEX idx_ogrenci_koc_eslesme_koc_id ON ogrenci_koc_eslesme(koc_id);
CREATE INDEX idx_gorusmeler_eslesme_id ON gorusmeler(eslesme_id);
CREATE INDEX idx_ilerleme_raporlari_eslesme_id ON ilerleme_raporlari(eslesme_id);

-- Örnek paket verileri
INSERT INTO paketler (paket_adi, fiyat, gorusme_sayisi, destek_suresi, ozellikler) VALUES
('Bronze Paket', 500.00, 4, '09:00-18:00', ARRAY['Haftalık 1 görüşme', 'Canlı Destek', 'Temel Çalışma Programı', 'Aylık İlerleme Raporu']),
('Silver Paket', 1000.00, 30, '7/24', ARRAY['Günde 1 görüşme', '7/24 Canlı Destek', 'Özel Çalışma Programı', 'Haftalık İlerleme Raporu']),
('Gold Paket', 2000.00, 90, '7/24', ARRAY['Günde 3 görüşme', '7/24 Öncelikli Destek', 'Kişiye Özel Program', 'Günlük İlerleme Raporu']);

-- Örnek veriler
INSERT INTO coaches (name, title, image_url, rating, student_count, education, dgs_ranking, experience_years, success_rate) VALUES
('Ahmet Yılmaz', 'DGS Matematik Uzmanı', 'https://images.unsplash.com/photo-1560250097-0b93528c311a', 4.9, 150, 'Boğaziçi Üniversitesi - Matematik', 1200, 5, 92),
('Ayşe Demir', 'DGS Türkçe Uzmanı', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2', 4.8, 120, 'İstanbul Üniversitesi - Türk Dili ve Edebiyatı', 850, 4, 88),
('Mehmet Kaya', 'DGS Genel Koordinatör', 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e', 5.0, 200, 'ODTÜ - İşletme', 350, 7, 95);

INSERT INTO coach_services (coach_id, service_name) VALUES
(1, 'Birebir Online Görüşme (Haftada 3)'),
(1, '7/24 WhatsApp Destek'),
(1, 'Özel Soru Çözüm Seansları'),
(1, 'Haftalık Gelişim Raporu'),
(2, 'Birebir Online Görüşme (Haftada 2)'),
(2, '7/24 WhatsApp Destek'),
(2, 'Paragraf Çözüm Teknikleri'),
(2, 'Aylık Gelişim Raporu'),
(3, 'Birebir Online Görüşme (Haftada 4)'),
(3, '7/24 Öncelikli Destek'),
(3, 'Kişiye Özel Soru Bankası'),
(3, 'Günlük Gelişim Takibi');

INSERT INTO service_packages (name, price, is_featured) VALUES
('Bronze Paket', 500.00, FALSE),
('Silver Paket', 1000.00, TRUE),
('Gold Paket', 2000.00, FALSE);

INSERT INTO package_features (package_id, feature_description) VALUES
(1, 'Haftalık 1 Görüşme'),
(1, 'Canlı Destek (09:00-18:00)'),
(1, 'Temel Çalışma Programı'),
(1, 'Aylık İlerleme Raporu'),
(2, 'Günde 1 Görüşme'),
(2, '7/24 Canlı Destek'),
(2, 'Özel Çalışma Programı'),
(2, 'Haftalık İlerleme Raporu'),
(3, 'Günde 3 Görüşme'),
(3, '7/24 Öncelikli Destek'),
(3, 'Kişiye Özel Program'),
(3, 'Günlük İlerleme Raporu'); 