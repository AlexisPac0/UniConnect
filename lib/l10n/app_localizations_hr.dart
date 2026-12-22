// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appTitle => 'UniConnect';

  @override
  String get commonCancel => 'Odustani';

  @override
  String get commonRetry => 'Pokušaj ponovno';

  @override
  String get commonLoading => 'Učitavanje';

  @override
  String get commonComingSoonTitle => 'Uskoro';

  @override
  String get commonComingSoonMessage => 'Ovaj zaslon još nije dostupan.';

  @override
  String get commonPageNotFound => 'Stranica nije pronađena';

  @override
  String get commonDone => 'Gotovo';

  @override
  String get errorTitle => 'Nešto je pošlo po zlu';

  @override
  String get errorNetwork => 'Provjerite internetsku vezu i pokušajte ponovno.';

  @override
  String get errorNotFound => 'Traženi sadržaj nije pronađen.';

  @override
  String get errorPermission => 'Nemate dopuštenje za ovu radnju.';

  @override
  String get errorUnexpected => 'Nešto je pošlo po zlu. Pokušajte ponovno.';

  @override
  String get errorSignedOut => 'Ponovno se prijavite.';

  @override
  String get loginSubtitle => 'Prijavite se za nastavak';

  @override
  String get loginEmailLabel => 'E-pošta';

  @override
  String get loginPasswordLabel => 'Lozinka';

  @override
  String get loginShowPassword => 'Prikaži lozinku';

  @override
  String get loginHidePassword => 'Sakrij lozinku';

  @override
  String get loginSubmit => 'Prijava';

  @override
  String get loginForgotPassword => 'Zaboravljena lozinka?';

  @override
  String get passwordResetTitle => 'Ponovno postavljanje lozinke';

  @override
  String get passwordResetMessage =>
      'Unesite adresu e-pošte i poslat ćemo vam poveznicu za odabir nove lozinke.';

  @override
  String get passwordResetSend => 'Pošalji poveznicu';

  @override
  String get passwordResetSentTitle => 'Provjerite pretinac e-pošte';

  @override
  String passwordResetSentMessage(String email) {
    return 'Ako postoji račun za $email, primit ćete e-poruku s poveznicom za ponovno postavljanje lozinke.';
  }

  @override
  String get passwordResetBackToSignIn => 'Natrag na prijavu';

  @override
  String get authErrorInvalidCredentials =>
      'Neispravna adresa e-pošte ili lozinka.';

  @override
  String get authErrorMissingCredentials => 'Unesite adresu e-pošte i lozinku.';

  @override
  String get authErrorUserDisabled =>
      'Ovaj je račun onemogućen. Obratite se administratoru.';

  @override
  String get authErrorTooManyAttempts =>
      'Previše pokušaja. Pričekajte trenutak i pokušajte ponovno.';

  @override
  String get authErrorSignIn => 'Prijava nije uspjela. Pokušajte ponovno.';

  @override
  String get authErrorSignOut => 'Odjava nije uspjela. Pokušajte ponovno.';

  @override
  String get authErrorMissingEmail => 'Unesite adresu e-pošte.';

  @override
  String get authErrorInvalidEmail => 'Unesite valjanu adresu e-pošte.';

  @override
  String get authErrorPasswordReset =>
      'Slanje e-poruke za ponovno postavljanje lozinke nije uspjelo. Pokušajte ponovno.';

  @override
  String get logoutAction => 'Odjava';

  @override
  String get logoutDialogTitle => 'Odjaviti se?';

  @override
  String get logoutDialogMessage =>
      'Za korištenje aplikacije UniConnect morat ćete se ponovno prijaviti.';

  @override
  String get profileErrorNotFound =>
      'Vaš korisnički profil nije pronađen. Obratite se administratoru.';

  @override
  String get profileErrorInvalidRole =>
      'Vaš račun ima neispravnu ulogu. Obratite se administratoru.';

  @override
  String get profileErrorLoad =>
      'Učitavanje profila nije uspjelo. Pokušajte ponovno.';

  @override
  String get homeWelcome => 'Dobro došli u UniConnect';

  @override
  String homeRoleSpace(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'student': 'Studentski prostor',
      'professor': 'Profesorski prostor',
      'admin': 'Administratorski prostor',
      'other': 'Vaš prostor',
    });
    return '$_temp0';
  }

  @override
  String get homeErrorLoad =>
      'Učitavanje početnog zaslona nije uspjelo. Pokušajte ponovno.';

  @override
  String get homeItemStudentTimetableTitle => 'Vaš raspored';

  @override
  String get homeItemStudentTimetableDescription =>
      'Pregledajte ovotjedna predavanja i primajte obavijesti o promjenama.';

  @override
  String get homeItemStudentCheckInTitle => 'Evidencija dolaska';

  @override
  String get homeItemStudentCheckInDescription =>
      'Skenirajte QR kôd prikazan u predavaonici kako biste potvrdili dolazak.';

  @override
  String get homeItemStudentAttendanceTitle => 'Moja prisutnost';

  @override
  String get homeItemStudentAttendanceDescription =>
      'Pratite postotak prisutnosti na svakom kolegiju.';

  @override
  String get homeItemProfessorTimetableTitle => 'Vaš raspored nastave';

  @override
  String get homeItemProfessorTimetableDescription =>
      'Pregledajte nadolazeća predavanja i ažurirajte termine.';

  @override
  String get homeItemProfessorScheduleLectureTitle => 'Zakaži predavanje';

  @override
  String get homeItemProfessorScheduleLectureDescription =>
      'Dodajte predavanje jednog od svojih kolegija u raspored.';

  @override
  String get homeItemProfessorSessionTitle => 'Pokreni evidenciju prisutnosti';

  @override
  String get homeItemProfessorSessionDescription =>
      'Prikažite QR kôd kako bi studenti mogli evidentirati dolazak.';

  @override
  String get homeItemProfessorDashboardTitle => 'Prisutnost';

  @override
  String get homeItemProfessorDashboardDescription =>
      'Pregledajte statistiku prisutnosti na svojim kolegijima.';

  @override
  String get homeItemAdminCoursesTitle => 'Kolegiji';

  @override
  String get homeItemAdminCoursesDescription =>
      'Dodajte kolegije i dodijelite im profesore i studente.';

  @override
  String get homeItemAdminTimetableTitle => 'Raspored';

  @override
  String get homeItemAdminTimetableDescription =>
      'Upravljajte predavanjima i rasporedom nastave na sveučilištu.';

  @override
  String get homeItemAdminAttendanceTitle => 'Pregled prisutnosti';

  @override
  String get homeItemAdminAttendanceDescription =>
      'Pratite prisutnost na svim kolegijima.';

  @override
  String get timetableTitle => 'Raspored';

  @override
  String get timetableToday => 'Danas';

  @override
  String timetableTodayLabel(String date) {
    return 'Danas · $date';
  }

  @override
  String get timetableDay => 'Dan';

  @override
  String get timetableWeek => 'Tjedan';

  @override
  String get timetablePreviousDay => 'Prethodni dan';

  @override
  String get timetableNextDay => 'Sljedeći dan';

  @override
  String get timetablePreviousWeek => 'Prethodni tjedan';

  @override
  String get timetableNextWeek => 'Sljedeći tjedan';

  @override
  String get timetableChangeView => 'Promijeni prikaz';

  @override
  String get timetableEmptyDay => 'Nema predavanja ovaj dan';

  @override
  String get timetableEmptyWeek => 'Nema predavanja ovaj tjedan';

  @override
  String get timetableEmptyMessage =>
      'Ovdje će se prikazati predavanja kolegija na koje ste upisani.';

  @override
  String timetableOffline(String date) {
    return 'Izvan mreže – raspored od $date. Možda nije ažuran.';
  }

  @override
  String get timetableOfflineUnknownDate =>
      'Izvan mreže – raspored možda nije ažuran.';

  @override
  String get timetableErrorLoad =>
      'Učitavanje rasporeda nije uspjelo. Pokušajte ponovno.';

  @override
  String get lectureStatusScheduled => 'Zakazano';

  @override
  String get lectureStatusMoved => 'Premješteno';

  @override
  String get lectureStatusCancelled => 'Otkazano';

  @override
  String get lectureDetailsTitle => 'Predavanje';

  @override
  String get lectureNotFoundTitle => 'Predavanje nije pronađeno';

  @override
  String get lectureErrorNotFound =>
      'Predavanje nije pronađeno. Možda je uklonjeno ili nije dio vaših kolegija.';

  @override
  String get lectureErrorLoad =>
      'Učitavanje predavanja nije uspjelo. Pokušajte ponovno.';

  @override
  String get lectureCancelledTitle => 'Ovo je predavanje otkazano';

  @override
  String get lectureCancelledNoReason => 'Razlog nije naveden.';

  @override
  String get lectureMovedTitle => 'Ovo je predavanje premješteno';

  @override
  String lectureMovedPrevious(String date) {
    return 'Prije: $date';
  }

  @override
  String lectureMovedPreviousTimeAndRoom(String time, String room) {
    return '$time · $room';
  }

  @override
  String get lectureMovedUnknown =>
      'Prethodno vrijeme i predavaonica nisu poznati.';

  @override
  String get lectureDateLabel => 'Datum';

  @override
  String get lectureTimeLabel => 'Vrijeme';

  @override
  String get lectureRoomLabel => 'Predavaonica';

  @override
  String get lectureProfessorLabel => 'Profesor';

  @override
  String get scheduleLectureTitle => 'Zakaži predavanje';

  @override
  String get scheduleLectureNoCoursesTitle => 'Nema kolegija za zakazivanje';

  @override
  String get scheduleLectureNoCoursesMessage =>
      'Još ne predajete nijedan kolegij. Zamolite administratora da vas doda kao profesora na kolegij.';

  @override
  String get scheduleLectureCourseLabel => 'Kolegij';

  @override
  String get scheduleLectureCourseRequired => 'Odaberite kolegij.';

  @override
  String get scheduleLectureTitleLabel => 'Naslov (neobavezno)';

  @override
  String get scheduleLectureTitleHint => 'npr. Uvod u Flutter';

  @override
  String get scheduleLectureRoomHint => 'npr. Predavaonica A1';

  @override
  String get scheduleLectureRoomRequired => 'Unesite predavaonicu.';

  @override
  String get scheduleLectureStartsAt => 'Početak';

  @override
  String get scheduleLectureEndsAt => 'Završetak';

  @override
  String get scheduleLectureSubmit => 'Zakaži predavanje';

  @override
  String get scheduleLectureSuccessTitle => 'Predavanje je zakazano';

  @override
  String get scheduleLectureSuccessMessage =>
      'Studenti upisani na ovaj kolegij vidjet će ga u svojem rasporedu.';

  @override
  String get scheduleLectureAnother => 'Zakaži još jedno predavanje';

  @override
  String get scheduleLectureErrorEndBeforeStart =>
      'Predavanje mora završiti nakon početka.';

  @override
  String get scheduleLectureErrorNotProfessor =>
      'Predavanja možete zakazati samo za kolegije koje predajete.';

  @override
  String get scheduleLectureErrorLoadCourses =>
      'Učitavanje vaših kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get scheduleLectureErrorSchedule =>
      'Zakazivanje predavanja nije uspjelo. Pokušajte ponovno.';

  @override
  String get attendanceSessionTitle => 'Evidencija prisutnosti';

  @override
  String get attendanceScanTitle => 'Skeniraj QR kôd';

  @override
  String get attendanceDashboardTitle => 'Statistika prisutnosti';

  @override
  String get myAttendanceTitle => 'Moja prisutnost';

  @override
  String get coursesTitle => 'Kolegiji';

  @override
  String get coursesAdd => 'Dodaj kolegij';

  @override
  String get coursesEmptyTitle => 'Još nema kolegija';

  @override
  String get coursesEmptyMessage => 'Dodajte prvi kolegij u katalog.';

  @override
  String coursesTileSubtitle(String code, String semester) {
    return '$code · $semester';
  }

  @override
  String coursesEditTooltip(String code) {
    return 'Uredi $code';
  }

  @override
  String coursesDeleteTooltip(String code) {
    return 'Izbriši $code';
  }

  @override
  String coursesManageTeachersTooltip(String code) {
    return 'Upravljaj nastavnicima kolegija $code';
  }

  @override
  String coursesManageStudentsTooltip(String code) {
    return 'Upravljaj studentima kolegija $code';
  }

  @override
  String courseMembersTitle(String courseId) {
    return 'Članovi kolegija $courseId';
  }

  @override
  String get coursesDeleteDialogTitle => 'Izbrisati kolegij?';

  @override
  String coursesDeleteDialogMessage(String name, String code) {
    return 'Kolegij $name ($code) i svi upisi na njega bit će trajno izbrisani.';
  }

  @override
  String get coursesDeleteConfirm => 'Izbriši';

  @override
  String coursesDeleted(String code) {
    return 'Kolegij $code je izbrisan.';
  }

  @override
  String get coursesErrorLoad =>
      'Učitavanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorCreate =>
      'Dodavanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorSave =>
      'Spremanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorDelete =>
      'Brisanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorNotFound =>
      'Ovaj kolegij više ne postoji. Osvježite popis.';

  @override
  String get coursesErrorInvalid =>
      'Kolegij mora imati naziv, šifru i semestar.';

  @override
  String get coursesErrorCodeTaken => 'Kolegij s tom šifrom već postoji.';

  @override
  String courseTeachersTitle(String code) {
    return 'Nastavnici · $code';
  }

  @override
  String get courseTeachersSearch => 'Pretraži nastavnike po imenu ili e-pošti';

  @override
  String get courseTeachersEmptyTitle => 'Nema nastavnika';

  @override
  String get courseTeachersEmptyMessage =>
      'Nema profesorskih računa za dodjelu.';

  @override
  String get courseTeachersErrorLoad =>
      'Učitavanje profesora nije uspjelo. Pokušajte ponovno.';

  @override
  String get courseTeachersErrorUpdate =>
      'Ažuriranje nastavnika kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String courseStudentsTitle(String code) {
    return 'Studenti · $code';
  }

  @override
  String get courseStudentsSearch => 'Pretraži studente po imenu ili e-pošti';

  @override
  String get courseStudentsEmptyTitle => 'Nema studenata';

  @override
  String get courseStudentsEmptyMessage => 'Nema studentskih računa za upis.';

  @override
  String get courseStudentsErrorLoad =>
      'Učitavanje studenata nije uspjelo. Pokušajte ponovno.';

  @override
  String get courseStudentsErrorUpdate =>
      'Ažuriranje upisa na kolegij nije uspjelo. Pokušajte ponovno.';

  @override
  String get courseMembersNoMatchTitle => 'Nema rezultata';

  @override
  String get courseMembersNoMatchMessage =>
      'Pokušajte s drugim imenom ili e-poštom.';

  @override
  String get courseFormNewTitle => 'Novi kolegij';

  @override
  String get courseFormEditTitle => 'Uredi kolegij';

  @override
  String get courseFormNameLabel => 'Naziv';

  @override
  String get courseFormNameHint => 'Razvoj mobilnih aplikacija';

  @override
  String get courseFormCodeLabel => 'Šifra';

  @override
  String get courseFormCodeHint => 'CS302';

  @override
  String get courseFormSemesterLabel => 'Semestar';

  @override
  String courseFormSemesterCurrent(String semester) {
    return '$semester (trenutni)';
  }

  @override
  String get courseFormRequired => 'Obavezno polje';

  @override
  String get courseFormCreate => 'Dodaj';

  @override
  String get courseFormSave => 'Spremi';

  @override
  String semesterFall(String startYear, String endYear) {
    return 'Zimski semestar $startYear./$endYear.';
  }

  @override
  String semesterSpring(String startYear, String endYear) {
    return 'Ljetni semestar $startYear./$endYear.';
  }

  @override
  String get settingsTitle => 'Postavke';

  @override
  String get settingsLanguageTitle => 'Jezik';

  @override
  String get settingsLanguageSystem => 'Zadano u sustavu';

  @override
  String get settingsLanguageSystemSubtitle => 'Prati jezik vašeg uređaja';

  @override
  String get languageNameCroatian => 'Hrvatski';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get attendanceSessionChooseLecture =>
      'Odaberite predavanje za koje vodite evidenciju prisutnosti.';

  @override
  String get attendanceSessionNoLectureTitle => 'Danas nema predavanja';

  @override
  String get attendanceSessionNoLectureMessage =>
      'Prisutnost možete evidentirati za predavanja koja danas održavate.';

  @override
  String get attendanceSessionOpenTitle => 'Evidencija je otvorena';

  @override
  String attendanceSessionOpenedAt(String time) {
    return 'Otvoreno u $time';
  }

  @override
  String attendanceQrCountdown(int seconds) {
    return 'Novi kod za $seconds s';
  }

  @override
  String get attendanceQrError =>
      'Nije moguće učitati QR kod. Pokušajte ponovno.';

  @override
  String get attendanceSessionOpenHint =>
      'Studenti mogu evidentirati dolazak dok ne zatvorite evidenciju.';

  @override
  String get attendanceSessionClose => 'Zatvori evidenciju';

  @override
  String get attendanceSessionCloseConfirmTitle => 'Zatvoriti evidenciju?';

  @override
  String get attendanceSessionCloseConfirmMessage =>
      'Studenti više neće moći evidentirati dolazak.';

  @override
  String get attendanceSessionCloseConfirm => 'Zatvori';

  @override
  String get attendanceSessionClosedTitle => 'Evidencija je zatvorena';

  @override
  String get attendanceSessionBackToLectures => 'Natrag na moja predavanja';

  @override
  String get attendanceSessionErrorLoad =>
      'Nije moguće učitati vaša predavanja. Pokušajte ponovno.';

  @override
  String get attendanceSessionErrorOpen =>
      'Nije moguće otvoriti evidenciju. Pokušajte ponovno.';

  @override
  String get attendanceSessionErrorClose =>
      'Nije moguće zatvoriti evidenciju. Pokušajte ponovno.';

  @override
  String get attendanceSessionErrorNotProfessor =>
      'Prisutnost možete evidentirati samo za svoja predavanja.';

  @override
  String get attendanceSessionErrorCancelled => 'Ovo predavanje je otkazano.';

  @override
  String get checkInLocationExplanationTitle => 'Potrebna je vaša lokacija';

  @override
  String get checkInLocationExplanationMessage =>
      'Kako bi potvrdio vašu prisutnost, UniConnect provjerava jeste li na fakultetu. Lokacija se čita samo tijekom evidentiranja dolaska, nikada u pozadini. Na sljedećem zaslonu dopustite preciznu lokaciju.';

  @override
  String get checkInLocationContinue => 'Nastavi';

  @override
  String get checkInLocationRefusedTitle => 'Evidentiranje nije moguće';

  @override
  String get checkInLocationOpenAppSettings => 'Otvori postavke aplikacije';

  @override
  String get checkInLocationOpenDeviceSettings => 'Uključi lokaciju';

  @override
  String get checkInLocationErrorDenied =>
      'Bez vaše lokacije UniConnect ne može potvrditi da ste na fakultetu. Pokušajte ponovno i dopustite pristup lokaciji.';

  @override
  String get checkInLocationErrorBlocked =>
      'Pristup lokaciji blokiran je za UniConnect. Dopustite ga u postavkama aplikacije pa pokušajte ponovno.';

  @override
  String get checkInLocationErrorApproximate =>
      'Približna lokacija nije dovoljna za potvrdu da ste na fakultetu. Dopustite preciznu lokaciju pa pokušajte ponovno.';

  @override
  String get checkInLocationErrorDisabled =>
      'Lokacija je isključena na vašem uređaju. Uključite je pa pokušajte ponovno.';

  @override
  String get checkInLocationErrorUnavailable =>
      'Vaš položaj nije pronađen. Približite se prozoru ili izađite van pa pokušajte ponovno.';

  @override
  String checkInLocationErrorInaccurate(String accuracy, String radius) {
    return 'Vaš položaj nije dovoljno precizan: odstupanje je oko $accuracy, više od dopuštenog polumjera od $radius. Približite se prozoru ili izađite van pa pokušajte ponovno.';
  }

  @override
  String get checkInLocationErrorAccuracyUnknown =>
      'Preciznost vašeg položaja nije poznata pa ga nije moguće provjeriti. Pokušajte ponovno.';

  @override
  String checkInLocationErrorOutside(String distance, String radius) {
    return 'Nalazite se izvan područja fakulteta: oko $distance od središta, a dopušteni polumjer je $radius. Vaša prisutnost nije evidentirana.';
  }
}
