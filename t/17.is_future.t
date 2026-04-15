use Test::More tests => 13;

BEGIN {
    chdir 't';
    unshift @INC, qw(lib ../lib);
    use_ok('Locale::Maketext::Utils');
    use_ok('MyTestLocale');
}

use DateTime;

my $lh = MyTestLocale->get_handle('en');

# --- Basic future/past with epoch ---

my $future_epoch = time() + 86400;    # tomorrow
my $past_epoch   = time() - 86400;    # yesterday

is( $lh->is_future( $future_epoch, 'will happen', 'happened' ), 'will happen', 'epoch in the future returns future string' );
is( $lh->is_future( $past_epoch,   'will happen', 'happened' ), 'happened',    'epoch in the past returns past string' );

# --- Basic future/past with DateTime object ---

my $dt_future = DateTime->from_epoch( epoch => $future_epoch );
my $dt_past   = DateTime->from_epoch( epoch => $past_epoch );

is( $lh->is_future( $dt_future, 'will happen', 'happened' ), 'will happen', 'DateTime in the future returns future string' );
is( $lh->is_future( $dt_past,   'will happen', 'happened' ), 'happened',    'DateTime in the past returns past string' );

# --- current_type 'hour' (default) ---

my $now_epoch = time();
is( $lh->is_future( $now_epoch, 'future', 'past', 'now' ), 'now', 'current hour returns current string (default type)' );
is( $lh->is_future( $now_epoch, 'future', 'past', 'now', 'hour' ), 'now', 'current hour returns current string (explicit hour)' );

# --- current_type 'day' ---

is( $lh->is_future( $now_epoch, 'future', 'past', 'today', 'day' ), 'today', 'current day returns current string' );
is( $lh->is_future( $past_epoch, 'future', 'past', 'today', 'day' ), 'past', 'yesterday with day granularity returns past' );
is( $lh->is_future( $future_epoch, 'future', 'past', 'today', 'day' ), 'future', 'tomorrow with day granularity returns future' );

# --- current_type 'minute' ---

is( $lh->is_future( $now_epoch, 'future', 'past', 'right now', 'minute' ), 'right now', 'current minute returns current string' );

# --- Non-matching current falls through ---

my $far_past = time() - 86400 * 365;    # a year ago
is( $lh->is_future( $far_past, 'future', 'past', 'now', 'hour' ), 'past', 'far past with current param still returns past' );
