package Date::Easter;

=head1 NAME

Date::Easter - Calculates Easter for any given year

=head1 SYNOPSIS

  use Date::Easter;
  ($month, $day) = julian_easter(1752);
  ($month, $day) = easter(1753);
  ($month, $day) = gregorian_easter(1753);
  ($month, $day) = orthodox_easter(1823);

=head1 DESCRIPTION

Calculates Easter for a given year.

easter() is, for the moment, an alias to gregorian_easter(), since
that's what most people use now. The thought was to somehow know which of the
other methods to call, that that proved to be rather sticky.

=cut

use strict;
use warnings;
use Carp qw(croak);
use Exporter 'import';

our @EXPORT    = qw( julian_easter gregorian_easter orthodox_easter easter );
our @EXPORT_OK = ( @EXPORT, qw( moveable_feast moveable_feasts easter_datetime ) );
our %EXPORT_TAGS = ( all => [@EXPORT_OK] );
our $VERSION   = '1.25';

=pod

Date::Easter provides the following functions:

=head2 julian_easter

    ( $month, $day ) = julian_easter( $year );

Returns the month and day of easter in the given year, in the Julian
calendar.

=cut

sub julian_easter {
    my ($year) = @_;
    _check_year($year);
    my ( $G, $I, $J, $L, $month, $day, );
    $G     = $year % 19;
    $I     = ( 19 * $G + 15 ) % 30;
    $J     = ( $year + int( $year / 4 ) + $I ) % 7;
    $L     = $I - $J;
    $month = 3 + int( ( $L + 40 ) / 44 );
    $day   = $L + 28 - ( 31 * ( int( $month / 4 ) ) );
    return ( $month, $day );
}

=head2 gregorian_easter

    ( $month, $day ) = gregorian_easter( $year );

Returns the month and day of easter in the given year, in the
Gregorian calendar, which is what most of the world uses.

=cut

sub gregorian_easter {
    my ($year) = @_;
    _check_year($year);
    my ( $G, $C, $H, $I, $J, $L, $month, $day, );
    $G = $year % 19;
    $C = int( $year / 100 );
    $H = ( $C - int( $C / 4 ) - int( ( 8 * $C + 13 ) / 25 ) + 19 * $G + 15 ) % 30;
    $I = $H - int( $H / 28 ) *
      ( 1 - int( $H / 28 ) * int( 29 / ( $H + 1 ) ) * int( ( 21 - $G ) / 11 ) );
    $J     = ( $year + int( $year / 4 ) + $I + 2 - $C + int( $C / 4 ) ) % 7;
    $L     = $I - $J;
    $month = 3 + int( ( $L + 40 ) / 44 );
    $day   = $L + 28 - ( 31 * int( $month / 4 ) );
    return ( $month, $day );
}

=head2 easter

    ( $month, $day ) = easter( $year );

Returns the month and day of easter in the given year, in the
Gregorian calendar, which is what most of the world uses.

=cut

sub easter { return gregorian_easter(@_); }

# sub orthodox_easter {{{

=head2 orthodox_easter

    ( $month, $day ) = orthodox_easter( $year );

Returns the month and day of easter in the given year, in the
Orthodox calendar.

From code by Pascalis Ligdas, based on original code by
Apostolos Syropoulos

=cut

sub orthodox_easter {
    my ($year) = @_;
    _check_year($year);

    # The Orthodox churches work out Easter in the Julian calendar (the
    # Alexandrian computus). Take that date and re-express it in the
    # Gregorian calendar, which is how the rest of us read a calendar.
    my ( $month, $day ) = julian_easter($year);
    my ( $y, $m, $d ) = _jdn_to_gregorian( _julian_to_jdn( $year, $month, $day ) );

    # The two calendars drift apart by about 3 days every 400 years. After
    # roughly the year 33,000 the Gregorian date of the Orthodox Easter
    # lands in the next year, and a month and day alone would be wrong.
    croak "Orthodox Easter for year $year falls in Gregorian year $y"
      if $y != $year;
    return ( $m, $d );
}

#}}}

=head2 moveable_feast

    ( $month, $day ) = moveable_feast( $feast, $year );
    ( $month, $day ) = moveable_feast( $feast, $year, $calendar );

Returns the month and day of one of the feasts and fasts that are counted
from Easter. This is not exported by default.

