package emmet

import "core:os"
import "core:fmt"
import "core:strings"

main :: proc() {
	if len(os.args) != 2 do return

	text := eval(os.args[1])
	defer delete(text)

	fmt.print(strings.trim_space(text))
}
