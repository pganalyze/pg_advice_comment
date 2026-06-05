-- pg_advice_comment regression test
--
-- Requires that both pg_plan_advice and pg_advice_comment be loaded via
-- shared_preload_libraries (see pg_advice_comment.conf).

CREATE TABLE t (id int primary key, v int);
INSERT INTO t SELECT g, g FROM generate_series(1, 5000) g;
ANALYZE t;

-- Keep parallelism out of the picture so plans (and generated advice) are
-- stable across machines.
SET max_parallel_workers_per_gather = 0;

-- Baseline: with no advice comment, the planner picks an index scan.
EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

-- An advice comment forces a sequential scan instead.
/*+ SEQ_SCAN(t) */ EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

-- The advice we supplied shows up under "Supplied Plan Advice".
/*+ SEQ_SCAN(t) */ EXPLAIN (PLAN_ADVICE, COSTS OFF) SELECT * FROM t WHERE id = 42;

-- Leading/trailing whitespace inside the comment is trimmed.
/*+    SEQ_SCAN(t)    */ EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

-- An empty advice comment supplies no advice; the planner is unconstrained.
/*+ */ EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

-- A comment that is not an advice comment (no leading '+') is ignored.
/* just a regular comment */ EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

-- The marker inside a string literal is NOT advice: this needs the full SQL
-- scanner, and is what distinguishes it from a naive substring search. The
-- planner is left unconstrained (Index Scan).
EXPLAIN (COSTS OFF) SELECT v, '/*+ SEQ_SCAN(t) */'::text FROM t WHERE id = 42;

-- Likewise inside a dollar-quoted string.
EXPLAIN (COSTS OFF) SELECT v, $$/*+ SEQ_SCAN(t) */$$ FROM t WHERE id = 42;

-- Likewise inside a quoted identifier.
EXPLAIN (COSTS OFF) SELECT v AS "/*+ SEQ_SCAN(t) */" FROM t WHERE id = 42;

-- A fake marker inside a string does not shadow a real advice comment that
-- appears later (Seq Scan).
/*+ SEQ_SCAN(t) */ EXPLAIN (COSTS OFF) SELECT v, '/*+ junk */'::text FROM t WHERE id = 42;

-- After all of the above, a query with no comment is still unconstrained.
EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 42;

DROP TABLE t;
