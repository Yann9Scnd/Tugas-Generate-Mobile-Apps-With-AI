# PRD — Orenji: Aplikasi E-Commerce Mobile (Flutter + GetX)

Versi 1.0 · 25 November 2026 · Status: Draft untuk review · Platform: Android & iOS

> **Catatan penggunaan.** Dokumen ini adalah *single source of truth* tahap PRD. Setiap hal yang belum ditentukan ditandai **Assumption (A-xx)** dan harus dikonfirmasi sebelum masuk TDD. Nama produk "Orenji" adalah *working name* (A-01) agar identitas visual tidak meniru Amazon.

## 1. Executive Summary

Orenji adalah aplikasi e-commerce mobile berbasis Flutter (Dart) dengan state management GetX (Obx sebagai mekanisme reaktif utama) dan arsitektur modular berbasis fitur. Aplikasi mencakup seluruh perjalanan belanja: penemuan produk, detail, wishlist, keranjang, checkout, hingga pelacakan pesanan.

Referensi UI (10 layar: splash, welcome, home, categories, deals, product detail, cart, checkout, track order, account) dipakai untuk **pola navigasi dan hierarki layout**, bukan untuk menyalin merek. Identitas visual Orenji: dominan putih, aksen oranye, kartu produk berfoto besar, sudut membulat, bayangan halus.

**Prioritas utama: modul Product Listing** — dipakai di Home, Category, Deals, Search, Wishlist, dan Related Products melalui komponen reusable yang sama.

Tahap awal memakai pembayaran simulasi (mock payment). Backend berbasis Laravel (REST API), namun endpointnya **tidak diasumsikan sudah ada**; PRD memisahkan *kebutuhan API* dari *implementasi backend* (lihat bagian 19).

## 2. Product Vision

*"Membuat belanja online di ponsel terasa cepat, jelas, dan menyenangkan — dari menemukan produk yang tepat sampai paket tiba."*

Pilar produk:

1. **Temukan cepat** — search, filter, sort yang responsif.
2. **Putuskan yakin** — detail produk, rating, stok, dan harga transparan (termasuk ongkir sebelum bayar).
3. **Bayar tanpa friksi** — checkout 3 langkah.
4. **Pantau tenang** — status dan timeline pesanan yang jelas.

## 3. Problem Statement

| # | Masalah pengguna | Dampak |
| --- | --- | --- |
| P1 | Sulit menemukan produk yang relevan di antara katalog besar | Pengguna keluar sebelum membeli |
| P2 | Perbandingan harga/diskon/rating tidak jelas | Keraguan, keranjang ditinggalkan |
| P3 | Total biaya (diskon, ongkir) baru terlihat di akhir | Kehilangan kepercayaan |
| P4 | Status pesanan tidak transparan | Banyak pertanyaan ke support |

## 4. Product Goals

| ID | Tujuan bisnis | Metrik (Assumption A-02: target awal, perlu validasi) |
| --- | --- | --- |
| G1 | Meningkatkan penemuan produk | ≥ 60% sesi membuka minimal 1 detail produk |
| G2 | Meningkatkan konversi | Add-to-cart rate ≥ 8%; checkout completion ≥ 50% |
| G3 | Pengalaman cepat | Listing tampil < 2 dtk (jaringan 4G); scroll ≥ 55 fps |
| G4 | Mengurangi beban support | ≥ 70% pengguna membuka tracking sendiri |
| G5 | Kualitas kode | Tidak ada file monolit; cakupan unit test logika bisnis ≥ 70% |

## 5. Target Users & Personas

**Persona 1 — Rina (24, karyawan, *browser* cepat).** Berbelanja saat commute, mengandalkan search dan filter harga, sensitif diskon. *Kebutuhan:* listing cepat, badge diskon jelas, wishlist.

**Persona 2 — Budi (31, pembanding teliti).** Membaca rating dan ulasan, membandingkan 3–5 produk sebelum beli. *Kebutuhan:* sort rating, galeri gambar, varian, produk terkait.

**Persona 3 — Sari (38, pembeli rutin).** Sering beli ulang, mengelola alamat dan pesanan. *Kebutuhan:* keranjang cepat, alamat tersimpan, riwayat dan tracking.

**Persona 4 — Tamu (guest).** Hanya melihat-lihat. *Kebutuhan:* bisa menjelajah tanpa daftar; diminta login hanya saat aksi yang butuh akun.

## 6. Scope & Out of Scope

**In scope (v1.0):** semua modul A–K pada master prompt: onboarding, auth, home, product listing, product detail, kategori, wishlist, cart, checkout (mock payment), order & tracking, profile & account.

**Out of scope (v1.0):**

- Payment gateway nyata (hanya simulasi) — A-03.
- Dashboard admin/seller dan marketplace multi-penjual — A-04: satu penjual (toko tunggal).
- Live chat, video produk, program afiliasi, loyalty point.
- Integrasi API kurir nyata; tracking dari data status backend.
- Mode offline penuh (hanya cache baca untuk home/kategori) — A-05.
- Multi-bahasa (v1.0: Bahasa Indonesia; struktur siap i18n) dan multi-mata-uang (IDR) — A-06.
- Login sosial (Google/Apple) — kandidat v1.1.

## 7. Functional Requirements

Prioritas: **P0** wajib rilis · **P1** penting · **P2** opsional.

| ID | Requirement | Modul | Prio |
| --- | --- | --- | --- |
| FR-A1 | Splash menampilkan logo dan memutuskan rute awal (onboarding / home / login) berdasarkan status first-launch dan sesi | Splash | P0 |
| FR-A2 | Onboarding 3 slide + welcome (Create Account, Sign In, Continue as Guest) | Onboarding | P1 |
| FR-B1 | Register, login email+password, logout, forgot password, validasi form | Auth | P0 |
| FR-B2 | Token disimpan di secure storage; auto-login; penanganan token kedaluwarsa | Auth | P0 |
| FR-C1 | Home: search bar, banner, flash sale, kategori, rekomendasi, terlaris, produk baru, terakhir dilihat | Home | P0 |
| FR-D1 | Listing menampilkan gambar, nama, harga, harga diskon, % diskon, rating, jumlah ulasan, kategori, status stok, tombol wishlist, tombol Add to Cart | Product | **P0** |
| FR-D2 | Search berdasarkan nama (debounce 400 ms) | Product | **P0** |
| FR-D3 | Filter kategori dan rentang harga | Product | **P0** |
| FR-D4 | Sort: termurah, tertinggi, rating, terbaru | Product | **P0** |
| FR-D5 | Infinite scroll dengan pagination (page size 20) | Product | **P0** |
| FR-D6 | Toggle layout grid/list (preferensi disimpan) | Product | P1 |
| FR-D7 | State loading (skeleton), empty, error + retry | Product | **P0** |
| FR-E1 | Detail: galeri, harga/diskon, rating, deskripsi, stok, varian, quantity, Add to Cart, Buy Now, related products | Product | P0 |
| FR-F1 | Daftar kategori (ikon/gambar) dan navigasi ke listing terfilter | Category | P0 |
| FR-G1 | Tambah/hapus wishlist, daftar wishlist, pindah ke cart | Wishlist | P0 |
| FR-H1 | Cart: pilih item (checkbox), ubah qty, hapus, subtotal, diskon, estimasi ongkir, total reaktif | Cart | P0 |
| FR-I1 | Checkout 3 langkah: Shipping → Payment → Review; alamat, penerima, telepon, kurir, metode bayar, voucher, total, konfirmasi | Checkout | P0 |
| FR-J1 | Order confirmation, riwayat, detail, status, timeline tracking, estimasi tiba | Order | P0 |
| FR-K1 | Profil, edit profil, kelola alamat, My Orders, Wishlist, Notifikasi, Pengaturan, Bantuan, Logout | Profile | P1 |

## 8. Detailed Feature Specification

Setiap fitur dijabarkan: tujuan bisnis, kebutuhan pengguna, perilaku UI, data, state, API, acceptance criteria (AC). Detail layar ada di bagian 11 dan kontrak API di bagian 19.

### 8.1 Splash & Onboarding

- **Tujuan bisnis:** kesan pertama dan aktivasi akun. **Kebutuhan:** masuk cepat tanpa friksi.
- **UI:** splash latar gelap/oranye dengan logo (maks 2 dtk, berhenti saat inisialisasi selesai); onboarding 3 slide dengan indikator titik, tombol *Lewati*; welcome dengan *Create Account*, *Sign In*, *Lanjut sebagai Tamu* (A-07: guest diaktifkan).
- **State:** `isFirstLaunch` (local storage), `currentPage` (Rx). **API:** tidak ada.
- **AC:** (1) Peluncuran pertama → onboarding; berikutnya langsung home/login sesuai sesi. (2) Lewati membawa ke welcome. (3) Guest membuka home tanpa token.

### 8.2 Authentication

- **Tujuan bisnis:** identitas pengguna untuk transaksi. **Kebutuhan:** daftar/masuk cepat, aman.
- **Alur:** Register → (A-08: langsung login otomatis, tanpa verifikasi email di v1.0) → Home. Login → simpan access token (+ refresh token) di secure storage. Forgot password: input email → konfirmasi *"jika email terdaftar, tautan dikirim"* (tidak membocorkan keberadaan akun).
- **Validasi:** email format valid; password ≥ 8 karakter, memuat huruf dan angka; konfirmasi password sama; nama wajib.
- **Pengguna belum login (guest):** boleh browse home, listing, detail, kategori. **Wajib login:** wishlist, cart sinkron server, checkout, orders, profile, notifikasi. Saat guest menekan aksi terproteksi → *bottom sheet* "Masuk untuk melanjutkan" lalu kembali ke aksi semula setelah login (*return route*).
- **Data:** User, token. **State:** `isLoggedIn`, `user`, `isLoading`, `errors` (Rx). **API:** `/api/auth/*`.
- **AC:** (1) Form tidak terkirim bila invalid dan menampilkan pesan per-field. (2) Token tidak pernah di SharedPreferences biasa. (3) Token kedaluwarsa → refresh otomatis sekali; gagal → logout dan arahkan ke login. (4) Logout menghapus token dan state sensitif (cart lokal, wishlist).

### 8.3 Home

- **Tujuan bisnis:** mendorong penemuan dan klik ke detail. **Kebutuhan:** melihat penawaran dan rekomendasi sekilas.
- **Layout (atas→bawah):** header (logo, ikon notifikasi, search bar) → banner promo (carousel auto-geser 5 dtk) → flash sale (countdown + baris horizontal) → kategori (ikon bulat horizontal) → Rekomendasi → Terlaris → Produk Baru → Terakhir Dilihat → listing produk lanjutan.
- **Reusable:** `SectionHeader` (judul + *Lihat semua*), `ProductCard`, `ProductHorizontalList`, `CategoryChip`, `PromoBanner`, `CountdownTimer`.
- **Data:** banner, kategori, produk per seksi, recently viewed (lokal, maks 20). **API:** `GET /api/home` (agregat, A-09) atau gabungan endpoint products/categories.
- **Reactive state:** `isLoading`, `banners`, `sections` per seksi (loading/error independen).
- **AC:** (1) Tiap seksi memiliki skeleton dan error retry sendiri; satu seksi gagal tidak mematikan halaman. (2) Pull-to-refresh memuat ulang semua. (3) "Lihat semua" membuka listing dengan sort/filter yang sesuai seksi. (4) Seksi Terakhir Dilihat tersembunyi bila kosong.

