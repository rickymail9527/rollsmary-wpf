SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentMarker]
    (
      --EXEC spq.GetCreditControlAgentMarker '1000010180'
      @pAgentCodeIn VARCHAR(14) 

    )
AS
    BEGIN
        SET NOCOUNT ON;

		/*
    DECLARE @sRtnLst TABLE
    (
    	wIOUAmount						NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount				NUMERIC (18,4) DEFAULT 0,
		wIOUPenalty						NUMERIC (18,4) DEFAULT 0,
		wIOUDownAmount					NUMERIC (18,4) DEFAULT 0,
        wIOUDownExpireAmount			NUMERIC (18,4) DEFAULT 0,
		wIOUDownPenalty					NUMERIC (18,4) DEFAULT 0,
		wOperationIOUAmount				NUMERIC (18,4) DEFAULT 0,
        wOperationIOUExpireAmount		NUMERIC (18,4) DEFAULT 0,
		wOperationIOUPenalty			NUMERIC (18,4) DEFAULT 0,
		wOperationIOUDownDownAmount		NUMERIC (18,4) DEFAULT 0,
        wOperationIOUDownExpireAmount	NUMERIC (18,4) DEFAULT 0,
		wOperationIOUDownPenalty		NUMERIC (18,4) DEFAULT 0,
        wForeignIOUAmount				NUMERIC (18,4) DEFAULT 0,
        wForeignIOUExpireAmount			NUMERIC (18,4) DEFAULT 0,
		wForeignIOUPenalty				NUMERIC (18,4) DEFAULT 0,
        wForeignIOUDownAmount			NUMERIC (18,4) DEFAULT 0,
        wForeignIOUDownExpireAmount		NUMERIC (18,4) DEFAULT 0,
		wForeignIOUDownPenalty			NUMERIC (18,4) DEFAULT 0
	);
	SELECT * FROM @sRtnLst
	*/
	-- End ---------------------------------------
		DECLARE 
		@wIOUAmount						NUMERIC (18,4) ,
        @wIOUExpireAmount				NUMERIC (18,4) ,
		@wIOUPenalty					NUMERIC (18,4) ,
		@wIOUDownAmount					NUMERIC (18,4) ,
        @wIOUDownExpireAmount			NUMERIC (18,4) ,
		@wIOUDownPenalty				NUMERIC (18,4) ,
		@wOperationIOUAmount			NUMERIC (18,4) ,
        @wOperationIOUExpireAmount		NUMERIC (18,4) ,
		@wOperationIOUPenalty			NUMERIC (18,4) ,
		@wOperationIOUDownDownAmount	NUMERIC (18,4) ,
        @wOperationIOUDownExpireAmount	NUMERIC (18,4) ,
		@wOperationIOUDownPenalty		NUMERIC (18,4) ,
        @wForeignIOUAmount				NUMERIC (18,4) ,
        @wForeignIOUExpireAmount		NUMERIC (18,4) ,
		@wForeignIOUPenalty				NUMERIC (18,4) ,
        @wForeignIOUDownAmount			NUMERIC (18,4) ,
        @wForeignIOUDownExpireAmount	NUMERIC (18,4) ,
		@wForeignIOUDownPenalty			NUMERIC (18,4), 
		@sMainCompNo					INT, 
		@sMainCageCodeIn				Varchar(14),
		@sYearMth						VARCHAR(6)

		 Select @sMainCompNo = dbo.fnGetMainCompNo(-1, '')
		 Select @sMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sMainCompNo And wCageCode ='001'
		 SELECT TOP 1 @sYearMth = wYear + wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @sMainCompNo  
		 And wCageCodeIn = @sMainCageCodeIn
		 ORDER BY wEndDateTime DESC;
		 
		WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wCurDateTime, wCreditDay, wStatus,
		  wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wCurDateTime, wCreditDay, wStatus,
		  wTranType FROM arch.vwIOUTran AS vit
		) 
		SELECT
			@wIOUAmount =SUM(CASE WHEN ei.wAgentCodeIn  = @pAgentCodeIn THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) , 
			@wIOUExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) AND ei.wAgentCodeIn  = @pAgentCodeIn THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END ) ,
			@wIOUDownAmount  = SUM(wAmountHKD - wTotSetAmtHKD) , 
			@wIOUDownExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END )  
		FROM cteAllIOUTran ei
		 INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ei.wAgentCodeIn
		WHERE
			ei.wStatus ='O' AND 

		    mal.wLvlAgentCodeIn = @pAgentCodeIn
				
                AND ( wEffectYearMth <= @sYearMth
                AND ( wExpireYearMth = '' OR wExpireYearMth >= @sYearMth))

		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wType, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wCurDateTime, wCreditDay, wStatus,
			wTranType 
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wType, wAmountHKD, wTotSetAmtHKD, wCheckOutDateTime, wCurDateTime, wCreditDay, wStatus,
			wTranType  
			FROM arch.vwSpecialIOUTran AS vsit
		)
		SELECT
			@wOperationIOUAmount =SUM(CASE WHEN ei.wAgentCodeIn  = @pAgentCodeIn AND ei.wType = 'Y' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) , 
			@wOperationIOUExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) AND ei.wAgentCodeIn  = @pAgentCodeIn AND ei.wType = 'Y' THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END ) ,
			@wOperationIOUDownDownAmount  = SUM(CASE WHEN ei.wType = 'Y' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) , 
			@wOperationIOUDownExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) AND ei.wType = 'Y' THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END )  ,
			@wForeignIOUAmount =SUM(CASE WHEN ei.wAgentCodeIn  = @pAgentCodeIn AND ei.wType = 'F' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) , 
			@wForeignIOUExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) AND ei.wAgentCodeIn  = @pAgentCodeIn AND ei.wType = 'F' THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END ) ,
			@wForeignIOUDownAmount  = SUM(CASE WHEN ei.wType = 'F' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) , 
			@wForeignIOUDownExpireAmount = SUM ( CASE WHEN (datediff(day, CONVERT(date, ISNULL(wCheckOutDateTime,wCurDateTime) ), dbo.fnUTC8Now())+ 1- wCreditDay > 0 ) AND ei.wType = 'F' THEN (wAmountHKD - wTotSetAmtHKD) ELSE 0 END )  
		FROM cteAllSpecialIOUTran ei
		 INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ei.wAgentCodeIn
		WHERE
			ei.wStatus ='O' AND 

		    mal.wLvlAgentCodeIn = @pAgentCodeIn
				
                AND ( wEffectYearMth <= @sYearMth
                AND ( wExpireYearMth = '' OR wExpireYearMth >= @sYearMth))
				AND wTranType NOT IN ('CWO','TSO')

	     ;WITH cteAllIOUPenalty AS 
		   (
			 SELECT RowID, wAgentCodeIn, wMType, wCurPenaltyHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wTotSettleAmtHKD FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			--  UNION ALL
			--  SELECT RowID, wAgentCodeIn, wMType, wCurPenaltyHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wTotSettleAmtHKD FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		   )
		SELECT
			@wIOUPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN ip.wAgentCodeIn = @pAgentCodein AND wMType = 'IOU' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  )),
			@wIOUDownPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN  wMType = 'IOU' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  )),
			@wOperationIOUPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN ip.wAgentCodeIn = @pAgentCodein AND wMType = 'Y' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  )),
			@wOperationIOUDownPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN wMType = 'Y' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  )),
			@wForeignIOUPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN ip.wAgentCodeIn = @pAgentCodein AND wMType = 'F' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  )),
			@wForeignIOUDownPenalty = CONVERT(NUMERIC(18, 4), SUM(CASE WHEN wMType = 'F' THEN ISNULL(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0) ELSE 0 END  ))

		FROM cteAllIOUPenalty ip
		 INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ip.wAgentCodeIn
		
		WHERE ip.wActionType = ''
			AND ip.wDisable_Current != 1
			AND ip.wDisable_Permanent != 1
			AND ip.wStatus = 'O'
			AND	mal.wLvlAgentCodeIn = @pAgentCodeIn
			
		GROUP BY ip.wAgentCodeIn
		HAVING (isnull(SUM(ip.wCurPenaltyHKD), 0) - isnull(SUM(ip.wTotSettleAmtHKD), 0)) <> 0


		SELECT 
		@wIOUAmount AS wIOUAmount,
        @wIOUExpireAmount AS wIOUExpireAmount,
		@wIOUPenalty AS wIOUPenalty,
		@wIOUDownAmount AS wIOUDownAmount,
        @wIOUDownExpireAmount AS wIOUDownExpireAmount,
		@wIOUDownPenalty AS wIOUDownPenalty,
		@wOperationIOUAmount AS wOperationIOUAmount,
        @wOperationIOUExpireAmount AS wOperationIOUExpireAmount,
		@wOperationIOUPenalty AS wOperationIOUPenalty,
		@wOperationIOUDownDownAmount AS wOperationIOUDownDownAmount,
        @wOperationIOUDownExpireAmount AS wOperationIOUDownExpireAmount,
		@wOperationIOUDownPenalty AS wOperationIOUDownPenalty,
        @wForeignIOUAmount AS wForeignIOUAmount,
        @wForeignIOUExpireAmount AS wForeignIOUExpireAmount,
		@wForeignIOUPenalty AS wForeignIOUPenalty,
        @wForeignIOUDownAmount AS wForeignIOUDownAmount,
        @wForeignIOUDownExpireAmount AS wForeignIOUDownExpireAmount,
		@wForeignIOUDownPenalty AS wForeignIOUDownPenalty
    END




GO
