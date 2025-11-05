import 'package:url_launcher/url_launcher.dart';

class PartnerOfferService {
  // 1. Singleton Pattern
  PartnerOfferService._privateConstructor();
  static final PartnerOfferService _instance = PartnerOfferService._privateConstructor();
  factory PartnerOfferService() {
    return _instance;
  }

  // 2. Статичні дані (заглушка для API)
  final List<Map<String, String>> _offers = [
    {
      'title': 'Ancient Gold Bonus',
      'description': 'Get 1000 free coins for our partner game!',
      'url': 'https://flutter.dev', // Використовуємо заглушку
    },
    {
      'title': 'Pyramid Treasure',
      'description': 'Special offer: Unlock the secret level.',
      'url': 'https://dart.dev', // Використовуємо заглушку
    },
  ];

  // 3. Метод для отримання пропозиції
  Map<String, String> getOffer() {
    // Поки що просто повертаємо першу пропозицію
    return _offers[0];
  }

  // 4. Метод для запуску URL
  Future<void> launchOfferUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      // Відкриваємо в системному браузері, як вимагає ТЗ
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Обробка помилки
      print('Could not launch $url');
    }
  }
}