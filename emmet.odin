package emmet

import "core:strings"
import "core:strconv"

parse :: proc(expr: string) -> ^Element {
	root := new_element()
	elem := root

	did_climb_up: bool
	for i := 0; i < len(expr); {
		if did_climb_up && expr[i] != '^' {
			elem = new_element(sibling = elem)
		}

		switch expr[i] {
		case '[':
			span := 1
			for span < len(expr[i:]) {
				defer span += 1
				if expr[i + span] == ']' do break
			}
			defer i += span

			attrs := expr[i + 1:][:span - 2]
			for cursor := 0; cursor < len(attrs); {
				if attrs[cursor] == ' ' {
					cursor += 1
					continue
				}

				name, value := take_word(attrs[cursor:]), ""
				cursor += len(name)

				if take_symbol(attrs[cursor:], '=') {
					cursor += 1

					switch {
					case take_symbol(attrs[cursor:], '"'):
						value = take_until(attrs[cursor + 1:], '"')
						cursor += len(value) + 2
					case take_symbol(attrs[cursor:], '\''):
						value = take_until(attrs[cursor + 1:], '\'')
						cursor += len(value) + 2
					case:
						value = take_word(attrs[cursor:])
						cursor += len(value)
					}
				}

				elem.attributes[name] = value
			}
		case '{':
			span := 1
			for span < len(expr[i:]) {
				defer span += 1
				if expr[i + span] == '}' do break
			}
			defer i += span

			text := new_element(parent = elem, is_text_node = true)
			text.tag = expr[i + 1:][:span - 2]
		case '^':
			if elem.parent == nil do continue
			elem = elem.parent
			did_climb_up = true

			defer i += 1
		case '>':
			elem = new_element(parent = elem)
			defer i += 1
		case '+':
			elem = new_element(sibling = elem)
			defer i += 1
		case '*':
			repeat := take_number(expr[i+1:])
			defer i += len(repeat) + 1

			elem.repeat = strconv.parse_uint(repeat) or_continue
		case '#':
			id := take_word(expr[i+1:])
			defer i += len(id) + 1

			elem.id = id
		case '.':
			class := take_word(expr[i+1:])
			defer i += len(class) + 1

			append(&elem.class, class)
		case:
			tag := take_word(expr[i:])
			if tag == "" do i += 1
			else {
				elem.tag = tag
				i += len(elem.tag)
			}
		}
	}
	return root
}

eval :: proc(expr: string) -> string {
	root := parse(expr)

	w := strings.builder_make()
	write_element(root, &w)
	return strings.clone(strings.to_string(w))
}
