SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- For Tracing Always ON Issue
CREATE PROCEDURE [dba].[GetRunningQueryXML]
	@pRtn AS NVARCHAR(MAX) OUTPUT
AS
BEGIN
	SET @pRtn = (
	SELECT
		p.spid, p.status, p.hostname, p.loginame, p.cpu, r.start_time, r.command,
		p.program_name, text AS [sqlQuery]
	FROM
		sys.dm_exec_requests AS r,
		master.dbo.sysprocesses AS p 
		CROSS APPLY sys.dm_exec_sql_text(p.sql_handle)
	WHERE
		p.status NOT IN ('sleeping', 'background') 
	AND r.session_id = p.spid

	FOR XML AUTO
	)

END
GO
