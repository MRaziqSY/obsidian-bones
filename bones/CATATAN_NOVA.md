# Catatan temuan dari Project Nova

24 Desember 2026. Hanya catatan untuk dibaca pemilik saat memperbaiki kerangka ini. Tidak mengubah aturan, skrip atau versi.

1. **Lihat sebelum memasang.** Gerak yang ditulis sebagai rumus dan tidak pernah dilihat pembuatnya terasa kaku. Tulis pose dan waktu, gambar beberapa bingkai di luar mesin gim, perbaiki, baru pasang.
2. **Satu contoh dinilai pemilik untuk hal rasa.** Peninjau AI meluluskan empat animasi, tetapi pemilik tidak menyukainya.
3. **Satu rumus untuk satu keluarga aset.** Bentuk dasar, palet dan satu ciri khas menghasilkan banyak aset murah. Terbukti untuk makhluk, dicoba untuk telur.
4. **Bunyi butuh telinga.** Volume yang terukur bukan bukti bunyi itu enak. Musik dari not dan alat musik rekaman mudah diulang tanpa celah dan mudah diubah.
5. **Token habis oleh bacaan ulang.** Beri AI penilai berkas kecil dan sesi baru, bukan seluruh repo. Satu bagian satu chat.
6. **Kerja otomatis berhasil dengan:** penanda satu penulis, tugas penjaga berkala, catatan serah tiap potongan, peninjau yang tidak ikut membuat, dan satu skrip merge.
7. **Perlindungan cabang harus mencakup admin.** Tanpa itu, akun pemilik yang dipakai AI tetap bisa melewatinya.
8. **Pilihan yang dibuka lebih awal mengubah peluang.** Bila hasil acak terlihat sebelum hadiah diamankan, periksa apakah pemain bisa membuang hasil jelek.
9. **Serah terima lewat repo, bukan berkas lepas.** Rencana, contoh dan bunyi yang akan dipakai chat lain masuk repo dan tiketnya. Pemilik cukup mengirim satu prompt pendek.
10. **AI yang mahal menilai, bukan membangun.** Satu AI mengerjakan sebagian besar, AI kedua menerima bahan kecil dan menjawab satu pertanyaan.
11. **Aturan "jangan bertanya" perlu daftar larangan yang jelas.** Kerja semalam lancar karena yang boleh dan yang tidak boleh sudah tertulis sebelum pemilik pergi.

## Dua puluh pelajaran membuat gim bersama AI

1 Januari 2027. Gabungan 58 catatan riset menjadi satu pelajaran per bidang. Angkanya dari satu proyek dan sebagian besar simulasi. Pakai sebagai titik awal, lalu ukur di proyek sendiri.

**Cara memakai.** Tulis tugas, batas dan ukuran berhasil sebelum mencoba. Ubah satu hal setiap kali. Simpan juga hasil yang gagal. Bila seri, pilih yang mudah diulang dan dibatalkan.

### Rasa, gambar dan suara

1. **Bunyi.** Hitung pukulan dengan telinga, bukan dengan alat ukur saja. Alat menandai 33–36 lonjakan energi pada lima klip, sedangkan pendengar mendengar 20 pukulan yang benar. Cari satu bunyi dengan beberapa kata, baca halaman asalnya, dan jangan menolak rekaman panjang karena bisa dipotong. Bila musik diredupkan, hitung ulang volumenya dari permintaan yang masih aktif. Mengembalikan "volume lama" salah pada 48 dari 90 urutan.
2. **Gerak memegang alat.** Ikat alat langsung ke tangan bila keduanya bergerak bersama. Saat dilepas, ambil posisinya pada waktu kejadian, bukan gambar berikutnya.
3. **Efek.** Beri tiap lapisan satu tugas: inti, bentuk, pemisah latar, arah, kontak, detail, peluruhan, cahaya. Hilangkan satu per satu. Yang tidak mengubah apa pun dibuang. Uji di latar terang dan gelap.
4. **Kamera.** Periksa seluruh jalur, bukan hanya titik awal dan akhir. Dari 978 pasangan posisi yang lolos sendiri-sendiri, 30 pandangannya tetap terhalang. Bila tidak ada jalur yang lolos, biarkan pemain memegang kamera.
5. **Petunjuk.** Adegan bisa dilewati, jadi tampilkan petunjuk menurut keadaan sesudah kendali kembali. Tanya pemain baru tanpa memberi jawaban.
6. **Suara dan gambar.** Pasangkan dengan identitas: objek, tindakan, lapisan. Hitung dulu yang hilang dan ganda, baru keterlambatannya. Nilai tengah yang bagus bisa menutupi 56 dari 60 kontak yang luput.
7. **Model 3D.** Sesudah mengurangi bidang, periksa arah permukaan dan tekstur, lalu lihat dari banyak sudut dengan sisi belakang dimatikan. Empat gambar melewatkan lubang yang ditemukan 120 sudut.
8. **Tata letak.** Hitung ruang dengan bahasa terpanjang, huruf besar, area aman dan ukuran jari. Bedakan "tidak ada ruang" dari "cara mencarinya kurang baik".
9. **Angka di layar.** Gabungkan angka yang muncul berdekatan supaya terbaca. Itu tidak mencegah hitungan ganda. Untuk itu setiap kejadian perlu ID.
10. **Waktu rekaman.** Baca waktu tampil dari berkasnya. Nomor gambar dibagi laju rata-rata bisa meleset 100 milidetik.