### 8.4 Product Listing (modul prioritas utama)

- **Tujuan bisnis:** mesin utama konversi. **Kebutuhan:** menemukan dan membandingkan produk cepat.
- **Konteks pemakaian (satu modul, banyak entry point):** semua produk, hasil search, per kategori, deals/flash sale, wishlist, related products. Dikendalikan lewat *argumen rute* (`ProductListArgs`: `categoryId?`, `query?`, `sort?`, `onlyDiscount?`, `title`).
- **Informasi per item:** gambar dominan (rasio 1:1, *cached*, placeholder), nama (maks 2 baris), harga normal tercoret + harga diskon + badge `-xx%`, rating bintang + jumlah ulasan, nama kategori, status stok (*Tersedia* / *Stok Terbatas* ≤ 5 / *Habis* → tombol Add to Cart nonaktif), ikon wishlist (toggle), tombol Add to Cart.
- **Kontrol:** search bar (debounce 400 ms), tombol *Filter* (bottom sheet: kategori multi/single \[A-10: single\], rentang harga min–max/slider, hanya diskon, hanya tersedia), tombol *Sort* (termurah, tertinggi, rating, terbaru), toggle grid/list, chip filter aktif yang bisa dihapus satu per satu + *Reset*.
- **Pagination:** infinite scroll; muat halaman berikutnya saat tersisa \~3 baris; indikator loading di dasar; berhenti saat `hasMore=false`.
- **State (Rx):** `products`, `isLoading` (muat awal), `isLoadingMore`, `hasMore`, `page`, `query`, `selectedCategory`, `priceRange`, `sortBy`, `isGridView`, `error`. Perubahan filter/sort/query mereset `page=1` dan membatalkan request sebelumnya.
- **API:** `GET /api/products?page&limit&q&category_id&min_price&max_price&sort`.
- **AC:**
  1. Setiap atribut FR-D1 tampil; harga diskon dan persentase konsisten dengan data server.
  2. Mengetik dalam 400 ms tidak memicu request berulang; request lama dibatalkan.
  3. Kombinasi filter+sort+query dapat dipakai bersamaan dan hasil sesuai.
  4. Hasil kosong → empty state dengan tombol *Reset filter*.
  5. Gagal jaringan → error state dengan *Coba lagi*, daftar yang sudah ada tidak hilang saat gagal memuat halaman berikutnya.
  6. Toggle wishlist/cart di kartu memperbarui UI langsung (optimistic) dan rollback bila gagal.
  7. Posisi scroll dipertahankan saat kembali dari detail.
  8. `ProductCard`/`ProductGrid` dipakai ulang di ≥ 5 halaman tanpa duplikasi.

### 8.4.1 Komponen Listing (kontrak reusable)

| Widget | Tanggung jawab | Input |
| --- | --- | --- |
| `ProductCard` | Tampilan satu produk (varian grid & list) | `ProductModel`, `layout`, callback tap/wishlist/add |
| `ProductGrid` | Menyusun kartu + footer loading + pemicu load-more | `List<ProductModel>`, `ScrollController`, `layout` |
| `ProductFilter` | Bottom sheet filter | nilai awal, callback apply/reset |
| `ProductSortSheet` | Pilihan sort | `sortBy`, callback |
| `ProductSearchBar` | Input search ber-debounce | `initialQuery`, callback |
| `ActiveFilterChips` | Chip filter aktif | state filter |
| `ProductListSkeleton` / `EmptyState` / `ErrorState` | State non-data | pesan, aksi |

Widget bersifat *stateless/presentational*; tidak memanggil repository dan tidak memuat logika bisnis.

### 8.5 Product Detail

- **Tujuan bisnis:** meyakinkan pembelian. **Kebutuhan:** informasi lengkap dan aksi jelas.
- **UI:** `ProductImageGallery` (PageView + thumbnail + zoom), nama, harga/diskon/badge, rating + total ulasan (tap → daftar ulasan, A-11: ulasan hanya dibaca di v1.0), stok, pemilih varian (chip: warna/ukuran; harga & stok mengikuti varian), `QuantitySelector` (min 1, maks min(stok, 10) \[A-12\]), deskripsi (expandable), related products, *sticky bottom bar* dengan **Add to Cart** dan **Buy Now**.
- **State:** `product`, `selectedVariant`, `quantity`, `isInWishlist`, `isLoading`, `related`.
- **API:** `GET /api/products/{id}`, `GET /api/products/{id}/related` (A-13).
- **AC:** (1) Varian wajib dipilih sebelum Add/Buy bila produk memiliki varian. (2) Quantity tak bisa melebihi stok. (3) Buy Now menuju checkout hanya dengan item tersebut tanpa mengubah isi cart. (4) Produk dicatat ke Recently Viewed.

### 8.6 Category

- **UI:** grid 2 kolom kategori (ikon/gambar + nama); tap → `/products` dengan `categoryId`. Tab kategori horizontal di atas listing untuk berpindah cepat.
- **API:** `GET /api/categories`, `GET /api/categories/{id}/products`.
- **AC:** kategori kosong menampilkan empty state; daftar kategori di-cache (TTL 24 jam, A-14).

### 8.7 Wishlist

- **Perilaku:** ikon hati toggle dari listing/detail; halaman wishlist memakai komponen listing (layout list); aksi *Pindah ke Cart* menghapus dari wishlist setelah berhasil masuk cart; produk habis ditandai dan tombol cart nonaktif.
- **State:** `wishlistIds` (RxSet) global-per-sesi agar semua ikon hati sinkron; `items`.
- **API:** `GET/POST /api/wishlist`, `DELETE /api/wishlist/{product_id}`.
- **AC:** (1) Ikon hati di semua halaman sinkron seketika. (2) Guest menekan hati → prompt login. (3) Gagal API → rollback + snackbar.

### 8.8 Shopping Cart

- **UI:** daftar `CartItemTile` (checkbox, gambar, nama, varian, harga, `QuantitySelector`, hapus via swipe/ikon), *select all*, ringkasan (subtotal, diskon, estimasi ongkir, total), tombol *Lanjut ke Checkout* (nonaktif bila tidak ada item terpilih).
- **Rumus (A-15):** `subtotal = Σ(harga_normal × qty)`; `diskon = Σ((harga_normal − harga_efektif) × qty)`; `total = subtotal − diskon − diskon_voucher + ongkir`; hanya item **tercentang** dihitung. Ongkir estimasi: gratis bila total belanja ≥ ambang (A-16: Rp 250.000), selain itu tarif flat.
- **Reaktivitas:** `subtotal`, `discount`, `total`, `selectedCount`, `badgeCount` berupa *computed* dari `items` (RxList); `Obx` terpisah per bagian agar hanya bagian terkait rebuild.
- **API:** `GET /api/cart`, `POST /api/cart/items`, `PATCH /api/cart/items/{id}`, `DELETE /api/cart/items/{id}`.
- **AC:** (1) Ubah qty → total berubah < 100 ms (optimistic), sinkron server di latar. (2) Qty 0 tidak diizinkan (minus pada qty 1 menawarkan hapus). (3) Stok berubah → item ditandai & qty disesuaikan dengan pesan. (4) Badge cart di bottom nav selalu akurat. (5) Harga final tetap divalidasi server saat checkout.

### 8.9 Checkout

- **Langkah:** (1) **Shipping** — pilih alamat (atau tambah), penerima, telepon, metode pengiriman (Reguler/Ekspres, estimasi hari & biaya) → (2) **Payment** — mock: Kartu, Transfer Bank/VA, E-Wallet, COD \[A-17\]; voucher → (3) **Review** — ringkasan item, alamat, pembayaran, total → *Buat Pesanan*.
- **Mock payment:** layar simulasi "Bayar sekarang" yang menghasilkan sukses/gagal (opsi uji) tanpa uang nyata.
- **State:** `step`, `selectedAddress`, `shippingMethod`, `paymentMethod`, `voucher`, `priceSummary`, `isSubmitting`.
- **API:** `GET /api/addresses`, `GET /api/shipping/options` (A-18), `POST /api/coupons/validate`, `POST /api/orders`, `POST /api/payments/mock`.
- **AC:** (1) Tidak bisa lanjut tanpa alamat, kurir, dan metode bayar. (2) Voucher tidak valid menampilkan alasan spesifik. (3) Tombol *Buat Pesanan* terkunci saat submit (anti-dobel). (4) Harga/stok berbeda di server → dialog ringkasan perubahan sebelum lanjut. (5) Sukses → halaman Order Confirmation dan cart item terkait dihapus.

### 8.10 Order & Tracking

- **Status:** `pending_payment` → `processing` → `shipped` → `delivered`; `cancelled` dari pending/processing.
- **UI:** riwayat (tab per status, kartu ringkas), detail (item, alamat, pembayaran, rincian biaya), tracking timeline vertikal (titik terisi untuk tahap tercapai, waktu, deskripsi), estimasi tiba, tombol *Batalkan* (hanya pending/processing), *Beli Lagi*.
- **Update status:** pull-to-refresh + polling 30 dtk di layar tracking (A-19; push notification v1.1).
- **API:** `POST/GET /api/orders`, `GET /api/orders/{id}`, `POST /api/orders/{id}/cancel`, `GET /api/orders/{id}/tracking`.
- **AC:** timeline mengikuti urutan status; pembatalan tidak tersedia setelah *shipped*; status pada daftar dan detail selalu sama.

### 8.11 Profile & Account

- **UI:** header profil (avatar, nama, email), menu: Pesanan Saya, Alamat, Wishlist, Notifikasi (badge), Pengaturan (bahasa-siap, tema A-20: terang saja v1.0), Bantuan, Logout. Edit profil: nama, telepon, foto (A-21: foto opsional).
- **Address management:** CRUD alamat, satu alamat utama.
- **API:** `GET/PUT /api/auth/profile`, `/api/addresses` CRUD.
- **AC:** perubahan alamat utama langsung terbaca di checkout; logout meminta konfirmasi.

## 9. User Stories

Format: *Sebagai \[peran\], saya ingin \[tujuan\] agar \[manfaat\].* Prioritas P0/P1.

