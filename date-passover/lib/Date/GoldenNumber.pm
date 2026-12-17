package Date::GoldenNumber;
use strict;
use warnings;
use Carp;
use Exporter ();

our $VERSION     = '1.15';
our @ISA         = qw(Exporter);
# Give a hoot don't pollute, do not export more than needed by default
our @EXPORT      = qw(golden);
our @EXPORT_OK   = ();
our %EXPORT_TAGS = ();

=head1 NAME

Date::GoldenNumber - Calculates the golden number used in John Conway's date calculations

=head1 SYNOPSIS

  use Date::GoldenNumber;
  $g = golden( 1992 );

=head1 DESCRIPTION

Most of John Conway's date calculation algorithms need the golden
number, which is Remainder(Y/19) + 1. Yes, this is very simple, but it
is inconvenient to have to rember this.

=head1 SUPPORT

datetime@perl.org

=head1 AUTHOR

	Rich Bowen
	CPAN ID: RBOW
	rbowen@rcbowen.com
	http://www.rcbowen.com

=head1 LICENSE

Copyright 2001-2026 Rich Bowen.

Licensed under the Apache License, Version 2.0 (the "License"); you may
not use this file except in compliance with the License. You may obtain a
copy of the License in the F<LICENSE> file, or at
L<https://www.apache.org/licenses/LICENSE-2.0>.

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

=head1 SEE ALSO

 perl
 Date::Easter
 Date::Passover

=cut

sub golden {
    my $year = shift;
    croak "golden: a year is required" unless defined $year;
    croak "golden: year '$year' is not an integer"
      unless $year =~ /\A[+-]?\d+\z/;
    my $g = ( $year % 19 ) + 1;
    return $g;
}

1;

