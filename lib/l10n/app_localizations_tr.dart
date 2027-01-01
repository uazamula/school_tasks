// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Okul Görevleri';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get settings => 'Ayarlar';

  @override
  String get appearance => 'Görünüm';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Dil';

  @override
  String get system => 'Sistem';

  @override
  String get light => 'Açık';

  @override
  String get dark => 'Koyu';

  @override
  String get ukrainian => 'Українська';

  @override
  String get english => 'English';

  @override
  String get turkish => 'Türkçe';

  @override
  String get profile => 'Profil';

  @override
  String get defaultUserName => 'Kullanıcı';

  @override
  String get editName => 'Adı değiştir';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get editAvatar => 'Avatarı değiştir';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get usageTime => 'Kullanım süresi';

  @override
  String get notAvailable => '—';

  @override
  String get hoursShort => 'sa';

  @override
  String get minutesShort => 'dk';

  @override
  String get secondsShort => 'sn';

  @override
  String get todayUsageTime => 'Bugün';

  @override
  String get totalUsageTime => 'Toplam';

  @override
  String get themeGentle => 'Yumuşak';

  @override
  String get sectionGeneral => 'Genel';

  @override
  String get sectionResults => 'Sonuçlar';

  @override
  String get sectionData => 'Veriler';

  @override
  String get kidsUiTitle => 'Çocuk arayüzü';

  @override
  String get kidsUiSubtitle => 'Okul öncesi için sade görünüm';

  @override
  String get serviceSounds => 'Arayüz sesleri';

  @override
  String get gradeScale => 'Not sistemi';

  @override
  String get gradeScaleHundred => '100 puanlık';

  @override
  String get gradeScaleTwelve => '12 puanlık';

  @override
  String get gradeScaleVisual => 'Görsel';

  @override
  String get gradeScaleEmoji => 'Emoji';

  @override
  String get resultDisplay => 'Sonuç gösterimi';

  @override
  String get resultDisplayGrade => 'Yalnızca not';

  @override
  String get resultDisplayDuration => 'Yalnızca süre';

  @override
  String get resultDisplayGradeAndDuration => 'Not + süre';

  @override
  String get resultAttempt => 'Karttaki sonuç';

  @override
  String get resultAttemptCurrent => 'Son deneme';

  @override
  String get resultAttemptBest => 'En iyi deneme';

  @override
  String get clearResults => 'Öğrenme sonuçlarını sil';

  @override
  String get clearResultsTitle => 'Sonuçlar silinsin mi?';

  @override
  String get clearResultsMessage =>
      'En iyiler dahil tüm konu sonuçları kalıcı olarak silinecek.';

  @override
  String get clearResultsConfirm => 'Evet, sil';

  @override
  String get no => 'Hayır';

  @override
  String get resultsCleared => 'Öğrenme sonuçları silindi';

  @override
  String get resetSettings => 'Varsayılan ayarları geri yükle';

  @override
  String get resetSettingsTitle => 'Ayarlar geri yüklensin mi?';

  @override
  String get resetSettingsMessage =>
      'Tema, not sistemi, sonuç gösterimi ve sesler varsayılana dönecek. Dil ve arayüz modu değişmeyecek.';

  @override
  String get restore => 'Geri yükle';

  @override
  String treeLoadError(String error) {
    return 'Konu ağacı yüklenemedi: $error';
  }

  @override
  String get close => 'Kapat';

  @override
  String get stay => 'Kal';

  @override
  String get exitAction => 'Çık';

  @override
  String get finish => 'Bitir';

  @override
  String get next => 'İleri';

  @override
  String get continueAction => 'Devam et';

  @override
  String get start => 'Başla';

  @override
  String get results => 'Sonuçlar';

  @override
  String get result => 'Sonuç';

  @override
  String get help => 'Yardım';

  @override
  String get reset => 'Sıfırla';

  @override
  String get yes => 'Evet';

  @override
  String get play => 'Oynat';

  @override
  String get stop => 'Durdur';

  @override
  String errorMessage(Object error) {
    return 'Hata: $error';
  }

  @override
  String parentGateQuestion(Object a, Object b) {
    return 'Çarpma işleminin sonucu:\n$a çarpı $b';
  }

  @override
  String get numberSix => 'altı';

  @override
  String get numberSeven => 'yedi';

  @override
  String get numberEight => 'sekiz';

  @override
  String get numberNine => 'dokuz';

  @override
  String get finishAndSaveTitle => 'Bitirip kaydedilsin mi?';

  @override
  String get exitTitle => 'Konudan çıkılsın mı?';

  @override
  String get resultWillBeLost => 'Mevcut ilerleme kaybolacak.';

  @override
  String get topicNotPlayed => 'Bu konu henüz oynanmadı.';

  @override
  String get scoringRulesBelow => 'Notlandırma kuralları aşağıdadır.';

  @override
  String get noBestAttempt => 'Henüz geçerli bir en iyi deneme yok.';

  @override
  String get resetResultTitle => 'Sonuç sıfırlansın mı?';

  @override
  String get resetResultMessage =>
      'Bu konunun son ve en iyi sonucu kalıcı olarak silinecek.';

  @override
  String dateLine(Object value) {
    return 'Tarih: $value';
  }

  @override
  String scoreLine(Object value) {
    return 'Sonuç: $value';
  }

  @override
  String passedLine(Object value) {
    return 'Geçti: $value';
  }

  @override
  String tasksLine(Object done, Object total) {
    return 'Tamamlanan görev: $done / $total';
  }

  @override
  String accuracyLine(Object correct, Object percent, Object total) {
    return 'Doğruluk: $correct / $total ($percent)';
  }

  @override
  String durationLine(Object value) {
    return 'Süre: $value';
  }

  @override
  String streakLine(Object value) {
    return 'Seri: $value';
  }

  @override
  String pairsLine(Object value) {
    return 'Eşleşen çift: $value';
  }

  @override
  String get howGraded => 'Not nasıl hesaplanır';

  @override
  String get gradingSettings => 'Notlandırma ayarları';

  @override
  String get passingConditions => 'Geçme koşulları';

  @override
  String get lastAttemptResults => 'Son denemenin ayrıntıları';

  @override
  String minAccuracyLine(Object value) {
    return 'En düşük doğruluk: $value';
  }

  @override
  String maxTimeLine(Object value) {
    return 'En uzun süre: $value';
  }

  @override
  String maxFailuresLine(Object value) {
    return 'En fazla hata: $value';
  }

  @override
  String maxFailuresActualLine(Object actual, Object max) {
    return 'En fazla hata: $max (yapılan: $actual)';
  }

  @override
  String accuracyWeightLine(Object value) {
    return 'Doğruluk: ağırlık $value';
  }

  @override
  String timeWeightLine(Object value) {
    return 'Süre: ağırlık $value';
  }

  @override
  String targetTimeLine(Object value) {
    return 'Hedef süre: $value';
  }

  @override
  String timeLimitLine(Object value) {
    return 'Ölçüt süre sınırı: $value';
  }

  @override
  String get noCriteria => 'Pozitif ağırlıklı ölçüt yok.';

  @override
  String completionReasonLine(Object value) {
    return 'Bitiş nedeni: $value';
  }

  @override
  String get noEvaluationDetails => 'Bu deneme için ayrıntılı hesaplama yok.';

  @override
  String get criteriaCalculation => 'Ölçütlere göre hesaplama';

  @override
  String get criterionAccuracy => 'Doğruluk';

  @override
  String get criterionTime => 'Süre';

  @override
  String actualAccuracyLine(Object value) {
    return 'Gerçek doğruluk: $value';
  }

  @override
  String actualTimeLine(Object value) {
    return 'Gerçek süre: $value';
  }

  @override
  String criterionScoreLine(Object value) {
    return 'Ölçüt puanı: $value';
  }

  @override
  String criterionWeightLine(Object value) {
    return 'Son nottaki ağırlık: $value';
  }

  @override
  String contributionLine(Object value) {
    return 'Son nota katkı: $value';
  }

  @override
  String criteriaScoreLine(Object value) {
    return 'Ölçütlere göre puan: $value';
  }

  @override
  String get attemptNotPassed => 'Denemenin sonucu: 0, konu geçilmedi.';

  @override
  String get passingCheck => 'Geçme koşullarının kontrolü';

  @override
  String get noExtraConditions => 'Ek geçme koşulu yok.';

  @override
  String get conditionMet => 'sağlandı';

  @override
  String get conditionNotMet => 'sağlanmadı';

  @override
  String get reasonCompleted => 'Tüm görevler tamamlandı';

  @override
  String get reasonFailureLimit => 'Hata sınırına ulaşıldı';

  @override
  String get reasonEdge => 'Oyun alanının kenarına ulaşıldı';

  @override
  String get reasonQuit => 'Oyuncu bitirdi';

  @override
  String get retryLabel => 'Tekrar';

  @override
  String get timeExpiredTitle => 'Süre doldu';

  @override
  String get timeExpiredMessage => 'Bu konu için süre sona erdi.';

  @override
  String get goalReached => 'Hedefe ulaşıldı!';

  @override
  String get newRecord => 'Yeni rekor!';

  @override
  String get gameOver => 'Oyun bitti';

  @override
  String gameStreakLine(Object value) {
    return 'Bu oyundaki seri: $value';
  }

  @override
  String gameStreakOfGoalLine(Object goal, Object value) {
    return 'Bu oyundaki seri: $value / $goal';
  }

  @override
  String goalLine(Object value) {
    return 'Hedef: $value';
  }

  @override
  String recordLine(Object value) {
    return 'Rekor: $value';
  }

  @override
  String get exitSavedStreakContinues =>
      'Sonuç kaydedilecek, seri bir dahaki sefere devam edecek.';

  @override
  String get exitStreakSaved => 'Seri kaydedilecek.';

  @override
  String get exitSavedWithoutStreak =>
      'Sonuç kaydedilecek ama mevcut seri kaydedilmeyecek.';

  @override
  String get exitSaved => 'Sonuç kaydedilecek.';

  @override
  String get confirm => 'Onayla';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get unlimitedMistakes => 'Sınırsız hata hakkı';

  @override
  String mistakesLeft(Object count) {
    return 'Kalan hata hakkı: $count';
  }

  @override
  String streakTooltip(Object best, Object current) {
    return 'Mevcut seri: $current, en iyi: $best';
  }

  @override
  String get promptBuildWord => 'Kelimeyi oluştur';

  @override
  String get promptTypeWord => 'Kelimeyi yaz';

  @override
  String get promptHowMuch => 'Kaç eder?';

  @override
  String get promptCountItems => 'Resimde kaç nesne var?';

  @override
  String get promptFind => 'Bul';

  @override
  String get promptFindAll => 'Hepsini bul';

  @override
  String get promptFindAny => 'Herhangi birini bul';

  @override
  String get promptListen => 'Dinle ve doğru cevabı bul';

  @override
  String get promptImageToWord => 'Hangi kelime resme uyuyor?';

  @override
  String get promptWordToImage => 'Hangi resim kelimeye uyuyor?';

  @override
  String get promptWordToWord => 'Eşleşen kelimeyi bul';

  @override
  String get promptFindAnswer => 'Doğru cevabı bul';

  @override
  String promptFirstPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'İlk harf hangisi?',
      'other': 'İlk hece hangisi?',
    });
    return '$_temp0';
  }

  @override
  String promptLastPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Son harf hangisi?',
      'other': 'Son hece hangisi?',
    });
    return '$_temp0';
  }

  @override
  String promptOnePart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'harf',
      'other': 'hece',
    });
    return 'Bu kelimeden bir $_temp0 seç';
  }

  @override
  String promptAllParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'harflerini',
      'other': 'hecelerini',
    });
    return 'Bu kelimenin tüm $_temp0 seç';
  }

  @override
  String promptSomeParts(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'harfleri',
      'other': 'heceleri',
    });
    return 'Bu kelimedeki tüm $_temp0 seç.';
  }

  @override
  String promptOneWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfle',
      'other': 'Bu heceyle',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfle',
      'other': 'Bu heceyle',
    });
    String _temp2 = intl.Intl.selectLogic(part, {
      'letter': 'bu harf',
      'other': 'bu hece',
    });
    String _temp3 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfi',
      'other': 'Bu heceyi',
    });
    String _temp4 = intl.Intl.selectLogic(place, {
      'first': '$_temp0 başlayan',
      'last': '$_temp1 biten',
      'middle': 'Ortasında $_temp2 olan',
      'other': '$_temp3 içeren',
    });
    String _temp5 = intl.Intl.selectLogic(target, {
      'image': 'resmi',
      'other': 'kelimeyi',
    });
    return '$_temp4 $_temp5 bul';
  }

  @override
  String promptAllWithPart(String part, String target, String place) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfle',
      'other': 'Bu heceyle',
    });
    String _temp1 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfle',
      'other': 'Bu heceyle',
    });
    String _temp2 = intl.Intl.selectLogic(part, {
      'letter': 'bu harf',
      'other': 'bu hece',
    });
    String _temp3 = intl.Intl.selectLogic(part, {
      'letter': 'Bu harfi',
      'other': 'Bu heceyi',
    });
    String _temp4 = intl.Intl.selectLogic(place, {
      'first': '$_temp0 başlayan',
      'last': '$_temp1 biten',
      'middle': 'Ortasında $_temp2 olan',
      'other': '$_temp3 içeren',
    });
    String _temp5 = intl.Intl.selectLogic(target, {
      'image': 'resimleri',
      'other': 'kelimeleri',
    });
    return '$_temp4 tüm $_temp5 bul.';
  }

  @override
  String get promptMayBeNone => 'Hiç olmayabilir.';

  @override
  String get fallingHintUseShift => 'Shift tuşuyla birlikte bas';

  @override
  String get fallingHintReleaseShift =>
      'Shift tuşunu bırak ve Caps Lock tuşunu kontrol et';

  @override
  String fallingHintSwitchLayout(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'uk': 'Ukraynaca',
      'en': 'İngilizce',
      'tr': 'Türkçe',
      'other': '$language',
    });
    return 'Klavye düzenini $_temp0 olarak değiştir';
  }
}