| ID | User story | Prio |
| --- | --- | --- |
| US-01 | Sebagai pengguna baru, saya ingin melihat onboarding singkat agar memahami manfaat aplikasi. | P1 |
| US-02 | Sebagai pengguna, saya ingin mendaftar dan masuk dengan email agar pesanan saya tersimpan. | P0 |
| US-03 | Sebagai tamu, saya ingin menjelajah produk tanpa akun agar bisa menilai aplikasi dulu. | P1 |
| US-04 | Sebagai pembeli, saya ingin mencari produk berdasarkan nama agar cepat menemukan yang saya mau. | P0 |
| US-05 | Sebagai pembeli, saya ingin memfilter kategori dan harga agar hasil sesuai anggaran. | P0 |
| US-06 | Sebagai pembeli, saya ingin mengurutkan berdasarkan harga/rating/terbaru agar membandingkan dengan mudah. | P0 |
| US-07 | Sebagai pembeli, saya ingin melihat diskon, rating, dan stok di daftar agar memutuskan tanpa membuka detail. | P0 |
| US-08 | Sebagai pembeli, saya ingin menggulir daftar tanpa henti agar tidak berpindah halaman manual. | P0 |
| US-09 | Sebagai pembeli, saya ingin galeri dan varian di detail produk agar yakin dengan pilihan saya. | P0 |
| US-10 | Sebagai pembeli, saya ingin menyimpan produk ke wishlist agar dapat membelinya nanti. | P0 |
| US-11 | Sebagai pembeli, saya ingin mengubah quantity dan melihat total langsung berubah agar tahu biaya sebenarnya. | P0 |
| US-12 | Sebagai pembeli, saya ingin memilih sebagian item di cart untuk dibayar agar fleksibel. | P0 |
| US-13 | Sebagai pembeli, saya ingin memilih alamat, kurir, dan pembayaran dalam checkout yang ringkas agar cepat selesai. | P0 |
| US-14 | Sebagai pembeli, saya ingin memakai voucher agar mendapat harga lebih murah. | P1 |
| US-15 | Sebagai pembeli, saya ingin melihat riwayat dan timeline pesanan agar tahu posisi paket saya. | P0 |
| US-16 | Sebagai pembeli, saya ingin membatalkan pesanan yang belum dikirim agar tidak rugi bila berubah pikiran. | P1 |
| US-17 | Sebagai pengguna, saya ingin mengelola profil dan alamat agar data selalu mutakhir. | P1 |
| US-18 | Sebagai pengembang, saya ingin komponen listing dipakai ulang agar perubahan cukup di satu tempat. | P0 |

## 10. User Flow

### 10.1 Alur utama (14 langkah)

```mermaid
flowchart TD
  A([Buka aplikasi]) --> B{Pertama kali?}
  B -- Ya --> C[Onboarding 3 slide]
  B -- Tidak --> D{Sesi valid?}
  C --> E[Welcome]
  E --> F{Pilihan}
  F -- Sign In / Register --> G[Auth]
  F -- Guest --> H[Home]
  D -- Ya --> H
  D -- Tidak --> E
  G --> H
  H --> I[Search / Kategori]
  I --> J[Listing + Filter + Sort]
  J --> K[Detail Produk]
  K --> L{Aksi}
  L -- Wishlist --> M{Login?}
  L -- Add to Cart --> M
  L -- Buy Now --> M
  M -- Belum --> G
  M -- Sudah --> N[Cart: ubah qty, pilih item]
  N --> O[Checkout: Shipping > Payment > Review]
  O --> P[Konfirmasi pesanan]
  P --> Q[Order Confirmation]
  Q --> R[Order History]
  R --> S[Order Detail + Tracking Timeline]
```

### 10.2 Alur status pesanan

```mermaid
flowchart LR
  PP[Pending Payment] -->|bayar sukses| PR[Processing]
  PR --> SH[Shipped]
  SH --> DL[Delivered]
  PP -->|batal / kedaluwarsa| CA[Cancelled]
  PR -->|batal| CA
```

### 10.3 Alur guard autentikasi

```mermaid
flowchart TD
  A[Aksi / rute terproteksi] --> B{Token valid?}
  B -- Ya --> C[Lanjut]
  B -- Kedaluwarsa --> D[Refresh token]
  D -- Berhasil --> C
  D -- Gagal --> E[Hapus sesi, simpan return route]
  B -- Tidak ada --> E
  E --> F[Halaman Login]
  F -- Sukses --> G[Kembali ke return route]
```

## 11. UI/UX Screen Specification

Format tiap layar: **Tujuan · Layout · Komponen · Info · Interaksi · Navigasi · Reactive state · Loading / Empty / Error**. Seluruh layar mobile-first (lebar referensi 360–430 dp) dan memakai komponen dari bagian 12.

### 11.1 Splash (`/splash`)

- **Tujuan:** inisialisasi dan penentuan rute awal. **Layout:** latar gelap dengan gradasi oranye, logo di tengah, tagline di bawah.
- **Interaksi:** otomatis. **Navigasi:** → `/onboarding` | `/home` | `/login`.
- **State:** `isInitializing`. **Loading:** indikator tipis di bawah logo. **Error:** gagal membaca sesi → anggap guest dan lanjut ke home.

### 11.2 Onboarding & Welcome (`/onboarding`)

- **Layout:** ilustrasi/foto besar (≈60% tinggi), judul + deskripsi, indikator titik, tombol utama oranye penuh, tautan *Lewati*.
- **Slide (contoh copy):** "Temukan jutaan produk", "Diskon & penawaran harian", "Lacak pesanan real-time".
- **Welcome:** *Create Account* (primary), *Sign In* (secondary), *Lanjut sebagai Tamu* (teks). **State:** `currentPage`.

### 11.3 Login & Register (`/login`, `/register`, `/forgot-password`)

- **Layout:** judul, form (email, password dengan tombol tampil/sembunyi; register menambah nama dan konfirmasi password), tombol utama, tautan *Lupa password?*, tautan pindah layar.
- **Interaksi:** validasi saat blur dan saat submit; tombol menampilkan spinner dan nonaktif saat submit.
- **State:** `isLoading`, `obscurePassword`, `fieldErrors`, `formError`. **Error:** 401 → "Email atau password salah"; 422 → pesan per-field; jaringan → banner retry.
- **Forgot password:** satu field email → layar konfirmasi.

### 11.4 Home (`/home`)

- **Layout:** lihat 8.3. Search bar tetap terlihat saat scroll (A-22).
- **Interaksi:** tap search → `/search`; tap banner → listing promo; tap kartu → detail; ikon hati dan cart langsung bekerja; pull-to-refresh.
- **State:** per-seksi `loading/error/data`; `bannerIndex`; `flashSaleRemaining`.
- **Loading:** skeleton per seksi. **Empty:** seksi kosong disembunyikan. **Error:** kartu kecil "Gagal memuat — Coba lagi" per seksi.

### 11.5 Product Listing (`/products`)

- **Layout:** app bar (judul + ikon search); baris kontrol lengket (Filter, Sort, toggle layout); chip filter aktif; grid 2 kolom atau list; footer loading-more.
- **Interaksi dan state:** lihat 8.4. **Navigasi:** tap item → `/product-detail` (argumen `productId`).
- **Loading:** 6 skeleton kartu. **Empty:** ilustrasi + "Produk tidak ditemukan" + *Reset filter*. **Error:** ilustrasi + pesan + *Coba lagi*; error load-more tampil sebagai baris kecil dengan *Coba lagi* di dasar daftar.

### 11.6 Search (`/search`)

- **Layout:** input fokus otomatis, riwayat pencarian (maks 10, dapat dihapus), saran populer (A-23: statis dari config). Submit → listing dengan `query`.
- **State:** `query`, `history` (lokal), `suggestions`. **Empty:** riwayat kosong menyembunyikan seksi.

### 11.7 Product Detail (`/product-detail`)

- **Layout:** galeri → info harga → varian → quantity → deskripsi → related; *sticky bottom bar* (ikon wishlist, Add to Cart, Buy Now).
- **State:** lihat 8.5. **Loading:** skeleton galeri + teks. **Error:** 404 → "Produk tidak tersedia" + tombol kembali; jaringan → retry. **Stok habis:** tombol nonaktif dan label "Habis".

### 11.8 Categories (`/categories`)

- **Layout:** grid 2 kolom kartu kategori (gambar + nama). **State:** `categories`, `isLoading`. **Empty/Error:** pola umum.

### 11.9 Deals (tab Deals)

- **Tujuan:** pusat penawaran. **Layout:** chip cepat (Semua, Flash Sale, Diskon Terbesar, Voucher), banner, listing produk berdiskon (modul listing dengan `onlyDiscount=true`). Seksi *Voucher saya* menampilkan kupon yang dapat diklaim (A-24).

### 11.10 Wishlist (`/wishlist`)

- **Layout:** list kartu (varian list) dengan *Pindah ke Cart* dan hapus. **Empty:** "Belum ada favorit" + CTA *Jelajahi produk*. **Guest:** layar ajakan login.

### 11.11 Cart (`/cart`)

- **Layout:** *select all*, daftar item, ringkasan lengket di bawah (subtotal, diskon, ongkir, total) + tombol *Checkout (n)*. **Empty:** "Keranjang kosong" + CTA. **Error:** gagal sinkron → banner "Perubahan belum tersimpan" dengan *Coba lagi*.

### 11.12 Checkout (`/checkout`)

- **Layout:** stepper 3 langkah di atas; konten per langkah; footer lengket berisi total dan tombol langkah berikutnya / *Buat Pesanan*.
- **Interaksi:** ganti alamat via bottom sheet; pilih kurir dan metode bayar (radio); input voucher dengan tombol *Pakai*.
- **State:** lihat 8.9. **Error:** validasi harga/stok server → dialog perubahan; gagal bayar mock → layar gagal dengan *Coba lagi* / *Ganti metode*.

### 11.13 Order Confirmation (`/order-confirmation`)

Ikon sukses, nomor pesanan, ringkasan, estimasi tiba, tombol *Lacak Pesanan* (primary) dan *Lanjut Belanja*. Tombol back mengarah ke home, bukan kembali ke checkout.

### 11.14 Orders (`/orders`) & Order Detail (`/order-detail`)

- **Orders:** tab status (Semua, Menunggu Bayar, Diproses, Dikirim, Selesai, Dibatalkan); kartu pesanan (nomor, tanggal, thumbnail, total, badge status). **Empty:** per tab.
- **Detail:** item, alamat, pembayaran, rincian biaya, aksi (Batalkan / Beli Lagi / Lacak).

### 11.15 Tracking (`/tracking`)

- **Layout:** kartu status + estimasi; timeline vertikal (Order Confirmed → Preparing to Ship → Out for Delivery → Delivered); nomor resi dari backend, tanpa peta (A-25). **State:** `order`, `events`, `isPolling`.

### 11.16 Profile, Edit Profile, Addresses, Notifications, Settings, Help

- **Profile:** header (avatar, nama, email) + menu bergrup. **Addresses:** daftar + form (penerima, telepon, provinsi, kota, kecamatan, kode pos, alamat lengkap, utama). **Notifications:** daftar dengan penanda belum dibaca. **Settings:** preferensi layout listing, bahasa (disiapkan), versi aplikasi. **Help:** FAQ statis + kontak support.
- **Guest:** `/profile` menampilkan ajakan Masuk/Daftar.

## 12. Design System

### 12.1 Color Palette

