class SaksiModel {
  final String id;
  final String isim;
  final String tur;
  double nem;           // final kaldırıldı, sulama hata vermez
  bool isHealthy;        // final kaldırıldı
  final double sicaklik;
  final double suDeposu;
  final double isik;

  SaksiModel({
    required this.id,
    required this.isim,
    required this.tur,
    required this.nem,
    required this.sicaklik,
    required this.suDeposu,
    required this.isik,
    this.isHealthy = true,
  });
}