SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileDownConditionSet]
(
   /*
	  API>SUNV2  18.6.3 Get Agent Profile DownConditionSet    下線獨立戶口設置 （下線戶口設定）
	  exec [apiGet].[SUN_GetAgentProfileDownConditionSet] '1000010180'

	  2019-07-05 17:13 改為用賬房月份
	  2019-07-07 12:33 修改本月最高批額的logic
	  2019-07-29 17:00 OP#31878   dbo.AgentProfileConditionSet 相關的SP去掉批額
	  2019-08-05 14:30 DefaultMarkerReturnDay 改為從罰息設定取
	  2019-08-07 23:13:00 Check時DefaultCreditDay改爲Max最大,因爲最大才合理, 找不到用Default=20
	  2019-08-08 01:50:10  Check時DefaultCreditDay改爲下線自己的 & 股東兩者取最大,因爲Sync Data有用下線的比股東的大, Save不了  ***s***
	  2019-08-09 18:49:32 DefaultMarkerReturnDay 1.所用於比較的值就是根據罰息表股東的預設 和 其所有直屬下線的設定中的_下線/個別天數_, 然後再取最大 2.如果沒有,則HardCode 20  ***s***
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sNow						DATETIME2 = dbo.fnUTC8Now();
	--DECLARE @sCageYear					VARCHAR(4) = DATEPART(YEAR,@sNow),
	--		@sCageMonth					VARCHAR(2) = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
	--		@sHighestCreditAmtCurrMth   NUMERIC(18,4) = 0

	--SELECT @sCageYear =  msp.wYear, @sCageMonth= msp.wMonth
	--FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
	--WHERE msp.wCompNo = 95 AND 
	--	  @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

	----本月最高要算上本月之前最後一次的金額
	----因為有可能上一個月也沒有設置，所以要找到這個月之前的最尾一條
	--SELECT TOP 1 @sHighestCreditAmtCurrMth = CreditAmt 
	--FROM AgentProfileConditionSetCreditHist WITH (NOLOCK)
	--WHERE AgentCodeIn = @pAgentCodeIn AND 
	--	CreditStatus = 'C' AND 
	--	RecStatus = 'A' AND
	--    (CageYear < @sCageYear OR
	--	 (CageYear = @sCageYear AND
	--	  CageMonth < @sCageMonth))
	--ORDER BY CrtTimestamp DESC

	----存在本月批額跟本月之前的批額高，用本月最高批額
	--SELECT @sHighestCreditAmtCurrMth = ISNULL(MAX(CreditAmt),@sHighestCreditAmtCurrMth)
	--FROM AgentProfileConditionSetCreditHist WITH (NOLOCK)
	--WHERE AgentCodeIn = @pAgentCodeIn AND 
	--	CreditStatus = 'C' AND 
	--	RecStatus = 'A' AND
	--    CageYear = @sCageYear AND 
	--	CageMonth = @sCageMonth AND
	--	CreditAmt > @sHighestCreditAmtCurrMth

	/*
       2019-08-09 18:36:51
		Check MarkerReturnDay Logic
		1.所用於比較的值就是根據罰息表股東的預設 和 其所有直屬下線的設定中的_下線/個別天數_, 然後再取最大 2.如果沒有,則HardCode 20
		*/


	DECLARE @sDefaultMarkerReturnDay int,--所用於比較的值就是根據罰息表股東的預設 和 其所有直屬下線的設定中的_下線/個別天數_, 然後再取最大, 如果沒有, 則HardCode 20
			@sShareDefaultMarkerReturnDay int,
			@sAllShareDownlineMarkerReturnDay int;		   
	   

	SELECT @sShareDefaultMarkerReturnDay = MAX(wCreditDay) 
	           FROM [RollsMary].dbo.eIOUPenaltySet ips
			   INNER JOIN [RollsMary].dbo.mAgent ma ON  ips.wAgentCodeIn_Share =  ma.wUpLvlAgentCodeIn
			   WHERE ips.wStatus = 'O' AND ma.wAgentCodeIn = @pAgentCodeIn	   
			  
	SELECT  @sAllShareDownlineMarkerReturnDay = MIN(wCreditDay)
		  FROM [RollsMary].dbo.eIOUPenaltySet ps
			INNER JOIN Rollsmary.dbo.mAgent subma ON ps.wAgentCodeIn = subma.wAgentCodeIn 
			INNER JOIN RollsMary.dbo.mAgent ma ON subma.wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
			WHERE ps.wStatus = 'O' AND ma.wAgentCodeIn = @pAgentCodeIn;

	IF (@sShareDefaultMarkerReturnDay IS NULL AND @sAllShareDownlineMarkerReturnDay IS NULL)
	BEGIN
		SELECT  @sDefaultMarkerReturnDay = 20
	END
	ELSE
    BEGIN
		SELECT  @sDefaultMarkerReturnDay = 	CASE WHEN ISNULL(@sShareDefaultMarkerReturnDay,0) > ISNULL(@sAllShareDownlineMarkerReturnDay,0) THEN @sShareDefaultMarkerReturnDay ELSE @sAllShareDownlineMarkerReturnDay END
	END

	SELECT m.wAgentCodeIn AS AgentCodeIn,
	       m.wAgentCode AS AgentCode ,
		   m.wCName AS AgentCName,
		   ap.RowID, ap.CrtTimestamp, ap.IsDefaultSetting, ap.IsBeforeMarkerNotify,
		   --CASE ap.CreditStatus WHEN 'C' THEN ap.CreditAmt ELSE ap.CreditAmtTemp END AS CreditAmt, 
		   --ap.CreditAmtTemp, HighestCreditAmtCurrMonth = ISNULL(@sHighestCreditAmtCurrMth,0), ap.CreditStatus,
		   ap.IsHoldCredit , ap.MarkerReturnDay ,ap.IsMappingAssistantContact, ap.IsChipIOrCashNotify, 
	       ap.IsReceiveCashCheckInSMS, ap.IsReceivePromoSMS, ap.UpdBy, ap.UpdDT, 
		   ISNULL(@sDefaultMarkerReturnDay,20) AS DefaultMarkerReturnDay 
    FROM [RollsMary].dbo.mAgent m WITH (NOLOCK)
	LEFT JOIN [dbo].[AgentProfileConditionSet] ap WITH (NOLOCK) ON m.wAgentCodeIn = ap.AgentCodeIn AND ap.RecStatus = 'A' AND ap.ProfileTranType = 'I' 

	WHERE m.wAgentCodeIn = @pAgentCodeIn
END
GO