| Token | Hex | Penggunaan |
| --- | --- | --- |
| `primary` | #FF7A00 | Tombol utama, aksen, ikon aktif |
| `primaryDark` | #E06600 | Pressed, teks tautan di atas putih |
| `primaryLight` | #FFF1E3 | Latar chip aktif, highlight |
| `navy` | #0F1B2D | Splash/header gelap, teks judul (A-26) |
| `background` | #FFFFFF | Latar halaman |
| `surface` | #F6F7F9 | Latar seksi, skeleton |
| `border` | #E5E7EB | Garis tipis, input |
| `textPrimary` | #111827 | Teks utama |
| `textSecondary` | #6B7280 | Teks pendukung |
| `success` | #16A34A | Tersedia, delivered |
| `warning` | #F59E0B | Stok terbatas, bintang rating |
| `error` | #DC2626 | Error, habis, badge diskon (A-27) |

Kontras teks putih di atas `primary` harus diverifikasi ≥ 4.5:1 (A-28); bila gagal, pakai `primaryDark` atau teks navy pada tombol.

### 12.2 Typography Scale

Font Inter (A-29; alternatif Plus Jakarta Sans). Dukung *text scale* sistem hingga 1.3×.

| Style | Ukuran / Berat | Pemakaian |
| --- | --- | --- |
| `display` | 28 / 700 | Judul welcome |
| `h1` | 22 / 700 | Judul halaman |
| `h2` | 18 / 600 | Judul seksi |
| `h3` | 16 / 600 | Nama produk detail, judul kartu |
| `bodyLarge` | 16 / 400 | Deskripsi |
| `body` | 14 / 400 | Teks umum |
| `caption` | 12 / 400 | Meta, label |
| `price` | 16–20 / 700 | Harga |
| `button` | 15 / 600 | Teks tombol |

### 12.3 Spacing System

Skala basis 4 dp: `xs 4 · sm 8 · md 12 · lg 16 · xl 24 · 2xl 32`. Padding halaman horizontal 16; jarak antar seksi 24; jarak antar kartu grid 12.

### 12.4 Border Radius

`sm 8` (chip, input kecil) · `md 12` (kartu, input) · `lg 16` (bottom sheet, banner) · `pill 999` (tombol utama, chip kategori) · `circle` (avatar, ikon wishlist).

### 12.5 Elevation & Shadow

| Level | Pemakaian | Nilai |
| --- | --- | --- |
| 0 | Latar, list datar | none |
| 1 | Kartu produk | blur 8, y 2, hitam 6% |
| 2 | Header lengket, bottom bar | blur 12, y 4, hitam 8% |
| 3 | Bottom sheet, dialog | blur 24, y 8, hitam 12% |

### 12.6 Button Variants

| Varian | Spesifikasi |
| --- | --- |
| Primary | Isi `primary`, teks putih, tinggi 48, pill |
| Secondary | Putih, border `primary`, teks `primaryDark` |
| Tertiary/Text | Tanpa latar, teks `primaryDark` |
| Icon | Lingkaran 40, ikon 20, area sentuh ≥ 44 |
| Destructive | Isi/teks `error` untuk hapus/batal |

State wajib: default, pressed, disabled (opacity 40%), loading (spinner, nonaktif).

### 12.7 Input Components

Text field tinggi 48, radius 12, border `border` → `primary` saat fokus → `error` saat invalid; pesan error di bawah (caption, `error`). Komponen: `AppTextField`, `PasswordField`, `SearchField`, `QuantitySelector` (− / nilai / +, tinggi 36), `PriceRangeSlider`, `RadioTile`, `AppCheckbox` (oranye), `ChipSelector`.

### 12.8 Product Card Components

- **Grid:** gambar 1:1 radius 12 di atas; ikon hati melayang di pojok kanan atas; badge `-xx%` di pojok kiri atas; nama 2 baris; rating + ulasan; harga diskon tebal + harga normal tercoret; tombol Add to Cart ringkas. Grid 2 kolom, rasio ≈ 0.62.
- **List:** gambar 96×96 di kiri, info di kanan, aksi di baris bawah.
- **Compact (daftar horizontal):** lebar 140–160, tanpa tombol Add.
- **Status stok:** label hijau/kuning/merah; kartu habis diberi overlay "Habis" dan tombol nonaktif.

### 12.9 Loading, Empty, dan Error States

| State | Komponen | Aturan |
| --- | --- | --- |
| Loading | Skeleton shimmer meniru bentuk konten | Untuk muat awal; spinner kecil untuk load-more dan aksi tombol |
| Empty | Ilustrasi sederhana + judul + penjelasan + 1 CTA | CTA selalu memberi jalan keluar |
| Error | Ikon + pesan manusiawi + *Coba lagi* | Jangan tampilkan stack trace atau kode teknis |

## 13. Navigation & Routing

### 13.1 Bottom Navigation (5 tab)

| # | Tab | Rute | Catatan |
| --- | --- | --- | --- |
| 1 | Home | `/home` | Default |
| 2 | Categories | `/categories` |  |
| 3 | Deals | `/deals` |  |
| 4 | Cart | `/cart` | Badge jumlah item (Obx) |
| 5 | Account | `/profile` | Guest melihat ajakan login |

Implementasi (A-30): `MainShellView` berisi `IndexedStack` agar state tiap tab terjaga; indeks aktif di `MainShellController.currentIndex` (Rx). Halaman detail dan lainnya dibuka di atas shell (bottom nav tersembunyi).

### 13.2 Peta Rute (terpusat di `app_routes.dart` dan `app_pages.dart`)

| Rute | Halaman | Auth guard |
| --- | --- | --- |
| `/splash` | Splash | Tidak |
| `/onboarding` | Onboarding & Welcome | Tidak |
| `/login`, `/register`, `/forgot-password` | Auth | Tidak (redirect ke home bila sudah login) |
| `/home`, `/categories`, `/deals` | Shell tab | Tidak |
| `/search` | Pencarian | Tidak |
| `/products` | Listing | Tidak |
| `/product-detail` | Detail | Tidak |
| `/wishlist` | Wishlist | **Ya** |
| `/cart` | Cart | Tidak untuk melihat (guest cart lokal, A-31); **Ya** untuk checkout |
| `/checkout` | Checkout | **Ya** |
| `/order-confirmation` | Konfirmasi | **Ya** |
| `/orders`, `/order-detail`, `/tracking` | Pesanan | **Ya** |
| `/profile` | Akun | Tampilan guest berbeda; sub-halaman **Ya** |
| `/edit-profile`, `/addresses`, `/notifications` | Akun | **Ya** |
| `/settings`, `/help` | Pengaturan, Bantuan | Tidak |

**Guard:** `AuthMiddleware` (GetMiddleware) pada rute bertanda *Ya*: tanpa sesi → redirect ke `/login` dengan `returnRoute` + argumen. `GuestOnlyMiddleware` pada `/login` dan `/register`. Navigasi memakai `Get.toNamed`, `Get.offAllNamed` (setelah login, logout, order sukses). Argumen antar halaman dibungkus kelas bertipe, bukan `Map` bebas.

## 14. Technical Architecture

- **Stack:** Flutter (stable terbaru, A-32), Dart null-safe, `get` (GetX), `dio` (HTTP), `flutter_secure_storage` (token), `get_storage` (preferensi non-sensitif), `cached_network_image`, `shimmer`, `flutter_test` + `mocktail` + `integration_test`.
- **Pola:** modular feature-based; di tiap modul: **View → Controller → Repository → Provider/API**; **Model** untuk struktur data.

```mermaid
flowchart LR
  V[View + Widgets] -- Obx / event --> C[GetxController]
  C --> R[Repository]
  R --> P[Provider / Dio client]
  P --> API[(REST API)]
  R --> L[(Cache lokal / secure storage)]
  M[Model] --- R
  M --- C
```

| Lapisan | Tanggung jawab | Dilarang |
| --- | --- | --- |
| View | Komposisi layout; membaca state via `Obx`; meneruskan event | Logika bisnis, panggilan API |
| Widget | Tampilan reusable, stateless | Memanggil repository atau `Get.find` untuk data bisnis |
| Controller | Logika bisnis, state reaktif, orkestrasi | Membangun widget, akses `Dio` langsung |
| Repository | Ambil/simpan data, mapping DTO ke Model, cache | State UI, navigasi |
| Provider | Panggilan HTTP/storage mentah | Logika bisnis |
| Model | Struktur data, `fromJson/toJson`, getter murni (mis. `discountPercent`) | Akses jaringan |

**Prinsip:** Separation of Concerns, SRP, DI terstruktur (Binding), tanpa *overengineering* — v1.0 tidak memakai lapisan use-case terpisah (A-33); kompleksitas ditambah hanya bila controller/repository membesar.

**Lintas-modul:** `AuthService`, `StorageService`, `ApiClient` didaftarkan permanen di `InitialBinding` karena berumur sepanjang aplikasi. `CartController` dan `WishlistController` didaftarkan *permanent* (A-34) karena badge dan ikon hati dibaca banyak halaman — hanya inilah controller global yang diizinkan, beserta alasannya.

### 14.1 Backend: Laravel

Backend REST API dibangun dengan **Laravel** (diputuskan pemilik produk). Bagian ini memetakan kontrak API (bagian 19) ke konvensi Laravel; detail implementasi masuk ke TDD dan Database Design.

| Aspek | Keputusan / Assumption | Dampak pada kontrak |
| --- | --- | --- |
| Versi & runtime | Laravel rilis stabil terbaru dengan PHP yang didukungnya (A-51) | — |
| Database | MySQL (A-52); migration + Eloquent untuk 15 entitas bagian 17; UUID via `HasUuids`; harga integer rupiah | Tipe data bagian 17 berlaku apa adanya |
| Autentikasi | Laravel Sanctum, token Bearer (A-53). Sanctum tidak punya *refresh token* bawaan: `POST /auth/refresh` diimplementasikan sebagai rotasi token kustom (access token berumur pendek + refresh token tersimpan ter-hash). Alternatif: Passport atau JWT — keputusan di TDD | Header `Authorization: Bearer` tetap; flow refresh bagian 8.2 tidak berubah |
| Validasi | `FormRequest`; format 422 bawaan Laravel (`message` + `errors`) diubah lewat exception handler ke format error seragam bagian 19.1 (A-54) | Klien hanya mengenal satu format error |
| Response | `JsonResource` / `ResourceCollection` untuk `Product`, `CartItem`, `Order`, dll.; pembungkus `{data, meta}` | `meta` memakai `page, limit, total, has_more` (dipetakan dari paginator Laravel: `current_page`, `per_page`, `total`, `last_page`) |
| Listing produk | Query scope untuk `q`, `category_id`, `min_price`, `max_price`, `sort`; indeks pada bagian 18; paginasi `paginate()` | Parameter query `/products` sesuai bagian 19.3 |
| Cart & order | `POST /orders` dalam *DB transaction* dengan `lockForUpdate` pada stok; harga dihitung ulang di server; middleware `Idempotency-Key` | Menghasilkan 409 `OUT_OF_STOCK` / `PRICE_CHANGED` bila berubah |
| Mock payment | Endpoint `/payments/mock` hanya aktif di environment non-produksi (A-56) | Dihapus/ditolak di produksi |
| Rate limiting | Middleware `throttle` (mis. login lebih ketat) | Menghasilkan 429 `RATE_LIMITED` |
| File gambar | Laravel Filesystem (disk lokal atau S3-compatible) + URL publik/CDN (A-57) | `images[].url`, `thumbnail_url` |
| Jadwal & antrean | Scheduler untuk membatalkan order `pending_payment` kedaluwarsa (A-58: 24 jam); queue untuk notifikasi (v1.1) | Status `cancelled` otomatis |
| Pengujian backend | Feature test per endpoint (PHPUnit/Pest), termasuk kasus 401/404/409/422 | Selaras dengan skenario bagian 22 |

