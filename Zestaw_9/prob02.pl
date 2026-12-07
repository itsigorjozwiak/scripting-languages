#!/usr/bin/env perl
# Igor Jóźwiak

use strict;
use warnings;

my %licznik;

while (my $linia = <>) {
    chomp $linia;
    next if $linia eq "";
    if (exists $licznik{$linia}) {
        $licznik{$linia}++;
    } else {
        $licznik{$linia} = 1;
    }
}

my @posortowane = sort keys %licznik;
foreach my $zwierze (@posortowane) {
    print "$zwierze $licznik{$zwierze}\n";
}