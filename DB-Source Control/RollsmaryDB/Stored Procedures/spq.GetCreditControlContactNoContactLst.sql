SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactNoContactLst]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201603',''
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
  SELECT 
	wDate AS wFrmDate,CAST(NULL AS DATE) AS wToDate,wIOUOutstanding,wIOUOutstandingF,wIOUOutstandingY,0 AS wNoContactDay
	INTO 
		#Rtn
	FROM 
		dbo.eCreditControlContact 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn

	*/
	

	;WITH cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wDate, wResponseStatus, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wCurDateTime FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wDate, wResponseStatus, wIOUOutstanding, wIOUOutstandingF, wIOUOutstandingY, wCurDateTime FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT 
		(row_number() over (order by wCurDateTime)) as wRowId,wDate AS wFrmDate,CAST(NULL AS DATE) AS wToDate,wIOUOutstanding,wIOUOutstandingF,wIOUOutstandingY,wCurDateTime,0 AS wNoContactDay
	INTO 
		#Rtn
	FROM 
		cteAllCreditControlContact
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
			
	AND 
		( wResponseStatus != 'ReceiveCall' and  wResponseStatus !=  'OtherPplReceiveCall' AND  wResponseStatus != 'TextReplay'  )

	AND 
		ISNULL(wResponseStatus,'') != ''

	DECLARE @sLoopStart INT  = 1,@sLoopCount INT,@sCurrDateTime AS DATETIME2,@sResponseCurrDateTime AS DATETIME2,@sResponseDate AS DATE
	SELECT @sLoopCount  = COUNT(*) FROM #Rtn

		--DECLARE @sUseArch VARCHAR(1)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheCreditControlContact VARCHAR(1);
							
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN		
			IF (SELECT COUNT(*) FROM #Rtn WHERE wRowId = @sLoopStart )	  > 0 BEGIN
				SELECT @sCurrDateTime = wCurDateTime FROM #Rtn WHERE wRowId = @sLoopStart
				SET @sResponseDate = NULL
				SET @sResponseCurrDateTime = null

				--SELECT @sUseArch = dbo.fnGetUseArch(@sCurrDateTime)
				SET @sTable = 'eCreditControlContact';
				SET @sDateTime = @sCurrDateTime ;
				EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
									@pDateTime = @sDateTime,  -- varchar(20)
									@pUseArch =  @sUseArcheCreditControlContact OUTPUT;

				;WITH cteAllCreditControlContact AS (
					SELECT RowID, wDate, wCurDateTime, wResponseStatus, wAgentCodeIn FROM dbo.eCreditControlContact AS eccc WITH (nolock)
					UNION ALL
					SELECT RowID, wDate, wCurDateTime, wResponseStatus, wAgentCodeIn FROM arch.vwCreditControlContact AS vccc WITH (nolock) WHERE @sUseArcheCreditControlContact = 'Y'
				)
				SELECT TOP 1 @sResponseDate = wDate,@sResponseCurrDateTime = wCurDateTime FROM cteAllCreditControlContact WHERE wAgentCodeIn = @pAgentCodeIn
				AND 
					( wResponseStatus = 'ReceiveCall' or  wResponseStatus =  'OtherPplReceiveCall' or  wResponseStatus = 'TextReplay'  )			
				AND 
					wCurDateTime > @sCurrDateTime 
				ORDER BY wCurDateTime 
				--SELECT @sResponseDate,@sCurrDateTime,@sResponseCurrDateTime
				IF @sResponseDate IS NOT NULL BEGIN
					UPDATE  #Rtn SET  wToDate = @sResponseDate,wNoContactDay = DATEDIFF(DAY,wFrmDate,@sResponseDate) WHERE wRowId = @sLoopStart
					DELETE #Rtn WHERE wCurDateTime > @sCurrDateTime AND wCurDateTime < @sResponseCurrDateTime
					
				END 
				--SELECT * FROM #Rtn
			END 

			SET  @sLoopStart =  @sLoopStart + 1;
		END;
		DELETE #Rtn WHERE wCurDateTime > (SELECT TOP 1 wCurDateTime FROM #Rtn  WHERE wToDate IS NULL ORDER BY wCurDateTime)
		UPDATE #Rtn SET wToDate = dbo.fnUTC8Now() ,wNoContactDay = DATEDIFF(DAY,wFrmDate,CAST (dbo.fnUTC8Now() AS DATE)) WHERE wToDate IS NULL

		SELECT
			wFrmDate,wToDate,wIOUOutstanding,wIOUOutstandingF,wIOUOutstandingY, wNoContactDay
		FROM 
			#Rtn


		IF OBJECT_ID('tempdb..#Rtn') IS NOT NULL
		DROP TABLE #Rtn
END




GO
