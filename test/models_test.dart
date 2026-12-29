import 'package:flutter_test/flutter_test.dart';
import 'package:tenders_platform/core/constants/app_constants.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/models/chat_models.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';

void main() {
  group('TenderModel.fromJson', () {
    test('parses a typical API payload', () {
      final tender = TenderModel.fromJson(const {
        'id': 7,
        'title': 'توريد أجهزة حاسوب',
        'description': 'وصف المناقصة',
        'category_id': 2,
        'budget': '15000',
        'location': 'غزة',
        'status': 'open',
        'company_id': 3,
        'closing_date': '2027-01-15T00:00:00.000',
        'created_at': '2026-12-01T00:00:00.000',
        'updated_at': '2026-12-02T00:00:00.000',
        'bids_count': 4,
      });

      expect(tender.id, 7);
      expect(tender.budget, 15000);
      expect(tender.status, TenderModel.open);
      expect(tender.bidsCount, 4);
    });

    test('defaults missing status to open', () {
      final tender = TenderModel.fromJson(const {
        'id': 1,
        'title': 't',
        'description': 'd',
        'category_id': 1,
        'budget': 100,
        'location': 'x',
        'company_id': 1,
        'closing_date': '2027-01-15T00:00:00.000',
        'created_at': '2026-12-01T00:00:00.000',
        'updated_at': '2026-12-02T00:00:00.000',
      });

      expect(tender.status, TenderModel.open);
    });
  });

  group('BidModel.fromJson', () {
    test('parses amounts sent as strings', () {
      final bid = BidModel.fromJson(const {
        'id': 11,
        'tender_id': 7,
        'provider_id': 5,
        'financial_amount': '12500.50',
        'technical_proposal': 'عرض فني',
        'status': 'pending',
        'created_at': '2026-12-03T00:00:00.000',
      });

      expect(bid.id, 11);
      expect(bid.tenderId, 7);
      expect(bid.financialAmount, 12500.50);
    });
  });

  group('Conversation copyWith', () {
    test('updates unread count and mute without mutating the original', () {
      const conversation = Conversation(
        id: 1,
        type: 'individual',
        unreadCount: 3,
        createdAt: '2026-12-01',
      );

      final updated = conversation.copyWith(unreadCount: 0, isMuted: true);

      expect(conversation.unreadCount, 3);
      expect(updated.unreadCount, 0);
      expect(updated.isMuted, isTrue);
    });
  });

  group('AppConstants', () {
    test('API URL is built from the configured origin', () {
      expect(AppConstants.baseUrl, isNot(contains('localhost')));
      expect(
        AppConstants.getApiUrl('/tenders'),
        '${AppConstants.baseUrl}/api/tenders',
      );
      expect(
        AppConstants.getApiUrl('tenders'),
        '${AppConstants.baseUrl}/api/tenders',
      );
    });
  });
}
