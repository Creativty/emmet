package emmet

import "core:strings"

Element :: struct {
	tag: string,
	id: string,
	class: [dynamic]string,
	attributes: map[string]string,
	is_text_node: bool,

	repeat: uint,
	parent: ^Element,
	sibling: ^Element,
	children: [dynamic]^Element,
}

new_element :: proc(parent: ^Element = nil, sibling: ^Element = nil, is_text_node := false) -> ^Element {
	elem := new(Element)

	elem.tag = "div"
	elem.repeat = 1
	elem.is_text_node = is_text_node

	elem.class = make([dynamic]string)
	elem.attributes = make(map[string]string)

	elem.children = make([dynamic]^Element)

	elem.parent = parent
	if parent != nil {
		append(&parent.children, elem)
	}

	if sibling != nil {
		sibling.sibling = elem
		elem.parent = sibling.parent
	}

	return elem
}

write_element :: proc(elem: ^Element, w: ^strings.Builder, indent := 0)  {
	if elem == nil do return

	for iter := uint(0); iter < elem.repeat; iter += 1 {
		if elem.is_text_node {
			strings.write_string(w, elem.tag)
			continue
		}

		for _ in 0..<indent do strings.write_byte(w, '\t')
		strings.write_byte(w, '<')
		strings.write_string(w, elem.tag)

		if elem.id != "" {
			strings.write_string(w, " id=\"")
			strings.write_string(w, elem.id)
			strings.write_byte(w, '"')
		}

		if len(elem.class) > 0 {
			strings.write_string(w, " class=\"")
			for i := 0; i < len(elem.class); i += 1 {
				if i > 0 {
					strings.write_byte(w, ' ')
				}

				strings.write_string(w, elem.class[i])
			}
			strings.write_byte(w, '"')
		}

		for key, value in elem.attributes {
			strings.write_byte(w, ' ')
			strings.write_string(w, key)
			strings.write_byte(w, '=')
			strings.write_byte(w, '"')
			strings.write_string(w, value)
			strings.write_byte(w, '"')
		}
		strings.write_byte(w, '>')

		// TODO(xenobas): innerText
		for child in elem.children {
			if !child.is_text_node do strings.write_byte(w, '\n')

			write_element(child, w, indent = indent + 1)
		}

		if len(elem.children) > 0 {
			for _ in 0..<indent do strings.write_byte(w, '\t')
		}
		strings.write_string(w, "</")
		strings.write_string(w, elem.tag)
		strings.write_string(w, ">\n")
	}
	write_element(elem.sibling, w, indent)
}

