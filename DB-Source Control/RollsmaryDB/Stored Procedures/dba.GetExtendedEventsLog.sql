SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dba].[GetExtendedEventsLog]
	@pExtendedEventName AS VARCHAR(100) = 'Deadlocks'
AS
BEGIN
	DECLARE
		@xml AS XML;

	SELECT 
		@xml = CAST(dt.target_data AS XML)
	FROM 
		sys.dm_xe_session_targets dt
	JOIN 
		sys.dm_xe_sessions ds ON ds.Address = dt.event_session_address
	JOIN 
		sys.server_event_sessions ss ON ds.Name = ss.Name
	WHERE 
		dt.target_name = 'ring_buffer'
	AND 
		ds.Name = @pExtendedEventName



	IF @pExtendedEventName = 'Blocking' BEGIN
		SELECT 
			event_name = events.data.value('(./@name)', 'varchar(500)'),
			time = events.data.value('(./@timestamp)', 'datetime2'),
			durationMS = events.data.value('(./data[@name="duration"]/value[1])[1]', 'bigint') / 1000,
			lock_mode = events.data.value('(./data[@name="lock_mode"]/text[1])[1]', 'VARCHAR(100)'),
			waittime = events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocked-process/process/@waittime)[1]', 'BIGINT'),
			blocked_process = REPLACE(events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocked-process)[1]', 'nvarchar(MAX)'), ')EXEC', ')' + CHAR(13) + CHAR(10) + 'EXEC'),
			blocking_process = REPLACE(events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocking-process)[1]', 'nvarchar(MAX)'), ')EXEC', ')' + CHAR(13) + CHAR(10) + 'EXEC'),
			blocking_hostname = events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocked-process/process/@hostname)[1]', 'nvarchar(100)'),
			blocking_loginname = events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocked-process/process/@loginname)[1]', 'nvarchar(100)'),
			blocking_isolationlevel = events.data.value('(./data[@name="blocked_process"]/value[1]/blocked-process-report/blocked-process/process/@isolationlevel)[1]', 'nvarchar(100)')
		FROM
			@xml.nodes('/RingBufferTarget/event') events(data)
		ORDER BY
			[time] DESC
	END
	ELSE IF @pExtendedEventName = 'Deadlocks' BEGIN
		SELECT 
			database_name = events.data.value('(./data[@name="database_name"]/value[1])[1]', 'VARCHAR(100)'),
			event_name = events.data.value('(./@name)', 'varchar(500)'),
			time = events.data.value('(./@timestamp)', 'datetime2'),
			victim_list = events.data.query('(./data[@name="xml_report"]/value/deadlock/victim-list)'),
			process_list = events.data.query('(./data[@name="xml_report"]/value/deadlock/process-list)'),
			resource_list = events.data.query('(./data[@name="xml_report"]/value/deadlock/resource-list)')
		FROM
			@xml.nodes('/RingBufferTarget/event') events(data)
		ORDER BY
			[time] DESC
	END
	ELSE BEGIN
		SELECT 
			database_name = events.data.value('(./action[@name="database_name"]/value[1])[1]', 'VARCHAR(100)'),
			client_hostname = events.data.value('(./action[@name="client_hostname"]/value[1])[1]', 'VARCHAR(100)'),
			event_name = events.data.value('(./@name)', 'varchar(500)'),
			time = events.data.value('(./@timestamp)', 'datetime2'),
			cpu = events.data.value('(./data[@name="cpu_time"]/value[1])[1]', 'bigint'),
			durationMS = events.data.value('(./data[@name="duration"]/value[1])[1]', 'bigint') / 1000,
			statement = events.data.value('(./data[@name="statement"]/value[1])[1]', 'nvarchar(MAX)'),
			writes = events.data.value('(./data[@name="writes"]/value[1])[1]', 'bigint'),
			physical_reads = events.data.value('(./data[@name="physical_reads"]/value[1])[1]', 'bigint'),
			logical_reads = events.data.value('(./data[@name="logical_reads"]/value[1])[1]', 'bigint'),
			row_count = events.data.value('(./data[@name="row_count"]/value[1])[1]', 'bigint')
		FROM
			@xml.nodes('/RingBufferTarget/event') events(data)
		ORDER BY
			[time] DESC
	END


END
GO
