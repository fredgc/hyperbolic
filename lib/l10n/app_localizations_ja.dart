// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get aboutHyperbolic => 'Hyperbolic について';

  @override
  String get addFreeParameterTooltip => '自由パラメータを追加';

  @override
  String get appTitle => '双曲幾何作図ツール';

  @override
  String get appVersion => 'Hyperbolic v2.0.0+5 について';

  @override
  String get cancel => 'キャンセル';

  @override
  String get chooseAFile => 'ファイルを選択';

  @override
  String get clearCacheAndReload => 'キャッシュを消去して再読み込み';

  @override
  String get closeTooltip => '閉じる';

  @override
  String get colorForNewObjectsTooltip => '新規オブジェクトの色';

  @override
  String get confirmPropertiesTitle => '保存前にプロパティを確認';

  @override
  String get copyAsUrl => 'URLとしてコピー';

  @override
  String get delete => '削除';

  @override
  String get deleteLocalFileTooltip => 'ローカルファイルを削除';

  @override
  String get deleteParameterTooltip => 'パラメータを削除';

  @override
  String get deleteSelectedTooltip => '選択項目を削除';

  @override
  String get descriptionLabel => '説明';

  @override
  String get deselectTooltip => '選択解除';

  @override
  String get discard => '破棄';

  @override
  String get done => '完了';

  @override
  String get downloadToFile => 'ファイルにダウンロード';

  @override
  String get drawingTitleLabel => '作図タイトル';

  @override
  String get editDescription => '説明を編集';

  @override
  String get editJsonSyntaxSubtitle =>
      '以下の構文や構造のエラーを修正し、「検証して読み込む」をクリックしてください。';

  @override
  String get editJsonSyntaxTitle => 'JSON構文の編集';

  @override
  String get editPropertiesTitle => 'プロパティの編集';

  @override
  String get enterValidJsonHint => '有効な作図JSON構文を入力...';

  @override
  String get errorLoadingFile => 'ファイル読み込みエラー';

  @override
  String get expandErrorDetails => 'エラー詳細を展開';

  @override
  String failedToLoadFile(String name) {
    return '$name の読み込みに失敗しました';
  }

  @override
  String get fileManagement => 'ファイル管理';

  @override
  String get helpAndDocs => 'ヘルプとドキュメント';

  @override
  String get helpAndGuidesTooltip => 'ヘルプとガイド';

  @override
  String get helpControlsGuide => '操作・ツールガイド';

  @override
  String get helpDeveloperDocs => '開発者向けドキュメント';

  @override
  String get helpMenu => 'ヘルプメニュー';

  @override
  String get helpObjectsGuide => '幾何オブジェクトガイド';

  @override
  String get helpOverview => 'ヘルプ概要';

  @override
  String get hyperbolicGeometry => '双曲幾何学';

  @override
  String get hyperbolicObjects => '双曲幾何オブジェクト';

  @override
  String get initializingApp => 'アプリを初期化中...';

  @override
  String get initializingSettings => '設定を読み込み中...';

  @override
  String get languageAuto => '自動 (システム)';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get legacyFileFormatMessage => 'このファイルは旧形式です。保存時に自動的に変換されます。';

  @override
  String get legacyFileFormatTitle => '旧ファイル形式';

  @override
  String loadingFile(String name) {
    return '$name を読み込み中...';
  }

  @override
  String get loadFromDrive => 'Google ドライブから読み込む';

  @override
  String get lockTooltip => 'ロック';

  @override
  String get menuCloseMenu => 'メニューを閉じる';

  @override
  String get menuCopy => 'コピー';

  @override
  String get menuCut => '切り取り';

  @override
  String get menuDelete => '削除';

  @override
  String get menuEdit => '編集';

  @override
  String get menuFile => 'ファイル';

  @override
  String get menuLogOut => 'ログアウト';

  @override
  String get menuNew => '新規';

  @override
  String get menuOpen => '開く';

  @override
  String get menuPaste => '貼り付け';

  @override
  String get menuRedo => 'やり直し';

  @override
  String get menuReload => '再読み込み';

  @override
  String get menuResetMobius => 'メビウス変換をリセット';

  @override
  String get menuResetView => 'ビューをリセット';

  @override
  String get menuSave => '保存';

  @override
  String get menuSaveAs => '名前を付けて保存';

  @override
  String get menuShare => '共有';

  @override
  String get menuToggleAxes => '軸の表示切替';

  @override
  String get menuTutorials => 'チュートリアル';

  @override
  String get menuUndo => '元に戻す';

  @override
  String get menuView => '表示';

  @override
  String get nameDrawingPrompt => '保存する前に作図のタイトルを入力してください：';

  @override
  String get nameLabel => '名前';

  @override
  String get nameYourDrawing => '作図に名前を付ける';

  @override
  String get newDiagram => '新規図面';

  @override
  String get newFile => '新規ファイル';

  @override
  String get newLocalFile => '新規ローカルファイル';

  @override
  String get noParametersMessage =>
      'シーンに数値オブジェクトがありません。\n+ をクリックして自由パラメータを追加するか、\nツールバーの測定ツールを使用してください。';

  @override
  String get ok => 'OK';

  @override
  String get openDrawerTooltip => 'メニューを開く';

  @override
  String get overview => '概要';

  @override
  String get parametersTitle => 'パラメータ';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get promptAngleBisectorFirst => '半直線1上の最初の点を選択';

  @override
  String get promptAngleBisectorSecond => '半直線2上の点を選択';

  @override
  String get promptAngleBisectorVertex => '角の頂点を選択';

  @override
  String get promptCircleCenter => '中心点を選択（またはキャンバスをクリック）';

  @override
  String get promptCircleCircumference => '円周上の点を選択（またはキャンバスをクリック）';

  @override
  String get promptCircleRadiusNumber => 'パネル内の半径数値オブジェクトを選択';

  @override
  String get promptCompassCenter => 'コンパス円の中心点を選択';

  @override
  String get promptCompassFirst => '半径線分の最初の点を選択';

  @override
  String get promptCompassSecond => '半径線分の2番目の点を選択';

  @override
  String get promptEquilateralFirst => '底辺の最初の頂点を選択（またはクリック）';

  @override
  String get promptEquilateralSecond => '底辺の2番目の頂点を選択（またはクリック）';

  @override
  String get promptIntersectionFirst => '1本目の直線または円を選択';

  @override
  String get promptIntersectionSecond => '2本目の直線または円を選択';

  @override
  String get promptLineFirst => '最初の点を選択（またはキャンバスをクリック）';

  @override
  String get promptLineSecond => '2番目の点を選択（またはキャンバスをクリック）';

  @override
  String get promptMeasureAngleFirst => '第1辺上の点を選択';

  @override
  String get promptMeasureAngleSecond => '第2辺上の点を選択';

  @override
  String get promptMeasureAngleVertex => '角の頂点を選択';

  @override
  String get promptMeasureDistFirst => '最初の点を選択';

  @override
  String get promptMeasureDistSecond => '2番目の点を選択';

  @override
  String get promptMidpointFirst => '最初の点を選択するか線分をクリック';

  @override
  String get promptMidpointSecond => '2番目の点を選択';

  @override
  String get promptPerpendicularFirst => '基準となる直線を選択';

  @override
  String get promptPerpendicularSecond => '直線上または外側の点を選択（またはクリック）';

  @override
  String get promptPerpBisectorFirst => '最初の点を選択するか線分をクリック';

  @override
  String get promptPerpBisectorSecond => '2番目の点を選択';

  @override
  String get promptPoint => 'ポアンカレ円盤内をクリックして点を配置します。';

  @override
  String get promptRayFirst => '始点を選択';

  @override
  String get promptRaySecond => '方向点を選択';

  @override
  String get promptSegmentFirst => '最初の端点を選択';

  @override
  String get promptSegmentSecond => '2番目の端点を選択';

  @override
  String get redoTooltip => 'やり直し';

  @override
  String get removeFromRecentTooltip => '最近使用した項目から削除';

  @override
  String get resetViewTooltip => 'ビューをリセット';

  @override
  String get retry => '再試行';

  @override
  String get save => '保存';

  @override
  String get saveFailedMessage => '保存処理に失敗しました。';

  @override
  String get saveFailedTitle => '保存失敗';

  @override
  String get saveToDrive => 'ドライブに保存';

  @override
  String get searchDriveHint => 'タイトルで検索 (例: owner:me)...';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsTooltip => '設定';

  @override
  String get sliderDecreaseSpeedTooltip => '速度を下げる';

  @override
  String get sliderIncreaseSpeedTooltip => '速度を上げる';

  @override
  String get switchLanguageTooltip => '言語を切り替え';

  @override
  String get tabGoogleDrive => 'Google ドライブ';

  @override
  String get tabLocalData => 'ローカルデータ';

  @override
  String get tabRecent => '最近使った項目';

  @override
  String get termsOfService => '利用規約';

  @override
  String get titleLabel => 'タイトル';

  @override
  String get toggleLockSelectedTooltip => '選択項目のロック切替';

  @override
  String get toolbarAndSliders => 'ツールバーとスライダー';

  @override
  String get toolAngleBisector => '角の二等分線';

  @override
  String get toolCircle => '円';

  @override
  String get toolCircleRadius => '円 (半径指定)';

  @override
  String get toolCompass => 'コンパス';

  @override
  String get toolEquilateralTriangle => '正三角形';

  @override
  String get toolGroupCircles => '円';

  @override
  String get toolGroupConstruct => '作図';

  @override
  String get toolGroupLines => '直線';

  @override
  String get toolGroupMeasure => '測定';

  @override
  String get toolGroupNavigate => 'ナビゲート';

  @override
  String toolGroupOptionsTooltip(String group) {
    return '$group のオプション';
  }

  @override
  String get toolGroupPoints => '点';

  @override
  String get toolIntersection => '交点';

  @override
  String get toolLine => '直線';

  @override
  String get toolMeasureAngle => '角度';

  @override
  String get toolMeasureDistance => '距離';

  @override
  String get toolMidpoint => '中点';

  @override
  String get toolMoveDisk => 'メビウス移動';

  @override
  String get toolPanZoom => '移動と拡大縮小';

  @override
  String get toolPerpendicular => '垂線';

  @override
  String get toolPerpendicularBisector => '垂直二等分線';

  @override
  String get toolPoint => '点';

  @override
  String get toolRay => '半直線';

  @override
  String get toolSegment => '線分';

  @override
  String get toolSelect => '選択';

  @override
  String get tutorialBack => '戻る';

  @override
  String get tutorialCloseTooltip => 'チュートリアルを閉じる';

  @override
  String get tutorialContinue => '続ける';

  @override
  String get tutorialDoItForMe => '代わりに実行';

  @override
  String get tutorialFinish => '完了';

  @override
  String get tutorialMinimizeTooltip => '最小化';

  @override
  String get tutorialResetStepTooltip => 'ステップをリセット';

  @override
  String tutorialStepCounter(int current, int total) {
    return 'ステップ $current / $total';
  }

  @override
  String tutorialStepCounterCompact(int current, int total) {
    return 'ステップ $current/$total';
  }

  @override
  String get typeLabel => '種類';

  @override
  String get undoTooltip => '元に戻す';

  @override
  String get unlockTooltip => 'ロック解除';

  @override
  String get unsavedSceneMessage => '作図が変更されています。\n保存しますか？';

  @override
  String get unsavedSceneTitle => '未保存の図面';

  @override
  String get uploadFromFile => 'ファイルから読み込む';

  @override
  String get userGuidesSection => 'ユーザーガイド';

  @override
  String get validateAndLoad => '検証して読み込む';

  @override
  String get toolMeasureCoordX => 'X 座標';

  @override
  String get toolMeasureCoordY => 'Y 座標';

  @override
  String get promptMeasureCoordX => '点を選択して X 座標を取得';

  @override
  String get promptMeasureCoordY => '点を選択して Y 座標を取得';

  @override
  String get toolSumNumbers => '数値の合計';

  @override
  String get promptSumNumbers => 'パラメータパネルで合計する数値を選択';

  @override
  String get promptSumNumbersOne => 'もう 1 つ以上数値を選択してください (1 個選択中)';

  @override
  String promptSumNumbersReady(int count) {
    return 'さらに数値を選択するか、完了をクリック ($count 個選択中)';
  }

  @override
  String get toolFreeNumber => '自由数値';

  @override
  String get toolReorderNumbers => '数値の並べ替え';

  @override
  String get promptFreeNumber => 'パラメータリストの下部にある + をクリックして自由数値を追加';

  @override
  String get promptReorderNumbers => 'パラメータパネルのハンドルをドラッグして数値を並べ替え';

  @override
  String get helpMacros => 'マクロとスクリプト';

  @override
  String get helpMacroLanguage => 'マクロ言語';

  @override
  String get helpMacroFunctions => 'マクロ関数';

  @override
  String get macroHelpTooltip => 'マクロのヘルプ';

  @override
  String get helpRecentChanges => '最近の変更点';

  @override
  String get objectsTitle => 'オブジェクト';

  @override
  String get noObjectsInScene => 'シーンにオブジェクトがありません。';

  @override
  String get unnamedObject => '(名称未設定)';

  @override
  String get hideTooltip => '非表示';

  @override
  String get showTooltip => '表示';

  @override
  String get useForNewObjects => '新規オブジェクトに使用';

  @override
  String get manageMacrosMenuItem => 'マクロの管理...';

  @override
  String get recordMacroTutorialMenuItem => 'マクロ / チュートリアルを記録...';

  @override
  String get switchToRadiansTooltip => 'ラジアンに切り替え';

  @override
  String get switchToDegreesTooltip => '度に切り替え';

  @override
  String limitsDialogTitle(String name) {
    return '範囲: $name';
  }

  @override
  String get minLabel => '最小';

  @override
  String get maxLabel => '最大';

  @override
  String get displayUnitLabel => '表示単位: ';

  @override
  String get unitRad => 'rad';

  @override
  String get unitDeg => 'deg (°)';

  @override
  String get limitsValidationError => '最小値は最大値より小さい有限の数である必要があります。';

  @override
  String get startRecordingBlankTitle => '空のシーンで記録を開始';

  @override
  String get startRecordingUnsavedMessage =>
      '記録は空のキャンバスから始まります。現在の図面には未保存の変更があります。一時退避（記録終了後に復元）、保存、または破棄しますか？';

  @override
  String get startRecordingSavedMessage =>
      '記録は空のキャンバスから始まります。現在の図面を一時退避（記録終了後に復元）または消去しますか？';

  @override
  String get clearAction => '消去';

  @override
  String get stashAction => '退避';

  @override
  String get recordCreateInputsTitle => '記録: 入力を作成';

  @override
  String recordingStepTitle(int step) {
    return '記録中 — ステップ $step';
  }

  @override
  String get cancelRecordingTooltip => '記録をキャンセル';

  @override
  String get recordInputsInstructions =>
      'キャンバス上に開始オブジェクト（点、直線、円、または数値）を作成し、「ステップ開始」をクリックしてください。';

  @override
  String get noInputObjectsYet => '入力オブジェクトはまだありません。';

  @override
  String get recordStepsInstructions =>
      '作図、非表示、名前変更、色の変更を行います。「次のステップ」をクリックして操作を別のチュートリアルステップに分けます。';

  @override
  String previousStepsRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前のステップが $count 件記録されています。',
      one: '前のステップが 1 件記録されています。',
    );
    return '$_temp0';
  }

  @override
  String get noActionsInStepYet => 'このステップにはまだ操作がありません。';

  @override
  String get startStepsButton => 'ステップ開始';

  @override
  String get nextStepButton => '次のステップ';

  @override
  String get finishRecordingTitle => '記録を終了';

  @override
  String get defaultCustomConstructionTitle => 'カスタム作図';

  @override
  String get descriptionOptionalLabel => '説明（任意）';

  @override
  String macroOutputsHeading(int count) {
    return 'マクロ出力 ($count)';
  }

  @override
  String get macroOutputsHelp =>
      '選択したオブジェクトはマクロ実行時に表示され、未選択の中間オブジェクトは非表示になります。';

  @override
  String get noDerivedOutputsMessage => '派生作図オブジェクトがありません（チュートリアルのみとして保存されます）。';

  @override
  String objectHiddenSuffix(String name) {
    return '$name (非表示)';
  }

  @override
  String get keepRecordingButton => '記録を続ける';

  @override
  String get editScriptButton => 'スクリプトを編集';

  @override
  String get objectKindPoint => '点';

  @override
  String get objectKindCircle => '円';

  @override
  String get objectKindNumber => '数値';

  @override
  String get objectKindObject => 'オブジェクト';

  @override
  String get manageMacrosTitle => 'マクロとスクリプトの管理';

  @override
  String get activeMacrosHeading => '有効なマクロ';

  @override
  String get newMacroTooltip => '新規マクロ';

  @override
  String get loadScriptTooltip => 'スクリプトを読み込む...';

  @override
  String get loadedAndCustomHeading => '読み込み済み・カスタム';

  @override
  String get builtInLabel => '組み込み';

  @override
  String get removeMacroTooltip => 'マクロを削除';

  @override
  String get loadEllipsis => '読み込む...';

  @override
  String get saveAsEllipsis => '名前を付けて保存...';

  @override
  String get shareLinkButton => 'リンクを共有';

  @override
  String get recordEllipsis => '記録...';

  @override
  String get editingBuiltInNotice => '組み込みスクリプトを編集するとカスタムコピーが保存されます。';

  @override
  String get runAsTutorialButton => 'チュートリアルとして実行';

  @override
  String get saveToolButton => 'ツールを保存';

  @override
  String get saveAndRunToolButton => '保存してツールを実行';

  @override
  String get defaultCustomScriptTitle => 'カスタムスクリプト';

  @override
  String macroWarningMissing(String names) {
    return '警告: 必要なマクロが読み込まれていません: $names。ここで編集できますが、実行前に必要なマクロを読み込んでください。';
  }

  @override
  String macroErrorMissingForRun(String name, String names) {
    return '「$name」を実行できません: 必要なマクロが読み込まれていません: $names。';
  }

  @override
  String macroSavedStatus(String name) {
    return '「$name」を有効なマクロに保存しました。';
  }

  @override
  String macroRemovedStatus(String name) {
    return '「$name」を有効なマクロから削除しました。';
  }

  @override
  String get macroErrorEmptyScript => 'スクリプトが空です。';

  @override
  String get macroErrorNoTutorialSteps =>
      'チュートリアルとして実行するには、少なくとも 1 つの ## ステップが必要です。';

  @override
  String tutorialErrorMissingForRun(String title, String names) {
    return 'チュートリアル「$title」を実行できません: 必要なマクロが読み込まれていません: $names。';
  }

  @override
  String get macroErrorLoadedEmpty => '読み込んだスクリプトが空です。';

  @override
  String macroStatusLoadedTutorial(String title) {
    return 'チュートリアル「$title」を読み込みました。編集して「チュートリアルとして実行」または「名前を付けて保存...」を使用してください。';
  }

  @override
  String macroStatusLoadedBuiltIn(String name) {
    return '組み込み「$name」を読み込みました。編集して「ツールを保存」または「名前を付けて保存...」を使用してください。';
  }

  @override
  String macroStatusLoadedCustom(String name) {
    return '「$name」を読み込み、有効なマクロに追加しました。';
  }

  @override
  String get macroStatusLoadedWithErrors => '検証エラーを含むスクリプトを読み込みました。';

  @override
  String macroErrorLoadFailed(String error) {
    return '読み込みエラー: $error';
  }

  @override
  String get macroErrorSaveEmpty => '空のスクリプトは保存できません。';

  @override
  String get macroErrorSaveFailed => 'スクリプトの保存に失敗しました。';

  @override
  String macroStatusCopiedUrl(String title) {
    return '「$title」の共有 URL をクリップボードにコピーしました。';
  }

  @override
  String macroStatusCopiedClipboard(String title) {
    return '「$title」をクリップボードにコピーしました。';
  }

  @override
  String macroStatusSavedLocal(String title) {
    return '「$title」をローカルストレージに保存しました。';
  }

  @override
  String macroStatusSavedDrive(String title) {
    return '「$title」を Google ドライブに保存しました。';
  }

  @override
  String macroStatusSavedGeneric(String title) {
    return '「$title」を保存しました。';
  }

  @override
  String macroErrorSaveFailedDetail(String error) {
    return '保存エラー: $error';
  }

  @override
  String get macroErrorShareEmpty => '空のスクリプトは共有できません。';

  @override
  String macroStatusCopiedShareLink(String title) {
    return '「$title」の共有リンクをクリップボードにコピーしました。';
  }

  @override
  String get poincareCanvasLabel => 'ポアンカレ円板 双曲幾何学キャンバス';

  @override
  String poincareCanvasValue(int points, int lines, int circles) {
    return '点 $points 個、直線 $lines 本、円 $circles 個';
  }

  @override
  String get geometryMenu => '幾何学';

  @override
  String get geometryEuclidean => 'ユークリッド';

  @override
  String get geometrySpherical => '球面';

  @override
  String get geometryHyperbolic => '双曲';

  @override
  String geometryActiveLabel(String name) {
    return '$name（使用中）';
  }

  @override
  String get undefinedIntersectionTooltip => '未定義: 現在の幾何学ではオブジェクトが交差しません。';
}
