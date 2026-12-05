module aoc2026::day5;
import std::io;
import std::time;
import std::collections;
import std::math;

import std::sort;

fn void main(String[] args)
{
	@pool()
	{
		Clock c = clock::now();
		io::printfn("Part1 answer: %d - completed in %s", part1(args[1]), c.mark());
		io::printfn("Part2 answer: %d - completed in %s", part2(args[1]), c.mark());
	};
}

fn int append(int input, String append) => string::tformat("%d%s", input, append).to_int()!!;

fn int replace(int input, String[2] replace) => string::tformat("%d", input).treplace(replace[0], replace[1])
	.to_int()!!;

fn int octal(int input)
{
	int result;
	for (sz i; input; ++i)
	{
		result += (int)math::exp10(i) * (input % 8);
		input /= 8;
	}
	return result;
}

fn int backspace(int input)
{
	String removed = string::tformat("%d", input)[..^2];
	return removed.len ? removed.to_int()!! : 9;
}


fn int part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit(" ");

	List{String} appends;
	appends.tinit();
	List{int} multiplies;
	multiplies.tinit();
	List{int} devides;
	devides.tinit();
	int octals, backspaces;
	List{String[2]} replaces;
	replaces.tinit();

	HashSet{int} results;
	results.tinit();

	foreach (instruction : data)
	{
		instruction = instruction[1..^2];
		if (instruction == "oct")
		{
			octals++;
		}
		else if (instruction == "bksp")
		{
			backspaces++;
		}
		else if (instruction[0] == '*')
		{
			multiplies.push(instruction[1..].to_int()!!);
		}
		else if (instruction[0] == '/')
		{
			devides.push(instruction[1..].to_int()!!);
		}
		else if (instruction.contains("->"))
		{
			replaces.push({ instruction.tsplit("->")[0], instruction.tsplit("->")[1] });
		}
		else
		{
			appends.push(instruction);
		}
	}

	sz total_instructions = appends.len() + multiplies.len() + devides.len() + replaces.len() + octals + backspaces;

	for (sz i; i < total_instructions; ++i)
	{
		for (sz j; j < total_instructions; ++j)
		{
			for (sz k; k < total_instructions; ++k)
			{
				int result = 0;
				foreach (instruction : (sz[]) { i, j, k })
				{
					if (instruction > appends.len() - 1)
					{
						instruction -= appends.len();
					}
					else
					{
						result = append(result, appends[instruction]);
						continue;
					}
					if (instruction > multiplies.len() - 1)
					{
						instruction -= multiplies.len();
					}
					else
					{
						result *= multiplies[instruction];
						continue;
					}
					if (instruction > devides.len() - 1)
					{
						instruction -= devides.len();
					}
					else
					{
						result /= devides[instruction];
						continue;
					}
					if (instruction > replaces.len() - 1)
					{
						instruction -= replaces.len();
					}
					else
					{
						result = replace(result, replaces[instruction]);
						continue;
					}
					if (instruction > (sz)octals - 1)
					{
						instruction -= octals;
					}
					else
					{
						result = octal(result);
						continue;
					}
					if (instruction > (sz)backspaces - 1)
					{
						instruction -= backspaces;
					}
					else
					{
						result = backspace(result);
						continue;
					}
					unreachable();
				}
				results.add(result);
			}
		}
	}

	return array::@sum(results.tvalues());
}

fn int part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit(" ");

	List{String} appends;
	appends.tinit();
	List{int} multiplies;
	multiplies.tinit();
	List{int} devides;
	devides.tinit();
	int octals, backspaces;
	List{String[2]} replaces;
	replaces.tinit();

	HashSet{int} results;
	results.tinit();

	foreach (instruction : data)
	{
		instruction = instruction[1..^2];
		if (instruction == "oct")
		{
			octals++;
		}
		else if (instruction == "bksp")
		{
			backspaces++;
		}
		else if (instruction[0] == '*')
		{
			multiplies.push(instruction[1..].to_int()!!);
		}
		else if (instruction[0] == '/')
		{
			devides.push(instruction[1..].to_int()!!);
		}
		else if (instruction.contains("->"))
		{
			replaces.push({ instruction.tsplit("->")[0], instruction.tsplit("->")[1] });
		}
		else
		{
			appends.push(instruction);
		}
	}

	sz total_instructions = appends.len() + multiplies.len() + devides.len() + replaces.len() + octals + backspaces;

	List{int} stack;
	stack.tinit();
	stack.push(0);

	while (stack.len())
	{
		int input = stack.pop_first()!!;
		for (sz i; i < total_instructions; ++i)
		{
			sz instruction = i;
			if (instruction > appends.len() - 1)
			{
				instruction -= appends.len();
			}
			else
			{
				int result = append(input, appends[instruction]);
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			if (instruction > multiplies.len() - 1)
			{
				instruction -= multiplies.len();
			}
			else
			{
				int result = input * multiplies[instruction];
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			if (instruction > devides.len() - 1)
			{
				instruction -= devides.len();
			}
			else
			{
				int result = input / devides[instruction];
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			if (instruction > replaces.len() - 1)
			{
				instruction -= replaces.len();
			}
			else
			{
				int result = replace(input, replaces[instruction]);
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			if (instruction > (sz)octals - 1)
			{
				instruction -= octals;
			}
			else
			{
				int result = octal(input);
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			if (instruction > (sz)backspaces - 1)
			{
				instruction -= backspaces;
			}
			else
			{
				int result = backspace(input);
				if(result < 10000 && !results.contains(result)){
					results.add(result);
					stack.push(result);
				}
				continue;
			}
			unreachable();
		}
	}

	for (sz i; i < total_instructions; ++i)
	{
		for (sz j; j < total_instructions; ++j)
		{
			for (sz k; k < total_instructions; ++k)
			{
				int result = 0;

				results.add(result);
			}
		}
	}

	return array::@sum(results.tvalues());
}