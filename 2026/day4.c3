module aoc2026::day4;
import std::io;
import std::time;

fn void main(String[] args)
{
	@pool()
	{
		Clock c = clock::now();
		io::printfn("Part1 answer: %d - completed in %s", part1(args[1]), c.mark());
		io::printfn("Part2 answer: %d - completed in %s", part2(args[1]), c.mark());
	};
}

fn int find_shortest_sequence(String code)
{
	for (sz size = 1; size < code.len; ++size)
	{
		bool incorrect  = false;
		String solution = string::tformat("%*c", size, '?');
		for (sz i; i < solution.len; ++i)
		{
			solution[i] = '?';
		}
		for (sz i; i < code.len && !incorrect; ++i)
		{
			if (code[i] == '?') continue;
			if (solution[i % solution.len] != '?' && solution[i % solution.len] != code[i]) incorrect = true;
			solution[i % solution.len] = code[i];
		}
		if (!incorrect) return solution.len;
	}
	return code.len;
}

fn int part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	int result;

	foreach (code : data) result += find_shortest_sequence(code);

	return result;
}

fn int part2(String file)
{
	String data = ((String)file::load_temp(file)!!).treplace("\n", "");

	return find_shortest_sequence(data);
}