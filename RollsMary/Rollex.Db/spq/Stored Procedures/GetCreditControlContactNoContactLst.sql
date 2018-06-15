
CREATE PROCEDURE [spq].[GetCreditControlContactNoContactLst]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201506',''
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
	

	
	SELECT 
		(row_number() over (order by wCurDateTime)) as wRowId,wDate AS wFrmDate,CAST(NULL AS DATE) AS wToDate,wIOUOutstanding,wIOUOutstandingF,wIOUOutstandingY,wCurDateTime,0 AS wNoContactDay
	INTO 
		#Rtn
	FROM 
		dbo.eCreditControlContact 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
			
	AND 
		( wResponseStatus != 'ReceiveCall' and  wResponseStatus !=  'OtherPplReceiveCall' AND  wResponseStatus != 'TextReplay'  )

	AND 
		ISNULL(wResponseStatus,'') != ''

	DECLARE @sLoopStart INT  = 1,@sLoopCount INT,@sCurrDateTime AS DATETIME2,@sResponseCurrDateTime AS DATETIME2,@sResponseDate AS DATE
	SELECT @sLoopCount  = COUNT(*) FROM #Rtn
	
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN		
			IF (SELECT COUNT(*) FROM #Rtn WHERE wRowId = @sLoopStart )	  > 0 BEGIN
				SELECT @sCurrDateTime = wCurDateTime FROM #Rtn WHERE wRowId = @sLoopStart
				SET @sResponseDate = NULL
				SET @sResponseCurrDateTime = null
				SELECT TOP 1 @sResponseDate = wDate,@sResponseCurrDateTime = wCurDateTime FROM dbo.eCreditControlContact WHERE wAgentCodeIn = @pAgentCodeIn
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