# pg_advice_comment Makefile

MODULE_big = pg_advice_comment
OBJS = \
	$(WIN32RES) \
	pg_advice_comment.o \
	query_scan.o

PGFILEDESC = "pg_advice_comment - supply pg_plan_advice advice from query comments"

# pg_plan_advice (and therefore the advisor hook this module relies on) is a
# PostgreSQL 19 feature. Build against that installation, e.g.:
#   make PG_CONFIG=~/postgres-install/bin/pg_config
PG_CONFIG ?= $(HOME)/postgres-install/bin/pg_config

REGRESS_OPTS = --temp-config $(srcdir)/pg_advice_comment.conf
REGRESS = pg_advice_comment

# query_scan.c is generated from query_scan.l by flex.
EXTRA_CLEAN = query_scan.c tmp_check results regression.diffs regression.out

PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)

# Run the regression test in a throwaway temporary instance built from the
# installed binaries, with pg_plan_advice + pg_advice_comment preloaded via
# pg_advice_comment.conf. Run "make install" first.
.PHONY: localcheck
localcheck:
	$(pgxsdir)/src/test/regress/pg_regress \
		--bindir='$(bindir)' \
		--inputdir=$(srcdir) \
		--temp-instance=./tmp_check \
		$(REGRESS_OPTS) $(REGRESS)
