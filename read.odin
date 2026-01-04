package emmet

take_symbol :: proc(expr: string, symbol: byte) -> bool {
	return len(expr) > 0 && expr[0] == symbol
}

take_number :: proc(expr: string) -> string {
	for i := 0; i < len(expr); i += 1 {
		switch expr[i] {
		case '0'..='9':
		case:
			return expr[:i]
		}
	}
	return expr
}

take_word :: proc(expr: string) -> string {
	for i := 0; i < len(expr); i += 1 {
		switch expr[i] {
		case 'a'..='z', 'A'..='Z', '0'..='9', '-', '_':
		case:
			return expr[:i]
		}
	}
	return expr
}

take_until :: proc(expr: string, end: byte) -> string {
	span := 0
	for ; span < len(expr); span += 1 {
		if expr[span] == end do break
	}
	return expr[:span]
}
