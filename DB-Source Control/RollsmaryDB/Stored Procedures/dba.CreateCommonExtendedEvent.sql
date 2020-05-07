SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dba].[CreateCommonExtendedEvent] AS 

BEGIN
-- EXEC Rollsmary.dba.CreateCommonExtendedEvent
------------------------------------
-- Deadlock
------------------------------------
IF EXISTS(SELECT * FROM sys.server_event_sessions WHERE name='Deadlocks')
DROP EVENT SESSION Deadlocks ON SERVER

CREATE EVENT SESSION [Deadlocks] ON SERVER
	ADD EVENT sqlserver.database_xml_deadlock_report (
		WHERE ([database_name] LIKE 'Rollsmary%' OR [database_name] LIKE 'CRM%' OR [database_name] = 'WCF_LOG')
	)
	ADD TARGET package0.asynchronous_file_target(
		SET filename='c:\SqlLog\Deadlocks.xel', metadatafile='c:\sql_log\Deadlocks.xem')
-- Add target for capturing the data - Ring Buffer. Can query while live, or just see how chatty it is
--, ADD TARGET package0.ring_buffer (SET max_memory = 4096) WITH (max_dispatch_latency = 1 SECONDS, TRACK_CAUSALITY = ON);

ALTER EVENT SESSION [Deadlocks] ON SERVER STATE = START;


------------------------------------
-- Blocking
------------------------------------
IF EXISTS(SELECT * FROM sys.server_event_sessions WHERE name='Blocking')
DROP EVENT SESSION Blocking ON SERVER

CREATE EVENT SESSION [Blocking] ON SERVER
ADD EVENT sqlserver.blocked_process_report (
		WHERE ([database_name] LIKE 'Rollsmary%' OR [database_name] LIKE 'CRM%' OR [database_name] = 'WCF_LOG')
	)    
ADD TARGET package0.asynchronous_file_target(
SET filename='c:\SqlLog\Blocking.xel', metadatafile='c:\sql_log\Blocking.xem')
-- Add target for capturing the data - Ring Buffer. Can query while live, or just see how chatty it is
--, ADD TARGET package0.ring_buffer (SET max_memory = 4096) WITH (max_dispatch_latency = 1 SECONDS, TRACK_CAUSALITY = ON);
ALTER EVENT SESSION [Blocking] ON SERVER STATE = START;


------------------------------------
-- Duration over 5s
------------------------------------
IF EXISTS(SELECT * FROM sys.server_event_sessions WHERE name='DurationGT5Seconds')
DROP EVENT SESSION DurationGT5Seconds ON SERVER

CREATE EVENT SESSION [DurationGT5Seconds] ON SERVER
ADD EVENT sqlserver.rpc_completed(SET collect_output_parameters=(1),collect_statement=(1)
    ACTION(sqlserver.client_app_name,sqlserver.client_hostname,sqlserver.database_name,sqlserver.is_system,sqlserver.nt_username,sqlserver.plan_handle,sqlserver.session_id)
    WHERE ([duration]>(5000000) AND [client_app_name] not like 'SqlQueryNotification%') AND
	([database_name] LIKE 'Rollsmary%' OR [database_name] LIKE 'CRM%' OR [database_name] = 'WCF_LOG')
),
ADD EVENT sqlserver.sql_statement_completed
-- or do sqlserver.rpc_completed, though getting the actual SP name seems overly difficult
(
-- Add action - event property ; can't add query_hash in R2
ACTION (sqlserver.sql_text, sqlserver.tsql_stack, sqlserver.client_app_name,
sqlserver.username, sqlserver.client_hostname, sqlserver.session_nt_username)
-- Predicate - time 1000 milisecond
WHERE (
	duration > 5000000
AND 
	sqlserver.client_hostname <> 'A'
AND
	([database_name] LIKE 'Rollsmary%' OR [database_name] LIKE 'CRM%' OR [database_name] = 'WCF_LOG')
)
)
ADD TARGET package0.asynchronous_file_target(
SET filename='c:\SqlLog\DurationGT5Seconds.xel', metadatafile='c:\sql_log\DurationGT5Seconds.xem')
-- Add target for capturing the data - Ring Buffer. Can query while live, or just see how chatty it is
--, ADD TARGET package0.ring_buffer (SET max_memory = 4096) WITH (max_dispatch_latency = 1 SECONDS, TRACK_CAUSALITY = ON);
ALTER EVENT SESSION [DurationGT5Seconds] ON SERVER STATE = START;

END
GO
