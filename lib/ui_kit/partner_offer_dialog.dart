import 'package:flutter/material.dart';
import 'package:ancient_spike/services/partner_offer_service.dart';

class PartnerOfferDialog extends StatelessWidget {
  const PartnerOfferDialog({super.key});

  @override
  Widget build(BuildContext context) {
    // Отримуємо сервіс та дані пропозиції
    final PartnerOfferService offerService = PartnerOfferService();
    final offer = offerService.getOffer();

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.85),
      body: SafeArea(
        child: Stack(
          children: [
            // Вміст
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      offer['title']!,
                      style: const TextStyle(
                        fontSize: 32,
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      offer['description']!,
                      style: const TextStyle(fontSize: 20, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                      ),
                      onPressed: () {
                        // Використовуємо сервіс для відкриття URL
                        offerService.launchOfferUrl(offer['url']!);
                      },
                      child: const Text(
                        'Claim Offer',
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Кнопка закриття (X)
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 36),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}