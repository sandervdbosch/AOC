module aoc2026::day8;
import std::io;
import std::time;
import std::collections;
import std::math;

fn void main(String[] args)
{
	@pool()
	{
		Clock c = clock::now();
		io::printfn("Part1 answer: %s - completed in %s", part1(args[1]), c.mark());
		io::printfn("Part2 answer: %s - completed in %s", part2(args[1]), c.mark());
	};
}

fn String part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	String seed = data[0][6..];
	sz index    = data[1][16..].to_int()!!;
	sz length   = data[2][17..].to_int()!!;

	List{char} tape;
	tape.tinit_with_array(seed);

	for (sz i = 1;; ++i)
	{
		if (tape.len() > index + length) return (String)tape.to_tarray()[index - 1:length];
		foreach_r (character : tape.array_view()[i - 1:i])
		{
			tape.push(character);
		}
	}
}

fn String part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	String seed = data[0][6..];
	sz index    = data[1][16..].to_int()!!;
	sz length   = data[2][17..].to_int()!!;

	DString result;
	result.tinit();
	
	for(sz i; i < length; ++i){
		long goal_index = index + i + 100_000_000_000_000;
		while (goal_index > seed.len)
		{
			long n_steps                 = (long)math::ceil((-1 + math::sqrt(8 * (goal_index - seed.len) + 1)) / 2);
			long index_of_new_value      = seed.len + (n_steps * (n_steps - 1) / 2);
			long index_of_original_value = n_steps + n_steps - goal_index + index_of_new_value;
			goal_index = index_of_original_value;
		}
		result.append_char(seed[goal_index - 1]);
	}

	return result.str_view();
}