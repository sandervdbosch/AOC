module aoc2026::day2;
import std::io;
import std::time;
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

fn int part1(String file)
{
	String data = ((String)file::load_temp(file)!!);

	String waypoints = "roygbv";
	char current     = 'r';

	int result = 0;

	foreach (waypoint : data)
	{
		if (waypoint == current)
		{
			result += 6;
		}
		else
		{
			int distance = (int)(waypoints.index_of_char(waypoint)!! - waypoints.index_of_char(current)!!);
			result += distance < 0 ? distance + 6 : distance;
			current = waypoint;
		}
	}

	return result;
}

fn int part2(String file)
{
	String data = ((String)file::load_temp(file)!!);

	String waypoints = "roygbv";
	char current     = 'r';

	mergesort(&data, fn sz (char a, char b) => "rvbgyo".index_of_char(a)!! - "rvbgyo".index_of_char(b)!!);

	int result = 0;

	foreach (waypoint : data)
	{
		if (waypoint == current)
		{
			result += 6;
		}
		else
		{
			int distance = (int)(waypoints.index_of_char(waypoint)!! - waypoints.index_of_char(current)!!);
			result += distance < 0 ? distance + 6 : distance;
			current = waypoint;
		}
	}

	return result;
}