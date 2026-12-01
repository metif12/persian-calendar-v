module main

import time
import ui2
import fashape

__global g_app &App

const win_w = 380
const win_h = 580

const persian_months = ['فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', 'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند']
const weekday_names = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']

pub struct App {
pub mut:
	year  int
	month int
	day   int
	sel_y int
	sel_m int
	sel_d int
}

fn (a &App) fa(s string) string {
	return fashape.sh_auto(s)
}

fn fst(size f64, color u32, bold bool) ui2.TextStyle {
	return ui2.TextStyle{
		color:       color
		size:        size
		bold:        bold
		font_family: 'Segoe UI'
	}
}

// We keep ASCII digits: the lightweight shaper used by the custom renderer
// reverses Persian-Indic digit runs (they sit in the Arabic Unicode block),
// which would display "10" as "01". Latin digits stay LTR inside RTL text.
fn to_fa_digits(s string) string {
	return s
}

fn is_holiday(m int, d int) bool {
	hols := [
		[1, 1], [1, 2], [1, 3], [1, 4], [1, 12], [1, 13],
		[3, 14], [3, 15], [8, 13], [9, 19], [11, 22],
	]
	for h in hols {
		if h[0] == m && h[1] == d {
			return true
		}
	}
	return false
}

fn first_day_offset(y int, m int) int {
	return persian_weekday(y, m, 1)
}

fn build_ui() ui2.Element {
	g := g_app
	if g == unsafe { nil } {
		return ui2.screen(u32(0xF5F5F5), [
			ui2.label('', 'loading', ui2.rect(20, 20, 200, 30), fst(14, u32(0x222222), false)),
		])
	}
	mut children := []ui2.Element{}
	// Header background
	children << ui2.view('', ui2.rect(0, 0, win_w, 70), ui2.BoxStyle{ bg: u32(0x1976D2) }, [])
	// Title
	children << ui2.label('title', g.fa(persian_months[g.month - 1]), ui2.rect(55, 18, 70, 30), fst(18, u32(0xFFFFFF), true))
	children << ui2.label('year', g.year.str(), ui2.rect(130, 20, 120, 26), fst(16, u32(0xFFFFFF), true))
	// Prev (right side in RTL? use left/right buttons)
	children << ui2.button('prev', '◀', ui2.rect(10, 18, 40, 34), ui2.BoxStyle{ bg: u32(0x1565C0), radius: 6 }, fst(16, u32(0xFFFFFF), true))
	children << ui2.button('next', '▶', ui2.rect(win_w - 50, 18, 40, 34), ui2.BoxStyle{ bg: u32(0x1565C0), radius: 6 }, fst(16, u32(0xFFFFFF), true))
	children << ui2.button('today', g.fa('امروز'), ui2.rect(win_w / 2 - 40, 52, 80, 26), ui2.BoxStyle{ bg: u32(0x42A5F5), radius: 6 }, fst(12, u32(0xFFFFFF), false))

	// Weekday header row
	y0 := 80.0
	for i in 0 .. 7 {
		x := f64(i) * (win_w / 7.0)
		children << ui2.label('wd${i}', g.fa(weekday_names[i]), ui2.rect(x, y0, win_w / 7.0, 24), fst(13, u32(0x555555), true))
	}

	// Grid
	grid_y := y0 + 28
	cell_w := win_w / 7.0
	cell_h := 46.0
	days_in_month := persian_month_days(g.year, g.month)
	offset := first_day_offset(g.year, g.month) // 0=Sat
	// offset is weekday of day1; columns Sat..Fri => index offset
	for row in 0 .. 6 {
		for col in 0 .. 7 {
			pos := row * 7 + col
			daynum := pos - offset + 1
			if daynum < 1 || daynum > days_in_month {
				continue
			}
			x := f64(col) * cell_w
			y := grid_y + f64(row) * cell_h
			// selected?
			sel := daynum == g.sel_d && g.month == g.sel_m && g.year == g.sel_y
			today_check := is_today(g.year, g.month, daynum)
			bg := if sel { u32(0x1976D2) } else if today_check { u32(0xBBDEFB) } else { u32(0xFFFFFF) }
			txt_color := if sel { u32(0xFFFFFF) } else { u32(0x222222) }
			// holiday dot
			children << ui2.view('cellbg${daynum}', ui2.rect(x + 2, y + 2, cell_w - 4, cell_h - 4), ui2.BoxStyle{ bg: bg, radius: 6 }, [])
			label_txt := to_fa_digits(daynum.str())
			children << ui2.button('day_${daynum}', g.fa(label_txt), ui2.rect(x + 2, y + 2, cell_w - 4, cell_h - 4), ui2.BoxStyle{ bg: bg, radius: 6 }, fst(16, txt_color, today_check))
			if is_holiday(g.month, daynum) {
				children << ui2.view('hol${daynum}', ui2.rect(x + cell_w / 2 - 3, y + cell_h - 8, 6, 6), ui2.BoxStyle{ bg: u32(0xE53935), radius: 3 }, [])
			}
		}
	}

	// Footer info
	footer_y := grid_y + 6 * cell_h + 10
	children << ui2.view('', ui2.rect(10, footer_y, win_w - 20, 110), ui2.BoxStyle{ bg: u32(0xFFFFFF), radius: 8 }, [])
	// selected date details
	gd := persian_to_gregorian(g.sel_y, g.sel_m, g.sel_d)
	hj_y, hj_m, hj_d := gregorian_to_hijri(gd.year, gd.month, gd.day)
	info1 := persian_months[g.sel_m - 1] + ' ' + to_fa_digits(g.sel_d.str()) + ' ' + to_fa_digits(g.sel_y.str())
	info2 := 'میلادی: ' + to_fa_digits(gd.day.str()) + '/' + to_fa_digits(gd.month.str()) + '/' + to_fa_digits(gd.year.str())
	info3 := 'هجری: ' + to_fa_digits(hj_d.str()) + '/' + to_fa_digits(hj_m.str()) + '/' + to_fa_digits(hj_y.str())
	wd := persian_weekday(g.sel_y, g.sel_m, g.sel_d)
	wdname := weekday_full(wd)
	children << ui2.label('sel1', g.fa(info1), ui2.rect(20, footer_y + 8, win_w - 40, 24), fst(16, u32(0x1976D2), true))
	children << ui2.label('selwd', g.fa(wdname), ui2.rect(20, footer_y + 32, win_w - 40, 20), fst(13, u32(0x555555), false))
	children << ui2.label('sel2', g.fa(info2), ui2.rect(20, footer_y + 54, win_w - 40, 20), fst(13, u32(0x222222), false))
	children << ui2.label('sel3', g.fa(info3), ui2.rect(20, footer_y + 76, win_w - 40, 20), fst(13, u32(0x222222), false))

	return ui2.screen(u32(0xF5F5F5), children)
}

