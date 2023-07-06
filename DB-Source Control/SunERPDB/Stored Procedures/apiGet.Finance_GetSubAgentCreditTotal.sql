SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentCreditTotal]
(
	/*
       Finance App
	   4.10 Get Sub Agent Credit Total 下線管理-總批額

	   EXEC [apiGet].[Finance_GetSubAgentCreditTotal] '10000000015857'

	*/
    @pAgentCodeIn VARCHAR(14),
	@pAppType VARCHAR(20)=''       
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnList TABLE( 
		CurrCode				VARCHAR(3), --貨幣
		Credit					NUMERIC(18, 4) NOT NULL, --總貸款(貨幣)
		CreditUsed				NUMERIC(18, 4) NOT NULL, --信貸額
		CreditBal				NUMERIC(18, 4) NOT NULL --股本
	);

	--FOR DBML 
	 
	  --SELECT * FROM @sRtnList
	  --RETURN
	

	DECLARE @sAgentCodeIn VARCHAR(14),
	        @sAgentCode NVARCHAR(20),
		    @sType		VARCHAR(10),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END
	--------------------------------------------------------------------------------------------------------------------
	SET @sAgentCodeIn = @pAgentCodeIn

	SELECT @sAgentCode = ma.wAgentCode, @sType = ma.wType
	FROM Rollsmary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	IF @sType <> 'AGENT'
	BEGIN
		SELECT @sAgentCodeIn = ma.wAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma
		WHERE ma.wAgentCode = @sAgentCode AND
			  ma.wType = 'AGENT' AND
			  ma.wStatus = 'A'
	END

	SELECT *
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel mal
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND --舊版有去掉YearMth的判斷，暫時跟[apiGet].[UEApps_GetAgentMarkerSummary]統一，要住先
            (mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  )

	--------------------------------------------------------------------------------------------------------------------

	;WITH cteCredit AS (
	   SELECT ct.wCurrCode,
			  ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) AS wCredit, --批額(批+U可簽)			
			  ISNULL(ct.wCreditCapitalAmt, 0) AS wCreditCapital,				  --批額(U可簽額)
			  ISNULL(ct.wCapitalAmt, 0) AS wCapital,						  --批額(股本)
			  ISNULL(ct.wForeignCapitalAmt, 0) AS wCapitalF,				  --批額(海外股本）
			  ISNULL(ct.wMthInterestAmt, 0) AS wMthInterest,				  --批額(月息)
			  ISNULL(ct.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCredit,	  --批額(娛樂場額)
			  ISNULL(ct.wCashLoanAmt, 0) AS wCreditC,						  --批額(個人)
			  ISNULL(ct.wCreditAmtYellow, 0) AS wCreditO,					  --批額(營運)
			  ISNULL(ct.wCreditAmtForeign, 0) AS wCreditF					  --批額(海外)
	   FROM Rollsmary.dbo.eCreditTran ct
	   WHERE ct.wAgentCodeIn = @sAgentCodeIn AND
		     ct.wStatus = 'O'
    ), cteTotalCredit AS(
		SELECT cc.wCurrCode, 
			   SUM(ISNULL(cc.wCapital,0) + ISNULL(cc.wCapitalF,0) + ISNULL(cc.wMthInterest,0) + ISNULL(cc.wCredit,0)  + ISNULL(cc.wMasterCasinoCredit,0)) AS wCredit --可簽額 = 股本+月息+批額(批+U可簽)+娛樂場額， 個人、營運、海外暫時不會有，不加先
		FROM cteCredit cc
		GROUP BY cc.wCurrCode
	)
	, cteIOU AS (
	    SELECT iou.wCurrCode,
			   ISNULL(iou.wAmount,0) - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
        FROM Rollsmary.dbo.eIOUTran iou  WITH (INDEX (PI_IOUTran03) NOLOCK)
		INNER JOIN #sSubAgentCodeIn a on a.wAgentCodeIn = iou.wAgentCodeIn
        WHERE iou.wTranType in ('SO','IO','CIO') AND
			  CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @sCutOffDate AND
			  (
				 iou.wStatus = 'O' OR
				 CONVERT(DATE, iou.wLastSettleDate) > @sCutOffDate		
			  )

		UNION ALL

	    SELECT iou.wCurrCode,
			   ISNULL(iou.wAmount,0) - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
        FROM Rollsmary.dbo.eSpecialIOUTran iou WITH(INDEX (PI_eSpeacialIOUTran_01) NOLOCK)
		INNER JOIN #sSubAgentCodeIn a on a.wAgentCodeIn = iou.wAgentCodeIn
        WHERE iou.wTranType in ('SO','IO','CIO') AND
			  iou.wStatus = 'O' AND
			  iou.wType IN ('Y','F') AND
        	  CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @sCutOffDate AND
			  (
				 iou.wStatus = 'O' OR
				 CONVERT(DATE, iou.wLastSettleDate) > @sCutOffDate		
			  )
	), cteTotalIOU AS(
		SELECT ci.wCurrCode, SUM(ci.wIOU) AS wIOU
		FROM cteIOU ci
		GROUP BY ci.wCurrCode
	)
	INSERT INTO @sRtnList
	(
	    CurrCode,
	    Credit,
	    CreditUsed,
	    CreditBal
	)
	SELECT ctc.wCurrCode AS CurrCode, --貨幣
		   ISNULL(ctc.wCredit,0) AS Credit, --可簽額
		   ISNULL(cti.wIOU,0) AS CreditUsed, --已簽額
		   ISNULL(ctc.wCredit,0) - ISNULL(cti.wIOU,0) AS CreditBal --可簽餘額
	FROM cteTotalCredit ctc
	LEFT JOIN cteTotalIOU cti ON cti.wCurrCode = ctc.wCurrCode

	SELECT *
	FROM @sRtnList

	--------------------------------------------------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn

	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU

END


GO
