SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dba].[GetAlwaysOnStatus]
AS
BEGIN
	SET NOCOUNT ON;

	select 'PROCESS Blocking Always On' = 'PROCESS Blocking Always On', session_id, command, blocking_session_id, wait_time, wait_type, wait_resource   
	from sys.dm_exec_requests where command = 'DB STARTUP'  

	;WITH 
		AG_Stats AS 
				(
				SELECT AR.replica_server_name,
					   HARS.role_desc, 
					   Db_name(DRS.database_id) [DBName], 
					   DRS.last_commit_time
				FROM   sys.dm_hadr_database_replica_states DRS 
				INNER JOIN sys.availability_replicas AR ON DRS.replica_id = AR.replica_id 
				INNER JOIN sys.dm_hadr_availability_replica_states HARS ON AR.group_id = HARS.group_id 
					AND AR.replica_id = HARS.replica_id 
				),
		Pri_CommitTime AS 
				(
				SELECT	replica_server_name
						, DBName
						, last_commit_time
				FROM	AG_Stats
				WHERE	role_desc = 'PRIMARY'
				),
		Sec_CommitTime AS 
				(
				SELECT	replica_server_name
						, DBName
						, last_commit_time
				FROM	AG_Stats
				WHERE	role_desc = 'SECONDARY'
				)
	SELECT p.replica_server_name [primary_replica]
		, p.[DBName] AS [DatabaseName]
		, s.replica_server_name [secondary_replica]
		, DATEDIFF(ss,s.last_commit_time,p.last_commit_time) AS [Sync_Lag_Secs]
	FROM Pri_CommitTime p
	LEFT JOIN Sec_CommitTime s ON [s].[DBName] = [p].[DBName]
	ORDER BY p.[DBName], s.replica_server_name
		
END
GO
