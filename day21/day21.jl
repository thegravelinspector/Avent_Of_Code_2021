module day21

# Code of Advent, day 21

# Part 1

function get_random_start(fname)
    lines = readlines(fname)
    p1 = parse(Int, lines[1][end-1:end])
    p2 = parse(Int, lines[2][end-1:end])
    (; pos = [p1, p2])
end

function get_deterministic_dice()
    face = 0
    return ()->(face += 1; face = mod1(face, 100); return face)
end

function game(startpositions, dice)
    positions, scores, turn = startpositions, [0, 0], 0
    while all(scores .< 1000)
        turn += 3
        player = mod1(turn, 2)
        d = [dice(), dice(), dice()]
        positions[player] = mod1(positions[player] + sum(d), 10)
        scores[player] += positions[player]
    end
    scores, positions, turn
end

function coa_part1(start)
    scores, positions, turn = game(start.pos, get_deterministic_dice())
    minimum(scores) * turn
end

# Part 2

function get_dirac_dice_branchings(diceset=[1:3, 1:3, 1:3])
    Ω = collect(Iterators.product(diceset...))
    ssd = collect(Iterators.flatten(sum.(Ω)))
    [(d,count(==(d), ssd)) for d in unique(ssd)]
end

function game_step(player, multiverse, branchings, wonn)
    next_step = Dict{Vector{Int64}, Int64}()
    for m_game in multiverse
        gamestate, multiplicity = first(m_game), last(m_game)
        for (dicesum, multitude) in branchings
            ng = copy(gamestate)
            ng[player] = mod1(ng[player] + dicesum, 10)
            ng[player+2] += ng[player]
            if ng[player+2] >= 21
                wonn[player] += multiplicity .* multitude
            else
                next_step[ng] = get(next_step, ng, 0) .+ multiplicity .* multitude
            end
        end
    end
    next_step
end

function multiverse_game(startpositions, branchings)
    pos_p1, pos_p2 = startpositions
    score_p1, score_p2 = 0, 0
    number_universes = 1

    multiverse = Dict([pos_p1, pos_p2, score_p1, score_p2] => number_universes)
    wonn = [0, 0]

    while ~isempty(multiverse)
        next_step = game_step(1, multiverse, branchings, wonn)
        multiverse = game_step(2, next_step, branchings, wonn)
    end
    wonn
end

coa_part2(start) = maximum(multiverse_game(start.pos, get_dirac_dice_branchings()))

# Run both parts

start = get_random_start("input.txt")

@show coa_part1(start)
@show coa_part2(start)

end # module
