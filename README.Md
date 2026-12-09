[![CI](https://github.com/Tugas-Kelompok-PBP-D-10/OlahRasa_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/Tugas-Kelompok-PBP-D-10/OlahRasa_mobile/actions/workflows/main.yaml)

# OlahRasa Mobile
**Olah Bahan Sisa, Jadi Suatu Rasa**

Proyek Akhir Pemrograman Berbasis Platform (PBP) — Kelompok D-10

## 1. Deskripsi Aplikasi
OlahRasa merupakan aplikasi berbasis mobile yang dirancang untuk membantu pengguna, khususnya mahasiswa dan anak kos, dalam menerapkan pola makan sehat, mengelola bahan makanan, serta membangun kebiasaan memasak secara mandiri.

OlahRasa hadir sebagai solusi atas berbagai permasalahan yang sering dihadapi mahasiswa, seperti kesulitan menentukan menu makanan, keterbatasan bahan makanan, kurangnya pemantauan asupan nutrisi, dan ketidakkonsistenan dalam menerapkan pola makan sehat.

Aplikasi ini merupakan pengembangan dari OlahRasa versi website yang sebelumnya dikembangkan pada proyek tengah semester mata kuliah Pemrograman Berbasis Platform. Pada pengembangan versi mobile, OlahRasa menggunakan Flutter sebagai frontend dan Django sebagai backend yang terintegrasi melalui REST API.

## 2. Anggota Kelompok
1. 2506657011 - MOHAMMAD ZAKY PRASTIO
2. 2506624101 - HAFIZA NURUL HIDAYAH
3. 2506621850 - NAUFAL KHAIRIY ZULKARNAIN SORMIN
4. 2506657384 - VELICIA WILLY
5. 2506606490 - NARENDRA RAMA PRAWIRA

## 3. Tujuan Aplikasi 
Membantu pengguna menemukan resep makanan sesuai kebutuhan.
Mempermudah pengelolaan bahan makanan yang tersedia.
Mendorong kebiasaan memasak secara mandiri.
Membantu pengguna memantau asupan nutrisi.
Memberikan motivasi melalui sistem pencapaian dan cooking streak.
Menyediakan pengalaman pengelolaan pola makan yang praktis dan terintegrasi.

## 4. Target Pengguna 
OlahRasa ditujukan kepada:

Mahasiswa, khususnya mahasiswa yang tinggal di kos.
Individu yang ingin menerapkan pola makan sehat.
Pengguna yang ingin mengelola persediaan bahan makanan.
Pengguna yang ingin membangun kebiasaan memasak secara konsisten.
Individu yang ingin memantau asupan nutrisi hariannya melalui aktivitas memasak.

## 5. Modul dan Pembagian Tugas

- Authentication : NAUFAL KHAIRIY ZULKARNAIN SORMIN
- Inventori : VELICIA WILLY
- Katalog Resep : MOHAMMAD ZAKY PRASTIO
- Voting & Bookmark : NARENDRA RAMA PRAWIRA
- Tracker & Achievement : HAFIZA NURUL HIDAYAH



## 5.1 Authentication 

Modul Authentication menyediakan fitur autentikasi dan pengelolaan akun pengguna pada aplikasi OlahRasa Mobile. Modul ini memungkinkan pengguna untuk melakukan registrasi, login, melihat profil, serta logout. Proses autentikasi menggunakan token-based authentication melalui Django REST Framework untuk mengintegrasikan aplikasi Flutter dengan backend Django.

**Fitur yang diimplementasikan:**
- Login menggunakan akun yang telah terdaftar.
- Registrasi akun baru dengan validasi input dan persetujuan penggunaan data.
- Menampilkan informasi profil pengguna.
- Logout untuk mengakhiri status autentikasi pengguna.
- Pengelolaan status autentikasi menggunakan AuthState dan ChangeNotifier.
- Pengiriman token autentikasi melalui header Authorization pada HTTP request yang memerlukan autentikasi.

**Pembagian tugas:**
1. Mengembangkan halaman Login, Register, dan Profile pada Flutter.
2. Mengintegrasikan modul Authentication dengan REST API Django.
3. Mengimplementasikan mekanisme token-based authentication.
4. Mengimplementasikan validasi formulir dan pengelolaan status autentikasi pengguna.
5. Melakukan pengujian dan debugging terhadap fitur Authentication.

**Integrasi dengan modul lain:**

Modul Authentication menyediakan status autentikasi dan token pengguna yang dapat digunakan oleh modul Inventori, Recipe, Voting & Bookmark, serta Tracker & Achievement dalam mengakses fitur dan data yang memerlukan autentikasi pengguna.

## 5.2 Inventori 
Modul Inventori menyediakan fitur yang memungkinkan pengguna untuk mencatat isi kulkas mereka. Modul ini memanfaatkan modul Resep agar pengguna bisa mendapatkan rekomendasi resep yang sesuai dengan bahan-bahan yang mereka miliki. Modul ini juga memanfaatkan modul Authentication untuk mendapatkan inventori dari masing-masing user.

Fitur:
1. Penambahan bahan dengan popup form.
2. Mode edit inventori yang memungkinkan pengguna untuk melakukan pengeditan beberapa objek bahan sekaligus dan menghapus bahan dari inventori.
3. Rekomendasi resep berdasarkan daftar bahan.

Tugas developer:
1. Mengimplementasikan Django REST API pada backend web (serializer, views, urls) yang dapat menerima request GET, POST, PATCH, dan DELETE.
2. Memeroleh dan menampilkan data dari backend web di aplikasi mobile.

## 5.3 Recipe 
### Modul Recipe

Modul Recipe menyediakan fitur yang memungkinkan pengguna untuk mencari, melihat, dan membagikan resep makanan. Modul ini memungkinkan pengguna mendapatkan informasi resep, termasuk bahan-bahan yang diperlukan, langkah-langkah memasak, serta informasi nutrisi dari setiap resep. Modul ini juga terintegrasi dengan modul Authentication untuk mengidentifikasi pengguna serta mendukung fitur interaksi seperti voting dan bookmark resep.

**Fitur:**
1. Pencarian dan penampilan daftar resep, termasuk resep dari API eksternal Spoonacular.
2. Penampilan detail resep yang mencakup gambar, daftar bahan, langkah-langkah memasak, dan informasi nutrisi.
3. Penambahan dan pengiriman resep oleh pengguna melalui form submission.
4. Fitur voting untuk memberikan penilaian terhadap resep.
5. Fitur bookmark untuk menyimpan resep favorit pengguna.
6. Integrasi dengan modul Tracker untuk mencatat aktivitas memasak resep.

**Tugas developer:**
1. Mengimplementasikan Django REST API pada backend web (models, serializers, views, dan urls) untuk mengelola data resep serta mendukung request yang diperlukan.
2. Mengintegrasikan API eksternal Spoonacular untuk memperoleh data resep dan informasi nutrisi.
3. Mengimplementasikan fitur pencarian, pengambilan detail, dan pengiriman resep pada backend.
4. Mengintegrasikan modul Authentication untuk mendukung fitur voting, bookmark, dan pengiriman resep oleh pengguna.
5. Memperoleh dan menampilkan data resep dari backend web pada aplikasi mobile (Flutter).
6. Mengimplementasikan fitur voting dan bookmark pada aplikasi mobile.
7. Mengintegrasikan aktivitas penyelesaian memasak resep dengan modul Tracker.


## 5.4 Voting n Bookmark 

Modul Voting & Bookmark memungkinkan pengguna memberi penilaian pada resep dan menyimpan resep yang ingin diakses kembali. Modul ini terintegrasi dengan Authentication untuk otorisasi pengguna, Recipe untuk detail resep, serta Tracker untuk menampilkan resep tersimpan.

Fitur utama:

- **Voting resep:** pengguna dapat memberikan *upvote* atau *downvote*. Menekan pilihan yang sama membatalkan vote, sedangkan memilih arah lain mengganti vote sebelumnya. Skor resep diperbarui langsung setelah respons API diterima.
- **Moderasi otomatis:** resep komunitas yang mencapai 100 *downvote* dihapus oleh backend; aplikasi menampilkan notifikasi dan memperbarui daftar resep.
- **Bookmark resep:** pengguna dapat menyimpan atau melepas resep melalui halaman detail. Status bookmark selalu mengikuti data terbaru dari server.
- **Halaman Bookmark Saya:** menampilkan resep tersimpan, detail ringkas resep, skor vote, serta status resep yang sudah dimasak.
- **Pencarian dan filter:** bookmark dapat dicari berdasarkan judul, lalu diurutkan berdasarkan terbaru, terlama, atau judul. Pengguna juga dapat memfilter sumber resep, vote pribadi, dan skor minimum.
- **Pengelolaan bookmark:** bookmark dapat dilepas satu per satu atau seluruhnya setelah konfirmasi. Daftar mendukung pagination, *loading state*, *empty state*, dan penanganan error.

Tanggung jawab pengembang:

1. Mengembangkan halaman detail resep dan Bookmark Saya sesuai rancangan UI/UX.
2. Mengintegrasikan REST API Voting & Bookmark dengan autentikasi token pada setiap aksi yang memerlukan login.
3. Mengimplementasikan model data, filter, pagination, serta pembaruan skor dan status bookmark secara langsung pada antarmuka.
4. Menangani validasi, kondisi login, respons gagal, dan pencegahan aksi ganda ketika request masih berjalan.
5. Menyediakan komponen *reusable* untuk tombol vote, tombol bookmark, dan kartu bookmark.

Integrasi antarmodul:

Modul ini mengambil detail resep dari Recipe dan hanya mengizinkan pengguna yang sudah login melalui Authentication untuk melakukan vote atau mengubah bookmark. Tracker menggunakan data bookmark yang sama untuk menampilkan resep tersimpan sehingga tidak membuat sistem bookmark terpisah.

## 5.5 Tracker n Achievement (Hafiza Nurul Hidayah)
Modul Tracker & Achievement membantu pengguna memantau perkembangan kebiasaan memasak, asupan nutrisi, serta pencapaian yang diperoleh selama menggunakan aplikasi.

Fitur utama:
- Cooking Streak
Menampilkan jumlah hari memasak berturut-turut dan rekor streak terpanjang.

- Weekly Activity
Menampilkan aktivitas memasak selama satu minggu, dari Senin hingga Minggu.

- Nutrition Progress
Menampilkan perkembangan asupan protein, karbohidrat, dan lemak.

- Nutrition Target
Mengelola target nutrisi mingguan melalui operasi CRUD.

- Cooking History
Menampilkan riwayat resep yang telah selesai dimasak.

- Achievements
Menampilkan pencapaian yang diperoleh dan perkembangan menuju pencapaian berikutnya.

- Bookmarked Recipes
Menampilkan resep yang telah disimpan pengguna pada halaman Tracker.

Tanggung jawab pengembang:
Mengembangkan antarmuka Tracker & Achievement berdasarkan rancangan UI/UX.
Mengembangkan REST API Tracker pada backend Django.
Mengimplementasikan serializer dan model data Flutter.
Mengintegrasikan cooking streak dan weekly activity dengan backend.
Mengimplementasikan visualisasi perkembangan nutrisi.
Mengembangkan CRUD target nutrisi mingguan.
Mengintegrasikan cooking history dan achievement.
Mengintegrasikan autentikasi berbasis token pada permintaan API Tracker.
Mengintegrasikan Complete Cooking dari modul Recipe.
Mengintegrasikan Bookmarked Recipes dari modul Voting & Bookmark.
Mengembangkan reusable widgets untuk halaman Tracker.
Mengimplementasikan loading state, empty state, validasi, dan error handling.

Integrasi antarmodul:
Ketika pengguna menyelesaikan aktivitas memasak melalui modul Recipe, backend mencatat aktivitas tersebut dan memperbarui data cooking streak, cooking history, nutrition progress, serta achievement sesuai ketentuan yang berlaku.

Modul Tracker juga menggunakan Voting API untuk menampilkan resep yang telah disimpan tanpa membuat sistem bookmark terpisah.

## 6. Struktur Proyek 
Berikut gambaran struktur direktori utama pada aplikasi Flutter.

OlahRasa_mobile/
├── .github/
│   └── workflows/
│       └── main.yaml
├── android/
├── assets/
│   └── images/
├── lib/
│   ├── config/
│   ├── models/
│   ├── pages/
│   ├── services/
│   ├── theme/
│   ├── voting/
│   ├── widgets/
│   │   └── tracker/
│   └── main.dart
├── test/
├── web/
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md

Keterangan direktori:
config/: konfigurasi alamat backend dan endpoint API.
models/: representasi data yang digunakan aplikasi.
pages/: halaman utama setiap modul.
services/: komunikasi API dan pengelolaan state terkait layanan.
theme/: konfigurasi warna, font, dan tema aplikasi.
voting/: komponen dan model terkait voting serta bookmark.
widgets/: komponen antarmuka yang dapat digunakan kembali.
assets/: penyimpanan logo dan aset visual.
test/: pengujian otomatis aplikasi.
.github/workflows/: konfigurasi CI/CD.

## 7. Dokumentasi proyek sebelumnya
- Website OlahRasa (PWS) :  https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id/
- Figma OlahRasa : https://www.figma.com/design/EKcWsMfWjaPVRe7VPFysq5/PBP-D-KEL-10--OlahRasa-?node-id=0-1&t=ulklVKoTZ9z7jOvy-1 
- Repository website : https://github.com/Tugas-Kelompok-PBP-D-10/main

## 8. Progress Mingguan
Panduan berikut dibagi menjadi tiga tahap pengembangan, mulai dari persiapan proyek hingga integrasi dan deployment.

Minggu 1 — Persiapan Proyek dan Implementasi UI/UX

Target pengembangan:

- Menyiapkan environment Flutter.

- Membagi tugas pengembangan setiap modul.

- Menyiapkan repository dan branch pengembangan.

- Mengimplementasikan rancangan antarmuka.

- Mengembangkan navigasi dan reusable widgets.

Langkah 1: Clone repository Flutter.
git clone https://github.com/Tugas-Kelompok-PBP-D-10/OlahRasa_mobile.git
cd OlahRasa_mobile

Langkah 2: Periksa environment Flutter.
flutter doctor

Langkah 3: Instal dependencies.
flutter pub get

Langkah 4: Generate file model yang diperlukan.
dart run build_runner build --delete-conflicting-outputs

Langkah 5: Periksa perangkat yang tersedia.
flutter devices

Hasil yang diharapkan:
Environment pengembangan tersedia, dependencies berhasil diinstal, dan struktur antarmuka aplikasi siap dikembangkan.

Minggu 2 — Integrasi Backend dan Autentikasi

Target pengembangan:

- Mengembangkan REST API setiap modul.

- Mengintegrasikan Flutter dengan Django.

- Mengimplementasikan autentikasi berbasis token.

- Mengimplementasikan model data dan JSON parsing.

- Mengembangkan operasi CRUD.

- Menggantikan data sementara dengan data backend.

Langkah 1: Clone repository Django.

git clone https://github.com/Tugas-Kelompok-PBP-D-10/main.git OlahRasa_backend
cd OlahRasa_backend

Langkah 2: Buat virtual environment.

python -m venv .venv

Aktivasi pada macOS atau Linux:

source .venv/bin/activate

Aktivasi pada Windows:

.venv\Scripts\activate

Langkah 3: Instal dependencies backend.

pip install -r requirements.txt

Langkah 4: Siapkan database.

python manage.py migrate
python manage.py check

Pastikan konfigurasi environment variable backend telah disiapkan sesuai kebutuhan repository Django. Jangan memasukkan secret key, API key, atau kredensial pribadi ke repository publik.

Langkah 5: Jalankan backend.

python manage.py runserver 8000

Backend dapat diakses melalui:

http://127.0.0.1:8000

Langkah 6: Jalankan frontend.

Buka terminal baru pada direktori OlahRasa_mobile.

flutter pub get
dart run build_runner build --delete-conflicting-outputs

Jalankan aplikasi menggunakan Chrome:

flutter run -d chrome \
  --web-hostname=127.0.0.1 \
  --web-port=3000 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000 \
  --dart-define=AUTH_API_URL=http://127.0.0.1:8000

Pastikan backend mengizinkan origin frontend melalui konfigurasi CORS.

Hasil yang diharapkan:

Pengguna dapat melakukan registrasi, login, dan mengakses fitur yang telah terintegrasi dengan backend.

Minggu 3 — Integrasi Antarmodul, Testing, dan Deployment

Target pengembangan:

- Mengintegrasikan seluruh modul.

- Menyelesaikan integrasi Recipe dengan Tracker.

- Menyelesaikan integrasi Voting & Bookmark.

- Menyempurnakan onboarding dan navigasi.

- Menyelesaikan merge conflict.

- Melakukan pengujian aplikasi.

- Mengimplementasikan CI/CD.

- Menghasilkan APK Android.

Langkah 1: Ambil versi terbaru repository.
Pastikan tidak terdapat perubahan lokal yang belum disimpan.

git status
git switch main
git pull --ff-only origin main

Langkah 2: Perbarui dependencies.
flutter pub get
dart run build_runner build --delete-conflicting-outputs

Langkah 3: Periksa formatting.
dart format --set-exit-if-changed lib test
Apabila terdapat file yang belum sesuai format:
dart format lib test

Langkah 4: Jalankan static analysis.
flutter analyze

Langkah 5: Jalankan automated testing.
flutter test

Langkah 6: Jalankan aplikasi dengan backend PWS.
flutter run -d chrome \
  --web-hostname=127.0.0.1 \
  --web-port=3000 \
  --dart-define=API_BASE_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id \
  --dart-define=AUTH_API_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id

Langkah 7: Build APK Android.
flutter build apk --release \
  --dart-define=API_BASE_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id \
  --dart-define=AUTH_API_URL=https://hafiza-nurul-olahrasa.pws.cs.ui.ac.id

File APK dapat ditemukan pada:
build/app/outputs/flutter-apk/app-release.apk

Hasil yang diharapkan:
Seluruh modul dapat digunakan secara terintegrasi, pemeriksaan kode berhasil dijalankan, dan aplikasi dapat dibangun dalam bentuk APK Android.

## 9. Alur Penggunaan Aplikasi
1. Pengguna membuka aplikasi OlahRasa.
2. Pengguna diarahkan menuju landing page.
3. Pengguna melakukan registrasi atau login.
4. Pengguna masuk ke halaman utama aplikasi.
5. Pengguna dapat mencari dan melihat detail resep.
6. Pengguna dapat mengelola persediaan bahan makanan dan mendapatkan rekomendasi resep melalui Inventori.
7. Pengguna dapat memberikan vote dan menyimpan resep melalui Bookmark.
8. Pengguna menyelesaikan aktivitas memasak melalui Complete Cooking.
9. Backend mencatat aktivitas memasak pengguna.
10. Pengguna dapat memantau perkembangan melalui Tracker & Achievement.
11. Pengguna dapat mengatur target nutrisi mingguan.
12. Pengguna dapat keluar dari aplikasi melalui fitur logout.


## 10. Transparasi Penggunaan AI 
1. NAUFAL KHAIRIY ZULKARNAIN SORMIN (Authentication) :

    **Tools AI yang digunakan:** OpenAI ChatGPT.

    **Strategi penggunaan AI:**
    - Context-Based Prompting: Memberikan konteks berupa potongan kode, struktur proyek, pesan error, dan kebutuhan modul Authentication agar solusi yang diberikan sesuai dengan kondisi proyek.
    - Iterative Prompting: Melakukan diskusi dan pengembangan secara bertahap untuk menyesuaikan implementasi dengan kebutuhan aplikasi.
    - Learning-Oriented Prompting: Meminta penjelasan mengenai konsep autentikasi berbasis token, REST API, HTTP request, dan state management pada Flutter.
    - Constraint-Based Prompting: Memberikan batasan agar implementasi tetap mengacu pada materi Tutorial PBP serta mempertahankan tampilan dan fitur yang sudah dikembangkan.

    **Bagian yang dibantu AI:**
    - Menyesuaikan mekanisme autentikasi dari session-based authentication menjadi token-based authentication menggunakan Django REST Framework.
    - Mengintegrasikan Flutter dengan backend Django melalui HTTP request dan header Authorization.
    - Memahami penggunaan AuthState dan ChangeNotifier untuk mengelola status autentikasi pengguna.
    - Menyesuaikan logika pada halaman Login, Register, dan Profile tanpa mengubah desain antarmuka secara keseluruhan.
    - Menambahkan validasi persetujuan penggunaan data pada proses registrasi.
    - Membantu menyusun skenario pengujian Authentication menggunakan MockClient serta melakukan debugging terhadap kendala yang ditemukan selama pengujian.

    **Evaluasi keterbatasan AI dan penyesuaian implementasi:**

    Tidak seluruh solusi yang diberikan AI dapat langsung diterapkan karena terdapat perbedaan struktur proyek, mekanisme autentikasi, serta kebutuhan integrasi antarmodul.

    Salah satu kendala yang ditemukan adalah penggunaan session-based authentication yang perlu disesuaikan dengan token-based authentication tanpa mengganggu fitur aplikasi web yang sudah berjalan. Selain itu, terdapat kesalahan dalam pengujian Flutter terkait akses properti obscureText pada TextFormField sehingga pendekatan pengujiannya perlu diperbaiki.

    Solusi yang diberikan AI ditinjau dan disesuaikan kembali dengan struktur proyek, kebutuhan modul, serta implementasi anggota kelompok lainnya.

    **Tujuan penggunaan AI:**
    - Mendukung proses pembelajaran dan pemahaman konsep autentikasi.
    - Membantu mengidentifikasi dan menyelesaikan kendala teknis.
    - Mempermudah integrasi antara Flutter, Django REST Framework, dan modul lainnya.
    - Meningkatkan kualitas kode dan pengujian aplikasi.

    **Link chat:**

    https://chatgpt.com/share/6b18c68c-a4f8-83ec-897c-abd000945c13


2. VELICIA WILLY (Inventori) :

    Tools AI yang digunakan: Gemini AI

    Strategi penggunaan AI:
    - Memberi konteks yang relevan, seperti potongan kode, pesan error, dan deskripsi tujuan atau masalah.
    - Membaca dan menguji solusi yang diberikan AI.
    - Memilih solusi yang paling tepat dan melakukan perbaikan manual apabila diperlukan.

    Bagian yang dibantu AI:
    - Memahami headers yang diperlukan untuk suatu request HTTP.
    - Membuat layout dan tampilan halaman. Saya membuat layout awal, kemudian meminta AI untuk membuatnya terlihat lebih menarik dan memberikan user experience yang lebih baik. 
    - Debugging dan refactoring. Saya memberi konteks (pesan error, potongan kode) yang relevan kepada AI, kemudian memintanya untuk mengusulkan perbaikan. Sebagian solusi tidak saya terapkan karena kurang cocok dengan codebase kelompok. Saya juga memberikan potongan kode akhir saya dan meminta AI untuk menemukan celah keamanan, edge case, ataupun bug.

    Link chat:
    - Fetching DRF dan UI/UX: https://gemini.google.com/share/d/1bpWS1hOZpGIaVlo7jFdy-arfq0tsoMwx?usp=sharing
    - Integrasi dengan Authentication dan Recipe: https://gemini.google.com/share/d/1eG0wuDg_Oi_xEbXGfKY1GhLE7sP6h0Sp?usp=sharing
    - Refactor code: https://gemini.google.com/share/d/1dPcgheg-8TC0gextaNPzcl7_Mim8DsKa?usp=sharing

3. Mohammad Zaky Prastio (Recipe) : 
### Tools AI yang Digunakan

Dalam pengembangan modul Recipe pada aplikasi OlahRasa, saya menggunakan **OpenAI ChatGPT, OpenAI Codex, dan Gemini** sebagai alat bantu pembelajaran dan pengembangan perangkat lunak.

Ketiga AI tersebut digunakan untuk membantu berbagai tahapan pengembangan, mulai dari memahami konsep pemrograman, menyusun strategi implementasi, menghasilkan kode program, integrasi frontend dan backend, debugging, refactoring, hingga penyusunan dokumentasi.

**OpenAI ChatGPT** digunakan untuk membantu memahami konsep teknis, berdiskusi mengenai solusi implementasi, menyusun prompt untuk proses pengembangan, menganalisis permasalahan, serta membantu penyusunan dokumentasi.

**OpenAI Codex** digunakan sebagai alat bantu implementasi kode secara langsung (*AI-assisted coding / vibe coding*). Codex membantu mengembangkan dan menyesuaikan kode pada repository proyek, baik pada backend Django maupun aplikasi mobile Flutter. Penggunaannya mencakup implementasi fitur, integrasi API, debugging, refactoring, serta pemeriksaan perubahan kode.

**Claude** digunakan sebagai alat bantu pembelajaran dan diskusi teknis, terutama untuk memperoleh penjelasan mengenai konsep pemrograman, menganalisis potongan kode, serta mempertimbangkan alternatif solusi selama pengembangan.

AI juga digunakan untuk membantu memahami dan menerapkan materi Tutorial Pemrograman Berbasis Platform (PBP), khususnya Django, Django REST Framework, Flutter, Dart, REST API, autentikasi, serta integrasi antarmodul.

### Strategi Prompting

Strategi prompting yang saya gunakan meliputi:

- **Context-Based Prompting:** Memberikan konteks berupa struktur direktori proyek, kode program yang sudah tersedia, rancangan UI/UX dari Figma, respons API, dokumentasi, dan pesan error agar solusi yang diberikan sesuai dengan kondisi proyek.
- **Iterative Prompting:** Melakukan pengembangan secara bertahap dengan memberikan instruksi lanjutan berdasarkan hasil implementasi, pengujian, dan evaluasi sebelumnya.
- **Task Decomposition:** Membagi pengembangan modul Recipe menjadi beberapa bagian, seperti implementasi model, serializer, views, URLs, integrasi REST API, pengembangan UI Flutter, serta integrasi antarmodul.
- **Constraint-Based Prompting:** Memberikan batasan agar implementasi mengikuti kebutuhan tugas dan struktur proyek yang sudah ada, tidak mengubah modul milik anggota kelompok lain, tidak menambahkan file atau dependency yang tidak diperlukan, serta mempertahankan fitur yang sudah berfungsi.
- **Vibe Coding / AI-Assisted Coding:** Menggunakan Codex untuk membantu menghasilkan dan mengimplementasikan kode berdasarkan instruksi dan kebutuhan fitur. Proses dilakukan secara iteratif dengan meninjau hasil perubahan, memberikan instruksi perbaikan, dan menyesuaikan implementasi dengan kondisi repository.
- **Debugging-Oriented Prompting:** Menyertakan pesan error, hasil `flutter analyze`, output terminal, respons backend, serta kendala integrasi agar AI dapat membantu mengidentifikasi kemungkinan penyebab masalah dan memberikan solusi.
- **Learning-Oriented Prompting:** Meminta penjelasan mengenai fungsi kode, alur komunikasi data, serta alasan penggunaan pendekatan tertentu agar tetap memahami implementasi yang dikembangkan.

### Contoh Prompt yang Digunakan

Berikut merupakan beberapa contoh prompt yang diparafrasakan dari proses pengembangan:

- "Bantu implementasikan fitur Recipe pada backend Django REST Framework berdasarkan struktur proyek yang sudah tersedia."
- "Bantu integrasikan API Spoonacular agar pengguna dapat mencari dan melihat resep dari sumber eksternal."
- "Implementasikan fitur pencarian dan detail resep menggunakan data aktual dari backend, bukan data dummy."
- "Bantu implementasikan form submission agar pengguna dapat mengirimkan resep baru."
- "Bantu integrasikan fitur voting dan bookmark dengan Authentication agar setiap interaksi tercatat berdasarkan pengguna yang sedang login."
- "Bantu mengintegrasikan API Recipe Django dengan aplikasi Flutter, termasuk model data, parsing JSON, dan pengelolaan token autentikasi."
- "Implementasikan halaman daftar resep dan detail resep Flutter sesuai rancangan UI/UX dari Figma."
- "Periksa dan perbaiki masalah gambar resep yang tidak muncul pada aplikasi mobile tanpa mengubah implementasi backend yang sudah berjalan."
- "Bantu integrasikan fitur Complete Cooking dengan modul Tracker agar aktivitas memasak resep dapat tercatat."
- "Periksa perubahan kode yang sudah dilakukan dan pastikan tidak mengubah file atau fitur milik anggota kelompok lain."
- "Lakukan pemeriksaan terhadap implementasi yang sudah ada dan perbaiki hanya bagian yang bermasalah tanpa menambahkan file atau dependency yang tidak diperlukan."

### Bagian Pengembangan yang Mendapat Bantuan AI

**Django Backend:** Membantu implementasi dan penyesuaian model, serializer, views, URLs, serta REST API untuk pengelolaan data resep.

**Spoonacular Integration:** Membantu integrasi API eksternal Spoonacular untuk pencarian resep, pengambilan detail resep, informasi bahan, gambar, dan informasi nutrisi.

**Recipe Submission:** Membantu implementasi form pengiriman resep oleh pengguna, validasi data, serta proses penyimpanan resep ke backend.

**Recipe Listing & Detail:** Membantu implementasi pengambilan dan penampilan daftar resep serta halaman detail yang mencakup gambar, bahan-bahan, langkah memasak, dan informasi nutrisi.

**Voting & Bookmark Integration:** Membantu integrasi fitur voting dan bookmark dengan sistem Authentication, termasuk pengiriman request dan pembaruan status interaksi pengguna.

**Flutter Integration:** Membantu implementasi model data Dart, service API, parsing JSON, pengelolaan respons backend, serta integrasi data resep pada aplikasi mobile.

**UI/UX Implementation:** Membantu implementasi halaman Recipe pada Flutter berdasarkan rancangan Figma, termasuk komponen tampilan, reusable widget, loading state, empty state, dan error handling.

**Recipe Image Handling:** Membantu debugging dan penyesuaian mekanisme pengambilan gambar resep agar gambar dapat ditampilkan secara konsisten pada daftar maupun halaman detail.

**Tracker Integration:** Membantu integrasi fitur Complete Cooking agar penyelesaian aktivitas memasak resep dapat diteruskan ke modul Tracker.

**Authentication Integration:** Membantu integrasi token autentikasi agar fitur yang membutuhkan identitas pengguna dapat berjalan sesuai dengan akun yang sedang login.

**Git & GitHub:** Membantu memahami pengelolaan branch, sinkronisasi repository,serta penyelesaian kendala integrasi kode dengan anggota kelompok lain.

**Dokumentasi:** Membantu penyusunan README dan dokumentasi teknis terkait fitur, struktur implementasi, serta kontribusi pengembangan modul Recipe.

### Kontribusi Pribadi dan Proses Verifikasi

Meskipun menggunakan bantuan AI dalam proses pengembangan, saya tetap terlibat secara aktif dalam menentukan kebutuhan fitur, menyusun instruksi implementasi, meninjau kode yang dihasilkan, menyesuaikan implementasi dengan struktur proyek, serta melakukan pengujian.

Kontribusi pribadi saya meliputi:

- Menentukan kebutuhan dan prioritas pengembangan modul Recipe.
- Menyediakan konteks berupa struktur proyek, kode program, rancangan UI/UX, dan dokumentasi sebagai dasar implementasi.
- Menyusun prompt dan instruksi untuk membantu proses pengembangan menggunakan AI.
- Menggunakan Codex untuk membantu implementasi dan penyesuaian kode pada repository proyek.
- Meninjau dan menyesuaikan kode yang dihasilkan AI agar sesuai dengan kebutuhan proyek.
- Menjalankan backend dan frontend secara lokal untuk memeriksa hasil implementasi.
- Melakukan pengujian fitur serta debugging berdasarkan hasil pengujian aktual.
- Mengidentifikasi dan memperbaiki permasalahan integrasi API, autentikasi, dan penampilan data.
- Mengelola perubahan kode serta melakukan sinkronisasi dengan repository kelompok.
- Memastikan perubahan pada modul Recipe tidak mengganggu implementasi modul anggota kelompok lainnya.
### Pernyataan Penggunaan AI

Penggunaan AI dalam pengembangan modul Recipe mencakup proses konsultasi, pembelajaran, penyusunan solusi teknis, hingga bantuan implementasi kode program *vibe coding*.

AI digunakan untuk membantu menghasilkan kode berdasarkan instruksi dan kebutuhan fitur yang diberikan, mempercepat proses pengembangan, serta membantu mengatasi kendala teknis selama implementasi. Penggunaan Codex secara khusus membantu proses pengerjaan kode secara langsung pada repository, sedangkan ChatGPT dan Gemini membantu proses diskusi, pemahaman konsep, penyusunan strategi, serta evaluasi solusi teknis.

Namun, kode dan solusi yang dihasilkan AI tetap memerlukan peninjauan, penyesuaian, integrasi, dan pengujian sebelum digunakan dalam proyek.

Saya bertanggung jawab atas proses pengembangan, pemilihan solusi, penyesuaian implementasi, integrasi antarmodul, serta verifikasi hasil akhir dari kode yang digunakan dalam modul Recipe pada proyek OlahRasa.

### Link AI Chatbot

1. **ChatGPT:** https://chatgpt.com/share/6b1900bc-70e8-83ec-8099-c01c6d242670 , 
2. **Gemini:** https://share.gemini.google/Mc1WVORdeStn

4. Narendra Rama Prawira (Voting & Bookmark) : 

  Dalam pembuatan modul voting & bookmark, Claude digunakan untuk membantu memberikan panduan dalam pengerjaan, alat bantu pembelajaran, serta diskusi teknis. ChatGPT digunakan untuk memperjelas cara prompting serta membantu membuat documentation.


  Prompt Strategy :
  - Concept Understanding: Meminta penjelasan konsep Flutter dan Dart, seperti widget, state management, proses parsing JSON dari REST API, dll
  - Code Assistance: Memberikan potongan kode widget, service, atau model yang sedang dikerjakan untuk memperoleh saran implementasi maupun perbaikan pada fitur vote, bookmark, dan halaman Bookmark 
  - Debugging: Menyertakan pesan error dari `flutter analyze`, debug console, respons API, dan output terminal agar AI dapat membantu mengidentifikasi kemungkinan penyebab masalah
  - Integration Guidance: Meminta panduan untuk menghubungkan Flutter dengan REST API Django, termasuk pengiriman token autentikasi, pembaruan data setelah request, serta integrasi Voting & Bookmark dengan modul Recipe dan Tracker
  - UI/UX Guidance: Meminta saran penyusunan *reusable widget*, *loading state*, *empty state*, *error state*, dialog konfirmasi, pencarian, filter, dan pagination agar antarmuka tetap konsisten serta mudah digunakan
  - Documentation: Menggunakan AI untuk membantu menyusun README Flutter agar struktur proyek, cara menjalankan aplikasi, dan integrasi backend lebih terstruktur dan mudah dipahami


  Tautan riwayat chat AI yang digunakan:
  1. https://claude.ai/share/aa6bde9f-a891-4b1c-9638-c501adb011c2
  2. https://chatgpt.com/s/cx_6b1823c40f68819181bd092e36c917af


  Purpose of AI Usage: 
  - Mendukung proses pembelajaran dan pemahaman teknis.
  - Membantu mengidentifikasi serta menyelesaikan masalah selama pengembangan.
  - Mempermudah proses integrasi antarmodul.
  - Meningkatkan keterbacaan kode dan dokumentasi.

5. HAFIZA NURUL HIDAYAH (Tracker & Achievement) :

- Tools AI yang Digunakan :
Dalam pengembangan modul Tracker & Achievement, saya menggunakan **OpenAI ChatGPT** sebagai alat bantu pembelajaran dan pengembangan perangkat lunak. Penggunaan AI mencakup pemahaman konsep, penyusunan kode program, integrasi frontend dan backend, debugging, refactoring, serta penyelesaian kendala teknis selama pengembangan aplikasi OlahRasa Mobile.
AI juga digunakan untuk membantu memahami dan menerapkan materi Tutorial Pemrograman Berbasis Platform (PBP), khususnya mengenai Flutter, Django REST Framework, autentikasi, integrasi backend, dan CI/CD.

- Strategi Prompting : 
Strategi prompting yang saya gunakan meliputi:
- **Context-Based Prompting:** Memberikan konteks berupa kode program yang telah tersedia, struktur direktori, rancangan UI/UX dari Figma, respons JSON dari backend, dan pesan error agar solusi yang diberikan sesuai dengan kondisi proyek.
- **Iterative Prompting:** Melakukan pengembangan secara bertahap dengan menguji setiap solusi yang diberikan sebelum melanjutkan ke fitur berikutnya.
- **Task Decomposition:** Membagi pengembangan modul menjadi beberapa tugas kecil, seperti pembuatan model data, integrasi API, pengembangan widget, implementasi CRUD, dan integrasi antarmodul.
- **Constraint-Based Prompting:** Memberikan batasan agar implementasi tetap mengacu pada tutorial PBP, menggunakan data aktual dari backend, memanfaatkan kode yang sudah tersedia, dan tidak merusak fitur yang telah berfungsi.
- **Learning-Oriented Prompting:** Meminta penjelasan mengenai fungsi kode, alur komunikasi data, serta alasan penggunaan pendekatan tertentu untuk meningkatkan pemahaman terhadap implementasi program.

- Contoh Prompt yang Digunakan :
Berikut merupakan beberapa contoh prompt yang diparafrasakan dari proses pengembangan:
- "Bantu saya mengintegrasikan halaman Tracker dengan REST API Django yang sudah tersedia tanpa menggunakan data dummy."
- "Apakah data dapat langsung diambil dari API agar tidak perlu melakukan implementasi yang sama sebanyak dua kali?"
- "Bantu mengimplementasikan CRUD Nutrition Target tanpa mengubah fitur Tracker yang sudah berjalan."
- "Bantu mengintegrasikan Complete Cooking pada modul Recipe agar aktivitas memasak tercatat pada Tracker."
- "Gunakan Voting API yang sudah tersedia untuk menampilkan bookmarked recipes pada halaman Tracker."
- "Bantu membuat struktur navigation bar dan drawer yang reusable."
- "Bantu mengimplementasikan CI/CD dengan mengikuti konfigurasi yang terdapat pada Tutorial 10 PBP."
- "Bantu menyelesaikan merge conflict tanpa menghilangkan fitur yang telah dikembangkan anggota kelompok lain."

- Bagian Pengembangan yang Mendapat Bantuan AI :
Django REST API: Membantu penyusunan endpoint, serializer, permissions, dan pemisahan API views dari web views.
Model Data Flutter: Membantu implementasi model data Dart dan proses parsing respons JSON.
Tracker Dashboard: Membantu penyusunan struktur halaman dan reusable widgets berdasarkan rancangan UI/UX.
Cooking Streak: Membantu integrasi data current streak dan longest streak dari backend.
Weekly Activity: Membantu implementasi visualisasi aktivitas memasak mingguan.
Nutrition Progress: Membantu implementasi indikator perkembangan protein, karbohidrat, dan lemak.
Nutrition Target: Membantu implementasi CRUD, validasi formulir, konfirmasi penghapusan, dan error handling.
Cooking History: Membantu integrasi dan visualisasi riwayat aktivitas memasak pengguna.
Achievement: Membantu implementasi tampilan badge, status pencapaian, dan indikator progress.
Authentication: Membantu integrasi token autentikasi agar data Tracker sesuai dengan pengguna yang sedang login.
Recipe Integration: Membantu debugging fitur Complete Cooking, autentikasi API, dan pencatatan aktivitas memasak.
Bookmark Integration: Membantu penggunaan kembali Voting API untuk menampilkan bookmarked recipes pada Tracker.
Navigation: Membantu refactoring navigation bar, drawer, dan struktur HomeShell yang reusable.
Onboarding: Membantu implementasi landing page dan alur navigasi menuju halaman login serta registrasi.
Terms & Conditions dan Privacy Policy: Membantu penyusunan draf konten dan implementasi antarmuka halaman.
CI/CD: Membantu konfigurasi GitHub Actions berdasarkan Tutorial 10 PBP serta penyelesaian kendala formatting, static analysis, testing, dan build APK.
Git dan GitHub: Membantu pengelolaan branch, penyusunan commit message, sinkronisasi repository, dan penyelesaian merge conflict.
Dokumentasi: Membantu penyusunan README dan dokumentasi teknis aplikasi.

- Kontribusi Pribadi dan Proses Verifikasi :
Meskipun menggunakan bantuan AI dalam proses pengembangan, saya tetap terlibat secara aktif dalam menentukan kebutuhan fitur, menyesuaikan implementasi dengan rancangan UI/UX, mengintegrasikan kode dengan repository kelompok, serta melakukan pengujian secara bertahap.

Kontribusi pribadi saya meliputi:
- Menentukan kebutuhan dan prioritas pengembangan modul Tracker & Achievement.
- Menyediakan rancangan UI/UX, kode program, dan respons API sebagai konteks pengembangan.
- Memilih dan menyesuaikan solusi yang diberikan AI dengan struktur proyek.
- Mengimplementasikan serta mengintegrasikan kode pada repository OlahRasa.
- Menjalankan backend Django dan frontend Flutter secara lokal.
- Melakukan pengujian fitur dan integrasi antarmodul.
- Mengidentifikasi kendala berdasarkan hasil pengujian aktual.
- Berkoordinasi dengan anggota kelompok terkait integrasi Authentication, Recipe, dan Voting & Bookmark.
- Mengelola branch, commit, pull request, serta penyelesaian merge conflict.
- Melakukan deployment backend dan troubleshooting pipeline CI/CD.

Tidak seluruh solusi yang diberikan AI dapat langsung digunakan. Beberapa kode memerlukan penyesuaian karena adanya perubahan struktur proyek, perbedaan mekanisme autentikasi, perubahan implementasi anggota kelompok lain, serta ketidaksesuaian versi dependencies dan environment pengembangan.

- Pernyataan Penggunaan AI : 
Penggunaan AI dalam pengembangan modul Tracker & Achievement tidak terbatas pada pemberian referensi atau perbaikan sintaks, tetapi juga mencakup pembuatan kode implementasi, penyusunan solusi teknis, debugging, dan refactoring.

AI digunakan sebagai alat bantu untuk meningkatkan efisiensi pengembangan sekaligus mendukung proses pembelajaran. Setiap solusi yang diberikan tetap memerlukan peninjauan, penyesuaian, dan pengujian oleh pengembang.

Saya bertanggung jawab atas pemahaman, implementasi, pemeliharaan, serta verifikasi kode program yang digunakan dalam modul Tracker & Achievement dan fitur pendukung yang menjadi bagian dari kontribusi saya pada proyek OlahRasa Mobile.

- Link AI Chatbot :
https://chatgpt.com/share/6b17cab7-d0f0-83ec-8ac0-ee2c6bc756c9



OlahRasa
Track what you eat, Feel what you gain.
Dikembangkan oleh Kelompok D-10 sebagai Proyek Akhir Mata Kuliah Pemrograman Berbasis Platform, Semester Gasal 2026/2027.