fn is_today(y int, m int, d int) bool {
	now := time.now()
	p := gregorian_to_persian(now.year, int(now.month), now.day)
	return p.year == y && p.month == m && p.day == d
}

fn weekday_full(wd int) string {
	// wd 0=Saturday
	names := ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه']
	if wd >= 0 && wd < 7 {
		return names[wd]
	}
	return ''
}

fn handle_ui(event string) {
	mut g := g_app
	if g == unsafe { nil } {
		return
	}
	mut changed := false
	if event == 'prev' {
		g.month--
		if g.month < 1 {
			g.month = 12
			g.year--
		}
		changed = true
	} else if event == 'next' {
		g.month++
		if g.month > 12 {
			g.month = 1
			g.year++
		}
		changed = true
	} else if event == 'today' {
		now := time.now()
		p := gregorian_to_persian(now.year, int(now.month), now.day)
		g.year = p.year
		g.month = p.month
		g.day = p.day
		g.sel_y = p.year
		g.sel_m = p.month
		g.sel_d = p.day
		changed = true
	} else if event.starts_with('day_') {
		n := event[4..].int()
		g.sel_y = g.year
		g.sel_m = g.month
		g.sel_d = n
		changed = true
	}
	if changed {
		ui2.request_refresh()
	}
}

fn main() {
	now := time.now()
	p := gregorian_to_persian(now.year, int(now.month), now.day)
	g_app = &App{
		year:  p.year
		month: p.month
		day:   p.day
		sel_y: p.year
		sel_m: p.month
		sel_d: p.day
	}
	ui2.run_window_with_options(ui2.WindowOptions{
		title:   'Persian Calendar'
		width:   win_w
		height:  win_h
		refresh: .on_demand
	}, build_ui, handle_ui)
}