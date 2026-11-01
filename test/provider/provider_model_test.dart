import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_booking_app/core/config/app_config.dart';
import 'package:makeup_booking_app/features/provider/data/model/provider_model.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';

void main() {
  group('ProviderModel.fromMap', () {
    test('reads every field', () {
      final account = ProviderModel.fromMap('p1', {
        ProviderFields.type: 'individual',
        ProviderFields.name: 'Priya',
        ProviderFields.city: 'Kochi',
        ProviderFields.commissionRate: 0.2,
        ProviderFields.repeatCommissionRate: 0.1,
        ProviderFields.ownerPhone: '+919100000001',
        ProviderFields.ownerUid: 'uid-1',
        ProviderFields.artistIds: ['a1', 'a2'],
      });

      expect(account.id, 'p1');
      expect(account.type, ProviderType.individual);
      expect(account.name, 'Priya');
      expect(account.commissionRate, 0.2);
      expect(account.repeatCommissionRate, 0.1);
      expect(account.ownerPhone, '+919100000001');
      expect(account.ownerUid, 'uid-1');
      expect(account.artistIds, ['a1', 'a2']);
      expect(account.hasLogin, isTrue);
      expect(account.isLinked, isTrue);
    });

    test('a document from before logins existed has no login', () {
      final account = ProviderModel.fromMap('p1', {
        ProviderFields.name: 'Priya',
        ProviderFields.commissionRate: 0.15,
      });

      expect(account.ownerPhone, isEmpty);
      expect(account.ownerUid, isEmpty);
      expect(account.artistIds, isEmpty);
      expect(account.hasLogin, isFalse);
      expect(account.isLinked, isFalse);
      // Missing rates fall back to the defaults.
      expect(account.repeatCommissionRate, AppConfig.repeatCommissionRate);
    });

    test('a login number nobody has used yet is not linked', () {
      final account = ProviderModel.fromMap('p1', {
        ProviderFields.ownerPhone: '+919100000001',
      });

      expect(account.hasLogin, isTrue);
      expect(account.isLinked, isFalse);
    });
  });

  group('ProviderModel writes', () {
    const account = ProviderAccount(
      id: 'p1',
      name: 'Priya',
      city: 'Kochi',
      commissionRate: 0.15,
      repeatCommissionRate: 0.05,
      ownerPhone: '+919100000001',
      ownerUid: 'uid-1',
    );

    test('the admin write never touches the linked account', () {
      final map = ProviderModel.toAdminMap(account);

      expect(map.containsKey(ProviderFields.ownerUid), isFalse);
      expect(map[ProviderFields.ownerPhone], '+919100000001');
      expect(map[ProviderFields.commissionRate], 0.15);
      expect(map[ProviderFields.type], 'individual');
    });

    test('linking writes only the uid', () {
      expect(ProviderModel.toLinkMap('uid-9'), {ProviderFields.ownerUid: 'uid-9'});
    });
  });
}
