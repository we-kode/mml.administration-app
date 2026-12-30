// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Администрация Моя Медиатека';

  @override
  String get serverName => 'Сервер (домен:порт)';

  @override
  String get serverNameUnchanged => 'Сервер (домен:порт) (прежний)';

  @override
  String get invalidServerName => 'Адрес сервера неправильный!';

  @override
  String get login => 'Войти';

  @override
  String get username => 'Логин';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get passwordUnchanged => 'Пароль (прежний)';

  @override
  String get clientId => 'Идентификатор клиента';

  @override
  String get clientIdUnchanged => 'Идентификатор клиента (прежний)';

  @override
  String get appKey => 'Ключ приложения';

  @override
  String get appKeyUnchanged => 'Ключ приложения (прежний)';

  @override
  String get invalidClientId => 'Идентификатор клиента неправильный!';

  @override
  String get invalidAppKey => 'Ключ приложения неправильный!';

  @override
  String get invalidUsername => 'Пожалуйста введите логин!';

  @override
  String get invalidPassword => 'Пожалуйста введите пароль!';

  @override
  String get badCertificate => 'Произошла ошибка с сертификатом!';

  @override
  String unexpectedError(String message) {
    return 'Произошла непредвиденная ошибка: $message';
  }

  @override
  String get forbidden =>
      'У вас нет необходимых прав, чтобы выполнить это действие!';

  @override
  String get incorrectCredentials => 'Не удалось войти в систему!';

  @override
  String get tooManyLogins =>
      'Слишком много попыток входа. Подождите немного и повторите попытку.';

  @override
  String get approveClient => 'Подтвердить';

  @override
  String get approveClientTitle => 'Подтвердить устройство';

  @override
  String get rejectClient => 'Отклонить';

  @override
  String get clientRejected => 'Устройство отклонено или больше не существует.';

  @override
  String get clientPending => 'Ожидает подтверждения';

  @override
  String get decideLater => 'Решить позже';

  @override
  String get pendingClientQuestion => 'Устройство ещё не подтверждено';

  @override
  String get pendingClientInfo =>
      'Устройство не получит данных, пока вы его не подтвердите. Оно есть в списке устройств. При отклонении оно удаляется.';

  @override
  String get confirmationCode => 'Код подтверждения';

  @override
  String get codeMatches => 'Совпадает';

  @override
  String get codeDiffers => 'Не совпадает';

  @override
  String get personChecked => 'Человек проверен';

  @override
  String get codeNotSupported =>
      'Приложение на устройстве слишком старое и не показывает код. Проверьте, что вы знаете этого человека и он сейчас регистрирует устройство.';

  @override
  String get enterCodeHint => 'Введите 4 цифры, которые показывает устройство.';

  @override
  String get compareCodeHint => 'Показывает ли устройство те же цифры?';

  @override
  String get wrongCode =>
      'Неверный код. После 5 неверных кодов устройство удаляется.';

  @override
  String get settingsDevicesInfo => 'Регистрация новых устройств';

  @override
  String get confirmationOff => 'Выкл.';

  @override
  String get confirmationCompare => 'Сравнить';

  @override
  String get confirmationEnter => 'Ввести';

  @override
  String get confirmationOffInfo => 'Новые устройства подтверждаются без кода.';

  @override
  String get confirmationCompareInfo =>
      'Устройство и приложение администратора показывают одни и те же 4 цифры, администратор сравнивает их.';

  @override
  String get confirmationEnterInfo =>
      'Только устройство показывает 4 цифры, администратор вводит их.';

  @override
  String get confirmationOldApps =>
      'Сначала обновите все приложения администратора и регистрации этого сервера. Версии до 4.1.0 с этой настройкой не могут подтверждать устройства.';

  @override
  String get records => 'Записи';

  @override
  String get adminUsers => 'Админы';

  @override
  String get devices => 'Устройства';

  @override
  String get settings => 'Настройки';

  @override
  String get logout => 'Выйти';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get navListeners => 'Слушатели';

  @override
  String get navAdministration => 'Управление';

  @override
  String get navOperations => 'Система';

  @override
  String get profile => 'Профиль';

  @override
  String get relogin =>
      'Срок действия вашего логина истёк! Пожалуйста, войдите в систему ещё раз!';

  @override
  String get advanced => 'Дополнительные настройки';

  @override
  String get add => 'Добавить';

  @override
  String get remove => 'Удалить';

  @override
  String get open => 'Открыть';

  @override
  String get select => 'Выбрать';

  @override
  String get cancel => 'Отменить';

  @override
  String get filter => 'Фильтр';

  @override
  String get filterByGroup => 'Фильтровать по этой группе';

  @override
  String get removeAllFilters => 'Удалить все фильтры';

  @override
  String get play => 'Воспроизвести';

  @override
  String get pause => 'Пауза';

  @override
  String get playbackPosition => 'Позиция воспроизведения';

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String get settingsAccountInfo => 'Пользователь, пароль и сеансы';

  @override
  String get settingsAppearance => 'Оформление и язык';

  @override
  String get settingsAppearanceInfo => 'Светлая или тёмная тема, цвета и язык';

  @override
  String get settingsRecordsInfo => 'Вид списка записей';

  @override
  String get groupingInfo => 'По какому признаку группируются записи в списке';

  @override
  String get groupAlbumFirst => 'Показывать альбом перед датой';

  @override
  String get settingsUploadInfo => 'Битрейты, проверка и резервная копия';

  @override
  String get settingsShareInfo => 'Значения по умолчанию и ваши ссылки';

  @override
  String get settingsSyncInfo => 'Хранение журнала аудита';

  @override
  String get settingsAiInfo => 'Обработка с помощью ИИ';

  @override
  String get settingsStatisticsInfo => 'Сбор и хранение';

  @override
  String get settingsStorageInfo => 'Занятость и порог предупреждения';

  @override
  String get settingsCacheInfo => 'Кэшированные изображения';

  @override
  String get connectionSettingsInfo =>
      'Адрес и QR-код для подключения приложения';

  @override
  String get sessionsInfo => 'Устройства, на которых вы вошли';

  @override
  String get defaultBitrateInfo => 'Битрейт для сжатия новых записей';

  @override
  String get genreBitratesInfo => 'Свой битрейт для отдельных жанров';

  @override
  String get uploadValidationInfo =>
      'Какие MP3-теги должны быть заданы при загрузке';

  @override
  String get shareSettingsInfo => 'Срок действия и ограничения ссылок';

  @override
  String get shareMyLinksInfo => 'Просмотр и удаление ваших ссылок';

  @override
  String get themeModeInfo => 'Светлая, тёмная или как в системе';

  @override
  String get colorsInfo => 'Цветовая схема приложения';

  @override
  String get languageInfo => 'Язык интерфейса';

  @override
  String get statisticsYearsInfo => 'Сколько лет хранится сводка';

  @override
  String get cacheRemoveTimeInfo => 'Как долго изображения хранятся в кэше';

  @override
  String get licensesInfo => 'Лицензии используемых пакетов';

  @override
  String get versionInfo => 'Версия приложения администратора';

  @override
  String get noSettingsFound => 'Нет подходящих настроек';

  @override
  String get shortcuts => 'Сочетания клавиш';

  @override
  String get shortcutsInfo => 'Управление с клавиатуры';

  @override
  String get shortcutSearch => 'Перейти к поиску';

  @override
  String get shortcutSettings => 'Открыть настройки';

  @override
  String get shortcutSave => 'Сохранить форму';

  @override
  String get shortcutClose => 'Закрыть форму';

  @override
  String get shortcutReload => 'Перезагрузить список';

  @override
  String get keyControl => 'Ctrl';

  @override
  String get keyDelete => 'Del';

  @override
  String get addGroup => 'Группа';

  @override
  String get cover => 'Обложка';

  @override
  String get enlargeCover => 'Увеличить обложку';

  @override
  String get enlargeQrCode => 'Увеличить QR-код';

  @override
  String stepOf(int step, int count) {
    return 'Шаг $step из $count';
  }

  @override
  String uploadRunning(int count, int percent) {
    return '$count в работе · $percent %';
  }

  @override
  String get uploadDone => 'Загрузки завершены';

  @override
  String get registerStepScan => 'Сканирование';

  @override
  String get registerStepConfirm => 'Проверка кода';

  @override
  String get registerStepCheck => 'Похожие';

  @override
  String get registerStepData => 'Название';

  @override
  String get registerStepDone => 'Зарегистрировано';

  @override
  String get deleteQuestion => 'Удалить окончательно?';

  @override
  String get saveNow => 'Сохранить сейчас';

  @override
  String get stepBack => 'Назад';

  @override
  String get uploadNavigation => 'Загрузка';

  @override
  String get uploads => 'Загрузки';

  @override
  String get uploadStart => 'Загрузить';

  @override
  String get uploadDrop => 'Перетащите сюда аудиофайлы или папки';

  @override
  String uploadUnsupported(Object files) {
    return 'Формат не поддерживается, пропущено: $files';
  }

  @override
  String get uploadQueueEmpty => 'Загрузок пока нет.';

  @override
  String get uploadCancel => 'Отменить загрузку';

  @override
  String get uploadClear => 'Убрать завершённые';

  @override
  String get uploadOpen => 'Открыть страницу загрузки';

  @override
  String uploadProgress(int done, int total) {
    return 'Готово $done из $total';
  }

  @override
  String get uploadFileTooLarge => 'Файл слишком большой.';

  @override
  String get uploadStateWaiting => 'Ожидает';

  @override
  String get uploadStateUploading => 'Загружается';

  @override
  String get uploadStateDone => 'Загружено';

  @override
  String get uploadStateInvalid => 'Недопустимо';

  @override
  String get uploadStateFailed => 'Ошибка';

  @override
  String get uploadStateCancelled => 'Отменено';

  @override
  String updateAvailable(String version) {
    return 'Доступно обновление $version';
  }

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get saved => 'Сохранено';

  @override
  String get discardChanges => 'Отменить изменения?';

  @override
  String get discardChangesInfo => 'Изменения в этой форме ещё не сохранены.';

  @override
  String get discard => 'Отменить';

  @override
  String get apply => 'Применить';

  @override
  String get requiredHint => '* Обязательное поле';

  @override
  String get grouping => 'Группировка';

  @override
  String get groupingDateAlbum => 'Дата + альбом';

  @override
  String get groupingDate => 'Дата';

  @override
  String get groupingNone => 'Нет';

  @override
  String get groupingAlbum => 'Альбом';

  @override
  String get groupingArtist => 'Исполнитель';

  @override
  String get groupingGenre => 'Жанр';

  @override
  String get groupingMonth => 'Месяц';

  @override
  String get groupingYear => 'Год';

  @override
  String get groupingLanguage => 'Язык';

  @override
  String get withoutAlbum => 'Без альбома';

  @override
  String get withoutArtist => 'Без исполнителя';

  @override
  String get withoutGenre => 'Без жанра';

  @override
  String get withoutLanguage => 'Без языка';

  @override
  String get shortcutNew => 'Создать';

  @override
  String get shortcutDelete => 'Удалить (с подтверждением)';

  @override
  String get shortcutMove => 'Выбрать строку';

  @override
  String get shortcutOpen => 'Открыть строку';

  @override
  String get shortcutArea => 'Открыть раздел';

  @override
  String get shortcutsGeneral => 'Общие';

  @override
  String get shortcutsList => 'Списки';

  @override
  String get shortcutsForm => 'Форма';

  @override
  String get moreActions => 'Другие действия';

  @override
  String get settingsInfo => 'Версия и лицензии';

  @override
  String get general => 'Общие';

  @override
  String get next => 'Далее';

  @override
  String get edit => 'Изменить';

  @override
  String get secretStored => 'Сохранено';

  @override
  String get transcriptSave => 'Сохранить транскрипт';

  @override
  String get transcriptSaved => 'Транскрипт сохранён';

  @override
  String get transcriptTimed => 'Со временем';

  @override
  String get transcriptSeek => 'Воспроизвести отсюда';

  @override
  String get search => 'Поиск';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get save => 'Сохранить';

  @override
  String get noChanges => 'Нет изменений';

  @override
  String get confirmAccount =>
      'Пожалуйста, обновите свой пароль, чтобы продолжить.';

  @override
  String get actualPassword => 'Текущий пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get confirmNewPassword => 'Подтвердить пароль';

  @override
  String get invalidConfirmPasswords =>
      'Новый пароль не соответствует проверке.';

  @override
  String get updatePasswordFailed => 'Не удалось обновить пароль!';

  @override
  String get passwordNotChanged =>
      'Новый пароль должен отличаться от текущего.';

  @override
  String get actualUser => 'Текущий пользователь';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get noData => 'Никаких записей найдено не было!';

  @override
  String get loadFailed => 'Не удалось загрузить.';

  @override
  String get reload => 'Перезагрузить';

  @override
  String get folderUp => 'На уровень выше';

  @override
  String get fastActions => 'Быстрое редактирование';

  @override
  String get editClient => 'Переименовать устройства';

  @override
  String get registerClient => 'Зарегистрировать устройство';

  @override
  String get displayName => 'Имя';

  @override
  String get invalidDisplayName => 'Пожалуйста введите имя!';

  @override
  String get deleteConfirmation =>
      'Вы действительно хотите удалить выбранные записи?';

  @override
  String get yes => 'Да';

  @override
  String get createUser => 'Создать администратора';

  @override
  String get editUser => 'Изменить администратора';

  @override
  String get notFound => 'Запрошенная запись не найдена!';

  @override
  String get retrieveTokenFailed => 'Не удалось загрузить токен!';

  @override
  String get connectingToServer => 'Подключение к серверу …';

  @override
  String get invalidDeviceName => 'Пожалуйста, введите название устройства!';

  @override
  String get deviceName => 'Название устройства';

  @override
  String lastTokenRefresh(String date) {
    return 'Последняя активность: $date';
  }

  @override
  String get groups => 'Группы';

  @override
  String get groupName => 'Название группы';

  @override
  String get createGroup => 'Создать группу';

  @override
  String get editGroup => 'Изменить группу';

  @override
  String get groupIsDefault => 'Стандартная группа';

  @override
  String get groupIsDefaultHint =>
      'Группа будет назначена по умолчанию при создании клиента.';

  @override
  String get invalidGroupName => 'Пожалуйста, введите название группы!';

  @override
  String get invalidGroupIsDefault =>
      'Пожалуйста, укажите, является ли группа стандартной или нет!';

  @override
  String get uploading => 'Загрузка файлов.';

  @override
  String get unknown => 'Неизвестный';

  @override
  String get date => 'Дата';

  @override
  String get artist => 'Исполнитель';

  @override
  String get genre => 'Жанр';

  @override
  String get album => 'Альбом';

  @override
  String toLargeFile(String fileName) {
    return 'Файл $fileName слишком большой.';
  }

  @override
  String uploadingFileFailed(String fileName, String error) {
    return 'Произошла ошибка при загрузке файла $fileName: $error';
  }

  @override
  String get invalidMp3File => 'Файл не является допустимым аудиофайлом.';

  @override
  String get invalidFileNoContent => 'В файле нет содержимого.';

  @override
  String get uploadFolder => 'Загрузить папку';

  @override
  String get uploadFiles => 'Загрузить файлы';

  @override
  String get actualConnectionSettings => 'Текущие настройки подключения';

  @override
  String get editRecord => 'Изменить запись';

  @override
  String get title => 'Название';

  @override
  String get invalidTitle => 'Необходимо указать название.';

  @override
  String get uploadFinished => 'Загрузка завершена';

  @override
  String get notUploadedFiles => 'Следующие файлы не были загружены.';

  @override
  String get uploadSettings => 'Параметры загрузки';

  @override
  String get compressionRate => 'Битрейт в кбит/с';

  @override
  String get compressionInfo =>
      'Сжатие происходит при следующей загрузке. При пустом битрейте действует 192 кбит/с.';

  @override
  String get invalidCompressionRate => 'Значение должно быть больше нуля.';

  @override
  String get version => 'Версия';

  @override
  String get back => 'назад';

  @override
  String get folder => 'Папка';

  @override
  String get selectGroups => 'Выберите группы для записи';

  @override
  String get language => 'Язык';

  @override
  String get defaults => 'По умолчанию';

  @override
  String get editBitrates => 'Редактировать битрейты';

  @override
  String get bitrates => 'Битрейты';

  @override
  String get bitrate => 'Битрейт';

  @override
  String get info => 'Инфо';

  @override
  String get ok => 'OK';

  @override
  String get livestreams => 'Трансляции';

  @override
  String get editLivestream => 'Редактировать трансляцию';

  @override
  String get createLivestream => 'Создать трансляцию';

  @override
  String get streamUrl => 'Ссылка на трансляцию';

  @override
  String get streamUrlHint =>
      'Внутренний url-адрес конечной точки трансляции: http://<адрес>:<порт>';

  @override
  String get similarClients => 'Похожее устройство';

  @override
  String get onlyNew => 'Новые';

  @override
  String get uploadValidation => 'Проверка MP3-тегов';

  @override
  String get uploadValidLanguage => 'Язык указан';

  @override
  String get uploadValidTitle => 'Название указана';

  @override
  String get uploadValidNumber => 'Номер трека указан';

  @override
  String get uploadValidCover => 'Обложка указана';

  @override
  String get uploadValidArtist => 'Исполнитель указан';

  @override
  String get uploadValidAlbum => 'Альбом указан';

  @override
  String get uploadValidGenre => 'Жанр указан';

  @override
  String get uploadValidAlbums => 'Допустимые альбомы';

  @override
  String get uploadValidAlbumInfo =>
      'Выберите известные альбомы или введите другие. Без выбора допустимы все альбомы.';

  @override
  String get uploadValidGenres => 'Допустимые жанры';

  @override
  String get uploadValidGenreInfo =>
      'Выберите известные жанры или введите другие. Без выбора допустимы все жанры.';

  @override
  String get uploadValidFilename => 'Формат названия файла';

  @override
  String get uploadValidFilenameInfo =>
      'Название файла должно соответствовать специальному формату. Regex. По умолчанию без ограничений.';

  @override
  String get uploadInvalidLanguage => 'Язык не указан или неизвестен.';

  @override
  String get uploadInvalidAlbum => 'Альбом не указан.';

  @override
  String get uploadInvalidAlbums => 'Альбом является недопустимым.';

  @override
  String get uploadInvalidGenre => 'Жанр не указан.';

  @override
  String get uploadInvalidGenres => 'Жанр является недопустимым.';

  @override
  String get uploadInvalidArtist => 'Исполнитель не указан.';

  @override
  String get uploadInvalidTitle => 'Название не указано.';

  @override
  String get uploadInvalidNumber => 'Номер трека не указан.';

  @override
  String get uploadInvalidCover => 'Обложка отсутствует.';

  @override
  String get uploadInvalidFilenameFormat =>
      'Имя файла не соответствует ожидаемому формату.';

  @override
  String get uploadValidFailed =>
      'При загрузке произошла непредвиденная ошибка.';

  @override
  String get doNotValidate => 'Не проверять';

  @override
  String get validate => 'Проверить';

  @override
  String get required => 'Обязательное';

  @override
  String get assignTo => 'Назначить';

  @override
  String get selectLoaded => 'Выбрать все загруженные элементы';

  @override
  String get makeUndeletable => 'Неудаляемый';

  @override
  String get lock => 'Заблокировать';

  @override
  String get newUpdate => 'Установить обновление?';

  @override
  String get later => 'Позже';

  @override
  String get checkUpdate => 'Посмотрите новые функции и улучшения.';

  @override
  String get updateInstall => 'Обновить и установить';

  @override
  String get downloading => 'Скачивание...';

  @override
  String get updateDownloadFailed =>
      'Не удалось загрузить. Попробуйте ещё раз.';

  @override
  String newVersion(String latestVersion) {
    return 'Доступна новая версия $latestVersion.';
  }

  @override
  String oldVersion(String appVersion) {
    return 'В данный момент используется версия $appVersion.';
  }

  @override
  String get inactive => 'Неактивный';

  @override
  String get clientOnline => 'В сети';

  @override
  String get clientListening => 'Слушает';

  @override
  String get cacheSettings => 'Управление памятью';

  @override
  String get cacheRemove => 'Очистить кэш';

  @override
  String get cacheRemoveTime => 'Очистить через';

  @override
  String get cacheRangeWeek => '1 неделя';

  @override
  String get cacheRangeMonth => '1 месяц';

  @override
  String get cacheRangeYear => '1 год';

  @override
  String get cacheRangeNever => 'Никогда';

  @override
  String get cacheCleared => 'Кэш был успешно очищен.';

  @override
  String get cacheClearedFailed => 'Кэш не может быть очищен.';

  @override
  String get instance => 'Инстанция';

  @override
  String get syncUnsupported =>
      'Сервер не поддерживает синхронизацию. Обновите сервер, чтобы использовать её.';

  @override
  String get sync => 'Синк';

  @override
  String notOwned(String owner) {
    return 'Свойства могут быть изменены только владельцем \'$owner\'.';
  }

  @override
  String get assignAndRemove => 'Перенести данные и удалить.';

  @override
  String get assign => 'Перенести данные и сохранить старое устройство.';

  @override
  String get assignFailed => 'Не удалось перенести избранное и настройки.';

  @override
  String get peers => 'Экземпляры';

  @override
  String get invitations => 'Приглашения';

  @override
  String get audit => 'Журнал';

  @override
  String get approve => 'Принять';

  @override
  String get reject => 'Отклонить';

  @override
  String get close => 'Закрыть';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано.';

  @override
  String get unlink => 'Отменить регистрацию';

  @override
  String get synchronize => 'Синхронизировать';

  @override
  String get unassigned => 'Не назначено';

  @override
  String get recordsOfInstance => 'Записи экземпляра';

  @override
  String get peerStateRequested => 'Запрошено';

  @override
  String get peerStatePendingApproval => 'Ожидает подтверждения';

  @override
  String get peerStateResponsePending => 'Подтверждено, ответ ожидается';

  @override
  String get peerStateLinked => 'Связано';

  @override
  String get peerStateRejected => 'Отклонено';

  @override
  String peerKeysUpdatedAt(String date) {
    return 'Ключи обновлены: $date';
  }

  @override
  String get peerPendingApprovalInfo =>
      'Экземпляр хочет синхронизировать записи с этим экземпляром. После подтверждения партнёр будет уведомлён, и синхронизация будет включена согласно правилам. Отклонённый запрос удаляется.';

  @override
  String get peerRequestedInfo =>
      'Запрос отправлен и ожидает подтверждения администратором партнёра.';

  @override
  String get peerUrl => 'Адрес партнёра';

  @override
  String get invitationCode => 'Код приглашения';

  @override
  String get requestRegistration => 'Запросить регистрацию';

  @override
  String get requestRegistrationSend => 'Запросить';

  @override
  String get requestRegistrationInfo =>
      'Введите HTTPS-адрес партнёра и код приглашения, созданный администратором партнёра.';

  @override
  String get invitationCreated => 'Приглашение создано';

  @override
  String invitationInfo(String date) {
    return 'Передайте адрес и код администратору партнёра. Код можно использовать один раз до $date, после этого он больше не отображается.';
  }

  @override
  String invitationExpiresAt(String date) {
    return 'Действительно до $date';
  }

  @override
  String get outgoingRules => 'Исходящие правила';

  @override
  String get incomingRules => 'Входящие правила';

  @override
  String get outgoingRule => 'Исходящее правило';

  @override
  String get incomingRule => 'Входящее правило';

  @override
  String get outgoingRulesInfo =>
      'Собственные записи, соответствующие правилу, отправляются партнёру. Без правила ничего не отправляется. Правила применяются только к новым записям или при ручной синхронизации.';

  @override
  String get incomingRulesInfo =>
      'Полученные записи назначаются группам наиболее точного подходящего правила. Без подходящего правила они не назначены.';

  @override
  String get ruleInfo =>
      'Несколько значений одного критерия объединяются через ИЛИ, критерии — через И. Полученные записи сопоставляются по имени без учёта регистра.';

  @override
  String get ruleEmptyMatchesAll => 'Пусто — подходит всё.';

  @override
  String get ruleMatchesAll => 'Все записи';

  @override
  String get ruleGroups => 'Группы для полученных записей';

  @override
  String unlinkTitle(String instance) {
    return 'Отменить регистрацию $instance';
  }

  @override
  String get unlinkInfo =>
      'Синхронизация прекращается, партнёр уведомляется. Синхронизированные записи сохраняются, если вы их не удалите.';

  @override
  String get unlinkDeleteRecords => 'Удалить синхронизированные записи';

  @override
  String unlinkDeleteRecordsInfo(String instance) {
    return 'Все записи, полученные от $instance, удаляются здесь, включая заблокированные. $instance будет предложено удалить записи этого экземпляра.';
  }

  @override
  String unlinkKeepRecordsInfo(String instance) {
    return 'Записи, полученные от $instance, сохраняются здесь и могут быть удалены вручную.';
  }

  @override
  String get unlinkLocally => 'Отменить только локально';

  @override
  String unlinkLocallyInfo(String instance) {
    return 'Не удалось уведомить $instance. Если отменить регистрацию только локально, $instance сохранит регистрацию, пока её не удалит администратор партнёра.';
  }

  @override
  String unlinkLocallyDeleteInfo(String instance) {
    return 'Не удалось уведомить $instance. Если отменить регистрацию только локально, полученные от $instance записи удаляются здесь. Записи этого экземпляра остаются у $instance.';
  }

  @override
  String registrationReceived(String instance) {
    return 'Новый запрос на регистрацию от $instance.';
  }

  @override
  String syncResult(int queued, int skipped) {
    return 'Запланировано передач: $queued, пропущено записей: $skipped.';
  }

  @override
  String get federationDisabled => 'Синхронизация не настроена на сервере.';

  @override
  String get federationInvalidUrl =>
      'Адрес должен быть действительным HTTPS-адресом.';

  @override
  String get federationRemoteUnreachable => 'Партнёр недоступен.';

  @override
  String get federationRemoteRejected =>
      'Партнёр отклонил запрос. Проверьте код приглашения.';

  @override
  String get federationInvalidDiscovery =>
      'Партнёр возвращает неверные данные.';

  @override
  String get federationInstanceConflict =>
      'Экземпляр с таким именем уже зарегистрирован.';

  @override
  String get federationInvalidState =>
      'Действие невозможно в текущем состоянии партнёра.';

  @override
  String get federationInvalidInvitation => 'Код приглашения недействителен.';

  @override
  String auditRecords(int count) {
    return 'Записей: $count';
  }

  @override
  String get auditStatus => 'Статус';

  @override
  String get auditSource => 'Источник';

  @override
  String get auditTarget => 'Цель';

  @override
  String get auditTransaction => 'Транзакция';

  @override
  String get auditMessage => 'Сообщение';

  @override
  String get auditSuccess => 'Успешно';

  @override
  String get auditFailed => 'Ошибка';

  @override
  String get auditSkipped => 'Пропущено';

  @override
  String get auditRegistrationRequested => 'Регистрация запрошена';

  @override
  String get auditRegistrationReceived => 'Получен запрос на регистрацию';

  @override
  String get auditRegistrationApproved => 'Регистрация принята';

  @override
  String get auditRegistrationRejected => 'Регистрация отклонена';

  @override
  String get auditUnlinked => 'Регистрация отменена';

  @override
  String get auditKeysChanged => 'Ключи изменены';

  @override
  String get auditRecordPushed => 'Запись отправлена';

  @override
  String get auditRecordReceived => 'Запись получена';

  @override
  String get auditRecordUpdated => 'Запись обновлена';

  @override
  String get auditRecordDeleted => 'Запись удалена';

  @override
  String get auditRecordsRemoved => 'Записи удалены';

  @override
  String rejectTitle(String instance) {
    return 'Отклонить запрос $instance';
  }

  @override
  String rejectInfo(String instance) {
    return '$instance будет уведомлён об отклонении, запрос будет удалён. Если $instance недоступен, запрос всё равно удаляется. Для нового запроса $instance нужен новый код приглашения.';
  }

  @override
  String get auditNewEntries => 'Новые записи — обновить';

  @override
  String get auditRetention => 'Хранить журнал';

  @override
  String get auditRetentionInfo =>
      'Более старые записи журнала синхронизации удаляются автоматически.';

  @override
  String get retentionThreeMonths => '3 месяца';

  @override
  String get retentionSixMonths => '6 месяцев';

  @override
  String get invitationAddress => 'Адрес этого экземпляра';

  @override
  String get rules => 'Правила';

  @override
  String get ruleAllInstances => 'Все экземпляры';

  @override
  String get ruleEmptyAllInstances =>
      'Пусто — действует для всех экземпляров, в том числе связанных позже.';

  @override
  String get peerNoRules => 'Для этого экземпляра нет правил.';

  @override
  String get peerRulesInfo =>
      'Правила управляются в разделе Sync → Правила. Правила, ограниченные экземпляром, имеют приоритет над правилами для всех экземпляров.';

  @override
  String approveTitle(String instance) {
    return 'Принять запрос $instance';
  }

  @override
  String approveInfo(String instance, int count) {
    return '$instance будет уведомлён, синхронизация включится. С этого момента для $instance действуют исходящие правила: $count. Новые собственные записи, соответствующие им, отправляются $instance.';
  }

  @override
  String get ruleSourceGroups => 'Группы отправляемых записей';

  @override
  String receivedFrom(String owner) {
    return 'Получено от $owner';
  }

  @override
  String get syncState => 'Синхронизация';

  @override
  String get syncStateReceived => 'Получено';

  @override
  String get syncStateSent => 'Отправлено';

  @override
  String get syncStateProblem => 'Проблема';

  @override
  String get syncStateNone => 'Не синхронизировано';

  @override
  String syncProblemWith(String instance) {
    return 'Ошибка синхронизации с $instance';
  }

  @override
  String get syncProblemFailed =>
      'Окончательная ошибка. Повторите через «Синхронизировать».';

  @override
  String syncProblemRetry(String date) {
    return 'Следующая попытка: $date';
  }

  @override
  String syncSentCount(int count) {
    return 'Отправлено экземплярам: $count';
  }

  @override
  String syncProblemCount(int count) {
    return 'Проблем: $count';
  }

  @override
  String get auditResult => 'Результат';

  @override
  String get auditDirection => 'Направление';

  @override
  String get auditAction => 'Действие';

  @override
  String get auditIncoming => 'Входящее';

  @override
  String get auditOutgoing => 'Исходящее';

  @override
  String get auditFilterReset => 'Сбросить фильтры';

  @override
  String get auditSelectionClear => 'Снять выделение';

  @override
  String get auditDeleteSelected => 'Удалить выбранные';

  @override
  String auditDeleteCount(int count) {
    return 'Будет удалено записей: $count. Продолжить?';
  }

  @override
  String get auditFilterRemove => 'Убрать фильтр';

  @override
  String get invitationNew => 'Новое приглашение';

  @override
  String get invitationNewInfo =>
      'Будет создан код приглашения, с помощью которого экземпляр-партнёр сможет один раз зарегистрироваться.';

  @override
  String get create => 'Создать';

  @override
  String get auditRecordRemoved => 'Запись больше не существует';

  @override
  String get auditPending => 'Ожидает';

  @override
  String get invitationValidity => 'Срок действия';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '1 час',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '1 день',
    );
    return '$_temp0';
  }

  @override
  String get syncStatePending => 'Отправляется';

  @override
  String get auditRecordRevoked => 'Синхронизация отменена';

  @override
  String get auditAddressChanged => 'Адрес изменён';

  @override
  String get federationInvalidPeer => 'Выбранный экземпляр не связан.';

  @override
  String get federationUnknownKeys =>
      'Экземпляр по новому адресу не может подтвердить владение известным ключом. Если ключи тоже были заменены, удалите связь и запросите её заново.';

  @override
  String get revokeSync => 'Отменить синхронизацию';

  @override
  String get revokeSyncInfo =>
      'Записи удаляются на выбранных экземплярах и остаются здесь. Они больше не отправляются туда автоматически или через папки, пока их снова не синхронизируют по отдельности.';

  @override
  String revokeResult(int count) {
    return 'Запланировано удалений у партнёров: $count.';
  }

  @override
  String transferPercent(int percent) {
    return '$percent %';
  }

  @override
  String transferWaiting(String date) {
    return 'Ожидает до $date';
  }

  @override
  String get allInstances => 'Все экземпляры';

  @override
  String get changeAddress => 'Изменить адрес';

  @override
  String changeAddressTitle(String instance) {
    return 'Изменить адрес $instance';
  }

  @override
  String changeAddressInfo(String instance) {
    return '$instance должен быть доступен по новому адресу с тем же именем и подписывать известным ключом. Открытые передачи затем сразу повторяются.';
  }

  @override
  String addressChanged(String instance, String url) {
    return '$instance теперь доступен по адресу $url.';
  }

  @override
  String syncRevokedAt(String date) {
    return 'Синхронизация отменена $date';
  }

  @override
  String syncPendingCount(int count) {
    return 'Открытых передач: $count';
  }

  @override
  String syncRevokedCount(int count) {
    return 'Отменено для экземпляров: $count';
  }

  @override
  String get changeCover => 'Изменить обложку';

  @override
  String get removeCover => 'Удалить обложку';

  @override
  String get invalidCover =>
      'Обложка должна быть изображением JPEG или PNG и не превышать размер, разрешённый сервером (по умолчанию 8 МБ).';

  @override
  String get licenses => 'Лицензии';

  @override
  String get announcements => 'Объявления';

  @override
  String get createAnnouncement => 'Создать объявление';

  @override
  String get editAnnouncement => 'Редактировать объявление';

  @override
  String get announcementsNotSupported =>
      'Сервер не поддерживает объявления. Обновите сервер, чтобы использовать объявления.';

  @override
  String get announcementActive => 'активно';

  @override
  String get announcementTargetInfo =>
      'Если группы и устройства не выбраны, объявление показывается всем устройствам.';

  @override
  String get message => 'Сообщение';

  @override
  String get invalidMessage => 'Необходимо указать сообщение.';

  @override
  String get severity => 'Тип';

  @override
  String get severityInfo => 'Информация';

  @override
  String get severityMaintenance => 'Техническое обслуживание';

  @override
  String get severityImportant => 'Важно';

  @override
  String get limitPeriod => 'Ограничить период';

  @override
  String get limitPeriodInfo =>
      'Объявление автоматически удаляется по истечении срока.';

  @override
  String get validUntilDeleted => 'Действует до удаления';

  @override
  String get validFrom => 'Действует с';

  @override
  String get validTo => 'Действует до';

  @override
  String validFromDate(Object date) {
    return 'с $date';
  }

  @override
  String validToDate(Object date) {
    return 'до $date';
  }

  @override
  String get validAlways => 'Без ограничений';

  @override
  String get invalidPeriod => 'Окончание должно быть позже начала.';

  @override
  String get noDevicesSelected => 'Устройства не выбраны';

  @override
  String get share => 'Поделиться';

  @override
  String get shareValidFor => 'Срок действия';

  @override
  String get shareValid1Hour => '1 час';

  @override
  String get shareValid1Day => '1 день';

  @override
  String get shareValid7Days => '7 дней';

  @override
  String get shareValid30Days => '30 дней';

  @override
  String get shareValid90Days => '90 дней';

  @override
  String get shareSingleUse => 'Одноразовая ссылка';

  @override
  String get shareSingleUseHint =>
      'Ссылку можно открыть для скачивания только один раз.';

  @override
  String get shareAllowListening => 'Разрешить прослушивание в браузере';

  @override
  String get shareAllowListeningHint =>
      'Получатели могут прослушивать записи на странице ссылки в браузере.';

  @override
  String get shareListening => 'Разрешить прослушивание';

  @override
  String get shareUseAsDefault =>
      'Использовать по умолчанию и больше не спрашивать';

  @override
  String get shareLinkCreated => 'Ссылка создана';

  @override
  String get shareLinkHint =>
      'Любой, кто откроет ссылку, сможет скачать записи без приложения. Несколько записей предоставляются в виде ZIP-архива.';

  @override
  String get linkCopied => 'Ссылка скопирована.';

  @override
  String get shareRulesInfo =>
      'Клиенты выбранных групп могут делиться записями, подходящими под правило. Внутри критерия достаточно одного совпадения, критерии должны совпасть все. Без правила клиенты делиться не могут.';

  @override
  String get addShareRule => 'Создать правило';

  @override
  String get editShareRule => 'Изменить правило';

  @override
  String get shareRuleName => 'Название';

  @override
  String get shareRuleNameHint =>
      'Без названия в списке отображаются жанры, альбомы и исполнители правила.';

  @override
  String get shareRuleNoGroup => 'Каждому правилу нужна хотя бы одна группа.';

  @override
  String get shareRuleEmpty =>
      'Каждому правилу нужен хотя бы один жанр, альбом или исполнитель, либо оно действует для всех записей.';

  @override
  String get shareNotSupported =>
      'Сервер не поддерживает обмен. Обновите сервер, чтобы делиться записями.';

  @override
  String get shareAllRecords => 'Делиться всеми записями';

  @override
  String get shareAllRecordsInfo =>
      'Клиенты групп могут делиться всеми записями, к которым у них есть доступ. Жанр, альбом и исполнитель тогда не учитываются.';

  @override
  String get shareSettings => 'Ссылки для обмена';

  @override
  String get shareMyLinks => 'Мои активные ссылки';

  @override
  String get shareNoLinks => 'Нет активных ссылок.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '1 запись',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Создана $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Ссылка сразу станет недействительной. Тот, кто уже получил её, больше ничего не сможет скачать.';

  @override
  String get shareAdminLinks => 'Мои ссылки';

  @override
  String get shareClientLinks => 'Ссылки клиентов';

  @override
  String get shareSearchLinks => 'Ссылки на поиск';

  @override
  String get shareSearchLinksInfo =>
      'Ссылки на поиск содержат только короткий токен. Сервер хранит фильтры поиска, одинаковые поиски получают один и тот же токен. Если ссылку не открывали в течение этого времени, она удаляется и перестаёт работать.';

  @override
  String get shareSearchLinkRetention => 'Хранить после последнего открытия';

  @override
  String get shareUserSettingsAllowed =>
      'Клиенты сами выбирают настройки ссылок';

  @override
  String get shareUserSettingsInfo =>
      'Выкл.: для ссылок клиентов действуют следующие настройки. Вкл.: клиенты сами выбирают срок и одноразовость в приложении.';

  @override
  String shareTooMany(int limit) {
    return 'Ссылка может содержать не более $limit записей. Выберите меньше записей или меньшую папку и при необходимости создайте несколько ссылок.';
  }

  @override
  String get sessions => 'Устройства со входом';

  @override
  String get sessionThisDevice => 'Это устройство';

  @override
  String get sessionUnknownDevice => 'Неизвестное устройство';

  @override
  String sessionSignedInAt(String date) {
    return 'Вход выполнен $date';
  }

  @override
  String sessionLastActivity(String date) {
    return 'Последняя активность $date';
  }

  @override
  String get sessionEnd => 'Завершить сеанс';

  @override
  String get sessionEndInfo =>
      'Сеанс будет завершён. Устройство выйдет из системы не позднее следующего обновления входа.';

  @override
  String get logoutAllDevices => 'Выйти на всех устройствах';

  @override
  String get logoutAllDevicesInfo =>
      'Все сеансы, включая этот, будут завершены. После этого на каждом устройстве потребуется новый вход.';

  @override
  String get storage => 'Хранилище';

  @override
  String get storageRecords => 'Медиа';

  @override
  String get storageData => 'Сервер и база данных';

  @override
  String storageUsage(String used, String total, String percent) {
    return 'Занято $used из $total ($percent %)';
  }

  @override
  String get storageWarningThreshold => 'Предупреждать от';

  @override
  String get storageWarningThresholdInfo =>
      'При таком заполнении показывается напоминание расширить хранилище.';

  @override
  String storageFull(String name, int percent) {
    return 'Хранилище «$name» заполнено на $percent %. Пожалуйста, расширьте хранилище.';
  }

  @override
  String get assignAndRemoveConfirmation =>
      'Группы, а также сохранённые на сервере избранное и настройки будут перенесены на новое устройство. Затем старое устройство будет удалено. Продолжить?';

  @override
  String get favoritesTransferFailed =>
      'Не удалось перенести избранное и настройки. Старое устройство не удалено.';

  @override
  String get themeMode => 'Режим';

  @override
  String get themeSystem => 'Системный';

  @override
  String get themeLight => 'Светлый';

  @override
  String get themeDark => 'Тёмный';

  @override
  String get colors => 'Цвета';

  @override
  String get paletteWekode => 'Стандартные';

  @override
  String get paletteSystem => 'Системные цвета';

  @override
  String get paletteOcean => 'Океан';

  @override
  String get paletteForest => 'Лес';

  @override
  String get paletteViolet => 'Фиолетовый';

  @override
  String get paletteCoral => 'Коралловый';

  @override
  String get paletteAmber => 'Янтарный';

  @override
  String get paletteRose => 'Розовый';

  @override
  String get languageSystem => 'Язык системы';

  @override
  String get display => 'Оформление';

  @override
  String get paletteSky => 'Небо';

  @override
  String get paletteIndigo => 'Индиго';

  @override
  String get paletteOlive => 'Оливковый';

  @override
  String get paletteSun => 'Солнце';

  @override
  String get paletteGraphite => 'Графит';

  @override
  String get paletteCocoa => 'Какао';

  @override
  String get statistics => 'Статистика';

  @override
  String get statisticsDisabled =>
      'Статистика отключена – включите её в настройках';

  @override
  String get statisticsEnabled => 'Собирать статистику прослушиваний';

  @override
  String get statisticsEnabledInfo =>
      'Только анонимные счётчики по дням, без привязки к устройствам.';

  @override
  String get statisticsRetentionDays => 'Хранить ежедневную статистику';

  @override
  String get statisticsRetentionDaysInfo =>
      'После этого остаются только суммы за год.';

  @override
  String get statisticsYears => 'Хранить годовую статистику';

  @override
  String daysCount(int count) {
    return '$count дн.';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лет',
      few: '$count года',
      one: '1 год',
    );
    return '$_temp0';
  }

  @override
  String get periodCustom => 'Период';

  @override
  String get periodYears => 'Годы';

  @override
  String get kpiPlays => 'Прослушивания';

  @override
  String get kpiListeningTime => 'Время прослушивания';

  @override
  String get kpiAveragePlay => 'Ø за прослушивание';

  @override
  String get kpiCompleted => 'Дослушано до конца';

  @override
  String get kpiSkipped => 'Пропущено';

  @override
  String get kpiListeners => 'Ø слушателей в день';

  @override
  String get kpiCoverage => 'Прослушано из каталога';

  @override
  String get kpiLivestreamTime => 'Время прослушивания трансляций';

  @override
  String get kpiOnlineNow => 'Сейчас в сети';

  @override
  String kpiListeningNow(int count) {
    return '$count слушают';
  }

  @override
  String comparedToPrevious(String change) {
    return '$change к прошлому периоду';
  }

  @override
  String get timeline => 'Динамика';

  @override
  String get topLists => 'Топ 10';

  @override
  String get artists => 'Исполнители';

  @override
  String get albums => 'Альбомы';

  @override
  String get genres => 'Жанры';

  @override
  String get languages => 'Языки';

  @override
  String get similarTitles => 'Похожие названия';

  @override
  String get metricListeners => 'Ø слушателей';

  @override
  String get metricLivestreamListeners => 'Ø слушателей эфира';

  @override
  String get peakTimes => 'Время прослушивания';

  @override
  String get layoutWeekdayHour => 'День недели × час';

  @override
  String get layoutMonthWeekday => 'Месяц × день недели';

  @override
  String get layoutYearMonth => 'Год × месяц';

  @override
  String get unplayedRecords => 'Не прослушано';

  @override
  String get deletedEntry => 'Неизвестно';

  @override
  String variantsCount(int count) {
    return '$count версий';
  }

  @override
  String get statisticsEmpty => 'В этот период ещё ничего не прослушивалось.';

  @override
  String get export => 'Экспорт';

  @override
  String get exportPdf => 'Отчёт PDF';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportSaved => 'Отчёт сохранён';

  @override
  String get loadMore => 'Загрузить ещё';

  @override
  String heatmapCell(String plays, String time, String listeners) {
    return 'Прослушивания $plays · время $time · Ø $listeners слушателей';
  }

  @override
  String heatmapLivestreamCell(String listeners) {
    return 'Ø $listeners слушателей эфира';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds мин';
  }

  @override
  String get statisticsPrivacy =>
      'Анонимные счётчики без привязки к отдельным устройствам.';

  @override
  String get legendLess => 'меньше';

  @override
  String get legendMore => 'больше';

  @override
  String get metricSkipRate => 'Доля пропусков';

  @override
  String skipRateHint(int count) {
    return 'Только записи минимум с $count прослушиваниями.';
  }

  @override
  String skipRateValue(String rate) {
    return '$rate пропущено';
  }

  @override
  String get trendsTitle => 'Рост и падение';

  @override
  String get trendsRising => 'Растут';

  @override
  String get trendsFalling => 'Падают';

  @override
  String get trendsNone => 'Нет изменений по сравнению с прошлым периодом.';

  @override
  String get discoveredTitle => 'Впервые прослушано';

  @override
  String get discoveredHint => 'Записи, впервые прослушанные в этот период.';

  @override
  String get discoveredUnknown => 'До этого периода статистики ещё нет.';

  @override
  String get kpiTopTenShare => 'Доля топ-10';

  @override
  String get kpiTopTenShareNote => 'прослушиваний';

  @override
  String get genreTrendTitle => 'Динамика жанров';

  @override
  String genreTrendHint(String bucket) {
    return 'Доля всех прослушиваний за $bucket.';
  }

  @override
  String get bucketWeek => 'неделю';

  @override
  String get bucketMonth => 'месяц';

  @override
  String get bucketYear => 'год';

  @override
  String get kpiOnlineNowInfo =>
      'Устройства, подключённые к серверу сейчас, и сколько из них что-то воспроизводят. Только устройства, которые делятся статусом в сети, поэтому их может быть больше.';

  @override
  String get kpiPlaysInfo =>
      'Изменение числа прослушиваний от 10 секунд к прошлому периоду. Только устройства, которые делятся статистикой, без офлайн-плейлистов.';

  @override
  String get kpiListeningTimeInfo =>
      'Изменение времени прослушивания записей к прошлому периоду. Только устройства, которые делятся статистикой.';

  @override
  String get kpiAveragePlayInfo =>
      'Средняя длительность одного прослушивания на устройствах, которые делятся статистикой.';

  @override
  String get kpiCompletedInfo =>
      'Доля прослушиваний, дошедших до конца записи.';

  @override
  String get kpiSkippedInfo =>
      'Доля прослушиваний, пропущенных к следующему треку.';

  @override
  String get kpiListenersInfo =>
      'Среднее число разных устройств в день, которые что-то слушали с сервера, записи и трансляции вместе. Устройство учитывается один раз в день. Сервер считает их сам и полностью.';

  @override
  String get kpiDistinctRecordsInfo =>
      'Доля каталога, которую прослушали. Только устройства, которые делятся статистикой, настоящая доля может быть выше.';

  @override
  String get kpiLivestreamTimeInfo =>
      'Общее время, в течение которого клиенты слушали трансляции. Сервер сам измеряет его каждую минуту.';

  @override
  String get kpiTopTenShareInfo =>
      'Доля прослушиваний, приходящаяся на десять самых популярных записей. Высокая доля означает, что слушают одно и то же.';

  @override
  String get kpiDiscoveredInfo =>
      'Доля прослушанных записей, которые впервые прослушаны в этот период с начала сбора статистики. Только устройства, которые делятся статистикой.';

  @override
  String get livestreamServerTooOld =>
      'Для прямых трансляций нужен Media 4.1.0 или новее. Обновите сервер, чтобы редактировать трансляции.';

  @override
  String get livestreamStart => 'Запустить трансляцию';

  @override
  String get livestreamStop => 'Остановить трансляцию';

  @override
  String livestreamListenersInfo(int listeners, int fallback) {
    String _temp0 = intl.Intl.pluralLogic(
      listeners,
      locale: localeName,
      other: '$listeners слушателей',
      many: '$listeners слушателей',
      few: '$listeners слушателя',
      one: '1 слушатель',
    );
    return '$_temp0, из них $fallback через HLS';
  }

  @override
  String get livestreamStateOnline => 'В эфире';

  @override
  String get livestreamStateStandby => 'Готова';

  @override
  String get livestreamStateConnecting => 'Подключение';

  @override
  String get livestreamStateSourceLost => 'Источник потерян';

  @override
  String get livestreamStateError => 'Ошибка';

  @override
  String get livestreamStateStopped => 'Остановлена';

  @override
  String get livestreamStateOffline => 'Офлайн';

  @override
  String get livestreamStateWaitingForSender => 'Ожидание отправителя';

  @override
  String get livestreamWaitingForSenderHint =>
      'Трансляция готова, но отправитель ещё не подключён. После остановки OBS повторяет попытку только через растущую паузу до одной минуты. Остановите поток в OBS и запустите его снова, тогда трансляция сразу выйдет в эфир.';

  @override
  String get livestreamSource => 'Источник';

  @override
  String get livestreamSourceType => 'Откуда идёт звук?';

  @override
  String get livestreamTypeHttpPull => 'Интернет-радио / Icecast / HLS';

  @override
  String get livestreamTypeLocalInput => 'Звуковая карта / микшер на сервере';

  @override
  String get livestreamTypeVirtualInput =>
      'Виртуальная звуковая карта на сервере';

  @override
  String get livestreamTypeChannelServer => 'Канал сервера каналов';

  @override
  String get livestreamTypeWebRtcPull => 'Источник WebRTC (WHEP)';

  @override
  String get livestreamTypeWebRtcPush => 'OBS / браузер / энкодер (WHIP)';

  @override
  String get livestreamTypeRtspSrtPull =>
      'Забирать с камеры / энкодера (RTSP, SRT)';

  @override
  String get livestreamTypeRtspSrtRtmpPush =>
      'Энкодер отправляет в MML (RTMP, SRT)';

  @override
  String get livestreamTypeIcecastPush =>
      'Программа вещания отправляет в MML (Icecast, напр. BUTT)';

  @override
  String get livestreamHelpHttpPull =>
      'Для веб-радио и потоков, которые уже идут в интернете. Нужен адрес потока.';

  @override
  String get livestreamHelpLocalInput =>
      'Для микшера или микрофона, подключённого к серверу. Выберите звуковую карту и входы.';

  @override
  String get livestreamHelpVirtualInput =>
      'Для программ на сервере, которые играют в виртуальную звуковую карту. Выберите звуковую карту и входы.';

  @override
  String get livestreamHelpChannelServer =>
      'Для каналов сервера каналов. Нужны его адрес и API-ключ, затем выберите канал.';

  @override
  String get livestreamHelpWebRtcPull =>
      'Для источников, которые сами отдают поток по WHEP. Нужен адрес WHEP и, возможно, токен.';

  @override
  String get livestreamHelpWebRtcPush =>
      'OBS, браузер или энкодер отправляет в MML по WHIP. После сохранения создайте данные доступа на вкладке «Отправка в MML».';

  @override
  String get livestreamHelpRtspSrtPull =>
      'Для камер и энкодеров, которые MML забирает по RTSP или SRT. Нужен адрес и, возможно, пользователь и пароль.';

  @override
  String get livestreamHelpRtspSrtRtmpPush =>
      'Энкодер отправляет в MML по RTMP или SRT. После сохранения создайте данные доступа на вкладке «Отправка в MML».';

  @override
  String get livestreamHelpIcecastPush =>
      'Программа вещания, например BUTT или Mixxx, отправляет как на сервер Icecast. После сохранения создайте данные доступа на вкладке «Отправка в MML».';

  @override
  String get livestreamDelayInstant => 'Задержка: мгновенно (меньше 0,2 с).';

  @override
  String get livestreamDelayOneSecond => 'Задержка: мгновенно до 1 с.';

  @override
  String get livestreamDelayBelowOneSecond => 'Задержка: меньше 1 с.';

  @override
  String get livestreamDelayAboutOneSecond => 'Задержка: около 1 с.';

  @override
  String get livestreamDelaySource =>
      'Задержка: как у источника, обычно 2–10 с.';

  @override
  String get livestreamUrl => 'Адрес источника';

  @override
  String get livestreamChannelServerUrl => 'Адрес сервера каналов';

  @override
  String get livestreamUrlHint =>
      'Данные доступа в адресе сохраняются в зашифрованном виде.';

  @override
  String get livestreamHttpWarning =>
      'Данные доступа передаются по http без шифрования. Используйте https, если источник его поддерживает.';

  @override
  String get livestreamUsername => 'Пользователь';

  @override
  String get livestreamPassword => 'Пароль';

  @override
  String get livestreamPasswordOrPassphrase => 'Пароль или парольная фраза SRT';

  @override
  String get livestreamToken => 'Токен';

  @override
  String get livestreamApiKey => 'API-ключ';

  @override
  String get livestreamHeaderName => 'Заголовок для токена';

  @override
  String get livestreamHeaderNameHint =>
      'Оставьте пустым, чтобы отправлять токен как Bearer-токен.';

  @override
  String get livestreamQueryName => 'Параметр запроса для токена';

  @override
  String get livestreamSecretStored =>
      'Сохранено. Оставьте пустым, чтобы сохранить.';

  @override
  String get livestreamRemoveSecret => 'Удалить сохранённые данные доступа';

  @override
  String get livestreamOnDemand => 'Подключать только по запросу';

  @override
  String get livestreamOnDemandHint =>
      'Источник подключается, когда кто-то слушает, и отключается через 30 с после последнего слушателя.';

  @override
  String get livestreamDevice => 'Звуковая карта';

  @override
  String get livestreamNoDevices =>
      'На сервере нет подключённой звуковой карты. См. документацию о звуковых картах в контейнере Media.';

  @override
  String get livestreamNoVirtualDevices =>
      'Для Media недоступен звуковой сервер (PulseAudio или PipeWire). См. документацию о виртуальных звуковых картах в контейнере Media.';

  @override
  String get livestreamInputs => 'Входы';

  @override
  String livestreamInputMono(Object input) {
    return 'Вход $input (моно)';
  }

  @override
  String livestreamInputStereo(Object first, Object second) {
    return 'Входы $first+$second (стерео)';
  }

  @override
  String get livestreamChannel => 'Канал';

  @override
  String get livestreamChannelsLoading => 'Каналы загружаются …';

  @override
  String get livestreamNoChannels => 'На сервере каналов нет каналов.';

  @override
  String get livestreamChannelMissing =>
      'Этого канала больше нет на сервере каналов. Выберите другой.';

  @override
  String get livestreamUnknownChannel =>
      'Сервер каналов не знает выбранный канал.';

  @override
  String get livestreamReasonChannelNotLive =>
      'Канал сейчас не передаёт. Как только он начнёт передачу, трансляция будет онлайн.';

  @override
  String get livestreamSecretReenter =>
      'Для изменённого адреса или типа введите заново.';

  @override
  String get livestreamRemoveSecretConfirm =>
      'Удалить сохранённые данные доступа сейчас? Затем источник подключается без данных доступа, пока не будут сохранены новые.';

  @override
  String get livestreamKind => 'Тип';

  @override
  String get livestreamKindAudio => 'Только звук';

  @override
  String get livestreamKindVideo => 'Видео со звуком';

  @override
  String get livestreamAudio => 'Аудио';

  @override
  String get livestreamVideo => 'Видео';

  @override
  String livestreamListening(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слушателей',
      few: '$count слушателя',
      one: '$count слушатель',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLiveBadge => 'LIVE';

  @override
  String get livestreamTest => 'Проверить соединение';

  @override
  String get livestreamTestOk => 'Источник работает.';

  @override
  String get livestreamInvalidUrl =>
      'Введите корректный адрес, например https://radio.example.com/stream.';

  @override
  String get livestreamForbiddenHost =>
      'Этот адрес не разрешён, например, потому что он указывает на сам сервер.';

  @override
  String get livestreamNoDevice => 'Выберите звуковую карту сервера.';

  @override
  String get livestreamInvalidInputs => 'У звуковой карты нет таких входов.';

  @override
  String get livestreamNoChannel => 'Выберите канал.';

  @override
  String get livestreamInvalidTokenName =>
      'Заголовок или параметр запроса, не оба, и только буквы, цифры и -.';

  @override
  String get livestreamNotTestable =>
      'Этот источник нельзя проверить, так как он сам отправляет в MML.';

  @override
  String get livestreamSourceUnreachable => 'Источник недоступен.';

  @override
  String get livestreamSourceUnauthorized =>
      'Источник отклоняет данные доступа.';

  @override
  String get livestreamInvalidResponse =>
      'Источник отправляет неподдерживаемый формат.';

  @override
  String livestreamReasonHostNotFound(String host) {
    return 'Сервер «$host» не найден. Проверьте адрес на опечатки.';
  }

  @override
  String livestreamReasonConnectionRefused(String host) {
    return '«$host» отклоняет соединение. Проверьте порт и работает ли источник.';
  }

  @override
  String livestreamReasonHostUnreachable(String host) {
    return '«$host» недоступен с сервера. Проверьте, есть ли у сервера доступ к сети источника.';
  }

  @override
  String livestreamReasonTimeout(String host) {
    return '«$host» не ответил в течение 10 секунд. Соединение блокирует брандмауэр, или источник перегружен.';
  }

  @override
  String livestreamReasonTlsFailed(String host) {
    return 'Зашифрованное соединение с «$host» не удалось, обычно из‑за недействительного или просроченного сертификата.';
  }

  @override
  String livestreamReasonHttpError(int status) {
    return 'Источник отвечает ошибкой $status. При 404 неверен путь, при 5xx проблема у источника.';
  }

  @override
  String get livestreamReasonTooManyRedirects =>
      'Источник слишком часто перенаправляет. Укажите адрес, по которому поток доступен напрямую.';

  @override
  String get livestreamReasonForbiddenTarget =>
      'Источник указывает на адрес, к которому сервер не может подключаться, например на внутреннюю сеть сервера.';

  @override
  String livestreamReasonUnsupportedFormat(String contentType) {
    return 'Источник отправляет «$contentType» вместо аудио или видео. Вероятно, адрес ведёт на веб‑страницу, а не на поток.';
  }

  @override
  String livestreamReasonNotAPlaylist(String contentType) {
    return 'По адресу находится не HLS‑плейлист (.m3u8), а «$contentType».';
  }

  @override
  String get livestreamReasonEmptyResponse =>
      'Источник отвечает без содержимого. Сейчас он ничего не передаёт.';

  @override
  String get livestreamUnknownError =>
      'Неизвестная ошибка. Попробуйте ещё раз.';

  @override
  String get livestreamMigrated =>
      'Эта трансляция перенесена. Введите данные доступа источника заново и сохраните.';

  @override
  String get livestreamPush => 'Отправка в MML';

  @override
  String get livestreamPushSaveFirst =>
      'Сохраните трансляцию, затем здесь можно создать данные доступа для отправки.';

  @override
  String get livestreamSourceSaveFirst =>
      'Изменения источника ещё не сохранены. Запуск и прослушивание используют сохранённый источник, поэтому сначала сохраните. «Проверить соединение» уже проверяет введённые данные.';

  @override
  String get livestreamSaveKeepOpen => 'Сохранить';

  @override
  String get livestreamSaveKeepOpenHint =>
      'Сохраняет трансляцию, не закрывая диалог.';

  @override
  String get livestreamPushNone => 'Данных доступа для отправки пока нет.';

  @override
  String get livestreamPushExists => 'Данные доступа для отправки созданы.';

  @override
  String get livestreamPushCredentials => 'Данные доступа';

  @override
  String get livestreamPushCredentialsInfo =>
      'Пароль показывается только при создании. Новые данные доступа заменяют прежние.';

  @override
  String get livestreamPushAddresses => 'Адрес в программе отправки';

  @override
  String get livestreamPushCreate => 'Создать данные доступа';

  @override
  String get livestreamPushRecreate => 'Создать новые данные доступа';

  @override
  String get livestreamPushRemove => 'Удалить данные доступа';

  @override
  String get livestreamPushShownOnce =>
      'Пароль показывается только сейчас. Скопируйте его в программу вещания.';

  @override
  String get livestreamPushUser => 'Пользователь';

  @override
  String get livestreamPushPassword => 'Пароль';

  @override
  String get livestreamPasswordPlaceholder => '<пароль>';

  @override
  String get livestreamObs => 'OBS (WHIP)';

  @override
  String get livestreamObsHint =>
      'В OBS: Настройки → Трансляция → сервис «WHIP», сервер = этот адрес, Bearer-токен = пароль. Отключите DTX в энкодере, иначе задержка растёт после тишины.';

  @override
  String get livestreamButt => 'BUTT / Icecast';

  @override
  String get livestreamButtHint =>
      'Тип сервера Icecast, адрес и порт из этого адреса, точка монтирования ingest/<ID>, пользователь source, пароль как выше, TLS включён.';

  @override
  String get livestreamRtmp => 'RTMP';

  @override
  String get livestreamSrt => 'SRT';

  @override
  String get livestreamNoIngest =>
      'Для этого способа на сервере ничего не включено. RTMP и SRT включаются в развёртывании.';

  @override
  String get livestreamDiagnostics => 'Состояние';

  @override
  String livestreamRestarts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перезапусков сегодня',
      many: '$count перезапусков сегодня',
      few: '$count перезапуска сегодня',
      one: '1 перезапуск сегодня',
      zero: 'Сегодня без перезапусков',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLastError => 'Последняя ошибка';

  @override
  String get livestreamPreviewListen => 'Слушать';

  @override
  String get livestreamPreviewWatch => 'Смотреть';

  @override
  String get livestreamPreviewStop => 'Прекратить прослушивание';

  @override
  String get livestreamPreviewOffline => 'Трансляция сейчас не передаётся.';

  @override
  String get livestreamPreviewFailed => 'Нет соединения с трансляцией.';

  @override
  String get livestreamPreviewUnavailable =>
      'Прослушивание на этой системе невозможно. Индикатор уровня показывает, поступает ли звук.';

  @override
  String get statisticsLivestreams => 'Трансляции';

  @override
  String get livestreamPeak => 'Пик';

  @override
  String get livestreamAverageListeners => 'Ø одновременно';

  @override
  String get livestreamClientsPerDay => 'Ø устройств в день';

  @override
  String get livestreamTimePerClient =>
      'Ø время прослушивания на устройство в день';

  @override
  String get livestreamHlsShare => 'Доля HLS';

  @override
  String get livestreamAvailability => 'Доступность';

  @override
  String get livestreamDeleted => 'Удалённая трансляция';

  @override
  String durationDaysDecimal(Object days) {
    return '$days дн.';
  }

  @override
  String get statisticsClients => 'Устройства';

  @override
  String get statisticsOverview => 'Обзор';

  @override
  String get statisticsListening => 'Прослушивание';

  @override
  String get clientsCourse => 'Устройства по времени';

  @override
  String get clientsChanges => 'Зарегистрированы и удалены';

  @override
  String get clientsTotal => 'Зарегистрированные устройства';

  @override
  String get clientsTotalInfo => 'Все устройства, зарегистрированные сейчас.';

  @override
  String get clientsActive => 'Активные устройства';

  @override
  String clientsActiveInfo(int days) {
    return 'Устройства, связавшиеся с сервером за последние $days дней.';
  }

  @override
  String get clientsActivePerDay => 'Активны за день';

  @override
  String get clientsRegistered => 'Новые регистрации';

  @override
  String get clientsRegisteredInfo =>
      'Устройства, зарегистрированные за период.';

  @override
  String get clientsDeleted => 'Удалено';

  @override
  String get clientsDeletedInfo =>
      'Устройства, удалённые за период администратором или удалением регистрации в приложении.';

  @override
  String clientsDeletedNote(int admin, int client) {
    return '$admin администратором, $client самостоятельно';
  }

  @override
  String get clientsDeletedByAdmin => 'Удалено администратором';

  @override
  String get clientsDeletedByClient => 'Регистрация удалена в приложении';

  @override
  String clientsCountedSince(String date) {
    return 'Удаления и активные устройства за день считаются с $date.';
  }

  @override
  String get clientsCountedSinceUnknown =>
      'Удаления и активные устройства за день считаются с этого момента.';

  @override
  String get aiNavigation => 'ИИ';

  @override
  String get aiProcessing => 'Обработка ИИ';

  @override
  String get aiProcessingInfo =>
      'Настройка моделей, названий и семантического поиска';

  @override
  String get aiEnabled => 'Использовать функции ИИ';

  @override
  String get aiEnabledInfo =>
      'Расшифровка, обработка, предложения и семантический поиск. Аудио и текст отправляются на указанные адреса.';

  @override
  String get aiTitleGeneration => 'Создавать названия';

  @override
  String get aiTitleGenerationInfo =>
      'Для файлов без названия: не более 7 слов по содержанию вместо имени файла.';

  @override
  String get aiTranscription => 'Расшифровка';

  @override
  String get aiPreparation => 'Обработка';

  @override
  String get aiSemanticSearch => 'Смысловой поиск';

  @override
  String get aiSharedApi => 'Общий адрес';

  @override
  String get aiSharedApiInfo =>
      'Адрес и API-ключ используются во всех разделах без собственного адреса. Модели выбираются в каждом разделе.';

  @override
  String get aiSharedApiHint =>
      'Оставьте пустым, чтобы использовать общий адрес из раздела «Общие».';

  @override
  String get aiEndpoint => 'Адрес (базовый URL)';

  @override
  String get aiEndpointHint =>
      'Совместимый с OpenAI, напр. http://192.168.1.5:8000';

  @override
  String get aiModel => 'Модель';

  @override
  String get aiApiKey => 'API-ключ';

  @override
  String get aiApiKeyStored => 'Сохранён – оставьте пустым, чтобы сохранить';

  @override
  String get aiRemoveKey => 'Удалить API-ключ';

  @override
  String get aiLanguage => 'Язык (необязательно, напр. ru)';

  @override
  String get aiContextTokens => 'Контекстное окно (токены)';

  @override
  String get aiContextTokensInfo =>
      'Размер контекстного окна модели. Длинные записи обрабатываются частями, которые в него помещаются, без обрезки текста.';

  @override
  String get aiReasoning => 'Рассуждение';

  @override
  String get aiReasoningDefault => 'Как в модели';

  @override
  String get aiReasoningEffort => 'Уровень';

  @override
  String get aiReasoningToggle => 'Thinking вкл/выкл';

  @override
  String get aiReasoningEnabled => 'Включить thinking';

  @override
  String get aiReasoningInfo =>
      'Не каждая модель поддерживает каждый уровень. Проверка соединения проверяет введённую настройку.';

  @override
  String get aiSemanticThreshold => 'Минимальное сходство';

  @override
  String get aiVectorStoreMissing =>
      'В базе данных нет pgvector. Смысловой поиск недоступен.';

  @override
  String get aiTest => 'Проверить соединение';

  @override
  String get aiTestInfo => 'Проверяются введённые значения без сохранения.';

  @override
  String get aiTestSuccess => 'Соединение успешно';

  @override
  String aiTestRateLimited(String message) {
    return 'Доступно, но провайдер сейчас ограничивает запросы: $message';
  }

  @override
  String aiTestFailed(String message) {
    return 'Ошибка соединения: $message';
  }

  @override
  String get aiInvalidUrl =>
      'Введите URL сервера с http или https. localhost и службы MML не допускаются.';

  @override
  String get aiInvalidLanguage => 'Введите код языка из 2–3 строчных букв';

  @override
  String get aiGenres => 'Жанры';

  @override
  String get aiTemplates => 'Шаблоны';

  @override
  String get aiJobs => 'Задания';

  @override
  String get aiWithoutGenre => 'Без жанра';

  @override
  String get aiTranscribe => 'Расшифровывать';

  @override
  String get aiNoPrompt => 'Только расшифровка';

  @override
  String get aiCustomPrompt => 'Свой промпт';

  @override
  String get aiTemplateName => 'Название';

  @override
  String get aiPrompt => 'Промпт';

  @override
  String get aiBuiltIn => 'Встроенный';

  @override
  String get aiAddTemplate => 'Создать шаблон';

  @override
  String get aiEditTemplate => 'Изменить шаблон';

  @override
  String get aiEditGenre => 'Изменить жанр';

  @override
  String get showInstance => 'Показать инстанцию';

  @override
  String get createRule => 'Создать правило';

  @override
  String get editIncomingRule => 'Изменить входящее правило';

  @override
  String get editOutgoingRule => 'Изменить исходящее правило';

  @override
  String get aiShowTemplate => 'Показать шаблон';

  @override
  String get aiBackfill => 'Обработать существующие записи';

  @override
  String aiBackfillDone(int count) {
    return 'Обрабатывается записей: $count';
  }

  @override
  String get aiFailedOnly => 'Только с ошибкой';

  @override
  String get aiStepTranscribe => 'Расшифровка';

  @override
  String get aiStepPrepare => 'Обработка';

  @override
  String get aiStepTitle => 'Название';

  @override
  String get aiStepEmbed => 'Поисковый индекс';

  @override
  String get aiJobRunning => 'Выполняется';

  @override
  String get aiJobFailed => 'Ошибка';

  @override
  String get aiJobPending => 'Ожидает';

  @override
  String get aiJobRetrying => 'Повторяется';

  @override
  String get aiJobStateFilter => 'Статус';

  @override
  String get aiJobStepFilter => 'Шаг';

  @override
  String get aiRetry => 'Повторить';

  @override
  String get transcript => 'Расшифровка';

  @override
  String get transcriptPrepared => 'Обработанный';

  @override
  String get transcriptRaw => 'Оригинал';

  @override
  String get transcriptEdited => 'Изменено администратором';

  @override
  String get transcriptNone =>
      'Расшифровки пока нет. Её можно ввести вручную или запустить обработку записи.';

  @override
  String get transcriptReprocess => 'Обработать заново';

  @override
  String get transcriptReprocessQuestion =>
      'Создать расшифровку заново? Ваши изменения будут заменены.';

  @override
  String get transcriptReprocessStarted => 'Запись обрабатывается заново';

  @override
  String get aiInvalidContext => 'Введите число от 2048 до 2000000';

  @override
  String get aiInvalidThreshold => 'Введите значение от 0,05 до 0,95';

  @override
  String get aiRequired => 'Введите текст';

  @override
  String get aiSummarize => 'Сжать текст';

  @override
  String get aiSummarizeInfo =>
      'Выкл.: весь текст сохраняется, только структурируется и исправляется, например тексты песен и стихи. Проверяется, что ничего не пропущено и не повторено. Вкл.: текст сжимается, например речь в резюме, основную мысль и цитаты; длинные записи дают одно общее резюме.';

  @override
  String get aiNotTranscribed => 'Не транскрибируется';

  @override
  String aiAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count неудачных попыток',
      many: '$count неудачных попыток',
      few: '$count неудачные попытки',
      one: '1 неудачная попытка',
    );
    return '$_temp0';
  }

  @override
  String get aiDeleteTemplatesQuestion =>
      'Удалить выбранные шаблоны? Жанры с этими шаблонами после этого будут только транскрибироваться.';

  @override
  String get transcriptExportPdf => 'Экспорт в PDF';

  @override
  String get transcriptExported => 'Транскрипт сохранён';

  @override
  String get aiCancelJob => 'Отменить задание';

  @override
  String get transcribe => 'Транскрибировать';

  @override
  String transcribeQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Транскрибировать и обработать $count выбранных записей? Существующие транскрипты будут заменены, если их не изменял администратор.',
      few:
          'Транскрибировать и обработать $count выбранные записи? Существующие транскрипты будут заменены, если их не изменял администратор.',
      one:
          'Транскрибировать и обработать выбранную запись? Существующий транскрипт будет заменён, если его не изменял администратор.',
    );
    return '$_temp0';
  }

  @override
  String transcribeStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записей транскрибируются',
      few: '$count записи транскрибируются',
      one: '1 запись транскрибируется',
    );
    return '$_temp0';
  }

  @override
  String get similarRecords => 'Похожие записи';

  @override
  String get noSimilarRecords => 'Похожие записи не найдены';

  @override
  String get aiParallelProcessing => 'Транскрипция и обработка параллельно';

  @override
  String get aiParallelProcessingInfo =>
      'Включайте, только если транскрипция и чат-модель не используют одну GPU, иначе они замедляют друг друга.';

  @override
  String get aiStagedProcessing => 'Обрабатывать по этапам';

  @override
  String get aiStagedProcessingInfo =>
      'Сначала транскрибирует все ожидающие записи, затем обрабатывает их. Полезно, если локальный сервер не может держать все модели в памяти одновременно.';

  @override
  String get excludeSelectionDescription =>
      'Инвертировать: показывать записи, не соответствующие ни одному выбранному значению';

  @override
  String excludedTag(String label) {
    return 'Не $label';
  }

  @override
  String get roles => 'Роли';

  @override
  String get role => 'Роль';

  @override
  String get fullAccess => 'Полный доступ';

  @override
  String get fullAccessHint => 'Разрешает всё, включая функции будущих версий.';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count прав',
      many: '$count прав',
      few: '$count права',
      one: '1 право',
      zero: 'Нет прав',
    );
    return '$_temp0';
  }

  @override
  String get editRole => 'Изменить роль';

  @override
  String get createRole => 'Создать роль';

  @override
  String get roleName => 'Название роли';

  @override
  String get invalidRoleName => 'Пожалуйста, укажите название.';

  @override
  String get permissionAreaTranscripts => 'Транскрипты';

  @override
  String get permissionAreaShareRules => 'Правила общего доступа';

  @override
  String get permissionAreaFederationPeers => 'Синхронизация – экземпляры';

  @override
  String get permissionAreaFederationInvitations =>
      'Синхронизация – приглашения';

  @override
  String get permissionAreaFederationRules => 'Синхронизация – правила';

  @override
  String get permissionAreaFederationAudit => 'Синхронизация – журнал';

  @override
  String get permissionAreaAiJobs => 'ИИ – задания';

  @override
  String get permissionAreaAiTemplates => 'ИИ – шаблоны';

  @override
  String get permissionAreaAiGenres => 'ИИ – жанры';

  @override
  String get permissionAreaSettings => 'Изменение глобальных настроек';

  @override
  String get permissionView => 'Просмотр';

  @override
  String get permissionCreate => 'Создание';

  @override
  String get permissionEdit => 'Изменение';

  @override
  String get permissionDelete => 'Удаление';

  @override
  String get permissionUpload => 'Загрузка';

  @override
  String get permissionAssignGroups => 'Назначение групп';

  @override
  String get permissionLock => 'Блокировка';

  @override
  String get permissionSync => 'Синхронизация';

  @override
  String get permissionExport => 'Экспорт';

  @override
  String get permissionRegister => 'Регистрация';

  @override
  String get permissionStatistics => 'Просмотр статистики';

  @override
  String get permissionControl => 'Запуск и остановка';

  @override
  String get permissionCredentials => 'Управление учётными данными';

  @override
  String get permissionApprove => 'Подтверждение или отклонение запросов';

  @override
  String get permissionUnlink => 'Разрыв связи';

  @override
  String get permissionAddress => 'Изменение адреса';

  @override
  String get permissionStart => 'Запуск';

  @override
  String get permissionCancel => 'Отмена';

  @override
  String get permissionReprocess => 'Повторная обработка';

  @override
  String get permissionAssignRoles => 'Назначение ролей';

  @override
  String get permissionSettingsCompression => 'Сжатие';

  @override
  String get permissionSettingsAi => 'ИИ';

  @override
  String get permissionSettingsStorage => 'Хранилище';

  @override
  String get errorSelfDelete => 'Нельзя удалить собственную учётную запись.';

  @override
  String get errorOwnRoles =>
      'Собственные роли может изменить только другой админ.';

  @override
  String get errorLastSuperadmin =>
      'Всегда должен быть хотя бы один суперадмин.';

  @override
  String get errorSuperadminRequired =>
      'Только суперадмин может предоставлять полный доступ или изменять админов и роли с полным доступом.';

  @override
  String get errorRoleProtected =>
      'Роль суперадмина нельзя изменить или удалить.';

  @override
  String get resetPassword => 'Сбросить пароль';

  @override
  String get resetPasswordQuestion => 'Сбросить пароль?';

  @override
  String get resetPasswordInfo =>
      'Текущий пароль перестанет действовать, и админ будет отключён на всех устройствах. Для следующего входа будет создан одноразовый пароль.';

  @override
  String get resetPasswordAction => 'Сбросить';

  @override
  String get oneTimePassword => 'Одноразовый пароль';

  @override
  String get oneTimePasswordInfo =>
      'Передайте пароль админу. После закрытия он больше не отображается, и его нужно изменить при следующем входе.';

  @override
  String get errorOwnPassword =>
      'Собственный пароль можно изменить только с помощью текущего пароля.';

  @override
  String get errorMorePermissions =>
      'У админа есть права, которых нет у вас. Сбросить его пароль может только админ с такими же правами.';

  @override
  String get errorMissingPermissions =>
      'Роль содержит права, которых у вас нет. Вы можете выдавать только те права, которые есть у вас.';

  @override
  String permissionRequires(String permissions) {
    return 'Требуется: $permissions';
  }

  @override
  String rolesNotAssigned(String names) {
    return 'Роли $names не изменены, так как у вас нет прав на их изменение.';
  }

  @override
  String get livestreamFullscreen => 'Полноэкранный режим';

  @override
  String get livestreamFullscreenExit => 'Выйти из полноэкранного режима';

  @override
  String get shareStepOptions => 'Настройки';

  @override
  String get shareStepLink => 'Ссылка';

  @override
  String get livestreamPlay => 'Воспроизвести';

  @override
  String get livestreamPause => 'Пауза';

  @override
  String get playOutcome => 'Завершение воспроизведений';

  @override
  String get playOutcomeHint => 'Как закончились воспроизведения за период.';

  @override
  String get playCompleted => 'До конца';

  @override
  String get playSkipped => 'Пропущено';

  @override
  String get playAborted => 'Прервано';

  @override
  String get clientsPlatforms => 'Устройства по системе';

  @override
  String get clientsPlatformsHint =>
      'Все зарегистрированные устройства, независимо от периода.';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDiscoveredNote => 'от прослушанных записей';

  @override
  String get trendNew => 'новое';

  @override
  String get unplayedHint =>
      'Без переданных прослушиваний. Устройства, которые не делятся статистикой, всё же могли их слушать.';

  @override
  String statisticsShared(String share) {
    return 'Прослушивания, время и рейтинги поступают только с устройств, которые делятся статистикой (сейчас $share). Поэтому они показаны в долях, 100 % — наибольшее значение. Слушателей сервер считает полностью.';
  }

  @override
  String get statisticsSharedUnknown =>
      'Прослушивания, время и рейтинги поступают только с устройств, которые делятся статистикой. Поэтому они показаны в долях, 100 % — наибольшее значение. Слушателей сервер считает полностью.';

  @override
  String get aiSuggestTitle => 'Определить название с помощью ИИ';

  @override
  String get aiSuggestingTitle => 'ИИ определяет название …';

  @override
  String get aiSuggestLanguage => 'Определить язык с помощью ИИ';

  @override
  String get aiSuggestingLanguage => 'ИИ определяет язык …';

  @override
  String get aiNoTitleFound => 'ИИ не смог определить название';

  @override
  String get aiNoLanguageFound => 'ИИ не смог определить язык';

  @override
  String aiSuggestionFailed(String message) {
    return 'ИИ не ответил: $message';
  }

  @override
  String aiModelsFailed(String message) {
    return 'Не удалось загрузить модели: $message';
  }

  @override
  String get aiTitleMode => 'Название из';

  @override
  String get aiTitleModeBeginning => 'Начало текста';

  @override
  String get aiTitleModeBeginningInfo =>
      'Первые слова без знаков препинания, не более 7, например для песен и стихов';

  @override
  String get aiTitleModeContent => 'Содержание';

  @override
  String get aiTitleModeContentInfo =>
      'Языковая модель называет тему, например для речей';

  @override
  String get transcriptProcessing => 'Запись сейчас обрабатывается';

  @override
  String get transcriptChangesKept =>
      'Запись обработана заново. Ваши несохранённые изменения расшифровки сохранены.';

  @override
  String get catalog => 'Каталог';

  @override
  String get covers => 'Обложки';

  @override
  String get trackNumber => 'Номер трека';

  @override
  String get invalidTrackNumber => 'Введите число от 0 до 2147483647.';

  @override
  String usageRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String usageShareRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила доступа',
      many: '$count правил доступа',
      few: '$count правила доступа',
      one: '$count правило доступа',
    );
    return '$_temp0';
  }

  @override
  String usageSyncRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила синхронизации',
      many: '$count правил синхронизации',
      few: '$count правила синхронизации',
      one: '$count правило синхронизации',
    );
    return '$_temp0';
  }

  @override
  String usageCovers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обложки по умолчанию',
      many: '$count обложек по умолчанию',
      few: '$count обложки по умолчанию',
      one: '$count обложка по умолчанию',
    );
    return '$_temp0';
  }

  @override
  String get usageAi => '1 настройка ИИ';

  @override
  String get usageBitrate => '1 битрейт';

  @override
  String get usageValidation => '1 проверка MP3-тегов';

  @override
  String usageDefault(String values) {
    return 'По умолчанию: $values';
  }

  @override
  String usageGenres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жанра',
      many: '$count жанров',
      few: '$count жанра',
      one: '$count жанр',
    );
    return '$_temp0';
  }

  @override
  String usageArtists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count исполнителя',
      many: '$count исполнителей',
      few: '$count исполнителя',
      one: '$count исполнитель',
    );
    return '$_temp0';
  }

  @override
  String usageAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбома',
      many: '$count альбомов',
      few: '$count альбома',
      one: '$count альбом',
    );
    return '$_temp0';
  }

  @override
  String stillUsed(String usage) {
    return 'Удаление невозможно, ещё используется: $usage';
  }

  @override
  String get usage => 'Использование';

  @override
  String get usageHidden =>
      'У вас нет прав на эти привязки, поэтому они не показаны по отдельности.';

  @override
  String get libraryName => 'Название';

  @override
  String get invalidLibraryName => 'Необходимо указать название.';

  @override
  String get createGenre => 'Создать жанр';

  @override
  String get createArtist => 'Создать исполнителя';

  @override
  String get createAlbum => 'Создать альбом';

  @override
  String get libraryNameExists => 'Такое название уже существует.';

  @override
  String get editGenre => 'Изменить жанр';

  @override
  String get editArtist => 'Изменить исполнителя';

  @override
  String get editAlbum => 'Изменить альбом';

  @override
  String get editCover => 'Изменить обложку';

  @override
  String get createCover => 'Создать обложку';

  @override
  String get merge => 'Объединить';

  @override
  String mergeQuestion(String name) {
    return 'Объединить с «$name»?';
  }

  @override
  String mergeMessage(String source, String target, String usage) {
    return '«$target» уже существует. Все привязки «$source» будут переведены на «$target» ($usage). Затем «$source» будет удалено. Это действие нельзя отменить.';
  }

  @override
  String mergeRulesHint(String source, String target) {
    return 'Правила для «$source» будут действовать для всех записей «$target». Поэтому может быть доступно или передано больше записей.';
  }

  @override
  String get coverExists => 'Это изображение уже есть в библиотеке.';

  @override
  String get mergeCoverQuestion => 'Объединить обложки?';

  @override
  String mergeCoverMessage(String usage) {
    return 'Это изображение уже есть в библиотеке. Все привязки этой обложки будут переведены на него ($usage), затем обложка будет удалена. Другие изменения в форме будут потеряны. Это действие нельзя отменить.';
  }

  @override
  String get coverFromLibrary => 'Выбрать из библиотеки';

  @override
  String get selectCover => 'Выбрать обложку';

  @override
  String get uploadImage => 'Загрузить изображение';

  @override
  String get invalidCoverMissing => 'Выберите изображение.';

  @override
  String get coverDefaultInfo =>
      'Назначается при загрузке записям без обложки. Жанр, исполнитель и альбом должны подходить, пустой выбор подходит всегда.';

  @override
  String get coverWithoutName => 'Без названия';

  @override
  String get coverDrop => 'Перетащите изображения сюда, чтобы загрузить их';

  @override
  String coversUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загружено $count обложки',
      many: 'Загружено $count обложек',
      few: 'Загружены $count обложки',
      one: 'Загружена $count обложка',
    );
    return '$_temp0';
  }

  @override
  String coversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изображения уже есть или недопустимы',
      many: '$count изображений уже есть или недопустимы',
      few: '$count изображения уже есть или недопустимы',
      one: '$count изображение уже есть или недопустимо',
    );
    return '$_temp0';
  }

  @override
  String get aiImageInfo =>
      'Создаёт обложки по описанию. Без API изображений функция недоступна.';

  @override
  String get download => 'Скачать';

  @override
  String coversDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено $count обложки',
      many: 'Сохранено $count обложек',
      few: 'Сохранены $count обложки',
      one: 'Сохранена $count обложка',
    );
    return '$_temp0';
  }

  @override
  String get coverAi => 'Создать с помощью ИИ';

  @override
  String get coverAiDescription => 'Описание';

  @override
  String get coverAiInfo =>
      'ИИ создаёт обложку по вашему описанию. Она используется только после «Применить».';

  @override
  String get coverAiCreate => 'Создать';

  @override
  String get coverAiBusy => 'Обложка создаётся';

  @override
  String get coverAiApply => 'Применить';

  @override
  String get invalidFilenameFormat =>
      'Формат не является допустимым регулярным выражением.';

  @override
  String selectedStillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удаление невозможно: $count выбранных элемента ещё используются',
      many: 'Удаление невозможно: $count выбранных элементов ещё используются',
      few: 'Удаление невозможно: $count выбранных элемента ещё используются',
      one: 'Удаление невозможно: $count выбранный элемент ещё используется',
    );
    return '$_temp0';
  }

  @override
  String get tagUpload => 'Загрузить исходные файлы';

  @override
  String get tagUploadInfo =>
      'Заполнить данные записей без тегов из папки и загрузить их по очереди.';

  @override
  String get uploadFilesInfo => 'Загрузить файлы, у которых уже есть теги.';

  @override
  String get uploadFolderInfo =>
      'Загрузить все аудиофайлы папки и её подпапок.';

  @override
  String uploadFormats(String formats) {
    return 'Форматы: $formats';
  }

  @override
  String get uploadBack => 'Назад к загрузкам';

  @override
  String get uploadFileExists => 'Файл уже есть в библиотеке.';

  @override
  String get taggingNew => 'Новый сеанс';

  @override
  String get taggingSource => 'Исходная папка';

  @override
  String get taggingSourceMissing => 'Выберите папку.';

  @override
  String get taggingChooseSource => 'Выбрать папку';

  @override
  String get taggingDate => 'Дата записей';

  @override
  String get taggingDateFile => 'Дата файла';

  @override
  String get taggingDateSession => 'Дата сеанса';

  @override
  String get taggingStart => 'Начать';

  @override
  String get taggingOpen => 'Открытые';

  @override
  String taggingProgress(int done, int total) {
    return 'Обработано $done из $total';
  }

  @override
  String get taggingStateOpen => 'Открыт';

  @override
  String get taggingStateDone => 'Обработан';

  @override
  String get taggingNoSession =>
      'Выберите папку с исходными файлами, чтобы задать теги и загрузить их.';

  @override
  String taggingFolderFailed(String folder) {
    return 'Не удаётся прочитать папку: $folder';
  }

  @override
  String get taggingFinished => 'Все файлы обработаны.';

  @override
  String get taggingFileChanged =>
      'Файл изменился или отсутствует. Если запись завершена, сохраните ещё раз.';

  @override
  String get taggingKeep => 'Использовать для всего сеанса';

  @override
  String get taggingKept => 'Действует для всего сеанса';

  @override
  String get taggingTitleAi =>
      'Без названия оно создаётся автоматически в фоне после загрузки.';

  @override
  String get taggingTitleFile => 'Без названия используется имя файла.';

  @override
  String get taggingCoverAuto => 'Из библиотеки';

  @override
  String get taggingTrackMissing => 'Введите число от 1.';

  @override
  String get taggingReopen => 'Отметить как открытый';

  @override
  String get taggingReopenHint =>
      'Файл обработан. Чтобы загрузить его снова, выберите в меню «Отметить как открытый».';

  @override
  String get backup => 'Резервная копия';

  @override
  String get backupFolder => 'Папка резервных копий';

  @override
  String get backupStateNotConfigured =>
      'На сервере не подключена папка резервных копий (BACKUP_PATH).';

  @override
  String get backupStateNotConnected => 'Папка найдена, но ещё не подключена.';

  @override
  String get backupStateConnected => 'Подключено';

  @override
  String get backupStateUnreachable =>
      'Папка не отвечает. Записи будут скопированы, как только она снова станет доступна.';

  @override
  String get backupStateOtherFolder =>
      'Сетевой диск не подключён на сервере, или это другой диск. Копирование остановлено.';

  @override
  String get backupStateAccessDenied =>
      'Серверу не разрешена запись в папку. Проверьте права доступа к папке.';

  @override
  String get backupStateDiskFull => 'В папке больше нет места.';

  @override
  String get backupConnect => 'Подключить';

  @override
  String get backupCheck => 'Проверить';

  @override
  String get backupReplaceTitle => 'Подключить другой диск?';

  @override
  String get backupReplaceInfo =>
      'Продолжайте, если вы намеренно сменили диск. Если NAS просто не подключён, записи окажутся на сервере, а не на NAS.';

  @override
  String get backupNames => 'Папки и имена файлов';

  @override
  String get backupNamesInfo => 'Правило размещения новых файлов';

  @override
  String get backupPreview => 'Предпросмотр';

  @override
  String get backupUseTemplate => 'Использовать шаблон';

  @override
  String get backupTemplateDay => 'Папка на каждый день';

  @override
  String get backupTemplateSessions => 'Подпапка на каждую сессию';

  @override
  String get backupTemplateSession => 'Папка на каждую сессию';

  @override
  String get backupTemplateSpaces => 'Год из четырёх цифр с пробелами';

  @override
  String get backupFolders => 'Папки';

  @override
  String backupFolderLevel(int level) {
    return 'Папка $level';
  }

  @override
  String get backupAddLevel => 'Добавить уровень';

  @override
  String get backupRemoveLevel => 'Удалить уровень';

  @override
  String get backupFileName => 'Имя файла';

  @override
  String get backupAddPart => 'Добавить элемент';

  @override
  String get backupPartMissing => 'Добавьте хотя бы один элемент.';

  @override
  String get backupMovePartBack => 'Сдвинуть влево';

  @override
  String get backupMovePartForward => 'Сдвинуть вправо';

  @override
  String get backupSimilarNames =>
      'Записи одного дня легко получат одинаковое имя. Следующие получат номер, например (2).';

  @override
  String get backupNamesLanguage => 'Язык месяцев и дней недели';

  @override
  String get backupPartText => 'Текст';

  @override
  String get backupPartYear => 'Год';

  @override
  String get backupPartMonth => 'Месяц';

  @override
  String get backupPartDay => 'День';

  @override
  String get backupPartWeekday => 'День недели';

  @override
  String get backupSession => 'Сессия';

  @override
  String get backupSessionName => 'Название сессии';

  @override
  String get backupPartFileName => 'Исходное имя файла';

  @override
  String get backupFormat => 'Формат';

  @override
  String get backupLetterCase => 'Регистр';

  @override
  String get backupCaseOriginal => 'Как введено';

  @override
  String get backupCaseUpper => 'Прописные';

  @override
  String get backupCaseLower => 'Строчные';

  @override
  String get backupSpaces => 'Пробелы';

  @override
  String get backupSpacesKeep => 'Оставить';

  @override
  String get backupSpacesRemove => 'Удалить';

  @override
  String backupSpacesReplace(String text) {
    return 'Заменить на $text';
  }

  @override
  String get backupFallback => 'Если пусто';

  @override
  String get backupFallbackInfo => 'Без текста элемент пропускается.';

  @override
  String get backupInvalidChars =>
      'Недопустимо в именах файлов: / \\ : * ? \" < > |';

  @override
  String get backupTextMissing => 'Введите текст, можно и пробел.';

  @override
  String get backupUpload => 'Сохранить в резервную копию';

  @override
  String get backupUploadInfo =>
      'Как MP3 с тегами. Исходный файл не изменяется.';

  @override
  String get backupStateSaved => 'Сохранено';

  @override
  String get backupStateWaiting => 'Ожидает';

  @override
  String get backupStateProblem => 'Проблема';

  @override
  String get backupStateNone => 'Не сохранено';

  @override
  String backupSavedAt(String date) {
    return 'Сохранено $date';
  }

  @override
  String get backupWaitingInfo => 'Скоро будет сохранено.';

  @override
  String backupRetryAt(String reason, String date) {
    return '$reason Следующая попытка: $date';
  }

  @override
  String get backupFileChanged =>
      'Файл был изменён вне MML и больше не обновляется.';

  @override
  String get backupFileMissing =>
      'Файл был удалён или перемещён в резервной копии.';

  @override
  String get backupErrorSource => 'Аудиофайл отсутствует в библиотеке.';

  @override
  String get backupErrorUnreachable => 'Папка резервных копий недоступна.';

  @override
  String get backupErrorFailed => 'Не удалось записать файл.';

  @override
  String get backupErrorConflict => 'Это имя файла уже используется.';

  @override
  String get backupErrorNotFound => 'Файла больше нет.';

  @override
  String get backupErrorPath =>
      'Введите допустимый путь с окончанием .mp3, папки разделяйте знаком /.';

  @override
  String backupRulePath(String path) {
    return 'По текущему правилу: $path';
  }

  @override
  String get backupRename => 'Переименовать';

  @override
  String get backupCreate => 'Создать';

  @override
  String get backupPath => 'Путь в резервной копии';

  @override
  String get backupRetry => 'Повторить';

  @override
  String get backupOverwrite => 'Заменить теги';

  @override
  String get backupLink => 'Связать с существующим файлом';

  @override
  String get backupUnlinkInfo =>
      'Файл останется в резервной копии, но больше не будет обновляться.';

  @override
  String get backupChooseFile => 'Выбрать файл резервной копии';

  @override
  String get backupChooseFileInfo => 'Показана папка резервных копий сервера.';

  @override
  String get backupFileLinked => 'Уже связан';

  @override
  String get backupFolderUp => 'Родительская папка';

  @override
  String get backupFolderEmpty => 'Нет папок или файлов MP3.';

  @override
  String backupSelected(int count) {
    return 'Записей для сохранения: $count.';
  }

  @override
  String get backupDeleteInfo =>
      'Файлы в резервной копии сохранятся. Ещё не сохранённые записи больше не будут сохранены.';

  @override
  String backupProblems(int count) {
    return 'Резервная копия: записей с проблемами: $count. Их показывает фильтр «Резервная копия».';
  }

  @override
  String backupDelayed(int count) {
    return 'Папка резервных копий недоступна более суток. Ожидают записей: $count.';
  }

  @override
  String backupWaitingCount(int count) {
    return 'Ожидают копирования: $count';
  }

  @override
  String get backupAddHyphen => 'Дефис -';

  @override
  String get backupAddUnderscore => 'Подчёркивание _';

  @override
  String get backupAddSpace => 'Пробел';

  @override
  String get backupAddText => 'Свой текст';

  @override
  String get backupRecordInfo =>
      'Как MP3 с тегами, которые обновляются при изменениях.';

  @override
  String get backupReplacesTags =>
      'При сохранении MML заменит теги этого файла. Звук, имя и расположение останутся прежними.';

  @override
  String get backupResetPath => 'Сбросить путь';

  @override
  String get backupUse => 'Использовать резервную копию';

  @override
  String get backupUseInfo => 'Копировать записи на NAS или в сетевую папку';

  @override
  String get backupUseOffInfo =>
      'Копирование выключено. Существующие файлы сохраняются.';
}