Batas tanggung jawab: dokumen ini menetapkan **kebutuhan** dan kontrak; struktur kode Laravel (controller/service/repository), skema migrasi final, dan deployment dirinci di TDD dan Database Design.

## 15. Flutter Folder Structure

```text
lib/
├─ main.dart
└─ app/
   ├─ app.dart                     # GetMaterialApp, tema, initialBinding
   ├─ routes/
   │  ├─ app_routes.dart           # konstanta nama rute
   │  ├─ app_pages.dart            # GetPage + binding + middleware
   │  └─ middleware/
   │     ├─ auth_middleware.dart
   │     └─ guest_only_middleware.dart
   ├─ bindings/
   │  └─ initial_binding.dart
   ├─ theme/
   │  ├─ app_colors.dart
   │  ├─ app_text_styles.dart
   │  ├─ app_spacing.dart
   │  └─ app_theme.dart
   ├─ core/
   │  ├─ constants/                # api_constants, storage_keys
   │  ├─ utils/                    # currency_formatter, debouncer, validators
   │  ├─ services/                 # auth_service, storage_service
   │  ├─ network/                  # api_client, interceptors, api_result
   │  └─ exceptions/               # app_exception, error_mapper
   ├─ data/
   │  ├─ models/                   # model bersama (user, address, coupon)
   │  ├─ providers/
   │  └─ repositories/
   ├─ modules/
   │  ├─ splash/  onboarding/  auth/  main_shell/
   │  ├─ home/  product/  category/  deals/
   │  └─ wishlist/  cart/  checkout/  order/  profile/
   └─ shared/
      └─ widgets/                  # app_button, app_text_field, quantity_selector,
                                      # empty_state, error_state, skeleton, section_header
```

Struktur internal tiap modul (contoh `product/`):

```text
product/
├─ bindings/       product_binding.dart, product_detail_binding.dart
├─ controllers/    product_list_controller.dart, product_detail_controller.dart
├─ models/         product_model.dart, product_variant_model.dart, product_filter_model.dart
├─ repositories/   product_repository.dart
├─ views/          product_list_view.dart, product_detail_view.dart
└─ widgets/        product_card.dart, product_grid.dart, product_filter_sheet.dart,
                   product_sort_sheet.dart, product_search_bar.dart,
                   active_filter_chips.dart, product_image_gallery.dart,
                   variant_selector.dart, related_products.dart
```

**Aturan penempatan:** widget yang dipakai ≥ 2 modul dipindah ke `shared/widgets`. `QuantitySelector` ada di `shared/widgets` (dipakai Detail dan Cart). `ProductCard` tetap di `product/widgets` dan diekspor ke modul lain karena terikat `ProductModel` (A-35). Penamaan: file `snake_case`, kelas `PascalCase`, `XxxController`, `XxxBinding`, `XxxRepository`, `AppRoutes.xxx`.

## 16. GetX State Management Strategy

### 16.1 Aturan inti

1. State bisnis = variabel Rx (`.obs`) di `GetxController`.
2. UI reaktif memakai **`Obx`**, dipasang sekecil mungkin (membungkus hanya widget yang berubah) untuk menekan rebuild.
3. `GetBuilder` hanya bila ada alasan teknis tertulis di PR.
4. `setState` dilarang untuk state bisnis; boleh untuk state visual lokal (animasi, focus).
5. Navigasi hanya lewat `Get.toNamed/offNamed/offAllNamed` dan konstanta `AppRoutes`.
6. DI: `Get.lazyPut` di Binding (default); `Get.put(permanent: true)` hanya untuk service dan Cart/Wishlist; dilarang `Get.put` di dalam `build()`.
7. Controller membersihkan sumber daya di `onClose()` (ScrollController, worker, timer).

### 16.2 Pemetaan Obx per fitur

| Fitur | Controller | State Rx | Pembaca Obx |
| --- | --- | --- | --- |
| Quantity produk | `ProductDetailController` / `CartController` | `quantity`, `items[i].qty` | `QuantitySelector` |
| Cart badge | `CartController` | `badgeCount` (turunan `items`) | ikon tab Cart |
| Wishlist | `WishlistController` | `wishlistIds` (RxSet) | ikon hati di semua kartu |
| Total harga | `CartController` | `subtotal`, `discount`, `shipping`, `total` | `CartSummary` |
| Filter produk | `ProductListController` | `selectedCategory`, `priceRange`, `sortBy`, `query` | `ActiveFilterChips`, daftar |
| Loading | semua controller | `isLoading`, `isLoadingMore` | skeleton, footer |
| Status pesanan | `OrderController` | `orders`, `selectedStatusTab`, `trackingEvents` | tab, timeline |
| Auth | `AuthService` | `isLoggedIn`, `user` | profil, guard UI |

### 16.3 Pola penting

- **Status data seragam:** `Rx<ViewState>` (`loading`, `success`, `empty`, `error`) per daftar, sehingga View cukup satu `Obx` untuk memilih skeleton/empty/error/data.
- **Debounce:** `debounce(query, (_) => fetchFirstPage(), time: Duration(milliseconds: 400))`.
- **Cancel request:** `CancelToken` Dio dibatalkan saat parameter berubah; hasil lama diabaikan.
- **Optimistic update:** wishlist/cart memperbarui Rx lebih dulu, memanggil API, rollback dan snackbar bila gagal.
- **Computed total:** getter yang dibaca di `Obx` (atau `ever(items, ...)`); rumus berada di Controller/Model, bukan di widget.
- **Cache dan duplikasi request:** repository menolak request identik yang sedang berjalan (in-flight dedupe) dan memberi cache singkat (TTL, A-14).
- **Error handling:** repository melempar `AppException`; controller menerjemahkannya ke pesan UI; tidak ada `try/catch` di widget.

## 17. Data Models

Konvensi (A-36): PK `id` bertipe UUID (string); uang disimpan sebagai **integer rupiah** (tanpa desimal); waktu ISO-8601 UTC; kolom JSON memakai `snake_case`, model Dart `camelCase`. **PK** primary key · **FK** foreign key · **R** required · **N** nullable.

### 17.1 User

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `u_01` |
| name | string(100) |  | R | Yann |
| email | string(150), unik |  | R | yann@mail.com |
| password\_hash | string |  | R (server saja) | — |
| phone | string(20) |  | N | 0812xxxx |
| avatar\_url | string |  | N | https://… |
| created\_at / updated\_at | datetime |  | R | 2026-11-25T08:00:00Z |

Relasi: 1–N Address, 1–1 Cart, 1–N Wishlist, 1–N Order, 1–N Review.

### 17.2 Category

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `c_01` |
| name | string(80) |  | R | Elektronik |
| slug | string, unik |  | R | elektronik |
| icon\_url | string |  | N | https://… |
| parent\_id | uuid | FK→Category | N | null (A-37: 1 level di v1.0) |

### 17.3 Product

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `p_01` |
| category\_id | uuid | FK→Category | R | `c_01` |
| name | string(200) |  | R | Sony WH-1000XM5 |
| description | text |  | R | … |
| price | int (Rp) |  | R | 6500000 |
| discount\_price | int (Rp) |  | N | 5200000 |
| discount\_percent | int |  | N (turunan) | 20 |
| stock | int ≥ 0 |  | R | 12 |
| rating\_avg | decimal(2,1) |  | R | 4.7 |
| review\_count | int |  | R | 1285 |
| thumbnail\_url | string |  | R | https://… |
| is\_featured | bool |  | R | true |
| created\_at | datetime |  | R | … |

Aturan: `discount_price < price`; `discount_percent` dihitung server dan juga ditampilkan klien dari harga yang sama (satu sumber kebenaran: server).

### 17.4 ProductImage

| Atribut | Tipe | Key | R/N |
| --- | --- | --- | --- |
| id | uuid | PK | R |
| product\_id | uuid | FK→Product | R |
| url | string |  | R |
| sort\_order | int |  | R |

### 17.5 ProductVariant

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `v_01` |
| product\_id | uuid | FK→Product | R | `p_01` |
| name | string |  | R | Hitam / 256GB |
| sku | string, unik |  | R | SONY-XM5-BLK |
| price\_override | int |  | N | null |
| stock | int |  | R | 5 |

### 17.6 Cart & CartItem

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| **Cart** id | uuid | PK | R | `cart_01` |
| Cart.user\_id | uuid, unik | FK→User | R | `u_01` |
| **CartItem** id | uuid | PK | R | `ci_01` |
| CartItem.cart\_id | uuid | FK→Cart | R | `cart_01` |
| CartItem.product\_id | uuid | FK→Product | R | `p_01` |
| CartItem.variant\_id | uuid | FK→ProductVariant | N | `v_01` |
| CartItem.quantity | int ≥ 1 |  | R | 2 |
| CartItem.is\_selected | bool |  | R | true (A-38: disimpan agar sinkron antar perangkat) |

Unik: (`cart_id`, `product_id`, `variant_id`).

### 17.7 Wishlist

| Atribut | Tipe | Key | R/N |
| --- | --- | --- | --- |
| id | uuid | PK | R |
| user\_id | uuid | FK→User | R |
| product\_id | uuid | FK→Product | R |
| created\_at | datetime |  | R |

Unik: (`user_id`, `product_id`).

### 17.8 Address

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `a_01` |
| user\_id | uuid | FK→User | R | `u_01` |
| label | string(30) |  | R | Rumah |
| recipient\_name | string(100) |  | R | Ali Nawaz |
| phone | string(20) |  | R | 0812xxxx |
| province / city / district | string |  | R | Jawa Timur / Malang / Lowokwaru |
| postal\_code | string(10) |  | R | 65141 |
| street | text |  | R | Jl. … No. 1 |
| is\_default | bool |  | R | true |

