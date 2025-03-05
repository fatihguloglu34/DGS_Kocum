import psycopg2
from psycopg2.extensions import ISOLATION_LEVEL_AUTOCOMMIT

def create_database():
    # PostgreSQL bağlantı bilgileri
    db_params = {
        'host': 'localhost',
        'user': 'postgres',  # PostgreSQL kullanıcı adınız
        'password': 'your_password',  # PostgreSQL şifreniz
        'port': '5432'
    }

    try:
        # PostgreSQL'e bağlan
        conn = psycopg2.connect(**db_params)
        conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
        cur = conn.cursor()

        # Veritabanını oluştur
        cur.execute("DROP DATABASE IF EXISTS dgs_kocluk")
        cur.execute("CREATE DATABASE dgs_kocluk")

        # Bağlantıyı kapat
        cur.close()
        conn.close()

        # Yeni veritabanına bağlan
        db_params['database'] = 'dgs_kocluk'
        conn = psycopg2.connect(**db_params)
        cur = conn.cursor()

        # SQL dosyasını oku ve komutları tek tek çalıştır
        with open('schema.sql', 'r', encoding='utf-8') as file:
            # SQL komutlarını ayır
            commands = file.read().split(';')
            
            # Her komutu tek tek çalıştır
            for command in commands:
                if command.strip():
                    try:
                        cur.execute(command)
                    except Exception as e:
                        print(f"Komut çalıştırılırken hata oluştu: {e}")
                        print(f"Komut: {command}")
                        raise e

        # Değişiklikleri kaydet ve bağlantıyı kapat
        conn.commit()
        cur.close()
        conn.close()

        print("Veritabanı başarıyla oluşturuldu!")

    except Exception as e:
        print(f"Hata oluştu: {e}")

if __name__ == "__main__":
    create_database() 