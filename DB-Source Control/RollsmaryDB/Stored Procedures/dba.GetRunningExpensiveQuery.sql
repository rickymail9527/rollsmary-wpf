SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dba].[GetRunningExpensiveQuery] (
	@pLogTime DateTime = null
)
AS
BEGIN
	SET NOCOUNT ON;
			
	SELECT s.session_id,
			r.status,
			r.blocking_session_id 'Blk by',
			r.wait_type,
			wait_resource,
			r.wait_time / (1000 * 60) 'Wait M',
			r.cpu_time,
			r.logical_reads,
			r.reads,
			r.writes,
			r.total_elapsed_time / (1000 * 60) 'Elaps M',
			SUBSTRING(   st.text,
						(r.statement_start_offset / 2) + 1,
						((CASE r.statement_end_offset
								WHEN -1 THEN
									DATALENGTH(st.text)
								ELSE
									r.statement_end_offset
							END - r.statement_start_offset
							) / 2
						) + 1
					) AS statement_text,
			COALESCE(
						QUOTENAME(DB_NAME(st.dbid)) + N'.' + QUOTENAME(OBJECT_SCHEMA_NAME(st.objectid, st.dbid)) + N'.'
						+ QUOTENAME(OBJECT_NAME(st.objectid, st.dbid)),
						''
					) AS command_text,
			r.command,
			s.login_name,
			s.host_name,
			s.program_name,
			s.last_request_end_time,
			s.login_time,
			r.open_transaction_count
	INTO #sTemp
	FROM sys.dm_exec_sessions AS s
		JOIN sys.dm_exec_requests AS r
			ON r.session_id = s.session_id
		CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) AS st
	WHERE r.session_id != @@SPID
	ORDER BY r.cpu_time DESC

	SELECT * FROM #sTemp

	-- Insert into log table
	IF @pLogTime IS NOT NULL AND OBJECT_ID('DbMaint.dbo.Monitor_Rollsmary_ExpensiveQuery') IS NOT NULL BEGIN
		INSERT INTO DbMaint.dbo.Monitor_Rollsmary_ExpensiveQuery
				(check_time, session_id, status, [Blk by], wait_type, wait_resource, [Wait M], cpu_time, logical_reads, reads, writes, [Elaps M], statement_text, command_text, command, login_name, host_name, program_name, 
				 last_request_end_time, login_time, open_transaction_count) 
		SELECT 
			@pLogTime, session_id, status, [Blk by], wait_type, wait_resource, [Wait M], cpu_time, logical_reads, reads, writes, [Elaps M], statement_text, command_text, command, login_name, host_name, program_name, 
				last_request_end_time, login_time, open_transaction_count 
		FROM #sTemp
	END

	IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
		DROP TABLE #sTemp
END
GO