### 17.9 Order & OrderItem

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| **Order** id | uuid | PK | R | `o_01` |
| Order.order\_number | string, unik |  | R | ORN-20261125-0001 |
| Order.user\_id | uuid | FK→User | R | `u_01` |
| Order.address\_snapshot | json |  | R | salinan alamat saat pesan |
| Order.coupon\_id | uuid | FK→Coupon | N | null |
| Order.subtotal / discount\_total / shipping\_cost / total | int (Rp) |  | R | 6500000 / 1300000 / 0 / 5200000 |
| Order.status | enum |  | R | `pending_payment` |
| Order.created\_at | datetime |  | R | … |
| **OrderItem** id | uuid | PK | R | `oi_01` |
| OrderItem.order\_id | uuid | FK→Order | R | `o_01` |
| OrderItem.product\_id | uuid | FK→Product | R | `p_01` |
| OrderItem.variant\_id | uuid | FK→ProductVariant | N | null |
| OrderItem.name\_snapshot / unit\_price / quantity | string / int / int |  | R | Sony WH-1000XM5 / 5200000 / 1 |

Nilai `status`: `pending_payment`, `processing`, `shipped`, `delivered`, `cancelled`. Harga dan nama pada OrderItem adalah *snapshot* agar riwayat tidak berubah saat katalog berubah.

### 17.10 Payment

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `pay_01` |
| order\_id | uuid, unik | FK→Order | R | `o_01` |
| method | enum (`card`, `bank_transfer`, `ewallet`, `cod`) |  | R | `ewallet` |
| status | enum (`pending`, `paid`, `failed`, `refunded`) |  | R | `paid` |
| amount | int (Rp) |  | R | 5200000 |
| provider\_ref | string |  | N | MOCK-8812 |
| paid\_at | datetime |  | N | … |

### 17.11 Shipment

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `sh_01` |
| order\_id | uuid, unik | FK→Order | R | `o_01` |
| courier | string |  | R | Reguler |
| tracking\_number | string |  | N | RES123456 |
| estimated\_arrival | date |  | N | 2026-12-01 |
| events | json array `{status, description, occurred_at}` (A-39: tabel `shipment_event` bila perlu query) |  | R | lihat bagian 19 |

### 17.12 Review

| Atribut | Tipe | Key | R/N |
| --- | --- | --- | --- |
| id | uuid | PK | R |
| product\_id | uuid | FK→Product | R |
| user\_id | uuid | FK→User | R |
| rating | int 1–5 |  | R |
| comment | text |  | N |
| created\_at | datetime |  | R |

### 17.13 Coupon

| Atribut | Tipe | Key | R/N | Contoh |
| --- | --- | --- | --- | --- |
| id | uuid | PK | R | `cp_01` |
| code | string, unik |  | R | HEMAT10 |
| type | enum (`percent`, `fixed`) |  | R | `percent` |
| value | int |  | R | 10 |
| max\_discount | int (Rp) |  | N | 50000 |
| min\_purchase | int (Rp) |  | N | 100000 |
| valid\_from / valid\_until | datetime |  | R | … |
| usage\_limit | int |  | N | 1000 |

### 17.14 Contoh JSON (Product)

```json
{
  "id": "p_01",
  "name": "Sony WH-1000XM5",
  "category": { "id": "c_01", "name": "Elektronik" },
  "price": 6500000,
  "discount_price": 5200000,
  "discount_percent": 20,
  "stock": 12,
  "stock_status": "in_stock",
  "rating_avg": 4.7,
  "review_count": 1285,
  "thumbnail_url": "https://cdn.example.com/p_01.jpg",
  "images": [{ "id": "img_1", "url": "https://cdn.example.com/p_01_1.jpg" }],
  "variants": [{ "id": "v_01", "name": "Hitam", "stock": 5, "price": 5200000 }],
  "is_wishlisted": false
}
```

## 18. ERD Database

```mermaid
erDiagram
  USER ||--o{ ADDRESS : has
  USER ||--|| CART : owns
  USER ||--o{ WISHLIST : saves
  USER ||--o{ ORDER : places
  USER ||--o{ REVIEW : writes
  CATEGORY ||--o{ PRODUCT : contains
  CATEGORY ||--o{ CATEGORY : parent_of
  PRODUCT ||--o{ PRODUCT_IMAGE : has
  PRODUCT ||--o{ PRODUCT_VARIANT : has
  PRODUCT ||--o{ REVIEW : receives
  PRODUCT ||--o{ WISHLIST : in
  CART ||--o{ CART_ITEM : contains
  PRODUCT ||--o{ CART_ITEM : in
  PRODUCT_VARIANT |o--o{ CART_ITEM : selected_as
  ORDER ||--o{ ORDER_ITEM : contains
  PRODUCT ||--o{ ORDER_ITEM : snapshot_of
  ORDER ||--|| PAYMENT : paid_by
  ORDER ||--|| SHIPMENT : shipped_by
  COUPON |o--o{ ORDER : applied_to
  USER {
    uuid id PK
    string email
    string name
  }
  PRODUCT {
    uuid id PK
    uuid category_id FK
    int price
    int discount_price
    int stock
  }
  ORDER {
    uuid id PK
    uuid user_id FK
    uuid coupon_id FK
    string status
    int total
  }
```

Indeks yang disarankan (A-40): `product(category_id, created_at)`, `product(price)`, `product(rating_avg)`, indeks teks pada `product.name`, `wishlist(user_id, product_id)` unik, `order(user_id, created_at)`.

## 19. API Contract

**Status backend (A-41):** kontrak di bawah adalah *kebutuhan* sisi aplikasi. Backend memakai Laravel (lihat 14.1), namun tidak diasumsikan semua endpoint sudah dibangun; tiap endpoint diberi status **Perlu dibangun** atau **Opsional/ditunda**. Sambil menunggu backend, repository dapat memakai *mock provider* dengan JSON yang sama (diganti lewat binding, tanpa mengubah controller).

### 19.1 Konvensi umum

