#!/usr/bin/env perl
# Igor Jóźwiak

use strict;
use warnings;
use lib '.';
use Modul;

if (@ARGV < 4) {
    die "Uzycie: ./main.pl plik.xlsx plik.csv n m\n";
}

my $plik_we = $ARGV[0];
my $plik_wy = $ARGV[1];
my $n = $ARGV[2];
my $m = $ARGV[3];

Modul::init($n, $m);
Modul::addReadXLS($plik_we);
Modul::saveCSV($plik_wy);