module main

// Persian (Jalali) calendar conversion, port of the Borkowski algorithm used
// by jalaali-js. Exact for Jalaali years -61..3177 (Gregorian ~560..3798).

pub struct PDate {
pub:
	year  int
	month int // 1..12
	day   int  // 1..31
}

pub struct GDate {
pub:
	year  int
	month int // 1..12
	day   int
}

const breaks = [-61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, 1210, 1635, 2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178]

fn idiv(a int, b int) int {
	return a / b
}

fn imod(a int, b int) int {
	r := a % b
	if r < 0 {
		return r + b
	}
	return r
}

pub struct JalCal {
pub:
	leap  int
	gy    int
	march int
}

pub fn jal_cal(jy int) JalCal {
	gy := jy + 621
	mut leap_j := -14
	mut jp := breaks[0]
	mut jm := 0
	mut jump := 0
	for i in 1 .. breaks.len {
		jm = breaks[i]
		jump = jm - jp
		if jy < jm {
			break
		}
		leap_j = leap_j + idiv(jump, 33) * 8 + idiv(imod(jump, 33), 4)
		jp = jm
	}
	n := jy - jp
	leap_j = leap_j + idiv(n, 33) * 8 + idiv(imod(n, 33) + 3, 4)
	if imod(jump, 33) == 4 && jump - n == 4 {
		leap_j++
	}
	leap_g := idiv(gy, 4) - idiv((idiv(gy, 100) + 1) * 3, 4) - 150
	march := 20 + leap_j - leap_g
	// leap code: 0 means leap year
	mut adj := n
	if jump - n < 6 {
		adj = n - jump + idiv(jump + 4, 33) * 33
	}
	mut leap := imod(imod(adj + 1, 33) - 1, 4)
	if leap == -1 {
		leap = 4
	}
	return JalCal{ leap: leap, gy: gy, march: march }
}

pub fn is_persian_leap(y int) bool {
	return jal_cal(y).leap == 0
}

pub fn persian_month_days(y int, m int) int {
	if m <= 6 {
		return 31
	}
	if m <= 11 {
		return 30
	}
	return if is_persian_leap(y) { 30 } else { 29 }
}

pub fn g2d(gy int, gm int, gd int) int {
	mut d := idiv((gy + idiv(gm - 8, 6) + 100100) * 1461, 4) + idiv(153 * imod(gm + 9, 12) + 2, 5) + gd - 34840408
	d = d - idiv(idiv(gy + 100100 + idiv(gm - 8, 6), 100) * 3, 4) + 752
	return d
}

pub fn d2g(jdn int) GDate {
	mut j := 4 * jdn + 139361631
	j = j + idiv(idiv(4 * jdn + 183187720, 146097) * 3, 4) * 4 - 3908
	i := idiv(imod(j, 1461), 4) * 5 + 308
	gd := idiv(imod(i, 153), 5) + 1
	gm := imod(idiv(i, 153), 12) + 1
	gy := idiv(j, 1461) - 100100 + idiv(8 - gm, 6)
	return GDate{ year: gy, month: gm, day: gd }
}

pub fn j2d(jy int, jm int, jd int) int {
	r := jal_cal(jy)
	return g2d(r.gy, 3, r.march) + (jm - 1) * 31 - idiv(jm, 7) * (jm - 7) + jd - 1
}

pub fn d2j(jdn int) PDate {
	gy := d2g(jdn).year
	mut jy := if gy > 3177 { 3177 } else { gy - 621 }
	r := jal_cal(jy)
	jdn1f := g2d(r.gy, 3, r.march)
	mut k := jdn - jdn1f
	if k >= 0 {
		if k <= 185 {
			return PDate{ year: jy, month: 1 + idiv(k, 31), day: imod(k, 31) + 1 }
		}
		k -= 186
	} else {
		jy--
		k += 179
		if r.leap == 1 {
			k++
		}
	}
	return PDate{ year: jy, month: 7 + idiv(k, 30), day: imod(k, 30) + 1 }
}

pub fn gregorian_to_persian(gy int, gm int, gd int) PDate {
	return d2j(g2d(gy, gm, gd))
}

pub fn persian_to_gregorian(jy int, jm int, jd int) GDate {
	return d2g(j2d(jy, jm, jd))
}

// Weekday, Saturday = 0
pub fn weekday_from_jdn(jdn int) int {
	return (imod(jdn, 7) + 2) % 7
}

pub fn persian_weekday(jy int, jm int, jd int) int {
	return weekday_from_jdn(j2d(jy, jm, jd)) % 7
}

// Hijri (tabular Islamic) calendar via Julian Day Number.
const hijri_epoch_jdn = 1948440

fn hijri_to_jdn(hy int, hm int, hd int) int {
	days_before_year := 354 * (hy - 1) + idiv(3 + 11 * hy, 30)
	days_before_month := 29 * (hm - 1) + idiv(hm, 2)
	return hijri_epoch_jdn + days_before_year + days_before_month + hd - 1
}

pub fn gregorian_to_hijri(gy int, gm int, gd int) (int, int, int) {
	return jdn_to_hijri(g2d(gy, gm, gd))
}

pub fn jdn_to_hijri(jdn int) (int, int, int) {
	mut hy := idiv(jdn - hijri_epoch_jdn, 355)
	if hy < 1 {
		hy = 1
	}
	for hijri_to_jdn(hy + 1, 1, 1) <= jdn {
		hy++
	}
	for hijri_to_jdn(hy, 1, 1) > jdn {
		hy--
	}
	mut hm := 1
	for hm < 12 && hijri_to_jdn(hy, hm + 1, 1) <= jdn {
		hm++
	}
	hd := jdn - hijri_to_jdn(hy, hm, 1) + 1
	return hy, hm, hd
}
