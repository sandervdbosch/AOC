module aoc2026::day6;
import std::io;
import std::time;
import std::collections;
import std::math;

fn void main(String[] args)
{
	@pool()
	{
		Clock c = clock::now();
		io::printfn("Part1 answer: %d - completed in %s", part1(args[1]), c.mark());
		io::printfn("Part2 answer: %s - completed in %s", part2(args[1]), c.mark());
	};
}

alias LightsMap = HashMap{int, List{int}};

fn int part1(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	LightsMap lights;
	lights.tinit();

	foreach (instruction : data)
	{
		int light = instruction.tsplit("-")[0].to_int()!!;
		if (!lights.has_key(light))
		{
			List{int} connections;
			connections.tinit();
			lights.set(light, connections);
		}
		List{int}* connections = lights.get_ref(light)!!;
		foreach (connection : instruction.tsplit("-")[1].tsplit(","))
		{
			if (!connections.contains(connection.to_int()!!)) connections.push(connection.to_int()!!);
			if (!lights.has_key(connection.to_int()!!))
			{
				List{int} connection_list;
				connection_list.tinit();
				lights.set(connection.to_int()!!, connection_list);
			}
			List{int}* connection_list = lights.get_ref(connection.to_int())!!;
			if (!connection_list.contains(light)) connection_list.push(light);
		}
	}

	sz side_length = (sz)math::sqrt(lights.len());

	HashSet{int} corners;
	corners.tinit();
	HashSet{int} edges;
	edges.tinit();
	HashSet{int} centers;
	centers.tinit();

	lights.@each(; key, value)
	{
		if (value.len() == 2) corners.add(key);
		if (value.len() == 3) edges.add(key);
		if (value.len() == 4) centers.add(key);
	};

	int[] edge_line;
	int first_corner = corners.tvalues()[0];

	List{int[]} stack;
	stack.tinit();
	stack.push({ first_corner, lights.get(first_corner)!![0] });

	while (stack.len())
	{
		int[] current_array = stack.pop_first()!!;
		List{int} current;
		current.tinit();
		defer current.free();
		foreach (connection : lights.get(current_array[^1])!!)
		{
			current.free();
			current.push_all(current_array);
			if (current.len() > side_length && current[0] == connection)
			{
				current.push(connection);
				edge_line = current.to_tarray();
				break;
			}
			if (current.contains(connection)) continue;
			if (centers.contains(connection)) continue;
			current.push(connection);
			stack.push(current.to_tarray());
		}
	}
	stack.free();

	sz center_idx = (side_length + 1) / 2 - 1;

	HashSet{int} center_a;
	HashSet{int} center_b;
	center_a.tinit();
	center_b.tinit();
	defer
	{
		center_a.free();
		center_b.free();
	}

	List{int} center_stack;
	center_stack.tinit();
	center_stack.push(edge_line[center_idx]);
	center_a.add(edge_line[center_idx]);
	center_stack.push(edge_line[^side_length + center_idx]);
	center_b.add(edge_line[^side_length + center_idx]);

	while (center_stack.len())
	{
		HashSet{int} intersection = center_a.tintersection(&center_b);
		if (intersection.len()) return intersection.tvalues()[0];
		intersection.free();
		List{int} next;
		next.tinit();
		defer next.free();
		foreach (entry : center_stack)
		{
			foreach (connection : lights.get(entry)!!)
			{
				if (center_a.contains(entry) && center_a.contains(connection)) continue;
				if (center_b.contains(entry) && center_b.contains(connection)) continue;
				if (!centers.contains(connection)) continue;
				if (center_a.contains(entry))
				{
					center_a.add(connection);
				}
				else if (center_b.contains(entry))
				{
					center_b.add(connection);
				}
				else
				{
					unreachable();
				}
				next.push(connection);
			}
		}
		center_stack.free();
		center_stack.add_all(&next);
		next.free();
	}

	unreachable();
}