- Base URL `https://api.orenji.example/api` (A-42), JSON, `Content-Type: application/json`, versi lewat prefix bila perlu.
- Auth: header `Authorization: Bearer <access_token>`; kolom **Auth** pada tabel: **Publik** / **Wajib**.
- Sukses: `{ "data": ..., "meta": { ... } }`. Daftar berpaginasi: `meta = { "page": 1, "limit": 20, "total": 134, "has_more": true }`.
- Error seragam:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Data tidak valid",
    "fields": { "email": ["Format email tidak valid"] }
  }
}
```

| HTTP | Arti | `error.code` contoh |
| --- | --- | --- |
| 400 | Request salah | `BAD_REQUEST` |
| 401 | Tidak terautentikasi/token kedaluwarsa | `UNAUTHENTICATED`, `TOKEN_EXPIRED` |
| 403 | Tidak berhak | `FORBIDDEN` |
| 404 | Tidak ditemukan | `NOT_FOUND` |
| 409 | Konflik (stok, duplikat) | `OUT_OF_STOCK`, `ALREADY_EXISTS` |
| 422 | Validasi gagal | `VALIDATION_ERROR` |
| 429 | Terlalu banyak request | `RATE_LIMITED` |
| 500 | Kesalahan server | `INTERNAL_ERROR` |

### 19.2 Authentication

| Method | Endpoint | Auth | Request body | Response (sukses) | Status |
| --- | --- | --- | --- | --- | --- |
| POST | `/auth/register` | Publik | `{name, email, password, password_confirmation}` | `{data:{user, access_token, refresh_token}}` | 201; 422, 409 (email ada) |
| POST | `/auth/login` | Publik | `{email, password}` | `{data:{user, access_token, refresh_token}}` | 200; 401, 422 |
| POST | `/auth/refresh` | Publik | `{refresh_token}` | `{data:{access_token, refresh_token}}` | 200; 401 |
| POST | `/auth/logout` | Wajib | `{refresh_token}` | `{data:{message}}` | 200 |
| POST | `/auth/forgot-password` | Publik | `{email}` | `{data:{message}}` (selalu sama) | 200 |
| GET | `/auth/profile` | Wajib | — | `{data:User}` | 200; 401 |
| PUT | `/auth/profile` | Wajib | `{name, phone, avatar_url?}` | `{data:User}` | 200; 422 |

### 19.3 Home, Products, Categories

| Method | Endpoint | Auth | Query / body | Response | Status |
| --- | --- | --- | --- | --- | --- |
| GET | `/home` (opsional, A-09) | Publik | — | `{data:{banners, flash_sale, categories, recommended, best_selling, new_arrivals}}` | 200 |
| GET | `/products` | Publik | `page, limit, q, category_id, min_price, max_price, sort (price_asc\|price_desc\|rating\|newest), only_discount, in_stock` | `{data:[Product], meta}` | 200; 400 |
| GET | `/products/search` | Publik | `q, page, limit` (alias `/products?q=`) | `{data:[Product], meta}` | 200 |
| GET | `/products/featured` | Publik | `type (recommended\|best_selling\|new)`, `limit` | `{data:[Product]}` | 200 |
| GET | `/products/{id}` | Publik | — | `{data:ProductDetail}` (images, variants, is\_wishlisted bila login) | 200; 404 |
| GET | `/products/{id}/related` | Publik | `limit` | `{data:[Product]}` | 200; 404 |
| GET | `/categories` | Publik | — | `{data:[Category]}` | 200 |
| GET | `/categories/{id}/products` | Publik | sama dengan `/products` | `{data:[Product], meta}` | 200; 404 |
| GET | `/vouchers` (opsional) | Publik | — | `{data:[Coupon]}` | 200 |

### 19.4 Wishlist

| Method | Endpoint | Auth | Request body | Response | Status |
| --- | --- | --- | --- | --- | --- |
| GET | `/wishlist` | Wajib | `?page&limit` | `{data:[Product], meta}` | 200; 401 |
| POST | `/wishlist` | Wajib | `{product_id}` | `{data:{product_id}}` | 201; 404; 409 (sudah ada, diperlakukan sukses oleh klien) |
| DELETE | `/wishlist/{product_id}` | Wajib | — | `{data:{product_id}}` | 200; 404 |

Catatan: kontrak master prompt memakai `DELETE /api/wishlist/{id}`; di sini `{id}` didefinisikan sebagai `product_id` agar klien tidak perlu menyimpan id baris wishlist (A-43).

### 19.5 Cart

| Method | Endpoint | Auth | Request body | Response | Status |
| --- | --- | --- | --- | --- | --- |
| GET | `/cart` | Wajib | — | `{data:{items:[CartItem], summary:{subtotal, discount_total, shipping_estimate, total}}}` | 200 |
| POST | `/cart/items` | Wajib | `{product_id, variant_id?, quantity}` | `{data:CartItem}` (menggabungkan item sama) | 201; 404; 409 `OUT_OF_STOCK`; 422 |
| PATCH | `/cart/items/{id}` | Wajib | `{quantity?, is_selected?}` | `{data:CartItem}` | 200; 404; 409; 422 |
| DELETE | `/cart/items/{id}` | Wajib | — | `{data:{id}}` | 200; 404 |
| POST | `/cart/merge` (A-44) | Wajib | `{items:[{product_id, variant_id?, quantity}]}` | `{data:{items, summary}}` (gabung cart guest setelah login) | 200 |

### 19.6 Checkout, Orders, Payment

| Method | Endpoint | Auth | Request body | Response | Status |
| --- | --- | --- | --- | --- | --- |
| GET | `/addresses` | Wajib | — | `{data:[Address]}` | 200 |
| POST | `/addresses` | Wajib | Address tanpa id | `{data:Address}` | 201; 422 |
| PUT | `/addresses/{id}` | Wajib | Address | `{data:Address}` | 200; 404; 422 |
| DELETE | `/addresses/{id}` | Wajib | — | `{data:{id}}` | 200; 404 |
| GET | `/shipping/options` | Wajib | `address_id, item_ids` (A-18) | `{data:[{code, name, cost, eta_days}]}` | 200 |
| POST | `/coupons/validate` | Wajib | `{code, subtotal}` | `{data:{coupon, discount}}` | 200; 404; 422 (`COUPON_EXPIRED`, `MIN_PURCHASE_NOT_MET`) |
| POST | `/orders` | Wajib | `{address_id, shipping_code, payment_method, coupon_code?, items:[{cart_item_id}] \| buy_now:{product_id, variant_id?, quantity}}`; header `Idempotency-Key` | `{data:Order}` status `pending_payment` | 201; 409 `PRICE_CHANGED`/`OUT_OF_STOCK` (+ rincian perubahan); 422 |
| POST | `/payments/mock` | Wajib | `{order_id, result: success\|failed}` | `{data:Payment}`; order → `processing` bila sukses | 200; 404; 409 |
| GET | `/orders` | Wajib | `status?, page, limit` | `{data:[OrderSummary], meta}` | 200 |
| GET | `/orders/{id}` | Wajib | — | `{data:OrderDetail}` (items, address, payment, shipment) | 200; 404; 403 |
| POST | `/orders/{id}/cancel` | Wajib | `{reason?}` | `{data:Order}` status `cancelled` | 200; 409 (sudah dikirim) |
| GET | `/orders/{id}/tracking` | Wajib | — | `{data:{status, estimated_arrival, tracking_number, events:[{status, description, occurred_at}]}}` | 200; 404 |

Contoh `POST /orders` (201):

```json
{
  "data": {
    "id": "o_01",
    "order_number": "ORN-20261125-0001",
    "status": "pending_payment",
    "subtotal": 6500000,
    "discount_total": 1300000,
    "shipping_cost": 0,
    "total": 5200000,
    "items": [{ "product_id": "p_01", "name": "Sony WH-1000XM5", "unit_price": 5200000, "quantity": 1 }]
  }
}
```

### 19.7 Notifikasi & lainnya

| Method | Endpoint | Auth | Status | Catatan |
| --- | --- | --- | --- | --- |
| GET | `/notifications` | Wajib | Opsional v1.0 | Daftar + penanda dibaca; push (FCM) ditunda ke v1.1 |
| PATCH | `/notifications/{id}/read` | Wajib | Opsional v1.0 |  |
| GET | `/products/{id}/reviews` | Publik | Opsional v1.0 | Hanya baca (A-11) |

### 19.8 Kebutuhan API vs implementasi backend

| Kelompok | Kebutuhan klien | Status backend (A-41) |
| --- | --- | --- |
| Auth, Products, Categories | Wajib untuk MVP | Perlu dibangun (atau mock provider sementara) |
| Wishlist, Cart, Addresses | Wajib | Perlu dibangun |
| Orders, Payment mock, Tracking | Wajib | Perlu dibangun; pembayaran nyata di luar scope |
| Shipping options, Coupons | Wajib untuk checkout lengkap | Perlu dibangun; tarif dapat flat sementara |
| Notifications, Reviews, Home agregat | Nilai tambah | Opsional |

**Aturan server (wajib):** harga, diskon, stok, dan total **selalu dihitung ulang di server** saat `POST /orders`; nilai dari klien hanya untuk tampilan.

## 20. Non-Functional Requirements

| ID | Kategori | Requirement | Ukuran (A-45: target awal) |
| --- | --- | --- | --- |
| NFR-P1 | Performance | Lazy loading daftar produk (`ListView/GridView.builder`), pagination 20 item | Tidak ada daftar yang dirender penuh sekaligus |
| NFR-P2 | Performance | Image caching (`cached_network_image`), ukuran thumbnail sesuai kebutuhan, placeholder | Gambar kedua kali muncul < 100 ms |
| NFR-P3 | Performance | Optimasi rebuild: `Obx` kecil, `const` widget, `Key` pada item daftar | Scroll ≥ 55 fps di perangkat menengah |
| NFR-P4 | Performance | Hindari request berulang: debounce, cancel token, in-flight dedupe, cache TTL | Satu request aktif per parameter unik |
| NFR-P5 | Performance | Waktu muat | Cold start ≤ 3 dtk; listing halaman 1 ≤ 2 dtk (4G) |
| NFR-M1 | Maintainability | Arsitektur modular, widget reusable, tanpa file monolit | Tidak ada file view > \~300 baris (A-46) |
| NFR-M2 | Maintainability | Pemisahan UI/Controller/Repository/Model; konvensi penamaan konsisten | Diperiksa lewat code review + `flutter analyze` bersih |
| NFR-M3 | Maintainability | Tanpa duplikasi widget/logika | Komponen yang dipakai ≥ 2 tempat berada di satu file |
| NFR-S1 | Security | Autentikasi berbasis token; token di `flutter_secure_storage` | Tidak ada token di log atau storage biasa |
| NFR-S2 | Security | Validasi input di klien **dan** server; HTTPS saja | TLS wajib; tanpa `http://` di build rilis |
| NFR-S3 | Security | Session: refresh sekali, logout membersihkan data sensitif | Lihat 8.2 |
| NFR-S4 | Security | Harga dan stok divalidasi di backend; `Idempotency-Key` pada pembuatan order | Klien tidak pernah menjadi sumber harga final |
| NFR-S5 | Security | Tidak menyimpan data kartu asli (mock only); *obfuscation* build rilis | — |
| NFR-U1 | Usability | Navigasi intuitif; bottom nav di jangkauan ibu jari | Maks 3 ketukan dari home ke checkout |
| NFR-U2 | Usability | Responsif: 320–430 dp (ponsel), grid adaptif untuk tablet (A-47) | Tanpa overflow pada 320 dp |
| NFR-U3 | Usability | Feedback tiap aksi: snackbar, spinner tombol, state sukses/gagal | Semua aksi mutasi punya umpan balik |
| NFR-U4 | Usability | Aksesibilitas: area sentuh ≥ 48 dp, kontras ≥ 4.5:1, label semantik, text scale 1.3× | Diperiksa manual per rilis |
| NFR-R1 | Reliability | Timeout 15 dtk, retry otomatis maks 2× untuk GET idempoten | Tidak ada spinner tak berujung |
| NFR-C1 | Compatibility | Android 8.0+ (API 26), iOS 13+ (A-48) | — |

## 21. Error & Empty State Handling

### 21.1 Kategori error dan penanganan

| Situasi | Perilaku UI | Kode / sumber |
| --- | --- | --- |
| Tanpa koneksi / timeout | Banner atau layar error "Tidak ada koneksi" + *Coba lagi*; data cache tetap tampil bila ada | `AppException.network` |
| 401 token kedaluwarsa | Refresh senyap; gagal → logout + ke login dengan `returnRoute` | `UNAUTHENTICATED` |
| 404 produk/pesanan | Layar "Tidak ditemukan" + kembali | `NOT_FOUND` |
| 409 stok habis | Dialog: item bermasalah + pilihan sesuaikan/hapus | `OUT_OF_STOCK` |
| 409 harga berubah | Dialog ringkasan perubahan; pengguna konfirmasi sebelum lanjut | `PRICE_CHANGED` |
| 422 validasi | Pesan per-field di bawah input | `VALIDATION_ERROR` |
| 429 / 5xx | Pesan umum "Terjadi kesalahan, coba lagi" + *Coba lagi* | `RATE_LIMITED`, `INTERNAL_ERROR` |
| Gagal pembayaran mock | Layar gagal; *Coba lagi* atau *Ganti metode*; order tetap `pending_payment` | `PAYMENT_FAILED` |

Prinsip: pesan memakai bahasa manusia; kode teknis hanya di log; satu `ErrorMapper` di `core/exceptions` menerjemahkan `AppException` ke pesan UI sehingga konsisten di semua modul.

### 21.2 Empty state per layar

| Layar | Judul (contoh) | CTA |
| --- | --- | --- |
| Listing / search | Produk tidak ditemukan | Reset filter |
| Wishlist | Belum ada favorit | Jelajahi produk |
| Cart | Keranjang kosong | Mulai belanja |
| Orders (per tab) | Belum ada pesanan | Belanja sekarang |
| Notifications | Belum ada notifikasi | — |
| Addresses | Belum ada alamat | Tambah alamat |
| Kategori kosong | Belum ada produk di kategori ini | Lihat kategori lain |

### 21.3 Loading state

Muat awal → skeleton; aksi tombol → spinner di tombol; load-more → indikator kecil di dasar; *pull-to-refresh* → indikator bawaan. Tidak memakai dialog loading layar penuh kecuali submit order.

## 22. Testing Strategy

Alat: `flutter_test`, `mocktail` (mock repository), `GetX` pola `Get.testMode = true`, `integration_test`. Repository diuji dengan *fake provider*; controller diuji tanpa UI.

### 22.1 Unit Testing (controller, repository, model, util)

| Area | Skenario inti |
| --- | --- |
| Authentication | Validator email/password; login sukses menyimpan token; login gagal 401 menampilkan error; refresh token berhasil/gagal; logout membersihkan state |
| Product listing | Muat halaman 1; `loadMore` menambah item dan menghentikan saat `hasMore=false`; perubahan filter mereset `page`; error tidak menghapus item yang ada |
| Product search | Debounce 400 ms hanya memicu satu request; query kosong → daftar penuh; request lama dibatalkan |
| Product filtering | Kategori, rentang harga (min > max ditolak), kombinasi dengan sort; reset filter |
| Product detail | Pemilihan varian mengubah harga/stok; quantity dibatasi stok; recently viewed tercatat |
| Wishlist | Toggle menambah/menghapus; rollback saat API gagal; ID tersinkron di semua pembaca |
| Add to cart | Item baru, item sama digabung, stok tidak cukup ditolak |
| Update quantity | Tambah/kurang; qty 1 dikurang menawarkan hapus; total terhitung ulang |
| Remove cart item | Item hilang, badge turun, total turun |
| Total price calculation | Subtotal, diskon, voucher (percent + max\_discount, fixed, min\_purchase), ongkir gratis di ambang, hanya item tercentang; pembulatan integer |
| Checkout | Tidak bisa lanjut tanpa alamat/kurir/metode; voucher tidak valid; total sama dengan hasil kalkulasi; submit ganda ditolak |
| Order tracking | Pemetaan status → langkah timeline; pembatalan hanya pending/processing |
| Model | `fromJson/toJson`, `discountPercent`, `stockStatus` |

### 22.2 Widget Testing

