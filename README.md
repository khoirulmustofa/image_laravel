# Laravel Inertia Vue 3 - Docker Image (Debian + PHP 8.4)

Repository ini berisi konfigurasi Dockerfile lengkap untuk menjalankan aplikasi Laravel dengan Inertia.js dan Vue 3 menggunakan stack **PHP 8.4 (FPM)**, **Nginx**, dan **Node.js** di atas **Debian**.

## Fitur Utama
- **Base OS**: Debian Bookworm (Stable).
- **PHP 8.4**: Dilengkapi ekstensi PDO (MySQL, PostgreSQL, SQLite), GD, Zip, BCMath, Intl, Opcache, dll.
- **Nginx**: Sudah dikonfigurasi untuk Laravel (Ready to Serve).
- **Process Manager**: Menggunakan **Supervisor** untuk menjalankan PHP-FPM dan Nginx secara bersamaan.
- **Node.js LTS**: Untuk kompilasi aset Vite / Vue 3.
- **Composer**: Versi terbaru disertakan.
- **Timezone**: Setel otomatis ke `Asia/Jakarta`.

## Komponen File
1. `Dockerfile`: Instruksi build image.
2. `nginx.conf`: Konfigurasi Virtual Host Nginx untuk Laravel.
3. `supervisord.conf`: Konfigurasi untuk menjaga PHP-FPM dan Nginx tetap berjalan.
4. `php.ini`: Custom konfigurasi PHP (Upload limit, dll).

---

## Cara Build Image

Gunakan perintah berikut untuk membangun image:

```bash
docker build -t laravel-complete-image .
```

## Cara Menjalankan (Development)

Jika Anda ingin menggunakan image ini untuk pengembangan dengan me-mount kode sumber lokal Anda:

```bash
docker run -d \
  -p 8080:80 \
  -v $(pwd):/var/www/html \
  --name my-laravel-app \
  laravel-complete-image
```

Aplikasi Anda akan dapat diakses di `http://localhost:8080`.

---

## Cara Menggunakan Agar Menjadi "Image Besar" (Production Ready)

Untuk membuat image yang berisi seluruh kode aplikasi Anda (Self-contained), Anda bisa menambahkan baris berikut di bagian akhir `Dockerfile`:

```dockerfile
# Copy semua file aplikasi ke dalam container
COPY . /var/www/html

# Install dependensi PHP
RUN composer install --no-dev --optimize-autoloader

# Install dependensi Node.js dan build aset
RUN npm install && npm run build

# Set ulang owner agar bisa diakses web server
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
```

Dengan cara ini, image yang dihasilkan akan berukuran besar karena menyertakan `node_modules`, `vendor`, dan hasil build Vite, namun image tersebut siap dideploy ke server mana pun tanpa perlu install apa pun lagi.

---

## Tips Ekstensi PHP
Jika Anda memerlukan database lain, pastikan ekstensi berikut sudah terinstall di `Dockerfile`:
- MySQL: `pdo_mysql`
- PostgreSQL: `pdo_pgsql`
- SQLite: `pdo_sqlite`

*Catatan: Konfigurasi saat ini sudah menyertakan ketiganya.*