C<$feast> is one of these names, with its distance from Easter Sunday in
days:

    clean_monday      -48   (the start of Lent in the Orthodox churches)
    ash_wednesday     -46
    palm_sunday        -7
    maundy_thursday    -3
    good_friday        -2
    holy_saturday      -1
    easter              0
    easter_monday      +1
    ascension         +39
    pentecost         +49
    trinity_sunday    +56

C<$calendar> is C<gregorian> (the default), C<orthodox> or C<julian>. The
first two give Gregorian dates. C<julian> gives the date on the Julian
calendar, as C<julian_easter> does. Every name works with every calendar,
whether or not that church keeps the day: the date is always Easter plus
the distance.

It croaks on an unknown feast or calendar, and on a bad year.

=cut

my %FEAST = (
    clean_monday    => -48,
    ash_wednesday   => -46,
    palm_sunday     => -7,
    maundy_thursday => -3,
    good_friday     => -2,
    holy_saturday   => -1,
    easter          => 0,
    easter_monday   => 1,
    ascension       => 39,
    pentecost       => 49,
    trinity_sunday  => 56,
);
my @FEAST_ORDER = sort { $FEAST{$a} <=> $FEAST{$b} } keys %FEAST;

my %CALENDAR = (
    gregorian => sub { _gregorian_to_jdn( $_[0], gregorian_easter( $_[0] ) ) },
    orthodox  => sub { _julian_to_jdn( $_[0], julian_easter( $_[0] ) ) },
    julian    => sub { _julian_to_jdn( $_[0], julian_easter( $_[0] ) ) },
);

# The date of a day counted from Easter, as (year, month, day), written in
# the calendar the reader expects: Julian for 'julian', else Gregorian.
sub _feast_date {
    my ( $offset, $year, $calendar ) = @_;
    my $jdn = $CALENDAR{$calendar}->($year) + $offset;
    my ( $y, $m, $d ) = $calendar eq 'julian' ? _jdn_to_julian($jdn) : _jdn_to_gregorian($jdn);
    return ( $y, $m, $d );
}

sub _check_calendar {
    my $calendar = defined $_[0] ? $_[0] : 'gregorian';
    croak "Unknown calendar '$calendar' (use gregorian, orthodox or julian)"
      unless exists $CALENDAR{$calendar};
    return $calendar;
}

sub moveable_feast {
    my ( $feast, $year, $calendar ) = @_;
    croak "Feast is required" unless defined $feast;
    croak "Unknown feast '$feast'" unless exists $FEAST{$feast};
    _check_year($year);
    $calendar = _check_calendar($calendar);
    my ( $y, $m, $d ) = _feast_date( $FEAST{$feast}, $year, $calendar );
    croak "$feast for year $year falls in year $y" if $y != $year;
    return ( $m, $d );
}

=head2 moveable_feasts

    @feasts = moveable_feasts( $year );
    @feasts = moveable_feasts( $year, $calendar );
    for my $feast (@feasts) {
        my ( $name, $month, $day ) = @$feast;
        ...
    }

Returns every feast that C<moveable_feast> knows, as a list of
C<[ $name, $month, $day ]>, in calendar order. This is not exported by
default.

=cut

sub moveable_feasts {
    my ( $year, $calendar ) = @_;
    return map { [ $_, moveable_feast( $_, $year, $calendar ) ] } @FEAST_ORDER;
}

=head2 easter_datetime

    $dt = easter_datetime( $year );
    $dt = easter_datetime( $year, feast => 'good_friday', calendar => 'orthodox' );
    $dt = easter_datetime( $datetime_object );

Returns a L<DateTime> object for Easter (or another feast) at midnight,
in the Gregorian calendar. This is not exported by default. L<DateTime>
is loaded only when you call this function, so Date::Easter does not need
it otherwise.

The first argument is a year, or any object with a C<year> method (a
DateTime, for example), in which case that object's year is used. The
options are C<feast> (default C<easter>), C<calendar> (default
C<gregorian>) and C<time_zone> (default C<floating>).

DateTime has no Julian calendar, so C<julian> gives the same day as
C<orthodox>: the Gregorian date of the Julian Easter.

=cut

sub easter_datetime {
    my ( $year, %opt ) = @_;
    $year = $year->year if ref $year && eval { $year->can('year') };
    my $feast    = defined $opt{feast} ? $opt{feast} : 'easter';
    my $calendar = _check_calendar( $opt{calendar} );
    croak "Unknown feast '$feast'" unless exists $FEAST{$feast};
    _check_year($year);
    eval { require DateTime; 1 } or croak "easter_datetime needs the DateTime module";

    # DateTime is always Gregorian, so a Julian date is read as the
    # Gregorian date of the same day.
    my ( $y, $m, $d ) = _jdn_to_gregorian( $CALENDAR{$calendar}->($year) + $FEAST{$feast} );
    return DateTime->new(
        year      => $y,
        month     => $m,
        day       => $d,
        time_zone => defined $opt{time_zone} ? $opt{time_zone} : 'floating',
    );
}

