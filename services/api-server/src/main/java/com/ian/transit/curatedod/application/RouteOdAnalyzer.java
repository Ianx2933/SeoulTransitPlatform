package com.ian.transit.curatedod.application;

import com.ian.transit.curatedod.dto.RouteSegmentResponse;
import com.ian.transit.curatedod.dto.RouteStopDetailResponse;
import com.ian.transit.curatedod.dto.RouteStopsCombinedResponse;
import com.ian.transit.curatedod.dto.RouteStopsResponse;
import com.ian.transit.curatedod.dto.StopFlow;
import com.ian.transit.curatedod.dto.StopLoad;
import com.ian.transit.curatedod.dto.StopReach;
import com.ian.transit.curatedod.dto.SegmentStop;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/**
 * Route analysis over one route's typical-day OD, computed in memory.
 *
 * A route has a few thousand OD pairs on a typical day, so the whole route is
 * read once and every figure below is derived from the same rows. Stops are
 * identified by their sequence on the route: a stop the route serves twice (a
 * loop, a depot) has two sequences and is two stops here.
 *
 * A stop served twice carries one ARS number at both sequences, and the source
 * does not always put a ride at the right one (100's 한성여객종점 at both ends,
 * a stop 541 serves in both directions): {@link #placeOnRoute} moves a leg
 * whose alighting sequence is not after its boarding one to the shortest
 * forward pair of its stops' sequences. A leg that already runs forward keeps
 * the source's sequences: riders do stay on through a loop (6411 at 17104,
 * checked against the route chart on 2026-11-18). The city's list also
 * repeats some stops at back-to-back sequences (one stop as 29 and 30);
 * {@link #mergeRepeatedStops} makes those one stop first.
 *
 * Rows whose alighting sequence is still not after the boarding sequence cannot be
 * placed on the route. They count in the route total and are reported as
 * unordered passengers, but not in any load or segment figure.
 */
public final class RouteOdAnalyzer {

    /** One OD pair of the route. */
    public record Leg(int boardSeq, String boardArs, String boardName,
                      int alightSeq, String alightArs, String alightName, double passengers) {
    }

    private record Stop(int seq, String ars, String name) {
    }

    /** Rows the page lists before "show all"; the response carries every stop. */
    public static final int TOP = 10;
    public static final List<Double> REACH_LEVELS = List.of(25.0, 50.0, 100.0, 200.0);
    /** At most this many reach levels in one request. */
    public static final int MAX_REACH_LEVELS = 10;

    private final String label;
    private final String route;
    private final Integer nDays;
    private final List<Leg> ordered = new ArrayList<>();
    private final TreeMap<Integer, Stop> stops = new TreeMap<>();
    private double total;
    private double unordered;

    public RouteOdAnalyzer(String label, String route, Integer nDays, List<Leg> legs) {
        if (legs.isEmpty()) {
            throw new IllegalArgumentException("legs must not be empty");
        }
        this.label = label;
        this.route = route;
        this.nDays = nDays;
        for (Leg leg : placeOnRoute(mergeRepeatedStops(legs))) {
            total += leg.passengers();
            stops.putIfAbsent(leg.boardSeq(), new Stop(leg.boardSeq(), leg.boardArs(), leg.boardName()));
            stops.putIfAbsent(leg.alightSeq(), new Stop(leg.alightSeq(), leg.alightArs(), leg.alightName()));
            if (leg.alightSeq() > leg.boardSeq()) {
                ordered.add(leg);
            } else {
                unordered += leg.passengers();
            }
        }
    }

    public boolean hasStop(int seq) {
        return stops.containsKey(seq);
    }

    /** Boardings, alightings and riders on board after every stop. */
    public RouteStopsResponse stops() {
        Map<Integer, Double> on = new HashMap<>();
        Map<Integer, Double> off = new HashMap<>();
        for (Leg leg : ordered) {
            on.merge(leg.boardSeq(), leg.passengers(), Double::sum);
            off.merge(leg.alightSeq(), leg.passengers(), Double::sum);
        }
        List<StopLoad> rows = new ArrayList<>();
        double load = 0;
        for (Stop stop : stops.values()) {
            double boardings = on.getOrDefault(stop.seq(), 0.0);
            double alightings = off.getOrDefault(stop.seq(), 0.0);
            load += boardings - alightings;
            rows.add(new StopLoad(stop.seq(), stop.ars(), stop.name(), boardings, alightings, Math.max(load, 0.0)));
        }
        return new RouteStopsResponse(label, route, nDays, total, unordered, rows);
    }

