#!/usr/bin/env perl
# Igor Jóźwiak

package Modul;
use strict;
use warnings;
use Spreadsheet::ParseXLSX;

my @array;
my ($rows, $cols);

sub init {
    my ($n, $m) = @_;
    $rows = $n;
    $cols = $m;
    @array = ();

    for my $i (0 .. $rows - 1) {
        my @row = ();
        for my $j (0 .. $cols - 1) {
            $row[$j] = 0;
        }
        $array[$i] = \@row;
    }
}

sub addReadXLS {
    my ($filename) = @_;

    if (!-e $filename) {
        die "Plik nie istnieje: $filename\n";
    }

    my $parser = Spreadsheet::ParseXLSX->new();
    my $workbook = $parser->parse($filename);

    if (!defined $workbook) {
        die "Nie udalo sie wczytac pliku: $filename\n";
    }

    for my $sheet ($workbook->worksheets()) {
        for my $r (0 .. $rows - 1) {
            for my $c (0 .. $cols - 1) {
                my $cell = $sheet->get_cell($r, $c);
                if (defined $cell) {
                    my $val = $cell->unformatted();
                    if (defined $val && $val ne '') {
                        $array[$r][$c] += $val;
                    }
                }
            }
        }
    }
}

sub saveCSV {
    my ($filename) = @_;

    open(my $fh, '>', $filename) or die "Nie moge pisac do pliku $filename: $!";

    for my $row (@array) {
        my $line = join(';', @$row);
        print $fh "$line\n";
    }

    close($fh);
}

1;