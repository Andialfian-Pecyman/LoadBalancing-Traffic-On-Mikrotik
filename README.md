# ⚖️ Loadbalance Route Pada Mikrotik 

Reposistory ini berisi tentang konfigurasi loadbalance pada router **Mikrotik** dengan menggunakan metode **PCC** (Per Conection Classifier).

---

![Topologi Jaringan](assets/image/Topology.png)

## 🛠️ Prequisite
Sebelum melakukan setup terdapat beberapa persyaratan yang wajib diketahui sebelum menerapakan nya :
* Input internet (membutuhkan minimal 2 input)
* Informasi kapasitas bandwith setiap input 
* Address list ip local 

## Instalasi 
Pada konfigurasi ini saya memilki 2 input internet , dengan kapasitas input pertama 50 Mbps dan input kedua 25 Mbps. 

1. Konfigurasi untuk accept traffic dari IP local agar tidak ter marking
```rsc
/ip firewall mangle add action=accept chain=prerouting comment=ACCEPT-TRAFFIC-LOKAL-IP dst-address-list=IP-LOCAL
```
2. Konfigurasi untuk PCC (Per Connection Clasifier )
```rsc
/ip firewall mangle
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT1 \
    connection-state=established,new new-connection-mark=CONN-INPUT1 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/0 \
    src-address-type=!local
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT1 \
    connection-state=established,new new-connection-mark=CONN-INPUT1 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/1 \
    src-address-type=!local
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT2 \
    connection-state=established,new new-connection-mark=CONN-INPUT2 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/2 \
    src-address-type=!local
```
3. Konfigurasi untuk mark routing input pertama dan input kedua 
```rsc
/ip firewaall mangle
add action=mark-routing chain=prerouting comment=MARK-ROUTE-INPUT1 \
    connection-mark=CONN-INPUT1 new-routing-mark=INPUT1 passthrough=no
add action=mark-routing chain=prerouting comment=MARK-ROUTE-INPUT2 \
    connection-mark=CONN-INPUT2 new-routing-mark=INPUT2 passthrough=no
```
4. Untuk menambahkan IP local / internal anda bisa masuk pada menu berikut di winbox `IP>Firewaall>Address Lists`, atau jika dengan command line seperti berikut :

```rsc
/ip firewall address-list
add list=IP-Local address=192.168.x.x/24 
```
## ❗Informasi Penting 
* Pada mikrotik untuk konfigurasi loadbalance  menggunakan atribute **Per Conection Classifier**.
* Metode loadbalance PCC tidak membagi bandwith namun membagi koneksi, dengan perhitungan hash & pembagian modulo (denominator & reminder).Nilai dari classifier di-hash menjadi angka, lalu dibagi dengan denominator (jumlah jalur/bucket yang ingin dibentuk, misalnya 2 untuk 2 ISP). Sisa pembagiannya (remainder).
* Nilai denominator tidak harus sesuai dengan jumlah input , namun bisa disesuaikan dengan kapasitas bandwith untuk setiap input nya , contoh ; input 1 50 Mbps dan input 2 25 mbps.Untuk menentukan denominitor bisa dilakukan dengan membagi setiap kapasitas input dengan faktor persekutuan terbesar (FPB) agar menjadi angka ringkas, hasil nya adalah 2:1 dengan denominator 3 <- (2+1)
* Untuk IP PTP input harus dimasukkan ke dalam list IP-LOCAL agar tidak ikut termarking.Kelalaian dalam memasukkan IP PTP kedalam list IP-LOCAL ini bisa menyebabkan load balance tidak berjalan akibat PTP tidak reply.
* Loadbalance bergantung pada Gateway dan Failover; Jika salah satu input mati atau gateway tidak reachable ,routing  harus di kombinasikan dengan check gateway atau recursive routing agar traffic tidak nyangkut saat ini salah satu link mati , berikut ini adalah contoh konfigurasi recursive routing :
```rsc
/ip route
add check-gateway=ping comment=Default-INPUT1 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=8.8.8.8 pref-src="" routing-table=main \
    scope=30 suppress-hw-offload=no target-scope=30
add comment=Default-INPUT2 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=1.1.1.1 pref-src="" routing-table=main scope=30 \
    suppress-hw-offload=no target-scope=31
add check-gateway=ping comment=Route-Via-INPUT2 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=1.1.1.1 pref-src="" routing-table=INPUT2 \
    scope=30 suppress-hw-offload=no target-scope=31
add check-gateway=ping comment=Route-Via-INPUT1 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=8.8.8.8 pref-src="" routing-table=INPUT1 \
    scope=30 suppress-hw-offload=no target-scope=30
add comment=Check-Gateway-INPUT1 disabled=no distance=1 dst-address=\
    8.8.8.8/32 gateway=192.168.10.1 pref-src="" routing-table=main scope=30 \
    suppress-hw-offload=no target-scope=10
add comment=Check-Gateway-INPUT2 disabled=no dst-address=1.1.1.1/32 gateway=\
    192.168.11.1 routing-table=main scope=31 suppress-hw-offload=no \
    target-scope=10
add comment=TO-INPUT1<-INPUT2 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=1.1.1.1 pref-src="" routing-table=INPUT1 scope=30 \
    suppress-hw-offload=no target-scope=31
add comment=TO-INPUT2<-INPUT1 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=8.8.8.8 pref-src="" routing-table=INPUT2 scope=30 \
    suppress-hw-offload=no target-scope=30
```
* Konfigurasi failover recursive diatas memiliki cara kerja dimana router cpe akan malakukan monitoring kearah IP DNS (IP Publik) dari INPUT1 dan INPUT2 , dan kemudian apabila monitoring ping kearah kearah IP DNS yang dilewatkan INPUT1 atau INPUT2 RTO maka untuk link akan otomatis terbackup. Dan berikut seperti berikut untuk workflow nya :
![Workflow failover recursive](assets/image/Workrflow.png)

