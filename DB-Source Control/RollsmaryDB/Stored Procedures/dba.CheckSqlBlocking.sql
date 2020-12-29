SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dba].[CheckSqlBlocking]
AS
BEGIN
    -----------------------------------------------------------------------------------------------
	-- Script : Find Currently executing Queries, Blocking, Waits, Statement, Procedure, CPU
		SELECT s.session_id
			,r.STATUS
			,r.blocking_session_id 'blocked by'		
			,r.cpu_time
			,r.logical_reads
			,r.reads
			,r.writes		
			,r.percent_complete
			,(r.estimated_completion_time*0.001/60/60) 'Est. Comp. Time (in Hr)'
			,(r.total_elapsed_time *0.001/60/60) 'Elapsed Time (in Hr)'
			,Substring(st.TEXT, (r.statement_start_offset / 2) + 1, (
					(
						CASE r.statement_end_offset
							WHEN - 1
								THEN Datalength(st.TEXT)
							ELSE r.statement_end_offset
							END - r.statement_start_offset
						) / 2
					) + 1) AS statement_text
			,Coalesce(Quotename(Db_name(st.dbid)) + N'.' + Quotename(Object_schema_name(st.objectid, st.dbid)) + N'.' + 
			 Quotename(Object_name(st.objectid, st.dbid)), '') AS command_text
			,r.command
			,r.wait_type
			,wait_resource
			,(r.wait_time*0.001/60/60) 'Wait Time (in Hr)'
			,r.start_time
			,s.login_name
			,s.host_name
			,s.program_name
			,s.host_process_id
			,s.last_request_end_time
			,s.login_time
			,r.open_transaction_count
		FROM sys.dm_exec_sessions AS s
		INNER JOIN sys.dm_exec_requests AS r ON r.session_id = s.session_id
		CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) AS st
		WHERE r.session_id != @@SPID
		ORDER BY 
			r.session_id,
			r.cpu_time DESC
			,r.STATUS
			,r.blocking_session_id
			,s.session_id

	-----------------------------------------------------------------------------------------------
	-- sp_who2
		CREATE TABLE #sp_who2 (SPID INT,Status VARCHAR(255),
			  Login  VARCHAR(255),HostName  VARCHAR(255), 
			  BlkBy  VARCHAR(255),DBName  VARCHAR(255), 
			  Command VARCHAR(255),CPUTime INT, 
			  DiskIO INT,LastBatch VARCHAR(255), 
			  ProgramName VARCHAR(255),SPID2 INT, 
			  REQUESTID INT) 
		INSERT INTO #sp_who2 EXEC sp_who2
		SELECT      * 
		FROM        #sp_who2
		-- Add any filtering of the results here :
		--WHERE       DBName <> 'rollsmary'
		-- Add any sorting of the results here :
		ORDER BY    SPID ASC
 
		IF OBJECT_ID('tempdb..#sp_who2') IS NOT NULL
			DROP TABLE #sp_who2

	-----------------------------------------------------------------------------------------------
	-- Show blocking 2
		SELECT
			 blocking_session_id AS BlockingSessionID,
			 session_id AS VictimSessionID,
    
			 (SELECT [text] FROM sys.sysprocesses
			  CROSS APPLY sys.dm_exec_sql_text([sql_handle])
			  WHERE spid = blocking_session_id) AS BlockingQuery,
    
			 [text] AS VictimQuery,
			 wait_time/1000 AS WaitDurationSecond,
			 wait_type AS WaitType,
			 percent_complete AS BlockingQueryCompletePercent
		FROM sys.dm_exec_requests
		CROSS APPLY sys.dm_exec_sql_text([sql_handle])
		WHERE blocking_session_id > 0

	-----------------------------------------------------------------------------------------------
	-- Show blocking query
		DECLARE @sqltext VARBINARY(128)
		SELECT @sqltext = sql_handle
		FROM sys.sysprocesses
		WHERE spid = 61
		SELECT TEXT
		FROM sys.dm_exec_sql_text(@sqltext)

	-----------------------------------------------------------------------------------------------
		--kill xxx
END;
GO
