#!/usr/bin/env v
// Build the desktop executable. Requires the ui2 module in VMODULES.
import os

const flags = ['-enable-globals', '-d', 'ui2_custom_rendering']

mut args := ['v']
args << flags
$if windows {
	args << ['-cc', 'gcc']
	args << ['-o', 'persian-calendar.exe']
} $else {
	args << ['-o', 'persian-calendar']
}
args << ['.']

println('building: ' + args.join(' '))
res := os.execute(args.join(' '))
if res.exit_code != 0 {
	eprintln(res.output)
	exit(1)
}
println('done')