## Kelebihan dan Kekurangan Loadbalance PCC
1. Kelebihan 
- Menjaga Stabilitas Sesi Koneksi (Session Persistence): Koneksi yang sudah terbentuk akan konsisten melewati jalur yang sama (berdasarkan classifier yang dipilih, misalnya both-addresses atau both-addresses-and-ports), sehingga tidak mudah putus atau mengalami masalah out-of-order packet pada sesi yang sama.

- Mendukung Pembagian Bobot Bandwidth Tidak Sama: Dengan mengatur nilai denominator dan pembagian remainder sesuai rasio kapasitas ISP (misalnya rasio 2:1 atau 4:2:1), distribusi jumlah koneksi dapat disesuaikan agar link berkapasitas lebih besar menerima porsi koneksi lebih banyak.

- Konfigurasi Relatif Sederhana & Fleksibel: Cukup mengandalkan mangle (mark-connection dan mark-routing) serta routing table terpisah tanpa membutuhkan protokol khusus di sisi ISP atau perangkat di ujung lain.

- Cocok untuk Trafik Multi-User / Multi-Koneksi: Sangat efektif ketika banyak klien membuka banyak koneksi bersamaan (browsing, streaming, aplikasi, speedtest multi-koneksi) karena beban tersebar ke beberapa jalur.

- Bisa Dipadukan dengan Policy Routing & Failover: Mudah dikombinasikan dengan address-list pengecualian (seperti bypass trafik lokal/PTP), routing rule, maupun Netwatch/recursive routing untuk skenario failover. 

2. Kekurangan 
- Membagi Koneksi, Bukan Menggabungkan Bandwidth Satu Sesi: Satu sesi download tunggal atau satu aliran TCP besar umumnya hanya berjalan di satu jalur saja, tidak menjumlahkan kecepatan dua ISP menjadi satu pipe tunggal untuk file tersebut.

- Distribusi Bersifat Probabilistik (Hash), Bukan Real-Time Byte Balancing: Pembagian bergantung pada hasil perhitungan hash dan jumlah koneksi aktif. Jika ada satu koneksi besar yang menyedot bandwidth penuh di salah satu link, PCC tidak otomatis memindahkan byte yang sedang berjalan ke link lain.

- Ketergantungan pada Connection Tracking Saat Link Down: Jika satu jalur mati, sesi koneksi lama yang sudah tercatat di /ip/firewall/connection bisa tetap "menggantung" ke jalur yang bermasalah sampai timeout atau dibersihkan lewat script/aksi tambahan.

- Keterbatasan Deteksi Upstream Mati Jika Hanya Mengandalkan Link/Gateway: Jika link fisik/VLAN tetap up atau gateway lokal masih merespons padahal jalur internet upstream ISP terputus, route bisa tetap terlihat aktif unless dipadukan dengan pengecekan lanjutan (seperti recursive routing atau Netwatch).

- Sensitif terhadap Classifier dan NAT/Routing yang Kurang Tepat: Pemilihan classifier yang kurang pas (misalnya hanya src-address pada jaringan dengan sedikit IP NAT di belakangnya) dapat membuat distribusi koneksi kurang merata; selain itu, kesalahan urutan mangle atau lupa mengecualikan trafik lokal/gateway dapat memicu routing yang tidak sesuai.