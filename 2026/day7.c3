module aoc2026::day7;
import std::io;
import std::time;
import std::collections;

fn void main(String[] args)
{
	@pool()
	{
		Clock c = clock::now();
		io::printfn("Part1 answer: %s - completed in %s", part1(args[1]), c.mark());
		io::printfn("Part2 answer: %s - completed in %s", part2(args[1]), c.mark());
	};
}

alias OffsetInstruction = List{Triple{String, int[<2>], String}};

fn String part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	HashMap{String, int[<2>]} locations;
	locations.tinit();
	OffsetInstruction offsets;
	offsets.tinit();
	List{String[3]} betweens;
	betweens.tinit();

	foreach (line : data)
	{
		String index = line.tsplit(" ", 2)[0];
		line = line.tsplit(" ", 2)[1];
		if (line.starts_with("is at"))
		{
			String[] numbers = line.strip_prefix("is at ").tsplit(",", 2);
			locations.set(index, { numbers[0].to_int()!!, numbers[1].to_int()!! });
		}
		else if ((line.starts_with("is between")))
		{
			String[] values = line.strip_prefix("is between ").tsplit(" ", 3);
			betweens.push({ index, values[0], values[2] });
		}
		else
		{
			String[] values  = line.strip_prefix("is ").tsplit(" ", 3);
			String[] numbers = values[0].tsplit(",");
			offsets.push({ index, { numbers[0].to_int()!!, numbers[1].to_int()!! }, values[2] });
		}
	}

	while (true)
	{
		if (locations.has_key("SHOVEL")) return string::tformat("%d,%d", ...locations.get("SHOVEL")!!);
		if (offsets.len() + betweens.len() == 0) unreachable();
		for (sz i = offsets.len(); i > 0; --i)
		{
			if (locations.has_key(offsets[^i].third))
			{

				locations.set(offsets[^i].first, locations.get(offsets[^i].third)!! + offsets[^i].second);
				offsets.remove_at(offsets.len() - i);
			}
		}
		for (sz i = betweens.len(); i > 0; --i)
		{
			if (locations.has_key(betweens[^i][1]) && locations.has_key(betweens[^i][2]))
			{

				locations.set(betweens[^i][0], (locations.get(betweens[^i][1])!! + locations.get(betweens[^i][2])!!) / 2);
				betweens.remove_at(betweens.len() - i);
			}
		}
	}
}

alias OffsetMap = HashMap{Pair{String, String}, int[<2>]};

macro uint Pair{String, String}.hash(self)
{
	String concatinated = self.first.tconcat(self.second);
	defer concatinated.free(tmem);
	return concatinated.hash();
}

fn String part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	HashMap{String, int[<2>]} locations;
	locations.tinit();
	OffsetMap offsets;
	offsets.tinit();
	List{String[3]} betweens;
	betweens.tinit();

	foreach (line : data)
	{
		String index = line.tsplit(" ", 2)[0];
		line = line.tsplit(" ", 2)[1];
		if (line.starts_with("is at"))
		{
			String[] numbers = line.strip_prefix("is at ").tsplit(",", 2);
			locations.set(index, { numbers[0].to_int()!!, numbers[1].to_int()!! });
		}
		else if ((line.starts_with("is between")))
		{
			String[] values = line.strip_prefix("is between ").tsplit(" ", 3);
			betweens.push({ values[0], index, values[2] });
			betweens.push({ values[2], index, values[0] });
		}
		else
		{
			String[] values  = line.strip_prefix("is ").tsplit(" ", 3);
			String[] numbers = values[0].tsplit(",");
			offsets.set({ values[2], index }, { numbers[0].to_int()!!, numbers[1].to_int()!! });
			offsets.set({ index, values[2] }, { -numbers[0].to_int()!!, -numbers[1].to_int()!! });
		}
	}

	foreach (between_a : betweens)
	{
		foreach (between_b : betweens)
		{
			if (between_a == between_b) continue;
			if (between_a[0] == between_b[0] && between_a[2] == between_b[2] && between_a[1] != between_b[1])
			{
				offsets.set({ between_a[1], between_b[1] }, { 0, 0 });
			}
			if (between_a[0] == between_b[0] && between_a[1] == between_b[1] && between_a[2] != between_b[2])
			{
				offsets.set({ between_a[2], between_b[2] }, { 0, 0 });
			}
			if (offsets.has_key({ between_a[0], between_b[0] }) && offsets.has_key({ between_a[2], between_b[2] }))
			{
				offsets.set(
					{ between_a[1], between_b[1] },
					(offsets.get({ between_a[0], between_b[0] })!! + offsets.get({ between_a[2], between_b[2] })!!) / 2
				);
			}
		}
	}

	sz prev_len = -1;
	while (true)
	{
		prev_len = locations.len();
		if (locations.has_key("X")) return string::tformat("%d,%d", ...locations.get("X")!!);
		// Apply offsets
		foreach (offset_key : offsets.key_iter())
		{
			if (locations.has_key(offset_key.first) && !locations.has_key(offset_key.second))
			{
				locations.set(offset_key.second, locations.get(offset_key.first)!! + offsets.get(offset_key)!!);
			}
		}

		// Apply betweens
		foreach (between : betweens)
		{
			if (locations.has_key(between[0]) && locations.has_key(between[2]) && !locations.has_key(between[1]))
			{
				locations.set(between[1], (locations.get(between[0])!! + locations.get(between[2])!!) / 2);
			}
			if (locations.has_key(between[0]) && locations.has_key(between[1]) && !locations.has_key(between[2]))
			{
				locations.set(between[2], 2 * locations.get(between[1])!! - locations.get(between[0])!!);
			}
		}

		if (prev_len == locations.len()) return "Could not find X";
	}
}