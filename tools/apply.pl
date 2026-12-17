use strict;
# perl apply.pl TARGET PATCH
# PATCH: blocks of
#   @@@OLD
#   ...exact text...
#   @@@NEW
#   ...replacement...
#   @@@END
# Each OLD must occur exactly once. All or nothing.
my ($target, $patch) = @ARGV;
my $s; { open(my $fh, '<:raw', $target) or die "open $target"; local $/; $s = <$fh>; }
my $p; { open(my $fh, '<:raw', $patch) or die "open $patch"; local $/; $p = <$fh>; }
$p =~ s/\r\n/\n/g;
my $n = 0;
while ($p =~ /\@\@\@OLD\n(.*?)\n\@\@\@NEW\n(.*?)\n?\@\@\@END/sg) {
	my ($a, $b) = ($1, $2);
	my $c = () = $s =~ /\Q$a\E/g;
	die "block $n: match $c:\n$a\n" unless $c == 1;
	my $i = index($s, $a);
	substr($s, $i, length($a)) = $b;
	$n++;
}
{ open(my $fh, '>:raw', $target) or die; print $fh $s; }
print "applied $n blocks to $target\n";
