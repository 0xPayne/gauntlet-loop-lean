#!/bin/sh
# Saves the plan usage that Claude Code passes to the status line into .gauntlet/usage.json,
# so the gauntlet lead can read it between rounds. Writes nothing in projects without a .gauntlet folder.
# Needs only perl, which macOS, Linux, and Git for Windows include.
# Usage: statusline.sh ['your existing status line command']
in=$(cat)
printf '%s' "$in" | GAUNTLET_WRAPS="$1" perl -MJSON::PP -e '
	local $/;
	my $j = eval { decode_json(<STDIN>) } or exit 0;
	my $rl = $j->{rate_limits} || {};
	my $root = ($j->{workspace} || {})->{project_dir} || $j->{cwd} || ".";
	my $dir = "$root/.gauntlet";
	if (-d $dir && $rl->{five_hour} && open(my $f, ">", "$dir/usage.json.tmp")) {
		print $f encode_json({five_hour => $rl->{five_hour}, seven_day => $rl->{seven_day}, saved_at => time});
		close $f;
		rename "$dir/usage.json.tmp", "$dir/usage.json";
	}
	exit 0 if $ENV{GAUNTLET_WRAPS};
	my @p = map { my $w = $rl->{$_}; $w && defined $w->{used_percentage} ? $w->{used_percentage} : "?" } qw(five_hour seven_day);
	print "5h $p[0]% \xc2\xb7 week $p[1]%\n";
'
if [ -n "$1" ]; then
	printf '%s' "$in" | sh -c "$1"
fi
