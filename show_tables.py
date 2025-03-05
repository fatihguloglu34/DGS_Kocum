import psycopg2

def show_database_structure():
    # PostgreSQL bağlantı bilgileri
    db_params = {
        'host': 'localhost',
        'user': 'postgres',  # PostgreSQL kullanıcı adınız
        'password': 'your_password',  # PostgreSQL şifreniz
        'port': '5432',
        'database': 'dgs_kocluk'
    }

    try:
        # Veritabanına bağlan
        conn = psycopg2.connect(**db_params)
        cur = conn.cursor()

        # Tüm tabloları listele
        cur.execute("""
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
            ORDER BY table_name;
        """)
        
        tables = cur.fetchall()
        
        print("\n=== DGS KOÇLUK VERİTABANI YAPISI ===\n")
        
        for table in tables:
            table_name = table[0]
            print(f"\n📋 TABLO: {table_name}")
            print("-" * 50)
            
            # Tablonun kolonlarını listele
            cur.execute(f"""
                SELECT column_name, data_type, character_maximum_length
                FROM information_schema.columns
                WHERE table_name = '{table_name}'
                ORDER BY ordinal_position;
            """)
            
            columns = cur.fetchall()
            
            for column in columns:
                col_name, data_type, max_length = column
                if max_length:
                    print(f"  • {col_name}: {data_type}({max_length})")
                else:
                    print(f"  • {col_name}: {data_type}")

        # Bağlantıyı kapat
        cur.close()
        conn.close()

    except Exception as e:
        print(f"Hata oluştu: {e}")

if __name__ == "__main__":
    show_database_structure() 