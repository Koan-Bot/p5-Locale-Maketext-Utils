use Test::More tests => 40;

BEGIN {
    chdir 't';
    unshift @INC, qw(lib ../lib);
    use_ok('Locale::Maketext::Utils');
    use_ok('MyTestLocale');
}

my $lh = MyTestLocale->get_handle('en');

# is_defined()

is( $lh->maketext( 'value [is_defined,_1,is defined,is not defined] end', 'hello' ), 'value is defined end', 'is_defined: defined true value' );
is( $lh->maketext( 'value [is_defined,_1,is defined,is not defined] end', 0 ),       'value is defined end', 'is_defined: defined false value (0)' );
is( $lh->maketext( 'value [is_defined,_1,is defined,is not defined] end', '' ),       'value is defined end', 'is_defined: defined false value (empty string)' );
is( $lh->maketext( 'value [is_defined,_1,is defined,is not defined] end', undef ),    'value is not defined end', 'is_defined: undef value' );

is( $lh->maketext( '[is_defined,_1,yes,no,falsy]', 'hello' ), 'yes',   'is_defined: 3-arg defined true' );
is( $lh->maketext( '[is_defined,_1,yes,no,falsy]', '' ),      'falsy', 'is_defined: 3-arg defined but false (empty string)' );
is( $lh->maketext( '[is_defined,_1,yes,no,falsy]', 0 ),       'falsy', 'is_defined: 3-arg defined but false (zero)' );
is( $lh->maketext( '[is_defined,_1,yes,no,falsy]', undef ),   'no',    'is_defined: 3-arg undef' );

# list_or() and list_or_quoted()

{
    my $loc = $lh->get_locales_obj;

    is( $lh->list_or( 1, 2, 3, 4, 5, 6 ), $loc->get_list_or( 1, 2, 3, 4, 5, 6 ), 'list_or() matches Locales behavior' );
    is( $lh->list_or(42), '42', 'list_or() single item' );
    is( $lh->list_or( 'a', 'b' ), $loc->get_list_or( 'a', 'b' ), 'list_or() two items' );

    my $str;
    {
        local $loc->{'misc'}{'list_quote_mode'} = 'all';
        $str = $loc->get_list_or( 1, 2, 3, 4, 5, 6 );
    }
    is( $lh->list_or_quoted( 1, 2, 3, 4, 5, 6 ), $str, "list_or_quoted() has 'all' behavior" );
}

# list_and/list_or with array ref flattening

is( $lh->list_and( 'a', [ 'b', 'c' ], 'd' ), $lh->list_and( 'a', 'b', 'c', 'd' ), 'list_and() flattens array refs' );
is( $lh->list_or( 'a', [ 'b', 'c' ], 'd' ),  $lh->list_or( 'a', 'b', 'c', 'd' ),  'list_or() flattens array refs' );

# comment()

is( $lh->maketext('before [comment,this is hidden] after'), 'before  after', 'comment() returns empty string' );
is( $lh->maketext('[comment,only a comment]'), '', 'comment() alone returns empty' );

# format_bytes() edge cases

like( $lh->format_bytes(0),     qr/^0\xC2\xA0bytes$/, 'format_bytes: zero' );
like( $lh->format_bytes(1),     qr/^1\xC2\xA0byte$/,  'format_bytes: 1 byte singular' );
like( $lh->format_bytes(2),     qr/^2\xC2\xA0bytes$/, 'format_bytes: 2 bytes plural' );
like( $lh->format_bytes(undef), qr/^0\xC2\xA0bytes$/, 'format_bytes: undef treated as zero' );
like( $lh->format_bytes(''),    qr/^0\xC2\xA0bytes$/, 'format_bytes: empty string treated as zero' );

# KB boundary
like( $lh->format_bytes(1024), qr/^\d.*KB$/, 'format_bytes: 1024 = KB' );

# MB boundary
like( $lh->format_bytes(1048576), qr/^\d.*MB$/, 'format_bytes: 1048576 = MB' );

# GB boundary
like( $lh->format_bytes(1073741824), qr/^\d.*GB$/, 'format_bytes: 1073741824 = GB' );

# TB boundary
like( $lh->format_bytes(1099511627776), qr/^\d.*TB$/, 'format_bytes: TB' );

# PB boundary
like( $lh->format_bytes(1125899906842624), qr/^\d.*PB$/, 'format_bytes: PB' );

# EB boundary
like( $lh->format_bytes( 1125899906842624 * 1024 ), qr/^\d.*EB$/, 'format_bytes: EB' );

# ZB boundary
like( $lh->format_bytes( 1125899906842624 * 1024 * 1024 ), qr/^\d.*ZB$/, 'format_bytes: ZB' );

# YB boundary
like( $lh->format_bytes( 1125899906842624 * 1024 * 1024 * 1024 ), qr/^\d.*YB$/, 'format_bytes: YB' );

# Negative values
like( $lh->format_bytes(-1024), qr/KB$/, 'format_bytes: negative value gives KB' );

# asis()

$lh->set_context('html');
is( $lh->maketext('[asis,hello world]'), 'hello world', 'asis() returns string as-is' );

# output_asis()

is( $lh->output_asis('test'), 'test', 'output_asis() returns string as-is' );

# output_nbsp()

is( $lh->output_nbsp(), "\xC2\xA0", 'output_nbsp() returns non-breaking space' );

# join() with array ref args

is( $lh->maketext( '[join,~,,_*]', 'a', [ 'b', 'c' ], 'd' ), 'a,b,c,d', 'join() flattens array ref args' );

# numerate()

is( $lh->maketext( '[numerate,_1,cat,cats]', 1 ), 'cat',  'numerate() singular' );
is( $lh->maketext( '[numerate,_1,cat,cats]', 2 ), 'cats', 'numerate() plural' );
is( $lh->maketext( '[numerate,_1,cat,cats]', 0 ), 'cats', 'numerate() zero returns plural form (en)' );

# quant() with %s in form

is( $lh->maketext( '[quant,_1,%s item,%s items]', 3 ), '3 items', 'quant() with %s substitution' );

$lh->set_context('plain');
