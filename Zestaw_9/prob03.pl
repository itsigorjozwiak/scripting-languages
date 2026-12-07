#!/usr/bin/env perl
# Igor Jóźwiak

use strict;
use warnings;

die "Uzycie: $0 plikA plikB plikWynik\n" if @ARGV != 3;

my @A;
open my $fh_a, '<', $ARGV[0] or die "Nie moge otworzyc $ARGV[0]: $!\n";
while (my $linia = <$fh_a>) {
    my @wiersz = split ' ', $linia;
    push @A, [@wiersz] if @wiersz;
}
close $fh_a;

my @B;
open my $fh_b, '<', $ARGV[1] or die "Nie moge otworzyc $ARGV[1]: $!\n";
while (my $linia = <$fh_b>) {
    my @wiersz = split ' ', $linia;
    push @B, [@wiersz] if @wiersz;
}
close $fh_b;

my $wiersze_a = scalar @A;
my $kolumny_a = scalar @{$A[0]};
my $kolumny_b = scalar @{$B[0]};

my @C;
for my $i (0 .. $wiersze_a - 1) {
    for my $j (0 .. $kolumny_b - 1) {
        my $suma = 0;
        for my $k (0 .. $kolumny_a - 1) {
            $suma += $A[$i][$k] * $B[$k][$j];
        }
        $C[$i][$j] = $suma;
    }
}

open my $fh_out, '>', $ARGV[2] or die "Nie moge otworzyc $ARGV[2]: $!\n";
for my $i (0 .. $wiersze_a - 1) {
    my @sformatowane;
    for my $j (0 .. $kolumny_b - 1) {
        push @sformatowane, sprintf("%8.3f", $C[$i][$j]);
    }
    print $fh_out join(" ", @sformatowane), "\n";
}
close $fh_out;