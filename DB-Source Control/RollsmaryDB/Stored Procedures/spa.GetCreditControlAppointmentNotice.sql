SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetCreditControlAppointmentNotice]
    --EXEC [spa].[GetCreditControlwAppointmentNotice]
AS
    BEGIN
        SET NOCOUNT ON;
		DECLARE
		@sRecipients				VARCHAR(MAX) ,
		@sSubject					NVARCHAR(100),
		@sMessage					NVARCHAR(MAX),
		@sBody						NVARCHAR(MAX) = '',
		@stmpBody						NVARCHAR(MAX) = ''

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())


	;WITH cteIOU AS(
			SELECT 
				wAgentCodeIn,
				SUM((wAmount - wTotSetAmt) * cr.wFxRate) AS wOutStanding,
				MAX(DATEDIFF(DAY,DATEADD(DAY, wCreditDay, CAST(wCheckOutDateTime AS DATE)) , dbo.fnUTC8Now())) AS wLstOverDay
	 FROM 
		dbo.mAgentIOU iou 
	INNER JOIN 
		#sCurrRate cr ON iou.wCurrCode = cr.wCurrCode
	WHERE 
		wOverdue = 'Y'
	GROUP BY 
		wAgentCodeIn

	)

	SELECT 
		ROW_NUMBER()OVER(ORDER BY wAgentCode_Old) AS wRowID,wAgentCode_Old,wCName,iou.wOutStanding,wLstOverDay,wResponse 
	INTO #tmpCreditControl
	FROM 
		eCreditControlContact ccRecord 
	INNER JOIN 
		(SELECT wAgentCodeIn,MAX(wCurDateTime) AS wCurDateTime FROM dbo.eCreditControlContact GROUP BY wAgentCodeIn) ccLastRecord
	ON ccLastRecord.wAgentCodeIn = ccRecord.wAgentCodeIn AND ccLastRecord.wCurDateTime = ccRecord.wCurDateTime 
	INNER JOIN 
		dbo.mAgent ma ON ccrecord.wAgentCodeIn=ma.wAgentCodeIn
	INNER JOIN 
		cteIOU iou ON iou.wAgentCodeIn = ccRecord.wAgentCodeIn
	WHERE 
			ccRecord.wAppointmentDate = CAST (dbo.fnUTC8Now() AS DATE)
		AND  
			ccRecord.wIsNotice= 'Y'

		DECLARE @sLoopStart INT
		DECLARE @sLoopCount INT
		SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM #tmpCreditControl
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN
		
			SELECT @stmpBody = N'戶口:' + wAgentCode_Old + N' 姓名' + wCName  + N' 過期數(萬)' +  CAST((wOutStanding / 10000 ) AS VARCHAR(100)) + N' 最長天期: ' +  CAST(wLstOverDay AS VARCHAR(100))  + N' 回應: ' + wResponse  FROM #tmpCreditControl WHERE wRowID =  @sLoopStart				
			SET @sBody = @sBody +  CHAR(13) + CHAR(10) +  @stmpBody

			SET @sLoopStart =  @sLoopStart + 1
		END;
		--PRINT @sBody


		SET @sSubject = N'信貸部當日(' + CAST(FORMAT(dbo.fnUTC8Now() ,'yyyy/mm/dd')AS VARCHAR(20)) + ') 跟進事項';
		EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
			@subject = @sSubject,
			@body = @sBody,
			@body_format = 'TEXT';
         
		 
		 IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate     
		 IF OBJECT_ID('tempdb..#tmpCreditControl') IS NOT NULL
			DROP TABLE #tmpCreditControl     

 END


GO
