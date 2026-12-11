import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email'**
  String get invalidEmail;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid Phone Number'**
  String get invalidPhoneNumber;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get ok;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTime;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @recentImages.
  ///
  /// In en, this message translates to:
  /// **'Recent Images'**
  String get recentImages;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @noRecentImages.
  ///
  /// In en, this message translates to:
  /// **'No recent images'**
  String get noRecentImages;

  /// No description provided for @deletedFromRecent.
  ///
  /// In en, this message translates to:
  /// **'Deleted from recent'**
  String get deletedFromRecent;

  /// No description provided for @clearRecentImagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Recent Images?'**
  String get clearRecentImagesTitle;

  /// No description provided for @clearRecentImagesMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all recent images?'**
  String get clearRecentImagesMessage;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @tryAdjustingSearch.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting search terms'**
  String get tryAdjustingSearch;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show here'**
  String get noDataSubtitle;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get selectColor;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom Color'**
  String get customColor;

  /// No description provided for @recentColors.
  ///
  /// In en, this message translates to:
  /// **'Recent Colors'**
  String get recentColors;

  /// No description provided for @invalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid Format'**
  String get invalidFormat;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @setAsFavorite.
  ///
  /// In en, this message translates to:
  /// **'Set as Favorite'**
  String get setAsFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove Favorite'**
  String get removeFavorite;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @selectIcon.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// No description provided for @idioms.
  ///
  /// In en, this message translates to:
  /// **'Idioms'**
  String get idioms;

  /// No description provided for @expressions.
  ///
  /// In en, this message translates to:
  /// **'Expressions'**
  String get expressions;

  /// No description provided for @slang.
  ///
  /// In en, this message translates to:
  /// **'Slang'**
  String get slang;

  /// No description provided for @proverbs.
  ///
  /// In en, this message translates to:
  /// **'Proverbs'**
  String get proverbs;

  /// No description provided for @sayings.
  ///
  /// In en, this message translates to:
  /// **'Sayings'**
  String get sayings;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @noEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'No Entries Yet'**
  String get noEntriesYet;

  /// No description provided for @noEntriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Idioms, expressions, slang, proverbs, and sayings will appear here.'**
  String get noEntriesSubtitle;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No Favorites Yet'**
  String get noFavoritesYet;

  /// No description provided for @noFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save idioms, expressions, and more to find them quickly here.'**
  String get noFavoritesSubtitle;

  /// No description provided for @noFlashcardsYet.
  ///
  /// In en, this message translates to:
  /// **'No Flashcards Yet'**
  String get noFlashcardsYet;

  /// No description provided for @noFlashcardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practice and review with flashcards here.'**
  String get noFlashcardsSubtitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dbSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing your English–Arabic idioms, expressions, slang, proverbs & sayings'**
  String get dbSetupSubtitle;

  /// No description provided for @dbSetupBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'English – Arabic Library'**
  String get dbSetupBadgeLabel;

  /// No description provided for @dbSetupOneTimeNote.
  ///
  /// In en, this message translates to:
  /// **'One-time setup for offline access'**
  String get dbSetupOneTimeNote;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @extract.
  ///
  /// In en, this message translates to:
  /// **'Extract'**
  String get extract;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @dbChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking local database...'**
  String get dbChecking;

  /// No description provided for @dbDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading database...'**
  String get dbDownloading;

  /// No description provided for @dbExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting database...'**
  String get dbExtracting;

  /// No description provided for @dbVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying database...'**
  String get dbVerifying;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @noInternetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again to download the database.'**
  String get noInternetSubtitle;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download Failed'**
  String get downloadFailed;

  /// No description provided for @dbDownloadFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t download the database. Please try again.'**
  String get dbDownloadFailedSubtitle;

  /// No description provided for @extractionFailed.
  ///
  /// In en, this message translates to:
  /// **'Extraction Failed'**
  String get extractionFailed;

  /// No description provided for @dbExtractionFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Could not extract the downloaded archive. Please retry.'**
  String get dbExtractionFailedSubtitle;

  /// No description provided for @databaseVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Database Verification Failed'**
  String get databaseVerificationFailed;

  /// No description provided for @dbVerificationFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The local database appears incomplete or corrupted. Please retry.'**
  String get dbVerificationFailedSubtitle;

  /// No description provided for @setupFailed.
  ///
  /// In en, this message translates to:
  /// **'Setup Failed'**
  String get setupFailed;

  /// No description provided for @dbSetupFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while preparing the database.'**
  String get dbSetupFailedSubtitle;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something Went Wrong'**
  String get somethingWentWrong;

  /// No description provided for @loadErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load content right now. Please try again.'**
  String get loadErrorSubtitle;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @meanings.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get meanings;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get example;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examples;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @entryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry Not Found'**
  String get entryNotFound;

  /// No description provided for @entryNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This entry could not be loaded from the database.'**
  String get entryNotFoundSubtitle;

  /// No description provided for @clearAllFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All Favorites?'**
  String get clearAllFavoritesTitle;

  /// No description provided for @clearAllFavoritesMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove all saved items from your favorites?'**
  String get clearAllFavoritesMessage;

  /// No description provided for @allFavoritesCleared.
  ///
  /// In en, this message translates to:
  /// **'All favorites cleared'**
  String get allFavoritesCleared;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save Image'**
  String get saveImage;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share Image'**
  String get shareImage;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Share Text'**
  String get shareText;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @couldNotSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Could not save image'**
  String get couldNotSaveImage;

  /// No description provided for @failedToShare.
  ///
  /// In en, this message translates to:
  /// **'Failed to share'**
  String get failedToShare;

  /// No description provided for @whatsappUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not available on this device'**
  String get whatsappUnavailable;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn English beyond words'**
  String get homeSubtitle;

  /// No description provided for @dailyPick.
  ///
  /// In en, this message translates to:
  /// **'Daily Pick'**
  String get dailyPick;

  /// No description provided for @quickQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quick Quiz'**
  String get quickQuiz;

  /// No description provided for @quizFirstTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Test yourself with 8 questions in 2 minutes'**
  String get quizFirstTimeSubtitle;

  /// No description provided for @quizOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quiz completed} other{{count} quizzes completed}} • Avg {avg}%'**
  String quizOverviewSubtitle(int count, int avg);

  /// No description provided for @startQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get startQuiz;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View Progress'**
  String get viewProgress;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @quizOverview.
  ///
  /// In en, this message translates to:
  /// **'Quiz Overview'**
  String get quizOverview;

  /// No description provided for @totalQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Total Quizzes'**
  String get totalQuizzes;

  /// No description provided for @averageScore.
  ///
  /// In en, this message translates to:
  /// **'Average Score'**
  String get averageScore;

  /// No description provided for @quizHistory.
  ///
  /// In en, this message translates to:
  /// **'Quiz History'**
  String get quizHistory;

  /// No description provided for @newQuiz.
  ///
  /// In en, this message translates to:
  /// **'New Quiz'**
  String get newQuiz;

  /// No description provided for @scoreOutOf.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total}'**
  String scoreOutOf(int correct, int total);

  /// No description provided for @quizAttemptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{correct} out of {total} in {duration}'**
  String quizAttemptSubtitle(int correct, int total, String duration);

  /// No description provided for @secondsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String secondsCount(int count);

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutesCount(int count);

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @flashcardProgress.
  ///
  /// In en, this message translates to:
  /// **'Flashcard {current} of {total}'**
  String flashcardProgress(int current, int total);

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @submitQuiz.
  ///
  /// In en, this message translates to:
  /// **'Submit Quiz'**
  String get submitQuiz;

  /// No description provided for @quizQuestionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which option matches this definition?'**
  String get quizQuestionPrompt;

  /// No description provided for @yourScore.
  ///
  /// In en, this message translates to:
  /// **'Your Score'**
  String get yourScore;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @leaveQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Quiz?'**
  String get leaveQuizTitle;

  /// No description provided for @leaveQuizMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current quiz progress will be lost.'**
  String get leaveQuizMessage;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @notEnoughItemsForQuiz.
  ///
  /// In en, this message translates to:
  /// **'Not enough items available to start a quiz.'**
  String get notEnoughItemsForQuiz;

  /// No description provided for @noQuizzesYet.
  ///
  /// In en, this message translates to:
  /// **'No Quizzes Completed Yet'**
  String get noQuizzesYet;

  /// No description provided for @noQuizzesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take your first 8-question quiz to track your progress here.'**
  String get noQuizzesSubtitle;

  /// No description provided for @reviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Answers'**
  String get reviewAnswers;

  /// No description provided for @unanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unanswered;

  /// No description provided for @addToFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Add to Flashcards'**
  String get addToFlashcards;

  /// No description provided for @savedToGroup.
  ///
  /// In en, this message translates to:
  /// **'Saved to \"{group}\"'**
  String savedToGroup(String group);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @chooseFlashcardGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose Flashcard Group'**
  String get chooseFlashcardGroup;

  /// No description provided for @movedToGroup.
  ///
  /// In en, this message translates to:
  /// **'Moved to \"{group}\"'**
  String movedToGroup(String group);

  /// No description provided for @removeFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Remove from Group'**
  String get removeFromGroup;

  /// No description provided for @removedFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Removed from group'**
  String get removedFromGroup;

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get createGroup;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get newGroup;

  /// No description provided for @renameGroup.
  ///
  /// In en, this message translates to:
  /// **'Rename Group'**
  String get renameGroup;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Group?'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{group}\" and remove its cards?'**
  String deleteGroupMessage(String group);

  /// No description provided for @clearAllFlashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All Flashcards?'**
  String get clearAllFlashcardsTitle;

  /// No description provided for @clearAllFlashcardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all flashcard groups and their cards?'**
  String get clearAllFlashcardsMessage;

  /// No description provided for @allFlashcardsCleared.
  ///
  /// In en, this message translates to:
  /// **'All flashcards cleared'**
  String get allFlashcardsCleared;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @enterGroupName.
  ///
  /// In en, this message translates to:
  /// **'Enter group name...'**
  String get enterGroupName;

  /// No description provided for @groupAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A group with this name already exists'**
  String get groupAlreadyExists;

  /// No description provided for @groupCreated.
  ///
  /// In en, this message translates to:
  /// **'Group created'**
  String get groupCreated;

  /// No description provided for @groupRenamed.
  ///
  /// In en, this message translates to:
  /// **'Group renamed'**
  String get groupRenamed;

  /// No description provided for @groupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get groupDeleted;

  /// No description provided for @flashcardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 Flashcards} =1{1 Flashcard} other{{count} Flashcards}}'**
  String flashcardsCount(int count);

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @tapCardToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap card to reveal translation & meaning'**
  String get tapCardToFlip;

  /// No description provided for @noOtherGroups.
  ///
  /// In en, this message translates to:
  /// **'No other groups available'**
  String get noOtherGroups;

  /// No description provided for @noGroupCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Cards in This Group'**
  String get noGroupCardsTitle;

  /// No description provided for @noGroupCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add cards from the details page or move them from another group.'**
  String get noGroupCardsSubtitle;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @savedToDownloads.
  ///
  /// In en, this message translates to:
  /// **'Saved to Downloads/Idiomer'**
  String get savedToDownloads;

  /// No description provided for @quizAttemptNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quiz attempt not found'**
  String get quizAttemptNotFound;

  /// No description provided for @takeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take Quiz'**
  String get takeQuiz;

  /// No description provided for @showCards.
  ///
  /// In en, this message translates to:
  /// **'Show Cards'**
  String get showCards;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loadingContent.
  ///
  /// In en, this message translates to:
  /// **'Loading content...'**
  String get loadingContent;

  /// No description provided for @loadingDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading details...'**
  String get loadingDetails;

  /// No description provided for @loadingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Loading favorites...'**
  String get loadingFavorites;

  /// No description provided for @loadingFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Loading flashcards...'**
  String get loadingFlashcards;

  /// No description provided for @preparingQuiz.
  ///
  /// In en, this message translates to:
  /// **'Preparing quiz...'**
  String get preparingQuiz;

  /// No description provided for @loadingQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Loading quizzes...'**
  String get loadingQuizzes;

  /// No description provided for @loadingReview.
  ///
  /// In en, this message translates to:
  /// **'Loading review...'**
  String get loadingReview;

  /// No description provided for @contentAndBehavior.
  ///
  /// In en, this message translates to:
  /// **'Content & Behavior'**
  String get contentAndBehavior;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show Translation'**
  String get showTranslation;

  /// No description provided for @showTranslationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display Arabic translations across idioms, phrases, and examples'**
  String get showTranslationSubtitle;

  /// No description provided for @whenTappingAnItem.
  ///
  /// In en, this message translates to:
  /// **'When Tapping an Item'**
  String get whenTappingAnItem;

  /// No description provided for @shareSheet.
  ///
  /// In en, this message translates to:
  /// **'Share Sheet'**
  String get shareSheet;

  /// No description provided for @defaultTab.
  ///
  /// In en, this message translates to:
  /// **'Default Tab'**
  String get defaultTab;

  /// No description provided for @textToSpeech.
  ///
  /// In en, this message translates to:
  /// **'Text-to-Speech'**
  String get textToSpeech;

  /// No description provided for @accent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get accent;

  /// No description provided for @us.
  ///
  /// In en, this message translates to:
  /// **'US'**
  String get us;

  /// No description provided for @uk.
  ///
  /// In en, this message translates to:
  /// **'UK'**
  String get uk;

  /// No description provided for @au.
  ///
  /// In en, this message translates to:
  /// **'AU'**
  String get au;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// No description provided for @defaultOption.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultOption;

  /// No description provided for @ttsNoVoicesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No installed English speakers found on this engine'**
  String get ttsNoVoicesAvailable;

  /// No description provided for @speechSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speech Speed'**
  String get speechSpeed;

  /// No description provided for @voiceSample.
  ///
  /// In en, this message translates to:
  /// **'Voice Sample'**
  String get voiceSample;

  /// No description provided for @ttsSampleSentence.
  ///
  /// In en, this message translates to:
  /// **'Break the ice and speak English with confidence.'**
  String get ttsSampleSentence;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @deviceTtsSettings.
  ///
  /// In en, this message translates to:
  /// **'Device TTS Settings'**
  String get deviceTtsSettings;

  /// No description provided for @deviceTtsSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage installed voices and speech engines'**
  String get deviceTtsSettingsSubtitle;

  /// No description provided for @deviceTtsSettingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open device TTS settings'**
  String get deviceTtsSettingsUnavailable;

  /// No description provided for @sharedViaIdiomerApp.
  ///
  /// In en, this message translates to:
  /// **'Shared via Idiomer app'**
  String get sharedViaIdiomerApp;

  /// No description provided for @learningReminder.
  ///
  /// In en, this message translates to:
  /// **'Learning Reminder'**
  String get learningReminder;

  /// No description provided for @notificationsAndReminders.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Reminders'**
  String get notificationsAndReminders;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @enableReminder.
  ///
  /// In en, this message translates to:
  /// **'Enable Reminder'**
  String get enableReminder;

  /// No description provided for @enableReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive learning notifications on your schedule'**
  String get enableReminderSubtitle;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @reminderFiltersRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one filter (Required)'**
  String get reminderFiltersRequiredHint;

  /// No description provided for @reminderFiltersRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please choose at least one filter for your reminder notifications'**
  String get reminderFiltersRequiredError;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @timesPerDay.
  ///
  /// In en, this message translates to:
  /// **'Times per Day'**
  String get timesPerDay;

  /// No description provided for @timesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Times per Week'**
  String get timesPerWeek;

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// No description provided for @twice.
  ///
  /// In en, this message translates to:
  /// **'Twice'**
  String get twice;

  /// No description provided for @threeTimes.
  ///
  /// In en, this message translates to:
  /// **'3 Times'**
  String get threeTimes;

  /// No description provided for @selectWeekdaysCount.
  ///
  /// In en, this message translates to:
  /// **'Select {count, plural, =1{1 day} other{{count} days}} ({selected}/{count})'**
  String selectWeekdaysCount(int count, int selected);

  /// No description provided for @reminderWeekdaysRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please select {count, plural, =1{1 day} other{{count} days}} for your weekly schedule'**
  String reminderWeekdaysRequiredError(int count);

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @firstReminder.
  ///
  /// In en, this message translates to:
  /// **'First Reminder'**
  String get firstReminder;

  /// No description provided for @secondReminder.
  ///
  /// In en, this message translates to:
  /// **'Second Reminder'**
  String get secondReminder;

  /// No description provided for @reminderDuplicateTimesError.
  ///
  /// In en, this message translates to:
  /// **'Please choose two different times for daily reminders'**
  String get reminderDuplicateTimesError;

  /// No description provided for @scheduleSummary.
  ///
  /// In en, this message translates to:
  /// **'Schedule Summary'**
  String get scheduleSummary;

  /// No description provided for @saveReminder.
  ///
  /// In en, this message translates to:
  /// **'Save Reminder'**
  String get saveReminder;

  /// No description provided for @reminderScheduled.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled'**
  String get reminderScheduled;

  /// No description provided for @reminderTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder turned off'**
  String get reminderTurnedOff;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is required to schedule reminders'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderNoMatchingItems.
  ///
  /// In en, this message translates to:
  /// **'No items found matching the selected filters'**
  String get reminderNoMatchingItems;

  /// No description provided for @learningReminders.
  ///
  /// In en, this message translates to:
  /// **'Learning Reminders'**
  String get learningReminders;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Scheduled English–Arabic learning reminders'**
  String get reminderChannelDescription;

  /// No description provided for @reminderDisabledSummary.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders and choose your filters to get started'**
  String get reminderDisabledSummary;

  /// No description provided for @reminderDailySummary.
  ///
  /// In en, this message translates to:
  /// **'{countLabel} • {times} • {category}'**
  String reminderDailySummary(String countLabel, String times, String category);

  /// No description provided for @reminderWeeklySummary.
  ///
  /// In en, this message translates to:
  /// **'{days} at {time} • {category}'**
  String reminderWeeklySummary(String days, String time, String category);

  /// No description provided for @autoplayFlashcardAudio.
  ///
  /// In en, this message translates to:
  /// **'Autoplay Flashcard Audio'**
  String get autoplayFlashcardAudio;

  /// No description provided for @autoplayFlashcardAudioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically pronounce the front text on unflipped flashcards'**
  String get autoplayFlashcardAudioSubtitle;

  /// No description provided for @fillWithCards.
  ///
  /// In en, this message translates to:
  /// **'Fill with {count} cards'**
  String fillWithCards(int count);

  /// No description provided for @fillWithCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add random cards matching your selected filters'**
  String get fillWithCardsSubtitle;

  /// No description provided for @deleteQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Quiz?'**
  String get deleteQuizTitle;

  /// No description provided for @deleteQuizMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this quiz from your history?'**
  String get deleteQuizMessage;

  /// No description provided for @quizDeleted.
  ///
  /// In en, this message translates to:
  /// **'Quiz deleted'**
  String get quizDeleted;

  /// No description provided for @clearQuizHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Quiz History?'**
  String get clearQuizHistoryTitle;

  /// No description provided for @clearQuizHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all completed quizzes and reset your stats?'**
  String get clearQuizHistoryMessage;

  /// No description provided for @quizHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'Quiz history cleared'**
  String get quizHistoryCleared;

  /// No description provided for @repeatedCount.
  ///
  /// In en, this message translates to:
  /// **'Repeated {count, plural, =1{1 time} other{{count} times}}'**
  String repeatedCount(int count);

  /// No description provided for @attempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get attempts;

  /// No description provided for @attemptNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Attempt #{number}'**
  String attemptNumberLabel(int number);

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortAZ.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get sortAZ;

  /// No description provided for @sortZA.
  ///
  /// In en, this message translates to:
  /// **'Z–A'**
  String get sortZA;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get mostPopular;

  /// No description provided for @leastPopular.
  ///
  /// In en, this message translates to:
  /// **'Least popular'**
  String get leastPopular;

  /// No description provided for @usUk.
  ///
  /// In en, this message translates to:
  /// **'US-UK'**
  String get usUk;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @alsoPhrasedAs.
  ///
  /// In en, this message translates to:
  /// **'Also phrased as'**
  String get alsoPhrasedAs;

  /// No description provided for @chooseQuizSections.
  ///
  /// In en, this message translates to:
  /// **'Choose Quiz Sections'**
  String get chooseQuizSections;

  /// No description provided for @customQuiz.
  ///
  /// In en, this message translates to:
  /// **'Custom Quiz'**
  String get customQuiz;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Idiomer'**
  String get appName;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutIdiomer.
  ///
  /// In en, this message translates to:
  /// **'About Idiomer'**
  String get aboutIdiomer;

  /// No description provided for @aboutIdiomerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App info, source code, privacy & licenses'**
  String get aboutIdiomerSubtitle;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get sourceCode;

  /// No description provided for @contributeOnGitHub.
  ///
  /// In en, this message translates to:
  /// **'Contribute on GitHub'**
  String get contributeOnGitHub;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read how your data and privacy are protected'**
  String get privacyPolicySubtitle;

  /// No description provided for @contactAndFeedback.
  ///
  /// In en, this message translates to:
  /// **'Contact & Feedback'**
  String get contactAndFeedback;

  /// No description provided for @contactAndFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback, suggestions, or report issues'**
  String get contactAndFeedbackSubtitle;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @openSourceLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View third-party packages and their licenses'**
  String get openSourceLicensesSubtitle;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open link.'**
  String get couldNotOpenLink;

  /// No description provided for @couldNotOpenEmail.
  ///
  /// In en, this message translates to:
  /// **'No email app found.'**
  String get couldNotOpenEmail;

  /// No description provided for @contactFeedbackNotice.
  ///
  /// In en, this message translates to:
  /// **'This message will be sent through your email app to our support team.'**
  String get contactFeedbackNotice;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackMessage;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Write your feedback or message here...'**
  String get feedbackHint;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @licensesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 license} other{{count} licenses}}'**
  String licensesCount(int count);

  /// No description provided for @noLicensesFound.
  ///
  /// In en, this message translates to:
  /// **'No Licenses Found'**
  String get noLicensesFound;

  /// No description provided for @noLicensesFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'There are no open-source licenses to display'**
  String get noLicensesFoundSubtitle;

  /// No description provided for @failedToLoadLicenses.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load licenses.'**
  String get failedToLoadLicenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
