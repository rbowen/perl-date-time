perl-date-time
==============

Rich Bowen's Perl date and time modules. Some are useful. Some are in the
Acme namespace, which means they are not.

All of them are on CPAN under the author ID
[RBOW](https://metacpan.org/author/RBOW). Each folder here is one CPAN
distribution, with its own `Makefile.PL`, tests and `Changes`.

| Folder | CPAN distribution | What it does |
|---|---|---|
| [`date-easter`](date-easter) | [Date-Easter](https://metacpan.org/dist/Date-Easter) | Calculates Easter for any year: Western (Gregorian), Orthodox and Julian. Comes with an `easter` command. |
| [`date-passover`](date-passover) | [Date-Passover](https://metacpan.org/dist/Date-Passover) | When is Passover? When is Rosh Hashanah? Also includes Date::GoldenNumber, the golden number used in John Conway's date calculations. |
| [`date-doomsday`](date-doomsday) | [Date-DayOfWeek](https://metacpan.org/dist/Date-DayOfWeek) | The day of the week for any date, using John Conway's Doomsday rule (Date::Doomsday). Also tells you what that means for your birthday, your nails and your sneezes. |
| [`acme-time-asparagus`](acme-time-asparagus) | [Acme-Time-Asparagus](https://metacpan.org/dist/Acme-Time-Asparagus) | Tells the time on a vegetable clock. Also in aubergine, dim sum and donut. Comes with a `veggietime` command. |

The folder name `date-doomsday` is older than the distribution name. The
distribution is Date-DayOfWeek.

## The modules

### Date-Easter

- **Date::Easter** - Easter Sunday for a given year, by the Western,
  Orthodox or Julian method.

### Date-Passover

- **Date::Passover** - the dates of Passover and Rosh Hashanah.
- **Date::GoldenNumber** - the golden number of a year, used to place a
  year in the 19-year lunar cycle.

### Date-DayOfWeek

- **Date::DayOfWeek** - the day of the week for any date.
- **Date::Doomsday** - Conway's "doomsday" for a year: the weekday that
  4/4, 6/6, 8/8, 10/10, 12/12 and the last day of February share.
- **Date::DayOfWeek::Birthday** - "Monday's child is fair of face ..."
- **Date::DayOfWeek::Nails** - "Cut your nails on a Friday, cut them for
  woe ..."
- **Date::DayOfWeek::Sneeze** - Sneezing on Sunday is bad luck!

### Acme-Time-Asparagus

- **Acme::Time::Asparagus** - time on the vegetable clock.
- **Acme::Time::Aubergine** - the vegetable clock, in the King's English.
- **Acme::Time::DimSum** - dim sum time!
- **Acme::Time::Donut** - donut time!!
- **Acme::Time::FooClock** - the base class for picture clocks, if you
  want to make your own.

## Installing

From CPAN, with any CPAN client:

    cpanm Date::Easter

From this repository, in one module's folder:

    cd date-easter
    perl Makefile.PL
    make
    make test
    make install

## Related

[Date::Discordian](https://metacpan.org/dist/Date-Discordian) converts
dates to and from the Discordian calendar. It lives in its own repository.

## License

Apache License, Version 2.0. Each folder has its own `LICENSE` file.

## Author

Rich Bowen (DrBacchus), <rbowen@rcbowen.com>. Report bugs at
<https://github.com/rbowen/perl-date-time/issues>.
