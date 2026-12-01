module main

fn test_gregorian_to_persian_today() {
	p := gregorian_to_persian(2026, 12, 1)
	assert p.year == 1405
	assert p.month == 9
	assert p.day == 10
}

fn test_persian_to_gregorian_round_trip() {
	cases := [
		[2026, 4, 11],
		[2026, 3, 21],
		[2026, 12, 1],
		[2024, 2, 29],
		[2016, 4, 11],
	]
	for c in cases {
		p := gregorian_to_persian(c[0], c[1], c[2])
		g := persian_to_gregorian(p.year, p.month, p.day)
		assert g.year == c[0]
		assert g.month == c[1]
		assert g.day == c[2]
	}
}

fn test_persian_month_lengths() {
	assert persian_month_days(1405, 1) == 31
	assert persian_month_days(1405, 7) == 30
	assert persian_month_days(1405, 12) == 29
	assert persian_month_days(1395, 12) == 30
}

fn test_weekday_saturday_based() {
	// 2026-12-01 is a Tuesday -> index 3 (Sat=0)
	assert persian_weekday(1405, 9, 10) == 3
	assert persian_weekday(1405, 1, 1) == 0 // 1405 Nowruz was a Saturday
}