    /**
     * Demand of the segment from stop {@code from} to stop {@code to}: trips with
     * both ends inside it, trips that start inside and leave past {@code to},
     * trips that enter from before {@code from} and end inside, and trips that
     * pass through without stopping inside.
     */
    public RouteSegmentResponse segment(int from, int to) {
        requireStop(from);
        requireStop(to);
        if (from >= to) {
            throw new IllegalArgumentException("from must come before to on the route (sequence "
                    + from + " is not before " + to + ")");
        }
        double within = 0, leaving = 0, entering = 0, through = 0;
        Map<Integer, Double> beyond = new HashMap<>();
        Map<Integer, Double> before = new HashMap<>();
        Map<Integer, Double> leavingBoard = new HashMap<>();
        for (Leg leg : ordered) {
            boolean boardsIn = leg.boardSeq() >= from && leg.boardSeq() <= to;
            boolean alightsIn = leg.alightSeq() >= from && leg.alightSeq() <= to;
            double p = leg.passengers();
            if (boardsIn && alightsIn) {
                within += p;
            } else if (boardsIn && leg.alightSeq() > to) {
                leaving += p;
                beyond.merge(leg.alightSeq(), p, Double::sum);
                leavingBoard.merge(leg.boardSeq(), p, Double::sum);
            } else if (leg.boardSeq() < from && alightsIn) {
                entering += p;
                before.merge(leg.boardSeq(), p, Double::sum);
            } else if (leg.boardSeq() < from && leg.alightSeq() > to) {
                through += p;
            }
        }
        RouteStopsResponse all = stops();
        List<SegmentStop> inside = new ArrayList<>();
        double leavingOnBoard = 0;
        for (StopLoad stop : all.stops()) {
            if (stop.seq() < from || stop.seq() > to) {
                continue;
            }
            double here = leavingBoard.getOrDefault(stop.seq(), 0.0);
            leavingOnBoard += here;
            inside.add(new SegmentStop(stop.seq(), stop.ars(), stop.name(), stop.boardings(),
                    stop.alightings(), stop.onBoardAfter(), here, leavingOnBoard));
        }
        Stop a = stops.get(from);
        Stop b = stops.get(to);
        return new RouteSegmentResponse(label, route, from, a.name(), to, b.name(), total,
                within, leaving, entering, through, inside, top(beyond), top(before));
    }

    /**
     * Where the riders of one stop go and come from, and how far the riders on
     * board as the bus leaves it carry: for each level, the farthest stop after
     * which more than that many of them are still on board.
     */
    public RouteStopDetailResponse stop(int seq) {
        return stop(seq, REACH_LEVELS);
    }

    /**
     * {@link #stop(int)} with the caller's reach levels: each must be a positive
     * number of riders. The levels are reported in ascending order, once each.
     */
    public RouteStopDetailResponse stop(int seq, List<Double> levels) {
        requireStop(seq);
        List<Double> reachLevels = reachLevels(levels);
        Map<Integer, Double> destinations = new HashMap<>();
        Map<Integer, Double> origins = new HashMap<>();
        double boardings = 0, alightings = 0, onBoard = 0;
        TreeMap<Integer, Double> cohortByAlight = new TreeMap<>();
        for (Leg leg : ordered) {
            double p = leg.passengers();
            if (leg.boardSeq() == seq) {
                boardings += p;
                destinations.merge(leg.alightSeq(), p, Double::sum);
            }
            if (leg.alightSeq() == seq) {
                alightings += p;
                origins.merge(leg.boardSeq(), p, Double::sum);
            }
            if (leg.boardSeq() <= seq && leg.alightSeq() > seq) {
                onBoard += p;
                cohortByAlight.merge(leg.alightSeq(), p, Double::sum);
            }
        }
        List<StopReach> reach = new ArrayList<>();
        for (double level : reachLevels) {
            // Walk forward: riders still on board after stop j are the cohort
            // minus those who alighted at or before j.
            Stop until = null;
            double remaining = onBoard;
            if (remaining > level) {
                until = stops.get(seq);
                for (Stop next : stops.tailMap(seq, false).values()) {
                    remaining -= cohortByAlight.getOrDefault(next.seq(), 0.0);
                    if (remaining > level) {
                        until = next;
                    } else {
                        break;
                    }
                }
            }
            reach.add(until == null
                    ? new StopReach(level, null, null, null)
                    : new StopReach(level, until.seq(), until.ars(), until.name()));
        }
        Stop stop = stops.get(seq);
        return new RouteStopDetailResponse(label, route, seq, stop.ars(), stop.name(), boardings,
                alightings, onBoard, top(destinations), top(origins), reach);
    }

