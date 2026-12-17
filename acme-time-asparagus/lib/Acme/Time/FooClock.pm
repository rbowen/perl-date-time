package Acme::Time::FooClock;
use strict;
use warnings;

our $VERSION = '1.21';

BEGIN {
}

# Documentation {{{

=head1 NAME

Acme::Time::FooClock - Base class for picture clocks

=head1 SYNOPSIS

Used for making arbitrary picture-clock classes.

 use Acme::Time::FooClock;
 $times = [
        'Tomato',      'Eggplant',       'Carrot',     'Garlic',
        'Green Onion', 'Pumpkin',        'Asparagus',  'Onion',
        'Corn',        'Brussels Sprout', 'Red Pepper', 'Cabbage',
    ];

 sub footime() {
     return Acme::Time::FooClock::time(shift);
 }

=head1 DESCRIPTION

"And now it's time for silly songs with Larry."

Figures out time on the vegetable clock. See
http://DrBacchus.com/images/clock.jpg

=head1 BUGS/ToDo

I suppose one could consider the very existence of this module to be a
bug. Also, I have never been quite sure if that thing was a brussel
sprout or a cauliflower.

The input checking could probably be improved.

Make it easier to extend for use with other varieties of clocks. I am
considering having a more generic Acme::Time::Food, of which this would
be a subclass. Subclasses would just pass in a listref of foods. This
would make the module more useful to the sushi crowd, for example.

Some way to convert back to "real" time from vegetable notation.

=head1 SUPPORT

You're kidding, right? Stop being so silly!

=head1 AUTHOR

	Rich 'DrBacchus' Bowen
	CPAN ID: RBOW
	rbowen@rcbowen.com
    http://www.DrBacchus.com/

Kudos to Kate L Pugh for submitting a patch, and demonstrating that
there are other people in the world as silly as I am.

=head1 LICENSE

Copyright 2002-2026 Rich Bowen.

Licensed under the Apache License, Version 2.0 (the "License"); you may
not use this file except in compliance with the License. You may obtain a
copy of the License in the F<LICENSE> file, or at
L<https://www.apache.org/licenses/LICENSE-2.0>.

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

=head1 veggietime

    print veggietime('5:17'); 
    print veggietime; # defaults to current time 

Returns the veggie time equivalent of a 12-hour time expressed in the
format hh:mm. Will round to the nearest vegetable.

=cut

# }}}

# sub time {{{

use Carp ();

# Errors should point at the code that called a clock, not at this module.
our @CARP_NOT = qw(
    Acme::Time::Asparagus Acme::Time::Aubergine
    Acme::Time::DimSum Acme::Time::Donut
);

# Find the list of twelve things for the module that called us.
sub _times_for {
    my $class = shift;
    my $times;
    {
        no strict 'refs';
        $times = ${ $class . '::times' };
    }
    Carp::croak("$class has no \$times list of twelve things")
        unless ref $times eq 'ARRAY' && @$times == 12;
    return $times;
}

# Turn 'H:MM' (or 'H:MM:SS') into hour and minute, or croak.
sub _parse {
    my $time = shift;
    Carp::croak('Time must be in the form hh:mm, not a reference')
        if ref $time;
    my ( $h, $m ) = $time =~ /^\s*(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?\s*$/
        or Carp::croak("Cannot understand time '$time'; use the form hh:mm");
    Carp::croak("Hour '$h' is out of range (0 to 24)") if $h > 24;
    Carp::croak("Minute '$m' is out of range (0 to 59)") if $m > 59;
    Carp::croak("Time '$time' is past 24:00") if $h == 24 && $m > 0;
    return ( $h, $m );
}

sub time {
    my $time  = shift;
    my $times = _times_for( scalar caller() );

    my ( $h, $m );

    if ( defined $time ) {
        ( $h, $m ) = _parse($time);
    }
    else {
        my @t = localtime;
        $h = $t[2];
        $m = $t[1];
    }

    # o/~ We are the pirates who don't do anything o/~
    # Round to the nearest five minutes. 58 minutes past rounds up to
    # the next hour.
    my $v = int( ( $m + 2 ) / 5 );
    if ( $v == 12 ) {
        $v = 0;
        $h += 1;
    }

    # 0 and 24 are twelve o'clock
    $h = $h % 12 || 12;

    if ( $v == 0 ) {
        return $times->[ $h - 1 ];
    }
    elsif ( $v > 6 ) {    # Won't you join me in my irritating little song?
        $h = $h % 12 + 1;
        return $times->[ $v - 1 ] . ' before ' . $times->[ $h - 1 ];
    }
    else {                # It would be an honor!
        return $times->[ $v - 1 ] . ' past ' . $times->[ $h - 1 ];
    }
}    # }}}

"Look. It's a cebu!";