# Croak unless the year is a whole number from 1 to MAX_YEAR.
use constant MAX_YEAR => 1_000_000_000;

sub _check_year {
    my $year = $_[0];
    croak "Year is required" unless defined $year;
    croak "Year must be a positive whole number, not '$year'"
      unless $year =~ /\A\+?[0-9]+\z/ && $year >= 1;
    croak "Year $year is too large (the limit is " . MAX_YEAR . ")"
      if $year > MAX_YEAR;
    $_[0] = $year + 0;
    return 1;
}

# Julian Day Numbers, from the standard integer algorithms. Years here
# are always 1 or more, so integer division never sees a negative number.
sub _to_jdn {
    my ( $y, $m, $d, $gregorian ) = @_;
    my $a  = int( ( 14 - $m ) / 12 );
    my $y2 = $y + 4800 - $a;
    my $m2 = $m + 12 * $a - 3;
    my $jdn = $d + int( ( 153 * $m2 + 2 ) / 5 ) + 365 * $y2 + int( $y2 / 4 );
    $jdn += $gregorian
      ? -int( $y2 / 100 ) + int( $y2 / 400 ) - 32045
      : -32083;
    return $jdn;
}

sub _gregorian_to_jdn { return _to_jdn( @_[ 0 .. 2 ], 1 ) }
sub _julian_to_jdn    { return _to_jdn( @_[ 0 .. 2 ], 0 ) }

sub _from_jdn {
    my ( $jdn, $gregorian ) = @_;
    my ( $b, $c );
    if ($gregorian) {
        my $a = $jdn + 32044;
        $b = int( ( 4 * $a + 3 ) / 146097 );
        $c = $a - int( 146097 * $b / 4 );
    }
    else {
        $b = 0;
        $c = $jdn + 32082;
    }
    my $d   = int( ( 4 * $c + 3 ) / 1461 );
    my $e   = $c - int( 1461 * $d / 4 );
    my $m   = int( ( 5 * $e + 2 ) / 153 );
    my $day = $e - int( ( 153 * $m + 2 ) / 5 ) + 1;
    my $month = $m + 3 - 12 * int( $m / 10 );
    my $year  = 100 * $b + $d - 4800 + int( $m / 10 );
    return ( $year, $month, $day );
}

sub _jdn_to_gregorian { return _from_jdn( $_[0], 1 ) }
sub _jdn_to_julian    { return _from_jdn( $_[0], 0 ) }

1;

=head1 AUTHOR

Rich Bowen <rbowen@rcbowen.com>

=head1 To Do

Since the dates that various countries switched to the Gregorian
calendar vary greatly, it's hard to figure out when to use
which method. Perhaps some sort of locale checking would be
cool?

I need to test the Julian easter calculations, but I'm a little
confused as to the difference between the Orthodox Easter and the
Julian Easter. I need to read some more.

The use of localtime and timelocal locks us into the epoch, which is a
rather silly limitation. Need to move to Date::DayOfWeek or other
module to calculate the day of the week. This should immediately make
the module usable back to the beginning of celebration of Easter.

=head1 Other Comments

Yes, Date::Manip already has code in it to do this. But Date::Manip
is very big, and rather slow. I needed something faster and
smaller, and did not need all that other stuff. And I have a real
interest in date calculations, so I thought this would be fun.
Date::Manip is a very cool module. I use it myself.

See also http://www.pauahtun.org/CalendarFAQ/cal/node3.html
for more details on calculating Easter.

And many thanks to Simon Cozens who provided me with the code for the
orthodox_easter function.

The tests are taken from a table at
http://www.chariot.net.au/~gmarts/eastcalc.htm

The script 'easter' is just a simple way to find out when easter falls
in a given year. Type 'easter' to find easter for this year, and 'easter
1983' to find when easter falls in 1983.



=head1 LICENSE

Copyright 2003-2026 Rich Bowen.

Licensed under the Apache License, Version 2.0 (the "License"); you may
not use this file except in compliance with the License. You may obtain a
copy of the License in the F<LICENSE> file, or at
L<https://www.apache.org/licenses/LICENSE-2.0>.

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

=cut
