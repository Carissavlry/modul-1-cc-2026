# Dokumentasi Starter Repository - JalanHalus

## Ringkasan

Repositori ini merupakan starter code resmi untuk Modul 1 (JalanHalus) pada LKS SMK Bidang Cloud Computing tingkat Kabupaten Sidoarjo. Repositori mencakup kode sumber awal aplikasi 3-tier (versi `1.0.0`), kerangka berkas Terraform pada direktori `infra/`, serta template pipeline CI/CD pada `.github/workflows/deploy.yml`.

Pelajari naskah soal Modul 1 sebagai acuan utama. Lengkapi seluruh bagian bertanda `TODO:` dan verifikasi seluruh konfigurasi infrastruktur serta pipeline agar sesuai dengan spesifikasi teknis yang ditetapkan.

## Struktur Direktori

```text
.
├── .github/
│   └── workflows/
│       └── deploy.yml          # Template pipeline GitHub Actions 4 job
├── backend/                    # Backend API Node.js 24 LTS (Express, pg, AWS SDK S3)
│   ├── Dockerfile
│   ├── package.json
│   └── src/
│       └── server.js
├── frontend/                   # Frontend web statis di atas Nginx port 80
│   ├── Dockerfile
│   ├── nginx.conf
│   └── public/
│       ├── index.html
│       ├── style.css
│       └── app.js
└── infra/                      # Konfigurasi Terraform (berkas datar per domain)
    ├── alb.tf
    ├── backend.tf
    ├── ecr.tf
    ├── ecs.tf
    ├── monitoring.tf
    ├── outputs.tf
    ├── providers.tf
    ├── rds.tf
    ├── s3.tf
    ├── security.tf
    ├── ssm.tf
    ├── variables.tf
    └── vpc.tf
```

## Referensi Variabel Lingkungan Backend API

Aplikasi `backend/src/server.js` membaca variabel lingkungan berikut saat beroperasi di dalam container Amazon ECS Fargate:

| Nama Variabel | Wajib | Default | Deskripsi |
| :--- | :---: | :--- | :--- |
| `PORT` | Tidak | `3000` | Port HTTP server Express |
| `NODE_ENV` | Tidak | `production` | Mode lingkungan runtime Node.js |
| `DB_HOST` | Ya | - | Hostname endpoint Amazon RDS PostgreSQL |
| `DB_PORT` | Tidak | `5432` | Port layanan PostgreSQL |
| `DB_NAME` | Ya | - | Nama basis data (`jalanhalusdb`) |
| `DB_USER` | Ya | - | Username basis data (`jhadmin`) |
| `DB_PASSWORD` | Ya | - | Password basis data (disuntikkan melalui SSM Parameter Store `SecureString`) |
| `S3_BUCKET_NAME` | Ya | - | Nama bucket Amazon S3 privat untuk penyimpanan foto bukti |
| `AWS_REGION` | Tidak | `us-east-1` | Region layanan AWS |
| `DB_SSL` | Tidak | Aktif | Pengaturan koneksi TLS menuju RDS PostgreSQL 16 (set `false` khusus pengujian lokal tanpa SSL) |

## Referensi Endpoint Backend API

| Method | Path | Deskripsi |
| :--- | :--- | :--- |
| GET | `/api/health` | Memeriksa koneksi RDS PostgreSQL, akses bucket S3, dan mengembalikan nilai `app_version` |
| GET | `/api/reports` | Mengambil daftar laporan jalan rusak (mendukung query opsional `?status=Baru\|Diproses\|Selesai`) |
| POST | `/api/reports` | Menyimpan laporan baru beserta unggahan foto bukti (`multipart/form-data`, field `photo`, maks 5 MB) |
| PUT | `/api/reports/:id` | Memperbarui status atau keterangan laporan berdasarkan ID |
| DELETE | `/api/reports/:id` | Menghapus laporan pada RDS beserta objek foto terkait pada bucket S3 |
| GET | `/api/reports/:id/photo` | Mengalirkan berkas foto bukti dari bucket S3 privat ke peramban web |

## Validasi Lokal

Sebelum melakukan commit dan push ke GitHub, jalankan pemeriksaan sintaks lokal berikut:

```bash
node --check backend/src/server.js
node --check frontend/public/app.js
```

Validasi sintaks dan format Terraform (setelah melengkapi seluruh berkas `infra/`):

```bash
cd infra
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Catatan Penanganan Kendala Umum

1. Apabila peramban web mengarahkan `http://<alb-dns>` secara otomatis ke `https://` hingga mengalami timeout, nonaktifkan sementara fitur HTTPS-First Mode atau hapus cache HSTS untuk `elb.amazonaws.com`, lalu verifikasi respons awal menggunakan `curl http://<alb-dns>/api/health`.
2. Apabila terjadi pesan `explicit deny in a service control policy` atau `policy/voc-cancel-cred` pada terminal atau GitHub Actions, pastikan sesi AWS Academy Learner Lab berstatus aktif (hijau), segarkan halaman browser AWS Academy (F5), lalu perbarui nilai `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, dan `AWS_SESSION_TOKEN` pada terminal dan GitHub Repository Secrets.
