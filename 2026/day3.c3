module aoc2026::day3;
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

fn int part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");
	int result;

	foreach (i, row : data)
	{
		foreach (j, column : row)
		{
			for (sz size = 1; size < row.len - max(i, j); ++size)
			{
				if (data[i][j] == '#' && data[i + size][j] == '#' && data[i][j + size] == '#'
					&& data[i + size][j + size] == '#') result++;
			}
		}
	}
	return result;
}

fn int part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");
	int result;

	foreach (i, row : data)
	{
		foreach (j, column : row)
		{
			for (sz size = 1; size < row.len - min(i, j); ++size)
			{
				for (sz k = size; k; --k)
				{
					sz l = size - k;
					if (i + k > row.len - 1 || i - l < 0 || j + l + k > row.len - 1) continue;
					if (data[i][j] == '#' && data[i + k][j + l] == '#' && data[i - l][j + k] == '#'
						&& data[i + k - l][j + l + k] == '#') result++;
				}
			}
		}
	}
	return result;
}