#!/usr/bin/env perl
# Igor Jóźwiak

use strict;
use warnings;
use DBI;
use File::Basename;

my $db_file = 'database.db';
unlink $db_file if -e $db_file;

my $dbh = DBI->connect(
    "dbi:SQLite:dbname=$db_file",
    "",
    "",
    { RaiseError => 1, AutoCommit => 1 }
);

foreach my $file (@ARGV) {
    my $table = basename($file, '.csv');

    open(my $fh, '<', $file) or die "Cannot open $file: $!";
    my $header = <$fh>;
    if (!defined $header) {
        close($fh);
        next;
    }

    chomp($header);
    $header =~ s/\r$//;
    my @cols = split(/,/, $header, -1);

    my @defs;
    foreach my $col (@cols) {
        $col =~ s/^\s+|\s+$//g;
        if ($col eq 'id') {
            push @defs, "$col INTEGER UNIQUE";
        } elsif ($col =~ /date/i) {
            push @defs, "$col DATE";
        } elsif ($col =~ /^i/) {
            push @defs, "$col INTEGER";
        } else {
            push @defs, "$col TEXT";
        }
    }

    my $create_sql = "CREATE TABLE $table (" . join(', ', @defs) . ")";
    $dbh->do($create_sql);

    my $placeholders = join(', ', ('?') x @cols);
    my $insert_sql = "INSERT INTO $table (" . join(', ', @cols) . ") VALUES ($placeholders)";
    my $sth = $dbh->prepare($insert_sql);

    $dbh->begin_work;
    while (my $line = <$fh>) {
        chomp($line);
        $line =~ s/\r$//;
        next if $line eq '';
        my @values = split(/,/, $line, -1);
        $sth->execute(@values);
    }
    $dbh->commit;

    close($fh);
}

$dbh->disconnect;

$dbh = DBI->connect(
    "dbi:SQLite:dbname=$db_file",
    "",
    "",
    { RaiseError => 1, AutoCommit => 1 }
);

my $select_sql = "
    SELECT e.name, e.surname, u.email, SUM(s.salary) AS total
    FROM employees e
    JOIN user_data u ON u.employee_id = e.id
    JOIN salaries s ON s.employee_id = e.id
    GROUP BY e.id
    ORDER BY total DESC, u.email ASC
    LIMIT ?
";

my $sth = $dbh->prepare($select_sql);
$sth->execute(4);

print "Top 4 employees with highest total salaries:\n";
print "----------------------------------------\n";
while (my ($name, $surname, $email, $total) = $sth->fetchrow_array) {
    print "$name | $surname | $email | $total\n";
}

$dbh->disconnect;