### Kode, data dan performa

11. **Performa.** FPS yang dibatasi 60 tidak bisa membandingkan apa pun. Pakai waktu kerja prosesor dan GPU. Uji alat ukurnya dengan versi yang sama persis dan versi yang pasti lebih ringan. Hitung dulu porsinya di layar: model 19% lebih ringan bisa berarti 2–3% dari seluruh gambar.
12. **Memilih tes.** Daftar impor hanya menangkap 39–53% hubungan antara kode dan tes. Tambahkan pemuatan lewat nama dan berkas yang dibaca sebagai teks. Jalankan semua tes sebelum menggabungkan.
13. **Simpanan.** Tulis satu profil sekaligus dan simpan pada kejadian berharga, bukan hanya berkala. Uji dengan server mati, jawaban hilang dan permintaan ganda yang diacak. Uji perpindahan versi dengan kode penulis lama yang asli. Simpan versi tertua yang masih boleh membuka data, supaya gim bisa mundur. Daftar pembelian yang dipangkas bisa membayar dua kali.
14. **Ketajaman tes.** Rusak kode secara acak dan lihat apakah tes berbunyi. Tutup celah yang terbukti dengan tes sempit. Tes umum yang dibuat dari contoh yang terlihat menangkap 0 dari 22 kesalahan yang disembunyikan. Tulis ulang kode tanpa mengubah perilaku untuk menghitung peringatan palsu. Aturan perusak yang mencari teks bisa basi diam-diam.

### Bekerja dengan AI

15. **Membaca riwayat.** Ambil semua baris yang cocok beserta tanggalnya, lalu buka catatan utuh hanya untuk yang dipakai. Cara ini menemukan 16 dari 18 jawaban dengan sekitar 2% teks. Tiga catatan terakhir hanya menemukan 7. Saat meralat, sebut nomor catatan lama dan pakai kata yang sama. Ringkasan yang basi lebih berbahaya daripada tidak ada. Video adalah sumber dugaan: catat menit, klaim dan uji yang bisa membatalkannya.
16. **Memilih model.** Kunci soal dan batas lulus sebelum jawaban pertama. Bila semua model lulus, soalnya terlalu mudah dan tidak membuktikan apa pun. Juri tidak boleh tahu pembuatnya, posisi diacak, dan "seri" boleh dipilih. Ukuran otomatis tidak menggantikan mata. Membuka agen baru punya ongkos tetap yang besar, jadi pakai untuk tugas yang benar-benar terpisah.
17. **Kerja paralel.** Gambar dulu pekerjaan mana yang menunggu. Bila utamanya berantai, pelaksana tambahan tidak mempercepat. Berkas yang sama belum tentu bentrok: dari 25 pasangan yang berbagi berkas, 10 yang benar-benar bentrok. Pecah berkas daftar yang ditambah semua orang.
18. **Berhenti dan pulih.** Periksa izin di tempat menulis, bukan sebelum mengirim. `git push --atomic` mengirim hasil dan penanda bersama atau tidak sama sekali. Beri ID pada setiap kiriman. Bila hasilnya tidak jelas, cari ID itu dulu sebelum mengirim ulang.
19. **Biaya CI.** Setiap job dibulatkan ke menit penuh, jadi job kosong tetap dibayar. Pada satu proyek Roblox, membuang job Godot yang kosong menghemat 40%, dan mesin kecil untuk pemeriksaan ringan menjadikannya 53%, tanpa mengurangi tes. Jangan menyaring seluruh workflow bila pemeriksaannya wajib, karena merge akan tertahan.
20. **Arti lulus.** Catat tindakan, tempat, versi dan hasil dalam satu baris. Mencari kata "lulus" saja memberi 78 salah lulus dari 88 baris, keempat isian itu nol. Bedakan lulus, dilewati, belum diuji dan gagal. Tanda hijau bisa berasal dari job yang tidak menjalankan apa pun.

Pelajaran yang bisa langsung dikerjakan sudah masuk ke skill terkait di `bones/skills/`.
