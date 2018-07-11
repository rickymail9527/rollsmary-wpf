SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[DBAdminLookForPhysicalOps] 
(@op VARCHAR(30))
AS
BEGIN
/* DBAdminLookForPhysicalOps ================================================================
Description : Query current database to find physical operations like Table scans, 
clustered index scans, Hash matches, etc.
Example Usage: EXEC DBAdminLookForPhysicalOps ‘Clustered Index Scan’
EXEC DBAdminLookForPhysicalOps ‘Hash Match’
EXEC DBAdminLookForPhysicalOps ‘Table Scan’
EXEC DBAdminLookForPhysicalOps ‘Index Scan’
Author: Glenn Berry 
Date: 12/11/2006 
Input: 
Output: 
Used By: Only used to maintain the database

Last Modified Developer Description
———————————————————————————————————–
12/11/2006 Glenn Berry Created
=========================================================================================================*/
SET NOCOUNT ON;

SELECT
	sql.text, qs.Execution_Count, qs.last_execution_time, qs.total_worker_time, qs.total_elapsed_time,
	qs.total_logical_reads, qs.total_logical_writes
	,p.query_plan
FROM 
	sys.dm_exec_query_stats AS qs 
CROSS APPLY 
	sys.dm_exec_sql_text(sql_handle) sql
CROSS APPLY 
	sys.dm_exec_query_plan(plan_handle) p
WHERE 
	query_plan.exist('
		declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/showplan";
		/ShowPlanXML/BatchSequence/Batch/Statements//RelOp/@PhysicalOp[. = sql:variable("@op")]
	') = 1
AND 
	sql.dbid = DB_ID() 
ORDER BY 
	qs.Execution_Count DESC
END



GO
