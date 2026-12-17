package Acme::Time::Donut;
use strict;
use warnings;

our $VERSION = '1.22';

BEGIN {
    use Exporter();
    our (@ISA, @EXPORT, $times);
    use Acme::Time::FooClock;

    @ISA     = qw( Exporter );
    @EXPORT = qw ( donuttime );
    our @EXPORT_OK = qw ( realtime );

    $times = [
        'Glazed Donut', 'Chocolate Bar', 'Cinnamon Roll', 'Cheese & Strawberry Danish',
        'Glazed Twist', 'Powdered Sugar Donut', 'Bear Claw', 'Blueberry Muffin',
        'Maple Donut', 'Chocolate Donut w/Peanuts', 'Plain Old Fashioned', 'Apple Turnover'
    ];
}

=head1 NAME

Acme::Time::Donut - Donut time!!

=head1 SYNOPSIS

    use Acme::Time::Donut;
    print dounttime("5:38");

See Acme::Time::Asparagus and Acme::Time::FooClock for more details.

Buy your donut clock at http://www.sushiclock.com/donut.html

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

=cut

# sub donuttime {{{

sub donuttime {
    return Acme::Time::FooClock::time(shift);
}    # }}}

# sub realtime {{{

sub realtime {
    return Acme::Time::FooClock::untime(shift);
}    # }}}

'mmmm, donuts';
