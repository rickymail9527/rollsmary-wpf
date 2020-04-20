SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dba].[CreateExtendedEventsLog]
AS
BEGIN
-- Blocking
CREATE EVENT SESSION [Blocking] ON SERVER 
ADD EVENT sqlserver.blocked_process_report(
    WHERE ([database_name] like 'Rollsmary%' OR [database_name] like 'CRM%' OR [database_name]='WCF_LOG')) 
ADD TARGET package0.ring_buffer(SET max_events_limit=(0),max_memory=(512000),occurrence_number=(5))
WITH (MAX_MEMORY=4096 KB,EVENT_RETENTION_MODE=ALLOW_SINGLE_EVENT_LOSS,MAX_DISPATCH_LATENCY=30 SECONDS,MAX_EVENT_SIZE=0 KB,MEMORY_PARTITION_MODE=NONE,TRACK_CAUSALITY=OFF,STARTUP_STATE=OFF)

-- Deadlock
CREATE EVENT SESSION [Deadlocks] ON SERVER 
ADD EVENT sqlserver.database_xml_deadlock_report(
    WHERE ([database_name] like 'Rollsmary%' OR [database_name] like 'CRM%' OR [database_name]='WCF_LOG')) 
ADD TARGET package0.ring_buffer(SET max_events_limit=(0),max_memory=(512000),occurrence_number=(5))
WITH (MAX_MEMORY=4096 KB,EVENT_RETENTION_MODE=ALLOW_SINGLE_EVENT_LOSS,MAX_DISPATCH_LATENCY=30 SECONDS,MAX_EVENT_SIZE=0 KB,MEMORY_PARTITION_MODE=NONE,TRACK_CAUSALITY=OFF,STARTUP_STATE=OFF)

-- Long run query (5s)
CREATE EVENT SESSION [DurationGT5Seconds] ON SERVER 
ADD EVENT sqlserver.rpc_completed(SET collect_output_parameters=(1),collect_statement=(1)
    ACTION(sqlserver.client_app_name,sqlserver.client_hostname,sqlserver.database_name,sqlserver.is_system,sqlserver.nt_username,sqlserver.plan_handle,sqlserver.session_id)
    WHERE ([duration]>(5000000) AND NOT [client_app_name] like 'SqlQueryNotification%' AND ([database_name] like 'Rollsmary%' OR [database_name] like 'CRM%' OR [database_name]='WCF_LOG'))),
ADD EVENT sqlserver.sql_statement_completed(
    ACTION(sqlserver.client_app_name,sqlserver.client_hostname,sqlserver.session_nt_username,sqlserver.sql_text,sqlserver.tsql_stack,sqlserver.username)
    WHERE ([duration]>(5000000) AND [sqlserver].[client_hostname]<>'A' AND ([database_name] like 'Rollsmary%' OR [database_name] like 'CRM%' OR [database_name]='WCF_LOG'))) 
ADD TARGET package0.event_file(SET filename=N'C:\SqlLog\DurationGT5s.xel',max_file_size=(300)),
ADD TARGET package0.ring_buffer(SET max_events_limit=(2000),max_memory=(512000),occurrence_number=(5))
WITH (MAX_MEMORY=4096 KB,EVENT_RETENTION_MODE=ALLOW_SINGLE_EVENT_LOSS,MAX_DISPATCH_LATENCY=30 SECONDS,MAX_EVENT_SIZE=0 KB,MEMORY_PARTITION_MODE=NONE,TRACK_CAUSALITY=OFF,STARTUP_STATE=OFF)

-- Monitor Specified SP / Keywords
CREATE EVENT SESSION [MonitorSpecifiedSP] ON SERVER 
ADD EVENT sqlserver.rpc_completed(SET collect_statement=(1)
    ACTION(sqlserver.client_hostname,sqlserver.database_name)
    WHERE ([sqlserver].[like_i_sql_unicode_string]([statement],N'%ExecuteQueProcs%'))),
ADD EVENT sqlserver.sql_statement_completed(SET collect_statement=(1)
    ACTION(sqlserver.client_hostname,sqlserver.database_name)
    WHERE ([sqlserver].[like_i_sql_unicode_string]([statement],N'%ExecuteQueProcs%'))) 
ADD TARGET package0.ring_buffer(SET max_events_limit=(0),max_memory=(512000),occurrence_number=(5))
WITH (MAX_MEMORY=4096 KB,EVENT_RETENTION_MODE=ALLOW_SINGLE_EVENT_LOSS,MAX_DISPATCH_LATENCY=30 SECONDS,MAX_EVENT_SIZE=0 KB,MEMORY_PARTITION_MODE=NONE,TRACK_CAUSALITY=OFF,STARTUP_STATE=OFF)


END
GO
