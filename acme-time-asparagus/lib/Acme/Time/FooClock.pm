package Acme::Time::FooClock;
use strict;
use warnings;

our $VERSION = '1.20';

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

sub time {
    my $time = shift;
    my $class =caller();

    my $times;
    {
        no strict 'refs';
        $times = ${ $class . '::times' };
    }

    my ($h, $m);

    if ($time) {
        ($h, $m) = split /:/, $time;
    } else {
        my @t = localtime;
        $h=$t[2];
        $m=$t[1];
    }

    # o/~ We are the pirates who don't do anything o/~
    my $v = ( int( $m / 5 + 0.5 ) );
    if ( $v == 12 ) {
        $v = 0;
        $h += 1;
    }

    $h-=12 if $h>12;

    if ($v == 0) {
        return $times->[$h - 1];
    } elsif ($v > 6) { # Won't you join me in my irritating little song?
        $h++;
        $h=1 if $h==13;
        return $times->[$v - 1] . ' before ' . $times->[$h - 1];
    } else { # It would be an honor!
        return $times->[$v - 1] . ' past ' . $times->[$h - 1];
    }
} # }}}

"Look. It's a cebu!";

