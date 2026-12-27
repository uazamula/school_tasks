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
}