    /** At most this many stops are taken together. */
    public static final int MAX_COMBINED_STOPS = 200;

    /**
     * Several stops taken together: riders boarding at any of them and where
     * they alight, riders alighting at any of them and where they boarded.
     * A stop served twice (a terminus at both ends) is two stops by sequence.
     */
    public RouteStopsCombinedResponse stops(java.util.Collection<Integer> seqs) {
        java.util.TreeSet<Integer> picked = new java.util.TreeSet<>(seqs);
        if (picked.isEmpty()) {
            throw new IllegalArgumentException("give at least one stop");
        }
        if (picked.size() > MAX_COMBINED_STOPS) {
            throw new IllegalArgumentException("at most " + MAX_COMBINED_STOPS + " stops");
        }
        picked.forEach(this::requireStop);
        Map<Integer, Double> destinations = new HashMap<>();
        Map<Integer, Double> origins = new HashMap<>();
        double boardings = 0, alightings = 0, inside = 0;
        for (Leg leg : ordered) {
            double p = leg.passengers();
            boolean from = picked.contains(leg.boardSeq());
            boolean to = picked.contains(leg.alightSeq());
            if (from) {
                boardings += p;
                destinations.merge(leg.alightSeq(), p, Double::sum);
            }
            if (to) {
                alightings += p;
                origins.merge(leg.boardSeq(), p, Double::sum);
            }
            if (from && to) {
                inside += p;
            }
        }
        List<String> names = picked.stream().map(s -> stops.get(s).name()).toList();
        return new RouteStopsCombinedResponse(label, route, List.copyOf(picked), names, boardings, alightings, inside,
                top(destinations), top(origins));
    }

    /**
     * Validated reach levels: the defaults when none are given, otherwise the
     * given levels sorted, without duplicates, at most {@link #MAX_REACH_LEVELS}.
     */
    static List<Double> reachLevels(List<Double> levels) {
        if (levels == null || levels.isEmpty()) {
            return REACH_LEVELS;
        }
        if (levels.size() > MAX_REACH_LEVELS) {
            throw new IllegalArgumentException("at most " + MAX_REACH_LEVELS + " reach levels, got " + levels.size());
        }
        for (Double level : levels) {
            if (level == null || level.isNaN() || level.isInfinite() || level <= 0) {
                throw new IllegalArgumentException("reach levels must be positive numbers, got " + level);
            }
        }
        return levels.stream().distinct().sorted().toList();
    }

    /**
     * One ARS at back-to-back sequences (29 and 30, or 29 to 31) is one stop
     * listed twice by the city: its legs are moved to the first of those
     * sequences. A ride that then boards and alights at the same sequence did
     * not travel and ends up unordered. Sequences further apart (a terminus at
     * both ends, a stop both directions use) are left to {@link #placeOnRoute}.
     */
    public static List<Leg> mergeRepeatedStops(List<Leg> legs) {
        Map<String, java.util.TreeSet<Integer>> seqsOf = new HashMap<>();
        for (Leg leg : legs) {
            if (leg.boardArs() != null) {
                seqsOf.computeIfAbsent(leg.boardArs(), k -> new java.util.TreeSet<>()).add(leg.boardSeq());
            }
            if (leg.alightArs() != null) {
                seqsOf.computeIfAbsent(leg.alightArs(), k -> new java.util.TreeSet<>()).add(leg.alightSeq());
            }
        }
        Map<String, Map<Integer, Integer>> firstOf = new HashMap<>();
        for (Map.Entry<String, java.util.TreeSet<Integer>> e : seqsOf.entrySet()) {
            Integer run = null;
            Integer previous = null;
            for (int seq : e.getValue()) {
                run = previous != null && seq == previous + 1 ? run : Integer.valueOf(seq);
                if (run != seq) {
                    firstOf.computeIfAbsent(e.getKey(), k -> new HashMap<>()).put(seq, run);
                }
                previous = seq;
            }
        }
        if (firstOf.isEmpty()) {
            return legs;
        }
        List<Leg> out = new ArrayList<>(legs.size());
        for (Leg leg : legs) {
            int board = firstOf.getOrDefault(leg.boardArs(), Map.of()).getOrDefault(leg.boardSeq(), leg.boardSeq());
            int alight = firstOf.getOrDefault(leg.alightArs(), Map.of()).getOrDefault(leg.alightSeq(), leg.alightSeq());
            out.add(board == leg.boardSeq() && alight == leg.alightSeq() ? leg
                    : new Leg(board, leg.boardArs(), leg.boardName(), alight, leg.alightArs(), leg.alightName(),
                            leg.passengers()));
        }
        return out;
    }

