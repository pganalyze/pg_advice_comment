/*-------------------------------------------------------------------------
 *
 * query_scan.h
 *	  lexical scanner for SQL commands
 *
 * This lexer is used to locate a plan-advice comment (a C-style comment that
 * begins with "+", i.e. the same marker pg_hint_plan uses) within a query
 * string, taking into account SQL lexical structure so that occurrences of
 * the marker inside string literals, quoted identifiers, dollar-quoted bodies
 * and ordinary comments are not mistaken for advice.
 *
 * This is adapted from pg_hint_plan's query_scan.l, which in turn borrows the
 * backend's flex lexer rules.
 *
 * Portions Copyright (c) 1996-2026, PostgreSQL Global Development Group
 * Portions Copyright (c) 1994, Regents of the University of California
 *
 * query_scan.h
 *
 *-------------------------------------------------------------------------
 */
#ifndef QUERY_SCAN_H
#define QUERY_SCAN_H

#include "lib/stringinfo.h"

/* Abstract type for lexer's internal state */
typedef struct QueryScanStateData *QueryScanState;

/* Termination states for query_scan() */
typedef enum
{
	QUERY_SCAN_INCOMPLETE,			/* end of line, SQL statement incomplete */
	QUERY_SCAN_EOL					/* end of line, SQL possibly complete */
} QueryScanResult;

extern QueryScanState query_scan_create(void);
extern void query_scan_setup(QueryScanState state,
							 const char *line, int line_len,
							 int elevel);
extern void query_scan_finish(QueryScanState state);
extern QueryScanResult query_scan(QueryScanState state,
								  StringInfo query_buf);

#endif							/* QUERY_SCAN_H */
