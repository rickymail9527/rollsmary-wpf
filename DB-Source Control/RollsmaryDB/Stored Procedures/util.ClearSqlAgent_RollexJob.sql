SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ClearSqlAgent_RollexJob]
AS
BEGIN

	Declare @sJobName nvarchar(200)
	DECLARE rec_cursor CURSOR FOR
		SELECT 
			[sJOB].[name] AS [JobName]
		FROM
			[msdb].[dbo].[sysjobs] AS [sJOB]
		Where ([sJOB].[name] like '%DailyAgentAccountTypeUpDownJob%' And [sJOB].[date_created] < DATEADD(HOUR, -1, getdate()))
				Or
				(([sJOB].[name] like '%spaCalcChipTranInterestJob%' Or [sJOB].[name] like '%spqGetMthEndInfoJob%')
					And [sJOB].[date_created] < DATEADD(MONTH, -1, CONVERT(DateTime, Convert(varchar(6), GETDATE(), 112)+'01')))			
		ORDER BY [JobName]
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @sJobName
	WHILE @@FETCH_STATUS = 0
	BEGIN
		EXEC msdb.dbo.sp_delete_job @job_name = @sJobName;
		------
		FETCH NEXT FROM rec_cursor INTO @sJobName
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;

END


GO
