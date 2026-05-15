use Test::More tests => 30;

BEGIN {
    unshift @INC, qw(lib ../lib);
    use_ok('Locale::Maketext::Utils');
}

package TestApp::Localize;
use Locale::Maketext::Utils;
use base 'Locale::Maketext::Utils';

our $Encoding = 'utf8';

our %Lexicon = (
    '_AUTO' => 42,
);

package TestApp::Localize::en;
use base 'TestApp::Localize';

package TestApp::Localize::fr;
use base 'TestApp::Localize';

package TestApp::Localize::ar;
use base 'TestApp::Localize';

package main;

my $en = TestApp::Localize->get_handle('en');
my $fr = TestApp::Localize->get_handle('fr');

# --- list_or() ---
{
    my $loc = $en->get_locales_obj;
    is( $en->list_or( 1, 2, 3 ), $loc->get_list_or( 1, 2, 3 ), 'list_or() matches Locales behavior (en)' );
    is( $en->list_or('only'), $loc->get_list_or('only'), 'list_or() single item' );

    my $loc_fr = $fr->get_locales_obj;
    is( $fr->list_or( 'a', 'b', 'c' ), $loc_fr->get_list_or( 'a', 'b', 'c' ), 'list_or() matches Locales behavior (fr)' );
}

# --- list_or_quoted() ---
{
    my $loc = $en->get_locales_obj;
    {
        local $loc->{'misc'}{'list_quote_mode'} = 'all';
        is( $en->list_or_quoted( 1, 2, 3 ), $loc->get_list_or( 1, 2, 3 ), "list_or_quoted() has 'all' behavior (en)" );
    }

    my $loc_fr = $fr->get_locales_obj;
    {
        local $loc_fr->{'misc'}{'list_quote_mode'} = 'all';
        is( $fr->list_or_quoted( 'x', 'y' ), $loc_fr->get_list_or( 'x', 'y' ), "list_or_quoted() has 'all' behavior (fr)" );
    }
}

# --- list_or() with array ref flattening ---
{
    my $loc = $en->get_locales_obj;
    is( $en->list_or( [1, 2], 3 ), $loc->get_list_or( 1, 2, 3 ), 'list_or() flattens array refs' );
    is( $en->list_and( [1, 2], 3 ), $loc->get_list_and( 1, 2, 3 ), 'list_and() flattens array refs' );
}

# --- get_language_tag_name() ---
{
    my $name = $en->get_language_tag_name();
    ok( defined $name && $name ne '', 'get_language_tag_name() returns a name for default tag' );
    like( $name, qr/english/i, 'get_language_tag_name() returns English for en handle' );

    my $fr_name = $en->get_language_tag_name('fr');
    ok( defined $fr_name && $fr_name ne '', 'get_language_tag_name() works with explicit tag' );
    ok( $fr_name ne $name, 'get_language_tag_name(fr) returns a different name than en' );

    my $fr_in_locale = $en->get_language_tag_name( 'fr', 1 );
    ok( defined $fr_in_locale && $fr_in_locale ne '', 'get_language_tag_name() with in_locale_tongue returns a value' );
}

# --- get_html_dir_attr() ---
{
    is( $en->get_html_dir_attr('left-to-right'), 'ltr', 'get_html_dir_attr() returns ltr for left-to-right' );
    is( $en->get_html_dir_attr('right-to-left'), 'rtl', 'get_html_dir_attr() returns rtl for right-to-left' );
    is( $en->get_html_dir_attr('something-else'), undef, 'get_html_dir_attr() returns undef for unknown orientation' );

    # with is_tag parameter
    is( $en->get_html_dir_attr( 'en', 1 ), 'ltr', 'get_html_dir_attr() with is_tag=1 resolves en to ltr' );
    is( $en->get_html_dir_attr( 'ar', 1 ), 'rtl', 'get_html_dir_attr() with is_tag=1 resolves ar to rtl' );
}

# --- get_language_tag_character_orientation() ---
{
    my $orient = $en->get_language_tag_character_orientation();
    is( $orient, 'left-to-right', 'get_language_tag_character_orientation() returns left-to-right for en' );

    my $ar_orient = $en->get_language_tag_character_orientation('ar');
    is( $ar_orient, 'right-to-left', 'get_language_tag_character_orientation(ar) returns right-to-left' );
}

# --- get_locale_display_pattern() ---
{
    my $pattern = $en->get_locale_display_pattern();
    ok( defined $pattern && $pattern ne '', 'get_locale_display_pattern() returns a value' );
}

# --- output_asis() ---
{
    is( $en->output_asis('hello'), 'hello', 'output_asis() returns input unchanged' );
    is( $en->output_asis(''),      '',      'output_asis() returns empty string unchanged' );
    is( $en->output_asis(0),       0,       'output_asis() returns falsy value unchanged' );
}

# --- comment() ---
{
    is( $en->comment(), '', 'comment() returns empty string' );
    is( $en->comment('ignored'), '', 'comment() ignores arguments' );
}

# --- is_future() ---
{
    my $far_future = time() + 86400 * 365;    # one year from now
    my $far_past   = time() - 86400 * 365;    # one year ago

    is( $en->is_future( $far_future, 'yes', 'no' ), 'yes', 'is_future() returns future string for future epoch' );
    is( $en->is_future( $far_past,   'yes', 'no' ), 'no',  'is_future() returns past string for past epoch' );
}

# --- numerate() ---
{
    my $result = $en->numerate( 1, 'cat', 'cats' );
    is( $result, 'cat', 'numerate() returns singular for 1' );

    $result = $en->numerate( 5, 'cat', 'cats' );
    is( $result, 'cats', 'numerate() returns plural for 5' );
}
