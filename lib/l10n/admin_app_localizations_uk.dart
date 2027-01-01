// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Моя медіатека — Адміністрування';

  @override
  String get serverName => 'Ім’я сервера (домен:порт)';

  @override
  String get serverNameUnchanged => 'Ім’я сервера (домен:порт) (без змін)';

  @override
  String get invalidServerName => 'Потрібно вказати дійсне ім’я сервера!';

  @override
  String get login => 'Увійти';

  @override
  String get username => 'Ім’я користувача';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показати пароль';

  @override
  String get hidePassword => 'Сховати пароль';

  @override
  String get passwordUnchanged => 'Пароль (без змін)';

  @override
  String get clientId => 'Client-ID';

  @override
  String get clientIdUnchanged => 'Client-ID (без змін)';

  @override
  String get appKey => 'App-Key';

  @override
  String get appKeyUnchanged => 'App-Key (без змін)';

  @override
  String get invalidClientId => 'Потрібно вказати дійсний Client-ID!';

  @override
  String get invalidAppKey => 'Потрібно вказати дійсний App-Key!';

  @override
  String get invalidUsername => 'Введіть ім’я користувача!';

  @override
  String get invalidPassword => 'Введіть пароль!';

  @override
  String get badCertificate => 'Сталася помилка сертифіката!';

  @override
  String unexpectedError(String message) {
    return 'Сталася неочікувана помилка: $message';
  }

  @override
  String get forbidden => 'У вас немає прав для виконання цієї дії!';

  @override
  String get incorrectCredentials => 'Не вдалося увійти!';

  @override
  String get tooManyLogins =>
      'Забагато спроб входу. Зачекайте трохи й повторіть спробу.';

  @override
  String get approveClient => 'Підтвердити';

  @override
  String get approveClientTitle => 'Підтвердити пристрій';

  @override
  String get rejectClient => 'Відхилити';

  @override
  String get clientRejected => 'Пристрій відхилено або він більше не існує.';

  @override
  String get clientPending => 'Очікує підтвердження';

  @override
  String get decideLater => 'Вирішити пізніше';

  @override
  String get pendingClientQuestion => 'Пристрій ще не підтверджено';

  @override
  String get pendingClientInfo =>
      'Пристрій не отримає даних, доки ви його не підтвердите. Він є у списку пристроїв. У разі відхилення його буде видалено.';

  @override
  String get confirmationCode => 'Код підтвердження';

  @override
  String get codeMatches => 'Збігається';

  @override
  String get codeDiffers => 'Не збігається';

  @override
  String get personChecked => 'Особу перевірено';

  @override
  String get codeNotSupported =>
      'Застосунок на пристрої застарий і не показує код. Перевірте, чи знаєте ви цю особу та чи вона саме зараз реєструє пристрій.';

  @override
  String get enterCodeHint => 'Введіть 4 цифри, які показує пристрій.';

  @override
  String get compareCodeHint => 'Чи показує пристрій ті самі цифри?';

  @override
  String get wrongCode =>
      'Неправильний код. Після 5 неправильних кодів пристрій видаляється.';

  @override
  String get settingsDevicesInfo => 'Реєстрація нових пристроїв';

  @override
  String get confirmationOff => 'Вимк.';

  @override
  String get confirmationCompare => 'Порівняти';

  @override
  String get confirmationEnter => 'Ввести';

  @override
  String get confirmationOffInfo => 'Нові пристрої підтверджуються без коду.';

  @override
  String get confirmationCompareInfo =>
      'Пристрій і застосунок адміністратора показують ті самі 4 цифри, адміністратор порівнює їх.';

  @override
  String get confirmationEnterInfo =>
      'Лише пристрій показує 4 цифри, адміністратор вводить їх.';

  @override
  String get confirmationOldApps =>
      'Спершу оновіть усі застосунки адміністратора та реєстрації цього сервера. Версії до 4.1.0 із цим налаштуванням не можуть підтверджувати пристрої.';

  @override
  String get records => 'Записи';

  @override
  String get adminUsers => 'Адміністратори';

  @override
  String get devices => 'Пристрої';

  @override
  String get settings => 'Налаштування';

  @override
  String get logout => 'Вийти';

  @override
  String get navLibrary => 'Бібліотека';

  @override
  String get navListeners => 'Слухачі';

  @override
  String get navAdministration => 'Керування';

  @override
  String get navOperations => 'Система';

  @override
  String get profile => 'Профіль';

  @override
  String get relogin => 'Вас автоматично виведено із системи! Увійдіть знову!';

  @override
  String get advanced => 'Додатково';

  @override
  String get add => 'Додати';

  @override
  String get remove => 'Видалити';

  @override
  String get open => 'Відкрити';

  @override
  String get select => 'Вибрати';

  @override
  String get cancel => 'Скасувати';

  @override
  String get filter => 'Фільтр';

  @override
  String get filterByGroup => 'Фільтрувати за цією групою';

  @override
  String get removeAllFilters => 'Видалити всі фільтри';

  @override
  String get play => 'Відтворити';

  @override
  String get pause => 'Пауза';

  @override
  String get playbackPosition => 'Позиція відтворення';

  @override
  String get settingsAccount => 'Обліковий запис';

  @override
  String get settingsAccountInfo => 'Користувач, пароль і сеанси';

  @override
  String get settingsAppearance => 'Вигляд і мова';

  @override
  String get settingsAppearanceInfo => 'Світла чи темна тема, кольори і мова';

  @override
  String get settingsRecordsInfo => 'Вигляд списку записів';

  @override
  String get groupingInfo => 'За якою ознакою групуються записи у списку';

  @override
  String get groupAlbumFirst => 'Показувати альбом перед датою';

  @override
  String get settingsUploadInfo => 'Бітрейти, перевірка та резервна копія';

  @override
  String get settingsShareInfo => 'Типові значення і ваші посилання';

  @override
  String get settingsSyncInfo => 'Зберігання журналу аудиту';

  @override
  String get settingsAiInfo => 'Обробка за допомогою ШІ';

  @override
  String get settingsStatisticsInfo => 'Збір і зберігання';

  @override
  String get settingsStorageInfo => 'Зайнятість і поріг попередження';

  @override
  String get settingsCacheInfo => 'Кешовані зображення';

  @override
  String get connectionSettingsInfo =>
      'Адреса та QR-код для підключення застосунку';

  @override
  String get sessionsInfo => 'Пристрої, на яких ви увійшли';

  @override
  String get defaultBitrateInfo => 'Бітрейт для стиснення нових записів';

  @override
  String get genreBitratesInfo => 'Власний бітрейт для окремих жанрів';

  @override
  String get uploadValidationInfo =>
      'Які MP3-теги мають бути задані під час завантаження';

  @override
  String get shareSettingsInfo => 'Термін дії та обмеження посилань';

  @override
  String get shareMyLinksInfo => 'Перегляд і видалення ваших посилань';

  @override
  String get themeModeInfo => 'Світла, темна або як у системі';

  @override
  String get colorsInfo => 'Колірна схема застосунку';

  @override
  String get languageInfo => 'Мова інтерфейсу';

  @override
  String get statisticsYearsInfo => 'Скільки років зберігається підсумок';

  @override
  String get cacheRemoveTimeInfo => 'Як довго зображення зберігаються в кеші';

  @override
  String get licensesInfo => 'Ліцензії використаних пакетів';

  @override
  String get versionInfo => 'Версія застосунку адміністратора';

  @override
  String get noSettingsFound => 'Немає відповідних налаштувань';

  @override
  String get shortcuts => 'Комбінації клавіш';

  @override
  String get shortcutsInfo => 'Керування з клавіатури';

  @override
  String get shortcutSearch => 'Перейти до пошуку';

  @override
  String get shortcutSettings => 'Відкрити налаштування';

  @override
  String get shortcutSave => 'Зберегти форму';

  @override
  String get shortcutClose => 'Закрити форму';

  @override
  String get shortcutReload => 'Перезавантажити список';

  @override
  String get keyControl => 'Ctrl';

  @override
  String get keyDelete => 'Del';

  @override
  String get addGroup => 'Група';

  @override
  String get cover => 'Обкладинка';

  @override
  String get enlargeCover => 'Збільшити обкладинку';

  @override
  String get enlargeQrCode => 'Збільшити QR-код';

  @override
  String stepOf(int step, int count) {
    return 'Крок $step з $count';
  }

  @override
  String uploadRunning(int count, int percent) {
    return '$count триває · $percent %';
  }

  @override
  String get uploadDone => 'Завантаження завершено';

  @override
  String get registerStepScan => 'Сканування';

  @override
  String get registerStepConfirm => 'Перевірка коду';

  @override
  String get registerStepCheck => 'Схожі';

  @override
  String get registerStepData => 'Назва';

  @override
  String get registerStepDone => 'Зареєстровано';

  @override
  String get deleteQuestion => 'Видалити остаточно?';

  @override
  String get saveNow => 'Зберегти зараз';

  @override
  String get stepBack => 'Назад';

  @override
  String get uploadNavigation => 'Завантаження';

  @override
  String get uploads => 'Завантаження';

  @override
  String get uploadStart => 'Завантажити';

  @override
  String get uploadDrop => 'Перетягніть сюди аудіофайли або теки';

  @override
  String uploadUnsupported(Object files) {
    return 'Формат не підтримується, пропущено: $files';
  }

  @override
  String get uploadQueueEmpty => 'Завантажень поки немає.';

  @override
  String get uploadCancel => 'Скасувати завантаження';

  @override
  String get uploadClear => 'Прибрати завершені';

  @override
  String get uploadOpen => 'Відкрити сторінку завантаження';

  @override
  String uploadProgress(int done, int total) {
    return 'Готово $done з $total';
  }

  @override
  String get uploadFileTooLarge => 'Файл завеликий.';

  @override
  String get uploadStateWaiting => 'Очікує';

  @override
  String get uploadStateUploading => 'Завантажується';

  @override
  String get uploadStateDone => 'Завантажено';

  @override
  String get uploadStateInvalid => 'Недійсний';

  @override
  String get uploadStateFailed => 'Помилка';

  @override
  String get uploadStateCancelled => 'Скасовано';

  @override
  String updateAvailable(String version) {
    return 'Доступне оновлення $version';
  }

  @override
  String selectedCount(int count) {
    return 'Вибрано: $count';
  }

  @override
  String get saved => 'Збережено';

  @override
  String get discardChanges => 'Скасувати зміни?';

  @override
  String get discardChangesInfo => 'Зміни в цій формі ще не збережено.';

  @override
  String get discard => 'Скасувати';

  @override
  String get apply => 'Застосувати';

  @override
  String get requiredHint => '* Обовʼязкове поле';

  @override
  String get grouping => 'Групування';

  @override
  String get groupingDateAlbum => 'Дата + альбом';

  @override
  String get groupingDate => 'Дата';

  @override
  String get groupingNone => 'Немає';

  @override
  String get groupingAlbum => 'Альбом';

  @override
  String get groupingArtist => 'Виконавець';

  @override
  String get groupingGenre => 'Жанр';

  @override
  String get groupingMonth => 'Місяць';

  @override
  String get groupingYear => 'Рік';

  @override
  String get groupingLanguage => 'Мова';

  @override
  String get withoutAlbum => 'Без альбому';

  @override
  String get withoutArtist => 'Без виконавця';

  @override
  String get withoutGenre => 'Без жанру';

  @override
  String get withoutLanguage => 'Без мови';

  @override
  String get shortcutNew => 'Створити';

  @override
  String get shortcutDelete => 'Видалити (з підтвердженням)';

  @override
  String get shortcutMove => 'Вибрати рядок';

  @override
  String get shortcutOpen => 'Відкрити рядок';

  @override
  String get shortcutArea => 'Відкрити розділ';

  @override
  String get shortcutsGeneral => 'Загальні';

  @override
  String get shortcutsList => 'Списки';

  @override
  String get shortcutsForm => 'Форма';

  @override
  String get moreActions => 'Інші дії';

  @override
  String get settingsInfo => 'Версія і ліцензії';

  @override
  String get general => 'Загальні';

  @override
  String get next => 'Далі';

  @override
  String get edit => 'Редагувати';

  @override
  String get secretStored => 'Збережено';

  @override
  String get transcriptSave => 'Зберегти транскрипт';

  @override
  String get transcriptSaved => 'Транскрипт збережено';

  @override
  String get transcriptTimed => 'З часом';

  @override
  String get transcriptSeek => 'Відтворити звідси';

  @override
  String get search => 'Пошук';

  @override
  String get clearSearch => 'Очистити пошук';

  @override
  String get save => 'Зберегти';

  @override
  String get noChanges => 'Немає змін';

  @override
  String get confirmAccount => 'Змініть пароль, щоб продовжити.';

  @override
  String get actualPassword => 'Поточний пароль';

  @override
  String get newPassword => 'Новий пароль';

  @override
  String get confirmNewPassword => 'Підтвердьте пароль';

  @override
  String get invalidConfirmPasswords =>
      'Новий пароль не збігається з підтвердженням.';

  @override
  String get updatePasswordFailed => 'Не вдалося змінити пароль!';

  @override
  String get passwordNotChanged =>
      'Новий пароль має відрізнятися від поточного.';

  @override
  String get actualUser => 'Поточний користувач';

  @override
  String get changePassword => 'Змінити пароль';

  @override
  String get noData => 'Записів не знайдено!';

  @override
  String get loadFailed => 'Не вдалося завантажити.';

  @override
  String get reload => 'Оновити';

  @override
  String get folderUp => 'На рівень вище';

  @override
  String get fastActions => 'Швидке редагування';

  @override
  String get editClient => 'Редагувати пристрій';

  @override
  String get registerClient => 'Зареєструвати клієнт';

  @override
  String get displayName => 'Назва';

  @override
  String get invalidDisplayName => 'Введіть назву!';

  @override
  String get deleteConfirmation => 'Ви дійсно хочете видалити вибрані записи?';

  @override
  String get yes => 'Так';

  @override
  String get createUser => 'Створити адміністратора';

  @override
  String get editUser => 'Редагувати адміністратора';

  @override
  String get notFound => 'Запитаний запис не знайдено!';

  @override
  String get retrieveTokenFailed => 'Не вдалося отримати токен!';

  @override
  String get connectingToServer => 'Підключення до сервера …';

  @override
  String get invalidDeviceName => 'Введіть назву пристрою!';

  @override
  String get deviceName => 'Назва пристрою';

  @override
  String lastTokenRefresh(String date) {
    return 'Остання активність: $date';
  }

  @override
  String get groups => 'Групи';

  @override
  String get groupName => 'Назва групи';

  @override
  String get createGroup => 'Створити групу';

  @override
  String get editGroup => 'Редагувати групу';

  @override
  String get groupIsDefault => 'Група за замовчуванням';

  @override
  String get groupIsDefaultHint =>
      'Група призначається за замовчуванням під час створення клієнта.';

  @override
  String get invalidGroupName => 'Введіть назву!';

  @override
  String get invalidGroupIsDefault =>
      'Вкажіть, чи є група групою за замовчуванням!';

  @override
  String get uploading => 'Файли завантажуються.';

  @override
  String get unknown => 'Невідомо';

  @override
  String get date => 'Дата';

  @override
  String get artist => 'Виконавець';

  @override
  String get genre => 'Жанр';

  @override
  String get album => 'Альбом';

  @override
  String toLargeFile(String fileName) {
    return 'Файл $fileName завеликий.';
  }

  @override
  String uploadingFileFailed(String fileName, String error) {
    return 'Під час завантаження файлу $fileName сталася помилка: $error';
  }

  @override
  String get invalidMp3File => 'Файл не є дійсним аудіофайлом.';

  @override
  String get invalidFileNoContent => 'Файл порожній.';

  @override
  String get uploadFolder => 'Завантажити папку';

  @override
  String get uploadFiles => 'Завантажити файли';

  @override
  String get actualConnectionSettings => 'Поточні налаштування підключення';

  @override
  String get editRecord => 'Редагувати запис';

  @override
  String get title => 'Назва';

  @override
  String get invalidTitle => 'Потрібно вказати назву.';

  @override
  String get uploadFinished => 'Завантаження завершено.';

  @override
  String get notUploadedFiles => 'Наступні файли не завантажено.';

  @override
  String get uploadSettings => 'Налаштування завантаження';

  @override
  String get compressionRate => 'Бітрейт у кбіт/с';

  @override
  String get compressionInfo =>
      'Стиснення виконується під час наступного завантаження. Якщо бітрейт порожній, діє 192 кбіт/с.';

  @override
  String get invalidCompressionRate => 'Значення має бути більшим за нуль.';

  @override
  String get version => 'Версія';

  @override
  String get back => 'назад';

  @override
  String get folder => 'Папка';

  @override
  String get selectGroups => 'Виберіть групи для записів';

  @override
  String get language => 'Мова';

  @override
  String get defaults => 'За замовчуванням';

  @override
  String get editBitrates => 'Редагувати бітрейти';

  @override
  String get bitrates => 'Бітрейти';

  @override
  String get bitrate => 'Бітрейт';

  @override
  String get info => 'Інформація';

  @override
  String get ok => 'Ок';

  @override
  String get livestreams => 'Прямі трансляції';

  @override
  String get editLivestream => 'Редагувати пряму трансляцію';

  @override
  String get createLivestream => 'Створити пряму трансляцію';

  @override
  String get streamUrl => 'URL прямої трансляції';

  @override
  String get streamUrlHint =>
      'Внутрішній URL кінцевої точки трансляції: http://<адреса>:<порт>';

  @override
  String get similarClients => 'Схожі пристрої';

  @override
  String get onlyNew => 'Нові';

  @override
  String get uploadValidation => 'Перевірка MP3-тегів';

  @override
  String get uploadValidLanguage => 'Мову вказано';

  @override
  String get uploadValidTitle => 'Назву вказано';

  @override
  String get uploadValidNumber => 'Номер треку вказано';

  @override
  String get uploadValidCover => 'Обкладинку вказано';

  @override
  String get uploadValidArtist => 'Виконавця вказано';

  @override
  String get uploadValidAlbum => 'Альбом вказано';

  @override
  String get uploadValidGenre => 'Жанр вказано';

  @override
  String get uploadValidAlbums => 'Дозволені альбоми';

  @override
  String get uploadValidAlbumInfo =>
      'Виберіть відомі альбоми або введіть інші. Без вибору дійсні всі альбоми.';

  @override
  String get uploadValidGenres => 'Дозволені жанри';

  @override
  String get uploadValidGenreInfo =>
      'Виберіть відомі жанри або введіть інші. Без вибору дійсні всі жанри.';

  @override
  String get uploadValidFilename => 'Шаблон назви файлу';

  @override
  String get uploadValidFilenameInfo =>
      'Назва файлу має відповідати певному формату. Регулярний вираз. За замовчуванням без обмежень.';

  @override
  String get uploadInvalidLanguage => 'Мову не вказано або вона невідома.';

  @override
  String get uploadInvalidAlbum => 'Альбом не вказано.';

  @override
  String get uploadInvalidAlbums => 'Альбом недійсний.';

  @override
  String get uploadInvalidGenre => 'Жанр не вказано.';

  @override
  String get uploadInvalidGenres => 'Жанр недійсний.';

  @override
  String get uploadInvalidArtist => 'Виконавця не вказано.';

  @override
  String get uploadInvalidTitle => 'Назву не вказано.';

  @override
  String get uploadInvalidNumber => 'Номер треку не вказано.';

  @override
  String get uploadInvalidCover => 'Обкладинка відсутня.';

  @override
  String get uploadInvalidFilenameFormat =>
      'Назва файлу не відповідає очікуваному формату.';

  @override
  String get uploadValidFailed =>
      'Під час завантаження сталася неочікувана помилка.';

  @override
  String get doNotValidate => 'Не перевіряти';

  @override
  String get validate => 'Перевіряти';

  @override
  String get required => 'Обов’язково';

  @override
  String get assignTo => 'Призначити';

  @override
  String get selectLoaded => 'Вибрати всі завантажені елементи';

  @override
  String get makeUndeletable => 'Не видаляється';

  @override
  String get lock => 'Заблокувати';

  @override
  String get newUpdate => 'Встановити оновлення?';

  @override
  String get later => 'Пізніше';

  @override
  String get checkUpdate => 'Перегляньте нові функції та покращення.';

  @override
  String get updateInstall => 'Оновити та встановити';

  @override
  String get downloading => 'Завантаження...';

  @override
  String get updateDownloadFailed =>
      'Не вдалося завантажити. Спробуйте ще раз.';

  @override
  String newVersion(String latestVersion) {
    return 'Доступна нова версія $latestVersion.';
  }

  @override
  String oldVersion(String appVersion) {
    return 'Зараз у вас версія $appVersion.';
  }

  @override
  String get inactive => 'Неактивний';

  @override
  String get clientOnline => 'У мережі';

  @override
  String get clientListening => 'Слухає';

  @override
  String get cacheSettings => 'Керування пам’яттю';

  @override
  String get cacheRemove => 'Очистити кеш';

  @override
  String get cacheRemoveTime => 'Очищати через';

  @override
  String get cacheRangeWeek => '1 тиждень';

  @override
  String get cacheRangeMonth => '1 місяць';

  @override
  String get cacheRangeYear => '1 рік';

  @override
  String get cacheRangeNever => 'Ніколи';

  @override
  String get cacheCleared => 'Кеш успішно очищено.';

  @override
  String get cacheClearedFailed => 'Не вдалося очистити кеш.';

  @override
  String get instance => 'Інстанція';

  @override
  String get syncUnsupported =>
      'Сервер не підтримує синхронізацію. Оновіть сервер, щоб нею користуватися.';

  @override
  String get sync => 'Синхронізація';

  @override
  String notOwned(String owner) {
    return 'Властивості може редагувати лише власник «$owner».';
  }

  @override
  String get assignAndRemove => 'Перенести дані та видалити.';

  @override
  String get assign => 'Перенести дані та зберегти старий пристрій.';

  @override
  String get assignFailed => 'Не вдалося перенести обране та налаштування.';

  @override
  String get peers => 'Інстанції';

  @override
  String get invitations => 'Запрошення';

  @override
  String get audit => 'Журнал аудиту';

  @override
  String get approve => 'Схвалити';

  @override
  String get reject => 'Відхилити';

  @override
  String get close => 'Закрити';

  @override
  String get copy => 'Копіювати';

  @override
  String get copied => 'Скопійовано.';

  @override
  String get unlink => 'Видалити реєстрацію';

  @override
  String get synchronize => 'Синхронізувати';

  @override
  String get unassigned => 'Не призначено';

  @override
  String get recordsOfInstance => 'Записи інстанції';

  @override
  String get peerStateRequested => 'Запит надіслано';

  @override
  String get peerStatePendingApproval => 'Очікує схвалення';

  @override
  String get peerStateResponsePending => 'Схвалено, очікується відповідь';

  @override
  String get peerStateLinked => 'Пов’язано';

  @override
  String get peerStateRejected => 'Відхилено';

  @override
  String peerKeysUpdatedAt(String date) {
    return 'Ключі востаннє оновлено: $date';
  }

  @override
  String get peerPendingApprovalInfo =>
      'Інстанція хоче синхронізувати записи з цією інстанцією. Після схвалення партнера буде повідомлено, і синхронізацію буде ввімкнено відповідно до правил. Відхилений запит видаляється.';

  @override
  String get peerRequestedInfo =>
      'Запит надіслано, він очікує схвалення адміністратора партнера.';

  @override
  String get peerUrl => 'Адреса партнера';

  @override
  String get invitationCode => 'Код запрошення';

  @override
  String get requestRegistration => 'Запросити реєстрацію';

  @override
  String get requestRegistrationSend => 'Надіслати запит';

  @override
  String get requestRegistrationInfo =>
      'Введіть HTTPS-адресу партнера та код запрошення, створений адміністратором партнера.';

  @override
  String get invitationCreated => 'Запрошення створено';

  @override
  String invitationInfo(String date) {
    return 'Передайте адресу та код адміністратору партнера. Код можна використати один раз до $date, і він більше не буде показаний.';
  }

  @override
  String invitationExpiresAt(String date) {
    return 'Дійсне до $date';
  }

  @override
  String get outgoingRules => 'Вихідні правила';

  @override
  String get incomingRules => 'Вхідні правила';

  @override
  String get outgoingRule => 'Вихідне правило';

  @override
  String get incomingRule => 'Вхідне правило';

  @override
  String get outgoingRulesInfo =>
      'Власні записи, що відповідають правилу, надсилаються партнеру. Без правила нічого не надсилається. Правила застосовуються лише до нових записів або ручної синхронізації.';

  @override
  String get incomingRulesInfo =>
      'Отримані записи призначаються групам найконкретнішого відповідного правила. Без відповідного правила вони не призначаються.';

  @override
  String get ruleInfo =>
      'Кілька значень одного критерію поєднуються через АБО, критерії — через І. Отримані записи зіставляються за назвою без урахування регістру.';

  @override
  String get ruleEmptyMatchesAll => 'Порожнє значення відповідає всьому.';

  @override
  String get ruleMatchesAll => 'Усі записи';

  @override
  String get ruleGroups => 'Групи отриманих записів';

  @override
  String unlinkTitle(String instance) {
    return 'Видалити реєстрацію $instance';
  }

  @override
  String get unlinkInfo =>
      'Синхронізацію буде зупинено, а партнера повідомлено. Синхронізовані записи залишаться, якщо ви їх не видалите.';

  @override
  String get unlinkDeleteRecords => 'Видалити синхронізовані записи';

  @override
  String unlinkDeleteRecordsInfo(String instance) {
    return 'Усі записи, отримані від $instance, буде видалено тут, зокрема заблоковані. $instance отримає запит видалити записи цієї інстанції.';
  }

  @override
  String unlinkKeepRecordsInfo(String instance) {
    return 'Записи, отримані від $instance, залишаться тут, і їх можна видалити вручну.';
  }

  @override
  String get unlinkLocally => 'Видалити лише локально';

  @override
  String unlinkLocallyInfo(String instance) {
    return 'Не вдалося повідомити $instance. Якщо видалити реєстрацію лише локально, $instance зберігатиме реєстрацію, доки її не видалить адміністратор партнера.';
  }

  @override
  String unlinkLocallyDeleteInfo(String instance) {
    return 'Не вдалося повідомити $instance. Якщо видалити реєстрацію лише локально, записи, отримані від $instance, буде видалено тут. Записи цієї інстанції $instance збереже.';
  }

  @override
  String registrationReceived(String instance) {
    return 'Новий запит на реєстрацію від $instance.';
  }

  @override
  String syncResult(int queued, int skipped) {
    return '$queued передач поставлено в чергу, $skipped записів пропущено.';
  }

  @override
  String get federationDisabled => 'Синхронізацію на сервері не налаштовано.';

  @override
  String get federationInvalidUrl => 'Адреса має бути дійсною HTTPS-адресою.';

  @override
  String get federationRemoteUnreachable => 'Партнер недоступний.';

  @override
  String get federationRemoteRejected =>
      'Партнер відхилив запит. Перевірте код запрошення.';

  @override
  String get federationInvalidDiscovery =>
      'Партнер повертає недійсну інформацію.';

  @override
  String get federationInstanceConflict =>
      'Інстанцію з такою назвою вже зареєстровано.';

  @override
  String get federationInvalidState =>
      'Дія неможлива в поточному стані партнера.';

  @override
  String get federationInvalidInvitation => 'Код запрошення недійсний.';

  @override
  String auditRecords(int count) {
    return '$count записів';
  }

  @override
  String get auditStatus => 'Статус';

  @override
  String get auditSource => 'Джерело';

  @override
  String get auditTarget => 'Ціль';

  @override
  String get auditTransaction => 'Транзакція';

  @override
  String get auditMessage => 'Повідомлення';

  @override
  String get auditSuccess => 'Успішно';

  @override
  String get auditFailed => 'Помилка';

  @override
  String get auditSkipped => 'Пропущено';

  @override
  String get auditRegistrationRequested => 'Реєстрацію запрошено';

  @override
  String get auditRegistrationReceived => 'Отримано запит на реєстрацію';

  @override
  String get auditRegistrationApproved => 'Реєстрацію схвалено';

  @override
  String get auditRegistrationRejected => 'Реєстрацію відхилено';

  @override
  String get auditUnlinked => 'Реєстрацію видалено';

  @override
  String get auditKeysChanged => 'Ключі змінено';

  @override
  String get auditRecordPushed => 'Запис надіслано';

  @override
  String get auditRecordReceived => 'Запис отримано';

  @override
  String get auditRecordUpdated => 'Запис оновлено';

  @override
  String get auditRecordDeleted => 'Запис видалено';

  @override
  String get auditRecordsRemoved => 'Записи вилучено';

  @override
  String rejectTitle(String instance) {
    return 'Відхилити запит $instance';
  }

  @override
  String rejectInfo(String instance) {
    return '$instance буде повідомлено про відхилення, а запит видалено. Якщо $instance недоступна, запит усе одно буде видалено. Для нового запиту $instance потрібен новий код запрошення.';
  }

  @override
  String get auditNewEntries => 'Нові записи – оновити';

  @override
  String get auditRetention => 'Зберігати журнал аудиту';

  @override
  String get auditRetentionInfo =>
      'Старіші записи журналу аудиту синхронізації видаляються автоматично.';

  @override
  String get retentionThreeMonths => '3 місяці';

  @override
  String get retentionSixMonths => '6 місяців';

  @override
  String get invitationAddress => 'Адреса цієї інстанції';

  @override
  String get rules => 'Правила';

  @override
  String get ruleAllInstances => 'Усі інстанції';

  @override
  String get ruleEmptyAllInstances =>
      'Порожнє значення застосовується до всіх інстанцій, зокрема пов’язаних пізніше.';

  @override
  String get peerNoRules =>
      'До цієї інстанції не застосовується жодне правило.';

  @override
  String get peerRulesInfo =>
      'Правилами керують у розділі Синхронізація → Правила. Правила, обмежені інстанцією, мають пріоритет над правилами для всіх інстанцій.';

  @override
  String approveTitle(String instance) {
    return 'Схвалити запит $instance';
  }

  @override
  String approveInfo(String instance, int count) {
    return '$instance буде повідомлено, і синхронізацію буде ввімкнено. Відтоді до $instance застосовуються $count вихідних правил: нові власні записи, що їм відповідають, надсилаються до $instance.';
  }

  @override
  String get ruleSourceGroups => 'Групи записів, які надсилаються';

  @override
  String receivedFrom(String owner) {
    return 'Отримано від $owner';
  }

  @override
  String get syncState => 'Синхронізація';

  @override
  String get syncStateReceived => 'Отримано';

  @override
  String get syncStateSent => 'Надіслано';

  @override
  String get syncStateProblem => 'Проблема';

  @override
  String get syncStateNone => 'Не синхронізовано';

  @override
  String syncProblemWith(String instance) {
    return 'Не вдалося синхронізувати з $instance';
  }

  @override
  String get syncProblemFailed =>
      'Остаточна помилка. Спробуйте ще раз через «Синхронізувати».';

  @override
  String syncProblemRetry(String date) {
    return 'Наступна спроба: $date';
  }

  @override
  String syncSentCount(int count) {
    return 'Надіслано до $count інстанцій';
  }

  @override
  String syncProblemCount(int count) {
    return '$count проблем';
  }

  @override
  String get auditResult => 'Результат';

  @override
  String get auditDirection => 'Напрямок';

  @override
  String get auditAction => 'Дія';

  @override
  String get auditIncoming => 'Вхідні';

  @override
  String get auditOutgoing => 'Вихідні';

  @override
  String get auditFilterReset => 'Скинути фільтри';

  @override
  String get auditSelectionClear => 'Скасувати вибір';

  @override
  String get auditDeleteSelected => 'Видалити вибране';

  @override
  String auditDeleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Буде видалено $count записів.',
      few: 'Буде видалено $count записи.',
      one: 'Буде видалено 1 запис.',
    );
    return '$_temp0 Продовжити?';
  }

  @override
  String get auditFilterRemove => 'Видалити фільтр';

  @override
  String get invitationNew => 'Нове запрошення';

  @override
  String get invitationNewInfo =>
      'Буде створено код запрошення, який партнерська інстанція може один раз використати для реєстрації.';

  @override
  String get create => 'Створити';

  @override
  String get auditRecordRemoved => 'Запис більше недоступний';

  @override
  String get auditPending => 'Очікує';

  @override
  String get invitationValidity => 'Термін дії';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count годин',
      few: '$count години',
      one: '1 година',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів',
      few: '$count дні',
      one: '1 день',
    );
    return '$_temp0';
  }

  @override
  String get syncStatePending => 'Надсилається';

  @override
  String get auditRecordRevoked => 'Синхронізацію відкликано';

  @override
  String get auditAddressChanged => 'Адресу змінено';

  @override
  String get federationInvalidPeer => 'Вибрану інстанцію не пов’язано.';

  @override
  String get federationUnknownKeys =>
      'Інстанція за новою адресою не може довести, що володіє відомим ключем. Якщо її ключі також замінено, видаліть реєстрацію та надішліть запит повторно.';

  @override
  String get revokeSync => 'Відкликати синхронізацію';

  @override
  String get revokeSyncInfo =>
      'Записи буде видалено у вибраних інстанціях і збережено тут. Вони більше не надсилатимуться туди автоматично або разом з папками, доки їх знову не синхронізують по одному.';

  @override
  String revokeResult(int count) {
    return 'Заплановано $count видалень у партнерів.';
  }

  @override
  String transferPercent(int percent) {
    return '$percent %';
  }

  @override
  String transferWaiting(String date) {
    return 'Очікування до $date';
  }

  @override
  String get allInstances => 'Усі інстанції';

  @override
  String get changeAddress => 'Змінити адресу';

  @override
  String changeAddressTitle(String instance) {
    return 'Змінити адресу $instance';
  }

  @override
  String changeAddressInfo(String instance) {
    return '$instance має бути доступна за новою адресою з тією ж назвою та підписувати відомим ключем. Відкриті передачі буде одразу повторено.';
  }

  @override
  String addressChanged(String instance, String url) {
    return '$instance тепер доступна за адресою $url.';
  }

  @override
  String syncRevokedAt(String date) {
    return 'Синхронізацію відкликано $date';
  }

  @override
  String syncPendingCount(int count) {
    return 'Відкрито $count передач';
  }

  @override
  String syncRevokedCount(int count) {
    return 'Відкликано для $count інстанцій';
  }

  @override
  String get changeCover => 'Змінити обкладинку';

  @override
  String get removeCover => 'Видалити обкладинку';

  @override
  String get invalidCover =>
      'Обкладинка має бути зображенням JPEG або PNG і не перевищувати розмір, дозволений сервером (за замовчуванням 8 МБ).';

  @override
  String get licenses => 'Ліцензії';

  @override
  String get announcements => 'Оголошення';

  @override
  String get createAnnouncement => 'Створити оголошення';

  @override
  String get editAnnouncement => 'Редагувати оголошення';

  @override
  String get announcementsNotSupported =>
      'Сервер не підтримує оголошення. Оновіть сервер, щоб користуватися оголошеннями.';

  @override
  String get announcementActive => 'активне';

  @override
  String get announcementTargetInfo =>
      'Якщо групи та пристрої не вибрано, оголошення показується на всіх пристроях.';

  @override
  String get message => 'Повідомлення';

  @override
  String get invalidMessage => 'Потрібно вказати повідомлення.';

  @override
  String get severity => 'Тип';

  @override
  String get severityInfo => 'Інформація';

  @override
  String get severityMaintenance => 'Технічне обслуговування';

  @override
  String get severityImportant => 'Важливо';

  @override
  String get limitPeriod => 'Обмежити період';

  @override
  String get limitPeriodInfo =>
      'Оголошення автоматично видаляється після завершення терміну дії.';

  @override
  String get validUntilDeleted => 'Дійсне до видалення';

  @override
  String get validFrom => 'Дійсне з';

  @override
  String get validTo => 'Дійсне до';

  @override
  String validFromDate(Object date) {
    return 'з $date';
  }

  @override
  String validToDate(Object date) {
    return 'до $date';
  }

  @override
  String get validAlways => 'Без обмежень';

  @override
  String get invalidPeriod => 'Кінець має бути пізніше за початок.';

  @override
  String get noDevicesSelected => 'Пристрої не вибрано';

  @override
  String get share => 'Поділитися';

  @override
  String get shareValidFor => 'Термін дії';

  @override
  String get shareValid1Hour => '1 година';

  @override
  String get shareValid1Day => '1 день';

  @override
  String get shareValid7Days => '7 днів';

  @override
  String get shareValid30Days => '30 днів';

  @override
  String get shareValid90Days => '90 днів';

  @override
  String get shareSingleUse => 'Одноразове посилання';

  @override
  String get shareSingleUseHint =>
      'Посилання можна відкрити для завантаження лише один раз.';

  @override
  String get shareAllowListening => 'Дозволити прослуховування в браузері';

  @override
  String get shareAllowListeningHint =>
      'Одержувачі можуть прослухати записи на сторінці посилання в браузері.';

  @override
  String get shareListening => 'Дозволити прослуховування';

  @override
  String get shareUseAsDefault =>
      'Використовувати за замовчуванням і більше не питати під час поширення';

  @override
  String get shareLinkCreated => 'Посилання створено';

  @override
  String get shareLinkHint =>
      'Кожен, хто відкриє посилання, може завантажити записи без застосунку. Кілька записів надаються як ZIP-архів.';

  @override
  String get linkCopied => 'Посилання скопійовано.';

  @override
  String get shareRulesInfo =>
      'Клієнти вибраних груп можуть ділитися записами, що відповідають правилу. У межах критерію достатньо одного збігу, мають збігатися всі критерії. Без правила клієнти не можуть ділитися.';

  @override
  String get addShareRule => 'Створити правило';

  @override
  String get editShareRule => 'Редагувати правило';

  @override
  String get shareRuleName => 'Назва';

  @override
  String get shareRuleNameHint =>
      'Без назви у списку відображаються жанри, альбоми та виконавці правила.';

  @override
  String get shareRuleNoGroup =>
      'Кожне правило потребує щонайменше однієї групи.';

  @override
  String get shareRuleEmpty =>
      'Кожне правило потребує щонайменше одного жанру, альбому або виконавця, або воно застосовується до всіх записів.';

  @override
  String get shareNotSupported =>
      'Сервер не підтримує поширення. Оновіть сервер, щоб ділитися записами.';

  @override
  String get shareAllRecords => 'Ділитися всіма записами';

  @override
  String get shareAllRecordsInfo =>
      'Клієнти груп можуть ділитися всіма записами, до яких мають доступ. Жанр, альбом і виконавець тоді не враховуються.';

  @override
  String get shareSettings => 'Посилання для поширення';

  @override
  String get shareMyLinks => 'Мої активні посилання';

  @override
  String get shareNoLinks => 'Активних посилань немає.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів',
      few: '$count записи',
      one: '1 запис',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Створено $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Посилання одразу стає недійсним. Ті, хто вже отримав його, більше нічого не зможуть завантажити.';

  @override
  String get shareAdminLinks => 'Мої посилання';

  @override
  String get shareClientLinks => 'Посилання клієнтів';

  @override
  String get shareSearchLinks => 'Посилання на пошук';

  @override
  String get shareSearchLinksInfo =>
      'Посилання на пошук містять лише короткий токен. Сервер зберігає фільтри пошуку, однакові пошуки отримують однаковий токен. Якщо посилання не відкривали протягом цього часу, його буде видалено, і воно перестане працювати.';

  @override
  String get shareSearchLinkRetention => 'Зберігати після останнього відкриття';

  @override
  String get shareUserSettingsAllowed =>
      'Клієнти самі вибирають налаштування посилань';

  @override
  String get shareUserSettingsInfo =>
      'Вимкнено: до посилань клієнтів застосовуються наведені нижче налаштування. Увімкнено: клієнти самі вибирають у застосунку термін дії та одноразове посилання.';

  @override
  String shareTooMany(int limit) {
    return 'Посилання може містити щонайбільше $limit записів. Виберіть менше записів або меншу папку і за потреби створіть кілька посилань.';
  }

  @override
  String get sessions => 'Пристрої, на яких виконано вхід';

  @override
  String get sessionThisDevice => 'Цей пристрій';

  @override
  String get sessionUnknownDevice => 'Невідомий пристрій';

  @override
  String sessionSignedInAt(String date) {
    return 'Вхід виконано з $date';
  }

  @override
  String sessionLastActivity(String date) {
    return 'Остання активність $date';
  }

  @override
  String get sessionEnd => 'Завершити сеанс';

  @override
  String get sessionEndInfo =>
      'Сеанс буде завершено. Пристрій буде виведено із системи щонайпізніше під час наступного оновлення входу.';

  @override
  String get logoutAllDevices => 'Вийти на всіх пристроях';

  @override
  String get logoutAllDevicesInfo =>
      'Усі сеанси, зокрема цей, буде завершено. Після цього кожен пристрій має увійти знову.';

  @override
  String get storage => 'Сховище';

  @override
  String get storageRecords => 'Медіа';

  @override
  String get storageData => 'Сервер і база даних';

  @override
  String storageUsage(String used, String total, String percent) {
    return 'Використано $used з $total ($percent %)';
  }

  @override
  String get storageWarningThreshold => 'Попереджати від';

  @override
  String get storageWarningThresholdInfo =>
      'Починаючи з цього рівня використання, показується повідомлення про потребу розширити сховище.';

  @override
  String storageFull(String name, int percent) {
    return 'Сховище «$name» заповнене на $percent %. Розширте сховище.';
  }

  @override
  String get assignAndRemoveConfirmation =>
      'Групи, а також обране та налаштування, збережені на сервері, буде перенесено на новий пристрій. Після цього старий пристрій буде видалено. Продовжити?';

  @override
  String get favoritesTransferFailed =>
      'Не вдалося перенести обране та налаштування. Старий пристрій не видалено.';

  @override
  String get themeMode => 'Режим';

  @override
  String get themeSystem => 'Системний';

  @override
  String get themeLight => 'Світлий';

  @override
  String get themeDark => 'Темний';

  @override
  String get colors => 'Кольори';

  @override
  String get paletteWekode => 'Стандартні';

  @override
  String get paletteSystem => 'Системні кольори';

  @override
  String get paletteOcean => 'Океан';

  @override
  String get paletteForest => 'Ліс';

  @override
  String get paletteViolet => 'Фіолетовий';

  @override
  String get paletteCoral => 'Кораловий';

  @override
  String get paletteAmber => 'Бурштиновий';

  @override
  String get paletteRose => 'Рожевий';

  @override
  String get languageSystem => 'Мова системи';

  @override
  String get display => 'Оформлення';

  @override
  String get paletteSky => 'Небо';

  @override
  String get paletteIndigo => 'Індиго';

  @override
  String get paletteOlive => 'Оливковий';

  @override
  String get paletteSun => 'Сонце';

  @override
  String get paletteGraphite => 'Графіт';

  @override
  String get paletteCocoa => 'Какао';

  @override
  String get statistics => 'Статистика';

  @override
  String get statisticsDisabled =>
      'Статистику вимкнено – увімкніть її в налаштуваннях';

  @override
  String get statisticsEnabled => 'Збирати статистику прослуховувань';

  @override
  String get statisticsEnabledInfo =>
      'Лише анонімні лічильники за день, без прив’язки до пристроїв.';

  @override
  String get statisticsRetentionDays => 'Зберігати щоденну статистику';

  @override
  String get statisticsRetentionDaysInfo =>
      'Після цього залишаються лише суми за рік.';

  @override
  String get statisticsYears => 'Зберігати річну статистику';

  @override
  String daysCount(int count) {
    return '$count дн.';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count років',
      few: '$count роки',
      one: '1 рік',
    );
    return '$_temp0';
  }

  @override
  String get periodCustom => 'Період';

  @override
  String get periodYears => 'Роки';

  @override
  String get kpiPlays => 'Прослуховування';

  @override
  String get kpiListeningTime => 'Час прослуховування';

  @override
  String get kpiAveragePlay => 'Ø за прослуховування';

  @override
  String get kpiCompleted => 'Дослухано до кінця';

  @override
  String get kpiSkipped => 'Пропущено';

  @override
  String get kpiListeners => 'Ø слухачів на день';

  @override
  String get kpiCoverage => 'Прослухано з каталогу';

  @override
  String get kpiLivestreamTime => 'Час прослуховування трансляцій';

  @override
  String get kpiOnlineNow => 'Зараз у мережі';

  @override
  String kpiListeningNow(int count) {
    return '$count слухають';
  }

  @override
  String comparedToPrevious(String change) {
    return '$change до попереднього періоду';
  }

  @override
  String get timeline => 'Динаміка';

  @override
  String get topLists => 'Топ 10';

  @override
  String get artists => 'Виконавці';

  @override
  String get albums => 'Альбоми';

  @override
  String get genres => 'Жанри';

  @override
  String get languages => 'Мови';

  @override
  String get similarTitles => 'Схожі назви';

  @override
  String get metricListeners => 'Ø слухачів';

  @override
  String get metricLivestreamListeners => 'Ø слухачів ефіру';

  @override
  String get peakTimes => 'Час прослуховування';

  @override
  String get layoutWeekdayHour => 'День тижня × година';

  @override
  String get layoutMonthWeekday => 'Місяць × день тижня';

  @override
  String get layoutYearMonth => 'Рік × місяць';

  @override
  String get unplayedRecords => 'Не прослухано';

  @override
  String get deletedEntry => 'Невідомо';

  @override
  String variantsCount(int count) {
    return '$count версій';
  }

  @override
  String get statisticsEmpty => 'У цей період ще нічого не прослуховувалося.';

  @override
  String get export => 'Експорт';

  @override
  String get exportPdf => 'Звіт PDF';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportSaved => 'Звіт збережено';

  @override
  String get loadMore => 'Завантажити ще';

  @override
  String heatmapCell(String plays, String time, String listeners) {
    return 'Прослуховування $plays · час $time · Ø $listeners слухачів';
  }

  @override
  String heatmapLivestreamCell(String listeners) {
    return 'Ø $listeners слухачів ефіру';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String durationMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds хв';
  }

  @override
  String get statisticsPrivacy =>
      'Анонімні лічильники без прив’язки до окремих пристроїв.';

  @override
  String get legendLess => 'менше';

  @override
  String get legendMore => 'більше';

  @override
  String get metricSkipRate => 'Частка пропусків';

  @override
  String skipRateHint(int count) {
    return 'Лише записи щонайменше з $count прослуховуваннями.';
  }

  @override
  String skipRateValue(String rate) {
    return '$rate пропущено';
  }

  @override
  String get trendsTitle => 'Зростання і падіння';

  @override
  String get trendsRising => 'Зростають';

  @override
  String get trendsFalling => 'Падають';

  @override
  String get trendsNone => 'Немає змін порівняно з попереднім періодом.';

  @override
  String get discoveredTitle => 'Вперше прослухано';

  @override
  String get discoveredHint => 'Записи, вперше прослухані в цей період.';

  @override
  String get discoveredUnknown => 'До цього періоду статистики ще немає.';

  @override
  String get kpiTopTenShare => 'Частка топ-10';

  @override
  String get kpiTopTenShareNote => 'прослуховувань';

  @override
  String get genreTrendTitle => 'Динаміка жанрів';

  @override
  String genreTrendHint(String bucket) {
    return 'Частка всіх прослуховувань за $bucket.';
  }

  @override
  String get bucketWeek => 'тиждень';

  @override
  String get bucketMonth => 'місяць';

  @override
  String get bucketYear => 'рік';

  @override
  String get kpiOnlineNowInfo =>
      'Пристрої, підключені до сервера зараз, і скільки з них щось відтворюють. Лише пристрої, які діляться статусом у мережі, тож їх може бути більше.';

  @override
  String get kpiPlaysInfo =>
      'Зміна кількості прослуховувань від 10 секунд до попереднього періоду. Лише пристрої, які діляться статистикою, без офлайн-плейлистів.';

  @override
  String get kpiListeningTimeInfo =>
      'Зміна часу прослуховування записів до попереднього періоду. Лише пристрої, які діляться статистикою.';

  @override
  String get kpiAveragePlayInfo =>
      'Середня тривалість одного прослуховування на пристроях, які діляться статистикою.';

  @override
  String get kpiCompletedInfo =>
      'Частка прослуховувань, що дійшли до кінця запису.';

  @override
  String get kpiSkippedInfo =>
      'Частка прослуховувань, пропущених до наступного треку.';

  @override
  String get kpiListenersInfo =>
      'Середня кількість різних пристроїв на день, які щось слухали із сервера, записи й трансляції разом. Пристрій враховується один раз на день. Сервер рахує їх сам і повністю.';

  @override
  String get kpiDistinctRecordsInfo =>
      'Частка каталогу, яку прослухали. Лише пристрої, які діляться статистикою, справжня частка може бути вищою.';

  @override
  String get kpiLivestreamTimeInfo =>
      'Загальний час, протягом якого клієнти слухали трансляції. Сервер сам вимірює його щохвилини.';

  @override
  String get kpiTopTenShareInfo =>
      'Частка прослуховувань, що припадає на десять найпопулярніших записів. Висока частка означає, що слухають одне й те саме.';

  @override
  String get kpiDiscoveredInfo =>
      'Частка прослуханих записів, які вперше прослухані в цей період від початку збору статистики. Лише пристрої, які діляться статистикою.';

  @override
  String get livestreamServerTooOld =>
      'Для прямих трансляцій потрібен Media 4.1.0 або новіший. Оновіть сервер, щоб редагувати трансляції.';

  @override
  String get livestreamStart => 'Запустити трансляцію';

  @override
  String get livestreamStop => 'Зупинити трансляцію';

  @override
  String livestreamListenersInfo(int listeners, int fallback) {
    String _temp0 = intl.Intl.pluralLogic(
      listeners,
      locale: localeName,
      other: '$listeners слухачів',
      many: '$listeners слухачів',
      few: '$listeners слухачі',
      one: '1 слухач',
    );
    return '$_temp0, з них $fallback через HLS';
  }

  @override
  String get livestreamStateOnline => 'В ефірі';

  @override
  String get livestreamStateStandby => 'Готова';

  @override
  String get livestreamStateConnecting => 'Підключення';

  @override
  String get livestreamStateSourceLost => 'Джерело втрачено';

  @override
  String get livestreamStateError => 'Помилка';

  @override
  String get livestreamStateStopped => 'Зупинена';

  @override
  String get livestreamStateOffline => 'Офлайн';

  @override
  String get livestreamStateWaitingForSender => 'Очікування відправника';

  @override
  String get livestreamWaitingForSenderHint =>
      'Трансляція готова, але відправник ще не під\'єднаний. Після зупинки OBS повторює спробу лише після зростаючої паузи до однієї хвилини. Зупиніть потік в OBS і запустіть його знову, тоді трансляція одразу вийде в ефір.';

  @override
  String get livestreamSource => 'Джерело';

  @override
  String get livestreamSourceType => 'Звідки йде звук?';

  @override
  String get livestreamTypeHttpPull => 'Інтернет-радіо / Icecast / HLS';

  @override
  String get livestreamTypeLocalInput => 'Звукова карта / мікшер на сервері';

  @override
  String get livestreamTypeVirtualInput =>
      'Віртуальна звукова карта на сервері';

  @override
  String get livestreamTypeChannelServer => 'Канал сервера каналів';

  @override
  String get livestreamTypeWebRtcPull => 'Джерело WebRTC (WHEP)';

  @override
  String get livestreamTypeWebRtcPush => 'OBS / браузер / енкодер (WHIP)';

  @override
  String get livestreamTypeRtspSrtPull =>
      'Забирати з камери / енкодера (RTSP, SRT)';

  @override
  String get livestreamTypeRtspSrtRtmpPush =>
      'Енкодер надсилає в MML (RTMP, SRT)';

  @override
  String get livestreamTypeIcecastPush =>
      'Програма мовлення надсилає в MML (Icecast, напр. BUTT)';

  @override
  String get livestreamHelpHttpPull =>
      'Для веб-радіо та потоків, що вже йдуть в інтернеті. Потрібна адреса потоку.';

  @override
  String get livestreamHelpLocalInput =>
      'Для мікшера або мікрофона, підключеного до сервера. Виберіть звукову карту та входи.';

  @override
  String get livestreamHelpVirtualInput =>
      'Для програм на сервері, що грають у віртуальну звукову карту. Виберіть звукову карту та входи.';

  @override
  String get livestreamHelpChannelServer =>
      'Для каналів сервера каналів. Потрібні його адреса та API-ключ, потім виберіть канал.';

  @override
  String get livestreamHelpWebRtcPull =>
      'Для джерел, які самі віддають потік через WHEP. Потрібна адреса WHEP і, можливо, токен.';

  @override
  String get livestreamHelpWebRtcPush =>
      'OBS, браузер або енкодер надсилає в MML через WHIP. Після збереження створіть дані доступу на вкладці «Надсилання в MML».';

  @override
  String get livestreamHelpRtspSrtPull =>
      'Для камер і енкодерів, які MML забирає через RTSP або SRT. Потрібна адреса і, можливо, користувач і пароль.';

  @override
  String get livestreamHelpRtspSrtRtmpPush =>
      'Енкодер надсилає в MML через RTMP або SRT. Після збереження створіть дані доступу на вкладці «Надсилання в MML».';

  @override
  String get livestreamHelpIcecastPush =>
      'Програма мовлення, наприклад BUTT або Mixxx, надсилає як на сервер Icecast. Після збереження створіть дані доступу на вкладці «Надсилання в MML».';

  @override
  String get livestreamDelayInstant => 'Затримка: миттєво (менше 0,2 с).';

  @override
  String get livestreamDelayOneSecond => 'Затримка: миттєво до 1 с.';

  @override
  String get livestreamDelayBelowOneSecond => 'Затримка: менше 1 с.';

  @override
  String get livestreamDelayAboutOneSecond => 'Затримка: близько 1 с.';

  @override
  String get livestreamDelaySource =>
      'Затримка: як у джерела, зазвичай 2–10 с.';

  @override
  String get livestreamUrl => 'Адреса джерела';

  @override
  String get livestreamChannelServerUrl => 'Адреса сервера каналів';

  @override
  String get livestreamUrlHint =>
      'Дані доступу в адресі зберігаються в зашифрованому вигляді.';

  @override
  String get livestreamHttpWarning =>
      'Дані доступу передаються через http без шифрування. Використовуйте https, якщо джерело його підтримує.';

  @override
  String get livestreamUsername => 'Користувач';

  @override
  String get livestreamPassword => 'Пароль';

  @override
  String get livestreamPasswordOrPassphrase => 'Пароль або парольна фраза SRT';

  @override
  String get livestreamToken => 'Токен';

  @override
  String get livestreamApiKey => 'API-ключ';

  @override
  String get livestreamHeaderName => 'Заголовок для токена';

  @override
  String get livestreamHeaderNameHint =>
      'Залиште порожнім, щоб надсилати токен як Bearer-токен.';

  @override
  String get livestreamQueryName => 'Параметр запиту для токена';

  @override
  String get livestreamSecretStored =>
      'Збережено. Залиште порожнім, щоб зберегти.';

  @override
  String get livestreamRemoveSecret => 'Видалити збережені дані доступу';

  @override
  String get livestreamOnDemand => 'Підключати лише за потреби';

  @override
  String get livestreamOnDemandHint =>
      'Джерело підключається, коли хтось слухає, і відключається через 30 с після останнього слухача.';

  @override
  String get livestreamDevice => 'Звукова карта';

  @override
  String get livestreamNoDevices =>
      'На сервері немає підключеної звукової карти. Див. документацію про звукові карти в контейнері Media.';

  @override
  String get livestreamNoVirtualDevices =>
      'Для Media недоступний звуковий сервер (PulseAudio або PipeWire). Див. документацію про віртуальні звукові карти в контейнері Media.';

  @override
  String get livestreamInputs => 'Входи';

  @override
  String livestreamInputMono(Object input) {
    return 'Вхід $input (моно)';
  }

  @override
  String livestreamInputStereo(Object first, Object second) {
    return 'Входи $first+$second (стерео)';
  }

  @override
  String get livestreamChannel => 'Канал';

  @override
  String get livestreamChannelsLoading => 'Канали завантажуються …';

  @override
  String get livestreamNoChannels => 'На сервері каналів немає каналів.';

  @override
  String get livestreamChannelMissing =>
      'Цього каналу більше немає на сервері каналів. Виберіть інший.';

  @override
  String get livestreamUnknownChannel =>
      'Сервер каналів не знає вибраний канал.';

  @override
  String get livestreamReasonChannelNotLive =>
      'Канал зараз не передає. Щойно він почне передавання, трансляція буде онлайн.';

  @override
  String get livestreamSecretReenter =>
      'Для зміненої адреси або типу введіть заново.';

  @override
  String get livestreamRemoveSecretConfirm =>
      'Видалити збережені дані доступу зараз? Після цього джерело підключається без даних доступу, доки не буде збережено нові.';

  @override
  String get livestreamKind => 'Тип';

  @override
  String get livestreamKindAudio => 'Лише звук';

  @override
  String get livestreamKindVideo => 'Відео зі звуком';

  @override
  String get livestreamAudio => 'Аудіо';

  @override
  String get livestreamVideo => 'Відео';

  @override
  String livestreamListening(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слухачів',
      few: '$count слухачі',
      one: '$count слухач',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLiveBadge => 'LIVE';

  @override
  String get livestreamTest => 'Перевірити з\'єднання';

  @override
  String get livestreamTestOk => 'Джерело працює.';

  @override
  String get livestreamInvalidUrl =>
      'Введіть коректну адресу, наприклад https://radio.example.com/stream.';

  @override
  String get livestreamForbiddenHost =>
      'Ця адреса не дозволена, наприклад, тому що вона вказує на сам сервер.';

  @override
  String get livestreamNoDevice => 'Виберіть звукову карту сервера.';

  @override
  String get livestreamInvalidInputs => 'Звукова карта не має таких входів.';

  @override
  String get livestreamNoChannel => 'Виберіть канал.';

  @override
  String get livestreamInvalidTokenName =>
      'Заголовок або параметр запиту, не обидва, і лише літери, цифри та -.';

  @override
  String get livestreamNotTestable =>
      'Це джерело не можна перевірити, бо воно саме надсилає в MML.';

  @override
  String get livestreamSourceUnreachable => 'Джерело недоступне.';

  @override
  String get livestreamSourceUnauthorized => 'Джерело відхиляє дані доступу.';

  @override
  String get livestreamInvalidResponse =>
      'Джерело надсилає формат, який не підтримується.';

  @override
  String livestreamReasonHostNotFound(String host) {
    return 'Сервер «$host» не знайдено. Перевірте адресу на помилки.';
  }

  @override
  String livestreamReasonConnectionRefused(String host) {
    return '«$host» відхиляє з\'єднання. Перевірте порт і чи працює джерело.';
  }

  @override
  String livestreamReasonHostUnreachable(String host) {
    return '«$host» недоступний із сервера. Перевірте, чи має сервер доступ до мережі джерела.';
  }

  @override
  String livestreamReasonTimeout(String host) {
    return '«$host» не відповів протягом 10 секунд. З\'єднання блокує брандмауер, або джерело перевантажене.';
  }

  @override
  String livestreamReasonTlsFailed(String host) {
    return 'Зашифроване з\'єднання з «$host» не вдалося, зазвичай через недійсний або прострочений сертифікат.';
  }

  @override
  String livestreamReasonHttpError(int status) {
    return 'Джерело відповідає помилкою $status. При 404 неправильний шлях, при 5xx проблема в джерела.';
  }

  @override
  String get livestreamReasonTooManyRedirects =>
      'Джерело надто часто перенаправляє. Вкажіть адресу, за якою потік доступний напряму.';

  @override
  String get livestreamReasonForbiddenTarget =>
      'Джерело вказує на адресу, до якої сервер не може підключатися, наприклад на внутрішню мережу сервера.';

  @override
  String livestreamReasonUnsupportedFormat(String contentType) {
    return 'Джерело надсилає «$contentType» замість аудіо чи відео. Ймовірно, адреса веде на вебсторінку, а не на потік.';
  }

  @override
  String livestreamReasonNotAPlaylist(String contentType) {
    return 'За адресою не HLS‑плейлист (.m3u8), а «$contentType».';
  }

  @override
  String get livestreamReasonEmptyResponse =>
      'Джерело відповідає без вмісту. Зараз воно нічого не передає.';

  @override
  String get livestreamUnknownError => 'Невідома помилка. Спробуйте ще раз.';

  @override
  String get livestreamMigrated =>
      'Цю трансляцію перенесено. Введіть дані доступу джерела знову та збережіть.';

  @override
  String get livestreamPush => 'Надсилання в MML';

  @override
  String get livestreamPushSaveFirst =>
      'Збережіть трансляцію, потім тут можна створити дані доступу для надсилання.';

  @override
  String get livestreamSourceSaveFirst =>
      'Зміни джерела ще не збережено. Запуск і прослуховування використовують збережене джерело, тож спочатку збережіть. «Перевірити з\'єднання» вже перевіряє введені дані.';

  @override
  String get livestreamSaveKeepOpen => 'Зберегти';

  @override
  String get livestreamSaveKeepOpenHint =>
      'Зберігає трансляцію, не закриваючи діалог.';

  @override
  String get livestreamPushNone => 'Даних доступу для надсилання ще немає.';

  @override
  String get livestreamPushExists => 'Дані доступу для надсилання створено.';

  @override
  String get livestreamPushCredentials => 'Дані доступу';

  @override
  String get livestreamPushCredentialsInfo =>
      'Пароль показується лише під час створення. Нові дані доступу замінюють попередні.';

  @override
  String get livestreamPushAddresses => 'Адреса в програмі надсилання';

  @override
  String get livestreamPushCreate => 'Створити дані доступу';

  @override
  String get livestreamPushRecreate => 'Створити нові дані доступу';

  @override
  String get livestreamPushRemove => 'Видалити дані доступу';

  @override
  String get livestreamPushShownOnce =>
      'Пароль показується лише зараз. Скопіюйте його в програму мовлення.';

  @override
  String get livestreamPushUser => 'Користувач';

  @override
  String get livestreamPushPassword => 'Пароль';

  @override
  String get livestreamPasswordPlaceholder => '<пароль>';

  @override
  String get livestreamObs => 'OBS (WHIP)';

  @override
  String get livestreamObsHint =>
      'В OBS: Налаштування → Трансляція → сервіс «WHIP», сервер = ця адреса, Bearer-токен = пароль. Вимкніть DTX в енкодері, інакше затримка зростає після тиші.';

  @override
  String get livestreamButt => 'BUTT / Icecast';

  @override
  String get livestreamButtHint =>
      'Тип сервера Icecast, адреса і порт з цієї адреси, точка монтування ingest/<ID>, користувач source, пароль як вище, TLS увімкнено.';

  @override
  String get livestreamRtmp => 'RTMP';

  @override
  String get livestreamSrt => 'SRT';

  @override
  String get livestreamNoIngest =>
      'Для цього способу на сервері нічого не ввімкнено. RTMP і SRT вмикаються в розгортанні.';

  @override
  String get livestreamDiagnostics => 'Стан';

  @override
  String livestreamRestarts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перезапусків сьогодні',
      many: '$count перезапусків сьогодні',
      few: '$count перезапуски сьогодні',
      one: '1 перезапуск сьогодні',
      zero: 'Сьогодні без перезапусків',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLastError => 'Остання помилка';

  @override
  String get livestreamPreviewListen => 'Слухати';

  @override
  String get livestreamPreviewWatch => 'Дивитися';

  @override
  String get livestreamPreviewStop => 'Припинити прослуховування';

  @override
  String get livestreamPreviewOffline => 'Трансляція зараз не передається.';

  @override
  String get livestreamPreviewFailed => 'Немає з\'єднання з трансляцією.';

  @override
  String get livestreamPreviewUnavailable =>
      'Прослуховування на цій системі неможливе. Індикатор рівня показує, чи надходить звук.';

  @override
  String get statisticsLivestreams => 'Трансляції';

  @override
  String get livestreamPeak => 'Пік';

  @override
  String get livestreamAverageListeners => 'Ø одночасно';

  @override
  String get livestreamClientsPerDay => 'Ø пристроїв на день';

  @override
  String get livestreamTimePerClient =>
      'Ø час прослуховування на пристрій за день';

  @override
  String get livestreamHlsShare => 'Частка HLS';

  @override
  String get livestreamAvailability => 'Доступність';

  @override
  String get livestreamDeleted => 'Видалена трансляція';

  @override
  String durationDaysDecimal(Object days) {
    return '$days дн.';
  }

  @override
  String get statisticsClients => 'Пристрої';

  @override
  String get statisticsOverview => 'Огляд';

  @override
  String get statisticsListening => 'Прослуховування';

  @override
  String get clientsCourse => 'Пристрої в часі';

  @override
  String get clientsChanges => 'Зареєстровані та видалені';

  @override
  String get clientsTotal => 'Зареєстровані пристрої';

  @override
  String get clientsTotalInfo => 'Усі пристрої, зареєстровані зараз.';

  @override
  String get clientsActive => 'Активні пристрої';

  @override
  String clientsActiveInfo(int days) {
    return 'Пристрої, що зв\'язувалися із сервером за останні $days днів.';
  }

  @override
  String get clientsActivePerDay => 'Активні за день';

  @override
  String get clientsRegistered => 'Нові реєстрації';

  @override
  String get clientsRegisteredInfo => 'Пристрої, зареєстровані за період.';

  @override
  String get clientsDeleted => 'Видалено';

  @override
  String get clientsDeletedInfo =>
      'Пристрої, видалені за період адміністратором або видаленням реєстрації в застосунку.';

  @override
  String clientsDeletedNote(int admin, int client) {
    return '$admin адміністратором, $client самостійно';
  }

  @override
  String get clientsDeletedByAdmin => 'Видалено адміністратором';

  @override
  String get clientsDeletedByClient => 'Реєстрацію видалено в застосунку';

  @override
  String clientsCountedSince(String date) {
    return 'Видалення та активні пристрої за день рахуються з $date.';
  }

  @override
  String get clientsCountedSinceUnknown =>
      'Видалення та активні пристрої за день рахуються відтепер.';

  @override
  String get aiNavigation => 'ШІ';

  @override
  String get aiProcessing => 'Обробка ШІ';

  @override
  String get aiProcessingInfo =>
      'Налаштування моделей, назв і семантичного пошуку';

  @override
  String get aiEnabled => 'Використовувати функції ШІ';

  @override
  String get aiEnabledInfo =>
      'Транскрипція, обробка, пропозиції та семантичний пошук. Аудіо й текст надсилаються на вказані адреси.';

  @override
  String get aiTitleGeneration => 'Створювати назви';

  @override
  String get aiTitleGenerationInfo =>
      'Для файлів без назви: не більше 7 слів за змістом замість імені файлу.';

  @override
  String get aiTranscription => 'Транскрипція';

  @override
  String get aiPreparation => 'Обробка';

  @override
  String get aiSemanticSearch => 'Смисловий пошук';

  @override
  String get aiSharedApi => 'Спільна адреса';

  @override
  String get aiSharedApiInfo =>
      'Адреса й API-ключ використовуються в усіх розділах без власної адреси. Моделі вибираються в кожному розділі.';

  @override
  String get aiSharedApiHint =>
      'Залиште порожнім, щоб використовувати спільну адресу з розділу «Загальні».';

  @override
  String get aiEndpoint => 'Адреса (базова URL)';

  @override
  String get aiEndpointHint =>
      'Сумісний з OpenAI, напр. http://192.168.1.5:8000';

  @override
  String get aiModel => 'Модель';

  @override
  String get aiApiKey => 'API-ключ';

  @override
  String get aiApiKeyStored => 'Збережено – залиште порожнім, щоб зберегти';

  @override
  String get aiRemoveKey => 'Видалити API-ключ';

  @override
  String get aiLanguage => 'Мова (необов’язково, напр. uk)';

  @override
  String get aiContextTokens => 'Контекстне вікно (токени)';

  @override
  String get aiContextTokensInfo =>
      'Розмір контекстного вікна моделі. Довгі записи обробляються частинами, що в нього вміщуються, без обрізання тексту.';

  @override
  String get aiReasoning => 'Міркування';

  @override
  String get aiReasoningDefault => 'Як у моделі';

  @override
  String get aiReasoningEffort => 'Рівень';

  @override
  String get aiReasoningToggle => 'Thinking увімк./вимк.';

  @override
  String get aiReasoningEnabled => 'Увімкнути thinking';

  @override
  String get aiReasoningInfo =>
      'Не кожна модель підтримує кожен рівень. Перевірка з’єднання перевіряє введене налаштування.';

  @override
  String get aiSemanticThreshold => 'Мінімальна схожість';

  @override
  String get aiVectorStoreMissing =>
      'База даних не має pgvector. Смисловий пошук недоступний.';

  @override
  String get aiTest => 'Перевірити з’єднання';

  @override
  String get aiTestInfo => 'Перевіряються введені значення без збереження.';

  @override
  String get aiTestSuccess => 'З’єднання успішне';

  @override
  String aiTestRateLimited(String message) {
    return 'Доступно, але провайдер зараз обмежує запити: $message';
  }

  @override
  String aiTestFailed(String message) {
    return 'Помилка з’єднання: $message';
  }

  @override
  String get aiInvalidUrl =>
      'Введіть URL сервера з http або https. localhost і служби MML не дозволені.';

  @override
  String get aiInvalidLanguage => 'Введіть код мови з 2–3 малих літер';

  @override
  String get aiGenres => 'Жанри';

  @override
  String get aiTemplates => 'Шаблони';

  @override
  String get aiJobs => 'Завдання';

  @override
  String get aiWithoutGenre => 'Без жанру';

  @override
  String get aiTranscribe => 'Транскрибувати';

  @override
  String get aiNoPrompt => 'Лише транскрипція';

  @override
  String get aiCustomPrompt => 'Власний промпт';

  @override
  String get aiTemplateName => 'Назва';

  @override
  String get aiPrompt => 'Промпт';

  @override
  String get aiBuiltIn => 'Вбудований';

  @override
  String get aiAddTemplate => 'Створити шаблон';

  @override
  String get aiEditTemplate => 'Редагувати шаблон';

  @override
  String get aiEditGenre => 'Редагувати жанр';

  @override
  String get showInstance => 'Показати інстанцію';

  @override
  String get createRule => 'Створити правило';

  @override
  String get editIncomingRule => 'Редагувати вхідне правило';

  @override
  String get editOutgoingRule => 'Редагувати вихідне правило';

  @override
  String get aiShowTemplate => 'Показати шаблон';

  @override
  String get aiBackfill => 'Обробити наявні записи';

  @override
  String aiBackfillDone(int count) {
    return 'Обробляється записів: $count';
  }

  @override
  String get aiFailedOnly => 'Лише з помилкою';

  @override
  String get aiStepTranscribe => 'Транскрипція';

  @override
  String get aiStepPrepare => 'Обробка';

  @override
  String get aiStepTitle => 'Назва';

  @override
  String get aiStepEmbed => 'Пошуковий індекс';

  @override
  String get aiJobRunning => 'Виконується';

  @override
  String get aiJobFailed => 'Помилка';

  @override
  String get aiJobPending => 'Очікує';

  @override
  String get aiJobRetrying => 'Повторюється';

  @override
  String get aiJobStateFilter => 'Статус';

  @override
  String get aiJobStepFilter => 'Крок';

  @override
  String get aiRetry => 'Повторити';

  @override
  String get transcript => 'Транскрипт';

  @override
  String get transcriptPrepared => 'Оброблений';

  @override
  String get transcriptRaw => 'Оригінал';

  @override
  String get transcriptEdited => 'Змінено адміністратором';

  @override
  String get transcriptNone =>
      'Транскрипту ще немає. Його можна ввести вручну або запустити обробку запису.';

  @override
  String get transcriptReprocess => 'Обробити знову';

  @override
  String get transcriptReprocessQuestion =>
      'Створити транскрипт заново? Ваші зміни буде замінено.';

  @override
  String get transcriptReprocessStarted => 'Запис обробляється знову';

  @override
  String get aiInvalidContext => 'Введіть число від 2048 до 2000000';

  @override
  String get aiInvalidThreshold => 'Введіть значення від 0,05 до 0,95';

  @override
  String get aiRequired => 'Введіть текст';

  @override
  String get aiSummarize => 'Стиснути текст';

  @override
  String get aiSummarizeInfo =>
      'Вимк.: увесь текст зберігається, лише структурується та виправляється, наприклад тексти пісень і вірші. Перевіряється, що нічого не пропущено й не повторено. Увімк.: текст стискається, наприклад промова в резюме, головну думку та цитати; довгі записи дають одне спільне резюме.';

  @override
  String get aiNotTranscribed => 'Не транскрибується';

  @override
  String aiAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count невдалих спроб',
      many: '$count невдалих спроб',
      few: '$count невдалі спроби',
      one: '1 невдала спроба',
    );
    return '$_temp0';
  }

  @override
  String get aiDeleteTemplatesQuestion =>
      'Видалити вибрані шаблони? Жанри з цими шаблонами після цього лише транскрибуватимуться.';

  @override
  String get transcriptExportPdf => 'Експорт у PDF';

  @override
  String get transcriptExported => 'Транскрипт збережено';

  @override
  String get aiCancelJob => 'Скасувати завдання';

  @override
  String get transcribe => 'Транскрибувати';

  @override
  String transcribeQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Транскрибувати та обробити $count вибраних записів? Наявні транскрипти буде замінено, якщо їх не змінював адміністратор.',
      few:
          'Транскрибувати та обробити $count вибрані записи? Наявні транскрипти буде замінено, якщо їх не змінював адміністратор.',
      one:
          'Транскрибувати та обробити вибраний запис? Наявний транскрипт буде замінено, якщо його не змінював адміністратор.',
    );
    return '$_temp0';
  }

  @override
  String transcribeStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів транскрибуються',
      few: '$count записи транскрибуються',
      one: '1 запис транскрибується',
    );
    return '$_temp0';
  }

  @override
  String get similarRecords => 'Схожі записи';

  @override
  String get noSimilarRecords => 'Схожих записів не знайдено';

  @override
  String get aiParallelProcessing => 'Транскрипція та обробка паралельно';

  @override
  String get aiParallelProcessingInfo =>
      'Вмикайте, лише якщо транскрипція та чат-модель не використовують одну GPU, інакше вони гальмують одна одну.';

  @override
  String get aiStagedProcessing => 'Обробляти поетапно';

  @override
  String get aiStagedProcessingInfo =>
      'Спочатку транскрибує всі записи в черзі, потім обробляє їх. Корисно, якщо локальний сервер не може тримати всі моделі в пам’яті одночасно.';

  @override
  String get excludeSelectionDescription =>
      'Інвертувати: показувати записи, що не відповідають жодному вибраному значенню';

  @override
  String excludedTag(String label) {
    return 'Не $label';
  }

  @override
  String get roles => 'Ролі';

  @override
  String get role => 'Роль';

  @override
  String get fullAccess => 'Повний доступ';

  @override
  String get fullAccessHint =>
      'Дозволяє все, зокрема функції майбутніх версій.';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прав',
      many: '$count прав',
      few: '$count права',
      one: '1 право',
      zero: 'Немає прав',
    );
    return '$_temp0';
  }

  @override
  String get editRole => 'Змінити роль';

  @override
  String get createRole => 'Створити роль';

  @override
  String get roleName => 'Назва ролі';

  @override
  String get invalidRoleName => 'Будь ласка, вкажіть назву.';

  @override
  String get permissionAreaTranscripts => 'Транскрипти';

  @override
  String get permissionAreaShareRules => 'Правила спільного доступу';

  @override
  String get permissionAreaFederationPeers => 'Синхронізація – екземпляри';

  @override
  String get permissionAreaFederationInvitations =>
      'Синхронізація – запрошення';

  @override
  String get permissionAreaFederationRules => 'Синхронізація – правила';

  @override
  String get permissionAreaFederationAudit => 'Синхронізація – журнал';

  @override
  String get permissionAreaAiJobs => 'ШІ – завдання';

  @override
  String get permissionAreaAiTemplates => 'ШІ – шаблони';

  @override
  String get permissionAreaAiGenres => 'ШІ – жанри';

  @override
  String get permissionAreaSettings => 'Зміна глобальних налаштувань';

  @override
  String get permissionView => 'Перегляд';

  @override
  String get permissionCreate => 'Створення';

  @override
  String get permissionEdit => 'Редагування';

  @override
  String get permissionDelete => 'Видалення';

  @override
  String get permissionUpload => 'Завантаження';

  @override
  String get permissionAssignGroups => 'Призначення груп';

  @override
  String get permissionLock => 'Блокування';

  @override
  String get permissionSync => 'Синхронізація';

  @override
  String get permissionExport => 'Експорт';

  @override
  String get permissionRegister => 'Реєстрація';

  @override
  String get permissionStatistics => 'Перегляд статистики';

  @override
  String get permissionControl => 'Запуск і зупинка';

  @override
  String get permissionCredentials => 'Керування обліковими даними';

  @override
  String get permissionApprove => 'Підтвердження або відхилення запитів';

  @override
  String get permissionUnlink => 'Розірвання зв\'язку';

  @override
  String get permissionAddress => 'Зміна адреси';

  @override
  String get permissionStart => 'Запуск';

  @override
  String get permissionCancel => 'Скасування';

  @override
  String get permissionReprocess => 'Повторна обробка';

  @override
  String get permissionAssignRoles => 'Призначення ролей';

  @override
  String get permissionSettingsCompression => 'Стиснення';

  @override
  String get permissionSettingsAi => 'ШІ';

  @override
  String get permissionSettingsStorage => 'Сховище';

  @override
  String get errorSelfDelete => 'Неможливо видалити власний обліковий запис.';

  @override
  String get errorOwnRoles => 'Власні ролі може змінити лише інший адмін.';

  @override
  String get errorLastSuperadmin =>
      'Завжди має бути щонайменше один суперадмін.';

  @override
  String get errorSuperadminRequired =>
      'Лише суперадмін може надавати повний доступ або змінювати адмінів і ролі з повним доступом.';

  @override
  String get errorRoleProtected =>
      'Роль суперадміна не можна змінити або видалити.';

  @override
  String get resetPassword => 'Скинути пароль';

  @override
  String get resetPasswordQuestion => 'Скинути пароль?';

  @override
  String get resetPasswordInfo =>
      'Поточний пароль більше не діятиме, і адміна буде відключено на всіх пристроях. Для наступного входу буде створено одноразовий пароль.';

  @override
  String get resetPasswordAction => 'Скинути';

  @override
  String get oneTimePassword => 'Одноразовий пароль';

  @override
  String get oneTimePasswordInfo =>
      'Передайте пароль адміну. Після закриття він більше не відображається, і його потрібно змінити під час наступного входу.';

  @override
  String get errorOwnPassword =>
      'Власний пароль можна змінити лише за допомогою поточного пароля.';

  @override
  String get errorMorePermissions =>
      'Адмін має права, яких немає у вас. Скинути його пароль може лише адмін з такими самими правами.';

  @override
  String get errorMissingPermissions =>
      'Роль містить права, яких у вас немає. Ви можете надавати лише ті права, які маєте самі.';

  @override
  String permissionRequires(String permissions) {
    return 'Потрібно: $permissions';
  }

  @override
  String rolesNotAssigned(String names) {
    return 'Ролі $names не змінено, оскільки у вас немає прав на їх зміну.';
  }

  @override
  String get livestreamFullscreen => 'Повноекранний режим';

  @override
  String get livestreamFullscreenExit => 'Вийти з повноекранного режиму';

  @override
  String get shareStepOptions => 'Налаштування';

  @override
  String get shareStepLink => 'Посилання';

  @override
  String get livestreamPlay => 'Відтворити';

  @override
  String get livestreamPause => 'Пауза';

  @override
  String get playOutcome => 'Завершення відтворень';

  @override
  String get playOutcomeHint => 'Як завершилися відтворення за період.';

  @override
  String get playCompleted => 'До кінця';

  @override
  String get playSkipped => 'Пропущено';

  @override
  String get playAborted => 'Перервано';

  @override
  String get clientsPlatforms => 'Пристрої за системою';

  @override
  String get clientsPlatformsHint =>
      'Усі зареєстровані пристрої, незалежно від періоду.';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDiscoveredNote => 'від прослуханих записів';

  @override
  String get trendNew => 'нове';

  @override
  String get unplayedHint =>
      'Без переданих прослуховувань. Пристрої, які не діляться статистикою, усе ж могли їх слухати.';

  @override
  String statisticsShared(String share) {
    return 'Прослуховування, час і рейтинги надходять лише з пристроїв, які діляться статистикою (зараз $share). Тому вони показані в частках, 100 % — найбільше значення. Слухачів сервер рахує повністю.';
  }

  @override
  String get statisticsSharedUnknown =>
      'Прослуховування, час і рейтинги надходять лише з пристроїв, які діляться статистикою. Тому вони показані в частках, 100 % — найбільше значення. Слухачів сервер рахує повністю.';

  @override
  String get aiSuggestTitle => 'Визначити назву за допомогою ШІ';

  @override
  String get aiSuggestingTitle => 'ШІ визначає назву …';

  @override
  String get aiSuggestLanguage => 'Визначити мову за допомогою ШІ';

  @override
  String get aiSuggestingLanguage => 'ШІ визначає мову …';

  @override
  String get aiNoTitleFound => 'ШІ не зміг визначити назву';

  @override
  String get aiNoLanguageFound => 'ШІ не зміг визначити мову';

  @override
  String aiSuggestionFailed(String message) {
    return 'ШІ не відповів: $message';
  }

  @override
  String aiModelsFailed(String message) {
    return 'Не вдалося завантажити моделі: $message';
  }

  @override
  String get aiTitleMode => 'Назва з';

  @override
  String get aiTitleModeBeginning => 'Початок тексту';

  @override
  String get aiTitleModeBeginningInfo =>
      'Перші слова без розділових знаків, не більше 7, наприклад для пісень і віршів';

  @override
  String get aiTitleModeContent => 'Зміст';

  @override
  String get aiTitleModeContentInfo =>
      'Мовна модель називає тему, наприклад для промов';

  @override
  String get transcriptProcessing => 'Запис зараз обробляється';

  @override
  String get transcriptChangesKept =>
      'Запис оброблено знову. Ваші незбережені зміни транскрипту збережено.';

  @override
  String get catalog => 'Каталог';

  @override
  String get covers => 'Обкладинки';

  @override
  String get trackNumber => 'Номер треку';

  @override
  String get invalidTrackNumber => 'Введіть число від 0 до 2147483647.';

  @override
  String usageRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запису',
      many: '$count записів',
      few: '$count записи',
      one: '$count запис',
    );
    return '$_temp0';
  }

  @override
  String usageShareRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила доступу',
      many: '$count правил доступу',
      few: '$count правила доступу',
      one: '$count правило доступу',
    );
    return '$_temp0';
  }

  @override
  String usageSyncRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила синхронізації',
      many: '$count правил синхронізації',
      few: '$count правила синхронізації',
      one: '$count правило синхронізації',
    );
    return '$_temp0';
  }

  @override
  String usageCovers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count типової обкладинки',
      many: '$count типових обкладинок',
      few: '$count типові обкладинки',
      one: '$count типова обкладинка',
    );
    return '$_temp0';
  }

  @override
  String get usageAi => '1 налаштування ШІ';

  @override
  String get usageBitrate => '1 бітрейт';

  @override
  String get usageValidation => '1 перевірка MP3-тегів';

  @override
  String usageDefault(String values) {
    return 'Типово: $values';
  }

  @override
  String usageGenres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жанру',
      many: '$count жанрів',
      few: '$count жанри',
      one: '$count жанр',
    );
    return '$_temp0';
  }

  @override
  String usageArtists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count виконавця',
      many: '$count виконавців',
      few: '$count виконавці',
      one: '$count виконавець',
    );
    return '$_temp0';
  }

  @override
  String usageAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбому',
      many: '$count альбомів',
      few: '$count альбоми',
      one: '$count альбом',
    );
    return '$_temp0';
  }

  @override
  String stillUsed(String usage) {
    return 'Видалення неможливе, ще використовується: $usage';
  }

  @override
  String get usage => 'Використання';

  @override
  String get usageHidden =>
      'У вас немає прав на ці прив’язки, тому вони не показані окремо.';

  @override
  String get libraryName => 'Назва';

  @override
  String get invalidLibraryName => 'Потрібно вказати назву.';

  @override
  String get createGenre => 'Створити жанр';

  @override
  String get createArtist => 'Створити виконавця';

  @override
  String get createAlbum => 'Створити альбом';

  @override
  String get libraryNameExists => 'Така назва вже існує.';

  @override
  String get editGenre => 'Редагувати жанр';

  @override
  String get editArtist => 'Редагувати виконавця';

  @override
  String get editAlbum => 'Редагувати альбом';

  @override
  String get editCover => 'Редагувати обкладинку';

  @override
  String get createCover => 'Створити обкладинку';

  @override
  String get merge => 'Об’єднати';

  @override
  String mergeQuestion(String name) {
    return 'Об’єднати з «$name»?';
  }

  @override
  String mergeMessage(String source, String target, String usage) {
    return '«$target» вже існує. Усі прив’язки «$source» буде переведено на «$target» ($usage). Після цього «$source» буде видалено. Цю дію не можна скасувати.';
  }

  @override
  String mergeRulesHint(String source, String target) {
    return 'Правила для «$source» діятимуть для всіх записів «$target». Тому може бути доступно або передано більше записів.';
  }

  @override
  String get coverExists => 'Це зображення вже є в бібліотеці.';

  @override
  String get mergeCoverQuestion => 'Об’єднати обкладинки?';

  @override
  String mergeCoverMessage(String usage) {
    return 'Це зображення вже є в бібліотеці. Усі прив’язки цієї обкладинки буде переведено на нього ($usage), потім обкладинку буде видалено. Інші зміни у формі буде втрачено. Цю дію не можна скасувати.';
  }

  @override
  String get coverFromLibrary => 'Вибрати з бібліотеки';

  @override
  String get selectCover => 'Вибрати обкладинку';

  @override
  String get uploadImage => 'Завантажити зображення';

  @override
  String get invalidCoverMissing => 'Виберіть зображення.';

  @override
  String get coverDefaultInfo =>
      'Призначається під час завантаження записам без обкладинки. Жанр, виконавець і альбом мають підходити, порожній вибір підходить завжди.';

  @override
  String get coverWithoutName => 'Без назви';

  @override
  String get coverDrop => 'Перетягніть зображення сюди, щоб завантажити їх';

  @override
  String coversUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завантажено $count обкладинки',
      many: 'Завантажено $count обкладинок',
      few: 'Завантажено $count обкладинки',
      one: 'Завантажено $count обкладинку',
    );
    return '$_temp0';
  }

  @override
  String coversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зображення вже є або недійсні',
      many: '$count зображень вже є або недійсні',
      few: '$count зображення вже є або недійсні',
      one: '$count зображення вже є або недійсне',
    );
    return '$_temp0';
  }

  @override
  String get aiImageInfo =>
      'Створює обкладинки за описом. Без API зображень функція недоступна.';

  @override
  String get download => 'Завантажити';

  @override
  String coversDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Збережено $count обкладинки',
      many: 'Збережено $count обкладинок',
      few: 'Збережено $count обкладинки',
      one: 'Збережено $count обкладинку',
    );
    return '$_temp0';
  }

  @override
  String get coverAi => 'Створити за допомогою ШІ';

  @override
  String get coverAiDescription => 'Опис';

  @override
  String get coverAiInfo =>
      'ШІ створює обкладинку за вашим описом. Вона використовується лише після «Застосувати».';

  @override
  String get coverAiCreate => 'Створити';

  @override
  String get coverAiBusy => 'Обкладинка створюється';

  @override
  String get coverAiApply => 'Застосувати';

  @override
  String get invalidFilenameFormat => 'Формат не є дійсним регулярним виразом.';

  @override
  String selectedStillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Видалення неможливе: $count вибраного елемента ще використовуються',
      many:
          'Видалення неможливе: $count вибраних елементів ще використовуються',
      few: 'Видалення неможливе: $count вибрані елементи ще використовуються',
      one: 'Видалення неможливе: $count вибраний елемент ще використовується',
    );
    return '$_temp0';
  }

  @override
  String get tagUpload => 'Завантажити вихідні файли';

  @override
  String get tagUploadInfo =>
      'Заповнити дані записів без тегів із теки й завантажити їх по черзі.';

  @override
  String get uploadFilesInfo => 'Завантажити файли, які вже мають теги.';

  @override
  String get uploadFolderInfo =>
      'Завантажити всі аудіофайли теки та її підтек.';

  @override
  String uploadFormats(String formats) {
    return 'Формати: $formats';
  }

  @override
  String get uploadBack => 'Назад до завантажень';

  @override
  String get uploadFileExists => 'Файл уже є в бібліотеці.';

  @override
  String get taggingNew => 'Новий сеанс';

  @override
  String get taggingSource => 'Вихідна тека';

  @override
  String get taggingSourceMissing => 'Виберіть теку.';

  @override
  String get taggingChooseSource => 'Вибрати теку';

  @override
  String get taggingDate => 'Дата записів';

  @override
  String get taggingDateFile => 'Дата файлу';

  @override
  String get taggingDateSession => 'Дата сеансу';

  @override
  String get taggingStart => 'Почати';

  @override
  String get taggingOpen => 'Відкриті';

  @override
  String taggingProgress(int done, int total) {
    return 'Оброблено $done з $total';
  }

  @override
  String get taggingStateOpen => 'Відкритий';

  @override
  String get taggingStateDone => 'Оброблено';

  @override
  String get taggingNoSession =>
      'Виберіть теку з вихідними файлами, щоб задати теги й завантажити їх.';

  @override
  String taggingFolderFailed(String folder) {
    return 'Не вдається прочитати теку: $folder';
  }

  @override
  String get taggingFinished => 'Усі файли оброблено.';

  @override
  String get taggingFileChanged =>
      'Файл змінився або відсутній. Якщо запис завершено, збережіть ще раз.';

  @override
  String get taggingKeep => 'Використовувати для всього сеансу';

  @override
  String get taggingKept => 'Діє для всього сеансу';

  @override
  String get taggingTitleAi =>
      'Без назви вона створюється автоматично у фоні після завантаження.';

  @override
  String get taggingTitleFile => 'Без назви використовується ім’я файлу.';

  @override
  String get taggingCoverAuto => 'З бібліотеки';

  @override
  String get taggingTrackMissing => 'Введіть число від 1.';

  @override
  String get taggingReopen => 'Позначити як відкритий';

  @override
  String get taggingReopenHint =>
      'Файл оброблено. Щоб завантажити його знову, виберіть у меню «Позначити як відкритий».';

  @override
  String get backup => 'Резервна копія';

  @override
  String get backupFolder => 'Папка резервних копій';

  @override
  String get backupStateNotConfigured =>
      'На сервері не підключено папку резервних копій (BACKUP_PATH).';

  @override
  String get backupStateNotConnected => 'Папку знайдено, але ще не підключено.';

  @override
  String get backupStateConnected => 'Підключено';

  @override
  String get backupStateUnreachable =>
      'Папка не відповідає. Записи буде скопійовано, щойно вона знову стане доступною.';

  @override
  String get backupStateOtherFolder =>
      'Мережевий диск не підключено на сервері, або це інший диск. Копіювання зупинено.';

  @override
  String get backupStateAccessDenied =>
      'Серверу не дозволено запис у папку. Перевірте права доступу до папки.';

  @override
  String get backupStateDiskFull => 'У папці більше немає місця.';

  @override
  String get backupConnect => 'Підключити';

  @override
  String get backupCheck => 'Перевірити';

  @override
  String get backupReplaceTitle => 'Підключити інший диск?';

  @override
  String get backupReplaceInfo =>
      'Продовжуйте, якщо ви навмисно змінили диск. Якщо NAS просто не підключено, записи опиняться на сервері, а не на NAS.';

  @override
  String get backupNames => 'Папки та імена файлів';

  @override
  String get backupNamesInfo => 'Правило розміщення нових файлів';

  @override
  String get backupPreview => 'Попередній перегляд';

  @override
  String get backupUseTemplate => 'Використати шаблон';

  @override
  String get backupTemplateDay => 'Папка на кожен день';

  @override
  String get backupTemplateSessions => 'Підпапка на кожну сесію';

  @override
  String get backupTemplateSession => 'Папка на кожну сесію';

  @override
  String get backupTemplateSpaces => 'Рік із чотирьох цифр із пробілами';

  @override
  String get backupFolders => 'Папки';

  @override
  String backupFolderLevel(int level) {
    return 'Папка $level';
  }

  @override
  String get backupAddLevel => 'Додати рівень';

  @override
  String get backupRemoveLevel => 'Видалити рівень';

  @override
  String get backupFileName => 'Ім\'я файлу';

  @override
  String get backupAddPart => 'Додати елемент';

  @override
  String get backupPartMissing => 'Додайте щонайменше один елемент.';

  @override
  String get backupMovePartBack => 'Зсунути вліво';

  @override
  String get backupMovePartForward => 'Зсунути вправо';

  @override
  String get backupSimilarNames =>
      'Записи одного дня легко отримають однакове ім\'я. Наступні отримають номер, наприклад (2).';

  @override
  String get backupNamesLanguage => 'Мова місяців і днів тижня';

  @override
  String get backupPartText => 'Текст';

  @override
  String get backupPartYear => 'Рік';

  @override
  String get backupPartMonth => 'Місяць';

  @override
  String get backupPartDay => 'День';

  @override
  String get backupPartWeekday => 'День тижня';

  @override
  String get backupSession => 'Сесія';

  @override
  String get backupSessionName => 'Назва сесії';

  @override
  String get backupPartFileName => 'Початкове ім\'я файлу';

  @override
  String get backupFormat => 'Формат';

  @override
  String get backupLetterCase => 'Регістр';

  @override
  String get backupCaseOriginal => 'Як введено';

  @override
  String get backupCaseUpper => 'Великі';

  @override
  String get backupCaseLower => 'Малі';

  @override
  String get backupSpaces => 'Пробіли';

  @override
  String get backupSpacesKeep => 'Залишити';

  @override
  String get backupSpacesRemove => 'Видалити';

  @override
  String backupSpacesReplace(String text) {
    return 'Замінити на $text';
  }

  @override
  String get backupFallback => 'Якщо порожньо';

  @override
  String get backupFallbackInfo => 'Без тексту елемент пропускається.';

  @override
  String get backupInvalidChars =>
      'Неприпустимо в іменах файлів: / \\ : * ? \" < > |';

  @override
  String get backupTextMissing => 'Введіть текст, можна й пробіл.';

  @override
  String get backupUpload => 'Зберегти в резервну копію';

  @override
  String get backupUploadInfo =>
      'Як MP3 з тегами. Вихідний файл не змінюється.';

  @override
  String get backupStateSaved => 'Збережено';

  @override
  String get backupStateWaiting => 'Очікує';

  @override
  String get backupStateProblem => 'Проблема';

  @override
  String get backupStateNone => 'Не збережено';

  @override
  String backupSavedAt(String date) {
    return 'Збережено $date';
  }

  @override
  String get backupWaitingInfo => 'Незабаром буде збережено.';

  @override
  String backupRetryAt(String reason, String date) {
    return '$reason Наступна спроба: $date';
  }

  @override
  String get backupFileChanged =>
      'Файл було змінено поза MML, і він більше не оновлюється.';

  @override
  String get backupFileMissing =>
      'Файл було видалено або переміщено в резервній копії.';

  @override
  String get backupErrorSource => 'Аудіофайл відсутній у бібліотеці.';

  @override
  String get backupErrorUnreachable => 'Папка резервних копій недоступна.';

  @override
  String get backupErrorFailed => 'Не вдалося записати файл.';

  @override
  String get backupErrorConflict => 'Це ім\'я файлу вже використовується.';

  @override
  String get backupErrorNotFound => 'Файлу більше немає.';

  @override
  String get backupErrorPath =>
      'Введіть припустимий шлях із закінченням .mp3, папки розділяйте знаком /.';

  @override
  String backupRulePath(String path) {
    return 'За поточним правилом: $path';
  }

  @override
  String get backupRename => 'Перейменувати';

  @override
  String get backupCreate => 'Створити';

  @override
  String get backupPath => 'Шлях у резервній копії';

  @override
  String get backupRetry => 'Повторити';

  @override
  String get backupOverwrite => 'Замінити теги';

  @override
  String get backupLink => 'Пов\'язати з наявним файлом';

  @override
  String get backupUnlinkInfo =>
      'Файл залишиться в резервній копії, але більше не оновлюватиметься.';

  @override
  String get backupChooseFile => 'Вибрати файл резервної копії';

  @override
  String get backupChooseFileInfo => 'Показано папку резервних копій сервера.';

  @override
  String get backupFileLinked => 'Уже пов\'язаний';

  @override
  String get backupFolderUp => 'Батьківська папка';

  @override
  String get backupFolderEmpty => 'Немає папок або файлів MP3.';

  @override
  String backupSelected(int count) {
    return 'Записів для збереження: $count.';
  }

  @override
  String get backupDeleteInfo =>
      'Файли в резервній копії збережуться. Ще не збережені записи більше не буде збережено.';

  @override
  String backupProblems(int count) {
    return 'Резервна копія: записів із проблемами: $count. Їх показує фільтр «Резервна копія».';
  }

  @override
  String backupDelayed(int count) {
    return 'Папка резервних копій недоступна понад добу. Очікують записів: $count.';
  }

  @override
  String backupWaitingCount(int count) {
    return 'Очікують копіювання: $count';
  }

  @override
  String get backupAddHyphen => 'Дефіс -';

  @override
  String get backupAddUnderscore => 'Підкреслення _';

  @override
  String get backupAddSpace => 'Пробіл';

  @override
  String get backupAddText => 'Власний текст';

  @override
  String get backupRecordInfo => 'Як MP3 з тегами, які оновлюються після змін.';

  @override
  String get backupReplacesTags =>
      'Під час збереження MML замінить теги цього файлу. Звук, ім\'я та розташування залишаться незмінними.';

  @override
  String get backupResetPath => 'Скинути шлях';

  @override
  String get backupUse => 'Використовувати резервну копію';

  @override
  String get backupUseInfo => 'Копіювати записи на NAS або в мережеву папку';

  @override
  String get backupUseOffInfo =>
      'Копіювання вимкнено. Наявні файли зберігаються.';
}
