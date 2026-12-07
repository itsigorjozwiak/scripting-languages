#!/usr/bin/env perl
# Igor Jóźwiak

use strict;
use warnings;
use utf8;
binmode STDOUT, ':encoding(UTF-8)';

my @zwierzeta = ("kot", "pies", "papuga", "kanarek", "ryba");

print "$zwierzeta[0]\n";
print scalar @zwierzeta, "\n";

$zwierzeta[1] = "kanarek";
push @zwierzeta, "żaba";
print scalar @zwierzeta, "\n";

pop @zwierzeta;
print scalar @zwierzeta, "\n";

foreach my $zwierze (@zwierzeta) {
    print "$zwierze\n";
}

for my $i (0..$#zwierzeta) {
    print "$i $zwierzeta[$i]\n";
}

foreach my $zwierze (@zwierzeta[1..3]) {
    print "$zwierze\n";
}