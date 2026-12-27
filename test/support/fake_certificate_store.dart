import 'package:flutter_test/flutter_test.dart';
import 'package:traffic_law/data/certificate_store.dart';
import 'package:traffic_law/model/achievement/certificate.dart';

// Remembers what was saved instead of writing it on a phone.
class FakeCertificateStore extends Fake implements CertificateStore {
  bool broken = false;
  Certificate? saved;

  @override
  Future<void> save(Certificate certificate) async {
    if (broken) throw StateError('cannot write');
    saved = certificate;
  }
}
