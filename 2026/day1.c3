module aoc2026::day1;
import std::io;
import std::time;
import std::math;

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

	int[] amounts = mem::temp_array(int, (sz)math::exp10(data[0].len));

	foreach(number : data) amounts[number.to_int()!!]++;

	int result = 1;

	for(sz i; i < 3; ++i){
		int highest, highest_idx;
		foreach(j, number : amounts){
			if (number > highest){
				highest = number;
				highest_idx = (int) j;
			}
		}
		amounts[highest_idx] = 0;
		result *= highest_idx;
	}

	return result;
}

fn int part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	int[] amounts = mem::temp_array(int, (sz)math::exp10(data[0].len));

	foreach(number : data) amounts[number.to_int()!!]++;

	int result = 1;

	for(sz i; i < 3; ++i){
		int lowest, lowest_idx;
		lowest = int::max;
		foreach(j, number : amounts){
			if (number && number < lowest){
				lowest = number;
				lowest_idx = (int) j;
			}
		}
		amounts[lowest_idx] = int::max;
		result *= lowest_idx;
	}

	return result;
}