fn String part2(String file)
{
	String[] data = ((String)file::load_temp(file)!!).tsplit("\n");

	LightsMap lights;
	lights.tinit();

	foreach (instruction : data)
	{
		int light = instruction.tsplit("-")[0].to_int()!!;
		if (!lights.has_key(light))
		{
			List{int} connections;
			connections.tinit();
			lights.set(light, connections);
		}
		List{int}* connections = lights.get_ref(light)!!;
		foreach (connection : instruction.tsplit("-")[1].tsplit(","))
		{
			if (!connections.contains(connection.to_int()!!)) connections.push(connection.to_int()!!);
			if (!lights.has_key(connection.to_int()!!))
			{
				List{int} connection_list;
				connection_list.tinit();
				lights.set(connection.to_int()!!, connection_list);
			}
			List{int}* connection_list = lights.get_ref(connection.to_int())!!;
			if (!connection_list.contains(light)) connection_list.push(light);
		}
	}

	sz side_length = (sz)math::sqrt(lights.len());

	HashMap{int, int[<2>]} locations;
	locations.tinit();

	HashSet{int} corners;
	corners.tinit();
	HashSet{int} edges;
	edges.tinit();
	HashSet{int} centers;
	centers.tinit();

	lights.@each(; key, value)
	{
		if (value.len() == 2) corners.add(key);
		if (value.len() == 3) edges.add(key);
		if (value.len() == 4) centers.add(key);
	};

	locations.set(corners.tvalues()[0], { 0, 0 });
	foreach (i, connection : lights.get(corners.tvalues()[0])!!)
	{
		bool first  = (bool)i;
		int dist    = 1;
		int current = connection;
		while (edges.contains(current))
		{
			locations.set(current, !first ? { dist++, 0 } : { 0, dist++ });
			foreach (entry : lights.get(current)!!)
			{
				if (locations.has_key(entry)) continue;
				if (edges.contains(entry))
				{
					current = entry;
					break;
				}
				if (corners.contains(entry))
				{
					current = entry;
					break;
				}
			}
		}
		locations.set(current, !first ? { dist++, 0 } : { 0, dist++ });
	}

	foreach (entry : locations.tkeys()) lights.remove(entry);
	while (lights.len())
	{
		foreach (entry : lights.tkeys())
		{
			List{int[<2>]} known_sides;
			known_sides.tinit();
			defer known_sides.free();
			foreach (side : lights.get(entry)!!) if (locations.has_key(side)) known_sides.push(locations.get(side)!!);
			if (known_sides.len() >= 2)
			{
				int dx = known_sides[0].x - known_sides[1].x;
				int dy = known_sides[0].y - known_sides[1].y;
				if (dx && dy)
				{
					locations.set(entry, { max(known_sides[1].x, known_sides[0].x), max(known_sides[1].y , known_sides[0].y) });
				}
				else if (dx)
				{
					locations.set(entry, { known_sides[0].x + dx / 2, known_sides[0].y });
				} else {
					locations.set(entry, { known_sides[0].x, known_sides[0].y + dy / 2 });
				}
				lights.remove(entry);
			}
		}
	}

	HashMap{int, int[<2>]} coordinates;
	int goal;

	// Puzzle input
	if (file.contains("example"))
	{
		coordinates.tinit_from_keys_and_values({ 1, 2, 3 }, { { 11, 20 }, { 10, 22 }, { 12, 20 } });
		goal = 7;
	}
	else
	{
		coordinates.tinit_from_keys_and_values({ 1, 2, 3 }, { { 47, 30 }, { 29, 59 }, { 56, 35 } });
		goal = 2026;
	}

	int[<2>] c12 = coordinates.get(1)!! - coordinates.get(2)!!;
	int[<2>] c23 = coordinates.get(2)!! - coordinates.get(3)!!;
	int[<2>] c13 = coordinates.get(1)!! - coordinates.get(3)!!;

	int[<2>] d12 = locations.get(1)!! - locations.get(2)!!;
	int[<2>] d23 = locations.get(2)!! - locations.get(3)!!;
	int[<2>] d13 = locations.get(1)!! - locations.get(3)!!;

	int rotations;

	while (!(c12 == d12 && c23 == d23 && c13 == d13))
	{
		if (rotations == 8) unreachable("No permitation of the grid worked");
		if (rotations == 3)
		{
			locations.@each_entry(; entry)
			{
				entry.value = { -entry.value.x, entry.value.y };
			};
		}
		else
		{
			locations.@each_entry(; entry)
			{
				entry.value = { entry.value.y, -entry.value.x };
			};
		}
		rotations++;
		d12 = locations.get(1)!! - locations.get(2)!!;
		d23 = locations.get(2)!! - locations.get(3)!!;
		d13 = locations.get(1)!! - locations.get(3)!!;
	}

	return string::tformat("%d,%d", ...(locations.get(goal)!! - locations.get(1)!! + coordinates.get(1)!!));
}