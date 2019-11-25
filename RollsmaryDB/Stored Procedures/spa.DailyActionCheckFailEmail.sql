SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[DailyActionCheckFailEmail]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	DECLARE @sRecipients VARCHAR(MAX) = '',
			@sSubject NVARCHAR(100) = '',
			@sMessage NVARCHAR(MAX) = '',
			@sStartDate DATETIME2,
			@sEndDate DATETIME2,
			@sTableHTML NVARCHAR(MAX);

	SELECT TOP 1 @sRecipients = mst.wValue
	FROM RollsMary.dbo.mSysTable mst
	WHERE mst.wItemCode = 'EMAIL_ACTIONCHECK_GROUP';

	SET @sSubject = 'Action Check Failed Report';
	SET @sStartDate = DATEADD(DAY, -1, DATEADD(HOUR, 9, CAST(CAST(dbo.fnUTC8Now() AS DATE)AS DATETIME)));
	SET @sEndDate =  DATEADD(HOUR, 9, CAST(CAST(dbo.fnUTC8Now() AS DATE)AS DATETIME));

	IF EXISTS(SELECT 1
	FROM RollsMary_Sync.dbo.eActionCheckFailLog eacfl
	WHERE eacfl.wFailedActionCodeDateTime BETWEEN @sStartDate AND @sEndDate
	AND eacfl.wLoginID <> ''
	GROUP BY eacfl.wLoginID
	HAVING COUNT(1) >= 5)
	BEGIN
		SET @sTableHTML = 
		N'<H1>Action Check Failed Report</H1>' +
		N'<table border="1">' +
		N'<tr><th>Machine Name</th><th>Login ID</th><th>Name</th><th>Department</th><th>Failed Action Code DateTime</th><th>MenuAction</th><th>Action Agent</th></tr>';

		WITH cteDetail AS ( 
				SELECT eacfl.wLoginID 
				FROM RollsMary_Sync.dbo.eActionCheckFailLog eacfl 
				WHERE eacfl.wFailedActionCodeDateTime BETWEEN @sStartDate AND @sEndDate
				AND eacfl.wLoginID <> ''
				GROUP BY eacfl.wLoginID
				HAVING COUNT(1) >= 5
			), cteData AS (
				SELECT eacfl.wMachineName,
						eacfl.wLoginID,
						eacfl.wName,
						eacfl.wDepartment,
						eacfl.wFailedActionCodeDateTime,
						eacfl.wMenuAction,
						eacfl.wActionAgentCodeIn 
				FROM RollsMary_Sync.dbo.eActionCheckFailLog eacfl 
				INNER JOIN cteDetail cd ON eacfl.wLoginID = cd.wLoginID				
				WHERE eacfl.wFailedActionCodeDateTime BETWEEN @sStartDate AND @sEndDate
				AND cd.wLoginID <> ''
			)
			SELECT @sMessage = CAST((SELECT td = wMachineName, '',
					td = wLoginID, '',
					td = wName, '',
					td = wDepartment, '',
					td = wFailedActionCodeDateTime, '',
					td = wMenuAction, '',
					td = ISNULL(ma.wAgentCode_Display, '') 
			FROM cteData cd
			LEFT JOIN RollsMary.dbo.mAgent ma ON cd.wActionAgentCodeIn = ma.wAgentCodeIn
			ORDER BY wLoginID, wFailedActionCodeDateTime DESC
			FOR XML PATH('tr'), TYPE) AS NVARCHAR(MAX));

		SET @sTableHTML = @sTableHTML + @sMessage;
		SET @sTableHTML = @sTableHTML + N'</table>';

		--PRINT @sTableHTML;
		IF @sMessage <> ''
		BEGIN
			EXEC msdb.dbo.sp_send_dbmail @profile_name = 'SUNCITY', 
										 @recipients= @sRecipients,
										 @subject = @sSubject,
										 @body = @sTableHTML,
										 @body_format = 'HTML';
		END;
	END;
END
GO