| Widget / layar | Skenario |
| --- | --- |
| `ProductCard` | Menampilkan semua atribut; badge diskon hanya bila ada; stok habis menonaktifkan tombol; tap hati/tombol memanggil callback |
| `ProductGrid` / listing view | Skeleton → data; empty; error + retry; footer load-more |
| `ProductFilter` / sort sheet | Terapkan dan reset; chip aktif muncul |
| `QuantitySelector` | Batas min/max; callback |
| `CartItemTile` / `CartSummary` | Perubahan qty memperbarui total lewat `Obx` |
| Form login/register | Pesan validasi per-field; tombol loading |
| Checkout stepper | Langkah maju/mundur; validasi per langkah |
| Order timeline | Tahap tercapai terisi, tahap berikut abu-abu |

### 22.3 Integration Testing (alur penuh, backend mock)

| Alur | Langkah |
| --- | --- |
| Guest → beli | Splash → onboarding → guest → cari → filter → detail → Add to Cart → diminta login → login → kembali ke aksi |
| Belanja lengkap | Home → detail → wishlist → cart (ubah qty) → checkout → mock payment → order confirmation → orders → tracking |
| Kegagalan | Stok berubah saat checkout; pembayaran gagal; sesi kedaluwarsa di tengah checkout |
| Persistensi | Tutup/buka aplikasi → auto-login; logout → data bersih |

## 23. Development Roadmap

Durasi bersifat estimasi (A-49: 1 tim kecil 2–3 developer Flutter; sprint 1 minggu) dan perlu divalidasi.

```mermaid
flowchart LR
  P1[P1 Foundation] --> P2[P2 Product Discovery]
  P2 --> P3[P3 Shopping]
  P3 --> P4[P4 Transaction]
  P4 --> P5[P5 Order Management]
  P1 --> P6[P6 Account & Auth]
  P6 --> P3
  P5 --> P7[P7 Optimization]
  P6 --> P7
```

Catatan urutan: master prompt menempatkan Authentication di Phase 6, tetapi guard rute (Phase 3–5) membutuhkannya. Rekomendasi (A-50): kerjakan **auth inti (login/register/session/guard)** paralel di akhir Phase 2, sedangkan Profile/Settings tetap di Phase 6.

### Phase 1 — Foundation (≈ 1 minggu)

- **Deliverables:** setup proyek, struktur folder, tema (`app_colors`, `app_text_styles`, `app_theme`), routing terpusat, `InitialBinding`, `ApiClient` + interceptor, `ErrorMapper`, widget dasar `shared/widgets`, CI (`flutter analyze` + test).
- **Dependencies:** keputusan Assumption A-01, A-29, A-32, A-42.
- **Acceptance criteria:** aplikasi berjalan ke splash → home kosong lewat rute bernama; `flutter analyze` tanpa peringatan; tema diterapkan; satu endpoint mock terpanggil lewat repository.

### Phase 2 — Product Discovery (≈ 2–3 minggu) — *prioritas utama*

- **Deliverables:** Home, Categories, **Product Listing lengkap** (search, filter, sort, pagination, grid/list, state), Product Detail, Search, Recently Viewed; auth inti + guard.
- **Dependencies:** Phase 1; endpoint products/categories (atau mock).
- **Acceptance criteria:** AC 8.3–8.6 lolos; `ProductCard` dipakai di ≥ 3 layar tanpa duplikasi; test unit listing/search/filter lulus; skeleton/empty/error terlihat.

### Phase 3 — Shopping (≈ 1–2 minggu)

- **Deliverables:** Wishlist, Cart, quantity, kalkulasi harga reaktif, badge cart, cart guest + merge.
- **Dependencies:** Phase 2 (auth guard, ProductCard); endpoint wishlist/cart.
- **Acceptance criteria:** AC 8.7–8.8; total berubah seketika; badge akurat; test total harga lulus.

### Phase 4 — Transaction (≈ 2 minggu)

- **Deliverables:** Checkout 3 langkah, manajemen alamat, pilihan kurir, voucher, mock payment, Order Confirmation.
- **Dependencies:** Phase 3; endpoint addresses/shipping/coupons/orders/payments.
- **Acceptance criteria:** AC 8.9; order terbentuk dengan status `pending_payment` → `processing` setelah mock sukses; error stok/harga ditangani.

### Phase 5 — Order Management (≈ 1–2 minggu)

- **Deliverables:** Order history (tab status), Order Detail, Tracking timeline, pembatalan, polling status.
- **Dependencies:** Phase 4.
- **Acceptance criteria:** AC 8.10; timeline sesuai status; pembatalan hanya pada status yang diizinkan.

### Phase 6 — Account (≈ 1 minggu)

- **Deliverables:** Profile, Edit Profile, Address management (lengkap), Notifications (dasar), Settings, Help, Logout, forgot password, onboarding/welcome final.
- **Dependencies:** Phase 2 (auth inti).
- **Acceptance criteria:** AC 8.1, 8.2, 8.11.

### Phase 7 — Optimization (≈ 2 minggu)

- **Deliverables:** test unit/widget/integration sesuai bagian 22, profiling performa, perbaikan rebuild, penanganan error menyeluruh, polesan UI, aksesibilitas, build rilis (obfuscation, signing).
- **Dependencies:** Phase 5 dan 6.
- **Acceptance criteria:** target NFR bagian 20 tercapai; cakupan unit test logika bisnis ≥ 70%; tidak ada bug severity tinggi terbuka; checklist rilis lengkap.

## 24. Acceptance Criteria

### 24.1 Kriteria tingkat produk (Definition of Done v1.0)

- [ ] Seluruh fitur P0 pada bagian 7 berfungsi di Android dan iOS.
- [ ] Semua AC per fitur pada bagian 8 lolos pengujian.
- [ ] Alur 14 langkah pada bagian 10.1 dapat diselesaikan end-to-end dengan data mock/backend.
- [ ] Product Listing memenuhi 8 AC pada 8.4 dan dipakai ulang di Home, Category, Deals, Search, Wishlist, Related.
- [ ] Aturan pengembangan wajib (bagian 24.2) terpenuhi dan diperiksa di code review.
- [ ] Tidak ada setState untuk state bisnis; state reaktif memakai Obx.
- [ ] Seluruh state loading/empty/error terimplementasi pada layar data.
- [ ] Target NFR tercapai; `flutter analyze` bersih; test lulus di CI.

### 24.2 Aturan pengembangan wajib (Strict Development Rules)

Ditetapkan sebagai standar yang harus dipenuhi setiap pull request:

1. Dilarang membuat satu file yang menampung seluruh halaman dan widget.
2. Setiap widget reusable memiliki file terpisah.
3. File parent hanya mengatur komposisi dan layout.
4. Controller terpisah dari UI.
5. Repository terpisah dari Controller.
6. Model hanya bertanggung jawab atas struktur data.
7. GetX adalah state management utama.
8. Prioritaskan Obx untuk UI reaktif.
9. Hindari setState untuk business state.
10. Hindari duplikasi widget dan business logic.
11. Dependency injection terstruktur lewat Binding.
12. Hindari controller global tanpa alasan (pengecualian terdaftar: Cart, Wishlist, service — bagian 14).
13. Semua routing terpusat di `app_routes.dart` dan `app_pages.dart`.
14. Naming convention konsisten (bagian 15).
15. Setiap module independen dan mudah dikembangkan (tanpa import silang antar `views`/`controllers` modul).
16. Jangan membuat kode lebih kompleks dari kebutuhan.
17. Hindari overengineering.
18. Setiap fitur memiliki acceptance criteria (bagian 8) dan pengujian terkait.

### 24.3 Checklist PR (ringkas)

- [ ] Tidak ada logika bisnis di widget/view; tidak ada pemanggilan API di controller langsung.
- [ ] Widget baru berada di file sendiri dan tidak menduplikasi komponen yang ada.
- [ ] Rute baru terdaftar terpusat; guard ditetapkan.
- [ ] State loading/empty/error ada; `Obx` sekecil mungkin; `onClose()` membersihkan resource.
- [ ] Test unit/widget relevan ditambahkan.

## 25. Potential Risks & Mitigation

| ID | Risiko | Dampak | Kemungkinan | Mitigasi |
| --- | --- | --- | --- | --- |
| R1 | Backend belum siap saat UI dikembangkan | Tinggi | Tinggi | Mock provider dengan kontrak JSON bagian 19; swap via Binding; kontrak dibekukan lebih awal |
| R2 | Kontrak API berubah di tengah jalan | Sedang | Sedang | Versi kontrak, DTO terpisah dari Model, contract test |
| R3 | Performa listing menurun (gambar besar, rebuild berlebih) | Tinggi | Sedang | Pagination, thumbnail terukuran, cache gambar, `Obx` granular, profiling di Phase 7 |
| R4 | Penyalahgunaan GetX: controller global, `Get.find` di widget, memory leak | Sedang | Sedang | Aturan 16.1, review PR, `onClose()`, hanya Cart/Wishlist permanen |
| R5 | Inkonsistensi harga/stok klien vs server | Tinggi | Sedang | Server menghitung ulang; dialog `PRICE_CHANGED`/`OUT_OF_STOCK`; cart menyegarkan data saat dibuka |
| R6 | Race condition cart/wishlist (update optimistic) | Sedang | Sedang | Antrian update per item, rollback, `PATCH` idempoten |
| R7 | Kebocoran token / sesi tidak aman | Tinggi | Rendah | Secure storage, HTTPS, tanpa log token, refresh terbatas |
| R8 | Scope creep (review, chat, payment nyata) | Sedang | Tinggi | Batas jelas bagian 6; fitur baru lewat change request |
| R9 | Kemiripan visual berlebihan dengan referensi merek | Sedang | Sedang | Identitas Orenji sendiri (nama, logo, palet, ikon, copy); review desain sebelum rilis |
| R10 | Estimasi waktu terlalu optimis | Sedang | Sedang | Buffer 20% dan prioritas P0/P1; Phase 7 tidak dipotong |
| R11 | Perbedaan perilaku Android vs iOS (keyboard, safe area, izin) | Rendah | Sedang | Uji di kedua platform tiap phase; gunakan `SafeArea` |
| R12 | Data seed/katalog tidak realistis untuk uji | Rendah | Sedang | Dataset contoh ≥ 100 produk, termasuk kasus stok habis, tanpa diskon, banyak varian |

### Daftar Assumption yang perlu dikonfirmasi

Paling berdampak (sisanya tertera inline sebagai A-xx): **A-01** nama produk Orenji · **A-03** pembayaran mock saja · **A-04** toko tunggal (bukan marketplace) · **A-07** guest browsing aktif · **A-08** tanpa verifikasi email di v1.0 · **A-15/A-16** rumus diskon dan ambang gratis ongkir Rp 250.000 · **A-17** daftar metode bayar · **A-31** cart guest bersifat lokal lalu digabung · **A-41** status pengerjaan backend Laravel · **A-49** ukuran tim dan durasi.

**Langkah berikutnya:** setelah asumsi dikonfirmasi → Technical Design Document → Database Design → API Contract final → UI Implementation → Integration → Testing.
