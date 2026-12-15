/// One entry per screen in the prototype (32 in total).
///
/// `built: true` means the screen is really implemented. Everything else
/// shows a placeholder until we build it.
class ScreenInfo {
  const ScreenInfo(this.path, this.title, this.group, {this.built = false});

  final String path;
  final String title;
  final String group;
  final bool built;
}

const _start = 'Start and permissions';
const _routes = 'Routes';
const _account = 'Account';
const _reports = 'Reports and special states';

const List<ScreenInfo> appScreens = [
  // Start and permissions (9)
  ScreenInfo('/splash', '01 Splash', _start, built: true),
  ScreenInfo('/welcome', '02 Welcome', _start, built: true),
  ScreenInfo('/sign-up', '03 Sign up', _start, built: true),
  ScreenInfo('/log-in', '04 Log in', _start, built: true),
  ScreenInfo('/forgot-password', '05 Forgot password', _start, built: true),
  ScreenInfo('/consent', '06 Privacy consent', _start, built: true),
  ScreenInfo('/permission-location', '07 Allow location', _start),
  ScreenInfo('/permission-notifications', '08 Allow notifications', _start),
  ScreenInfo('/permission-camera', '09 Allow camera', _start),

  // Routes (10)
  ScreenInfo('/home', '10 Home', _routes, built: true),
  ScreenInfo('/routes', '11 Route list and filters', _routes, built: true),
  ScreenInfo('/route-detail', '12 Route details', _routes, built: true),
  ScreenInfo('/draw', '13 Draw a route', _routes, built: true),
  ScreenInfo('/route-form', '14 Add route details', _routes, built: true),
  ScreenInfo('/search', '15 Where to?', _routes, built: true),
  ScreenInfo('/results', '16 Search results', _routes, built: true),
  ScreenInfo('/favorites', '17 Saved routes', _routes, built: true),
  ScreenInfo('/report-route', '18 Verify or suggest edit', _routes, built: true),
  ScreenInfo('/moderation', '19 Moderation', _routes, built: true),

  // Account (6)
  ScreenInfo('/profile', '20 Profile', _account, built: true),
  ScreenInfo('/edit-profile', '21 Edit profile', _account, built: true),
  ScreenInfo('/notifications', '22 Notifications', _account, built: true),
  ScreenInfo('/settings', '23 Settings', _account, built: true),
  ScreenInfo('/privacy-data', '24 Privacy and your data', _account, built: true),
  ScreenInfo('/delete-account', '25 Delete account', _account, built: true),

  // Reports and special states (7)
  ScreenInfo('/report-problem', '26 Report a problem', _reports, built: true),
  ScreenInfo('/my-reports', '27 My reports', _reports, built: true),
  ScreenInfo('/feedback', '28 Send feedback', _reports, built: true),
  ScreenInfo('/empty-routes', '29 Empty: no routes yet', _reports, built: true),
  ScreenInfo('/empty-results', '30 Empty: no results', _reports, built: true),
  ScreenInfo('/loading', '31 Loading skeleton', _reports, built: true),
  ScreenInfo('/offline', '32 No internet', _reports, built: true),
];