    /**
     * Legs that cannot run as recorded (alighting sequence not after boarding)
     * on a stop the route serves at more than one sequence, moved to the pair of
     * those sequences that is the shortest forward ride. Legs that already run
     * forward keep their sequences, even where a shorter pair exists, because
     * the source's sequence is right there (riders staying on through 6411's
     * loop). Sequences of an ARS are the ones the legs themselves use.
     */
    public static List<Leg> placeOnRoute(List<Leg> legs) {
        Map<String, java.util.TreeSet<Integer>> seqsOf = new HashMap<>();
        for (Leg leg : legs) {
            if (leg.boardArs() != null) {
                seqsOf.computeIfAbsent(leg.boardArs(), k -> new java.util.TreeSet<>()).add(leg.boardSeq());
            }
            if (leg.alightArs() != null) {
                seqsOf.computeIfAbsent(leg.alightArs(), k -> new java.util.TreeSet<>()).add(leg.alightSeq());
            }
        }
        List<Leg> out = new ArrayList<>(legs.size());
        for (Leg leg : legs) {
            java.util.Set<Integer> boards = seqsOf.getOrDefault(leg.boardArs(), new java.util.TreeSet<>(List.of(leg.boardSeq())));
            java.util.Set<Integer> alights = seqsOf.getOrDefault(leg.alightArs(), new java.util.TreeSet<>(List.of(leg.alightSeq())));
            if (boards.size() < 2 && alights.size() < 2) {
                out.add(leg);
                continue;
            }
            if (leg.alightSeq() > leg.boardSeq()) {
                out.add(leg);
                continue;
            }
            int bestBoard = leg.boardSeq();
            int bestAlight = leg.alightSeq();
            int bestGap = Integer.MAX_VALUE;
            for (int b : boards) {
                for (int a : alights) {
                    if (a > b && a - b < bestGap) {
                        bestBoard = b;
                        bestAlight = a;
                        bestGap = a - b;
                    }
                }
            }
            out.add(bestBoard == leg.boardSeq() && bestAlight == leg.alightSeq() ? leg
                    : new Leg(bestBoard, leg.boardArs(), leg.boardName(),
                            bestAlight, leg.alightArs(), leg.alightName(), leg.passengers()));
        }
        return out;
    }

    /** Key of an OD pair by its boarding and alighting ARS. */
    public static String pairKey(String boardArs, String alightArs) {
        return boardArs + "|" + alightArs;
    }

    /**
     * The same legs with their passengers replaced from {@code byPair} (keyed by
     * {@link #pairKey}), keeping each leg's sequences and names. Legs with no
     * passengers in {@code byPair} are dropped. Used to analyze one hour of the
     * typical day: the hourly table has the OD pairs but not their sequences.
     */
    public static List<Leg> withPassengers(List<Leg> legs, Map<String, Double> byPair) {
        List<Leg> out = new ArrayList<>();
        for (Leg leg : legs) {
            Double p = byPair.get(pairKey(leg.boardArs(), leg.alightArs()));
            if (p != null && p > 0) {
                out.add(new Leg(leg.boardSeq(), leg.boardArs(), leg.boardName(),
                        leg.alightSeq(), leg.alightArs(), leg.alightName(), p));
            }
        }
        return out;
    }

    private List<StopFlow> top(Map<Integer, Double> bySeq) {
        return bySeq.entrySet().stream()
                .sorted(Map.Entry.<Integer, Double>comparingByValue(Comparator.reverseOrder())
                        .thenComparing(Map.Entry.comparingByKey()))
                .map(e -> {
                    Stop s = stops.get(e.getKey());
                    return new StopFlow(s.seq(), s.ars(), s.name(), e.getValue());
                })
                .toList();
    }

    private void requireStop(int seq) {
        if (!stops.containsKey(seq)) {
            throw new IllegalArgumentException("route " + route + " has no stop with sequence " + seq);
        }
    }
}
