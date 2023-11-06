SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[Finance_GetAgentMarkerDetailByType]
(	
	/*
		Finance App
		3.2 Get Agent Marker Detail by Type  戶口貸款-貸款/過期貸款明細


		 EXEC [apiGet].[Finance_GetAgentMarkerDetailByType] '1000010180','HKD','MARKER','A'
		 EXEC [apiGet].[Finance_GetAgentMarkerDetailByType] '10000000015857','HKD','OVERDUE','S'
		 EXEC [apiGet].[Finance_GetAgentMarkerDetailByType] '10000000015857','HKD','MARKER','S'
	*/

    @pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pShowType VARCHAR(10), --貸款類型(MARKER(貸款)/OVERDUE(過期貸款)
	@pIncludeDown VARCHAR(1), --包下線類型(S(自己)/D(只是下線)/A(自己+下線)
	@pAppType VARCHAR(20)=''

)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnList TABLE( 
		TotalIouAmount				NUMERIC(18,4) NOT NULL, --個人貸款
		MarkerType					VARCHAR(1), --貸款類型(I(下線貸款)/O(下線營運貸款),F(下線海外貸款)
		MarkerTypeTotalIouAmt		NUMERIC(18,4) NOT NULL, --戶口貸款
		AgentCodeIn					VARCHAR(14), --代理
		AgentCode_Display			NVARCHAR(30), --戶口
		AgentCName					NVARCHAR(50), --戶口名稱 
		CurDateTime					DATETIME2(7) NOT NULL, --借貸日期
		IsExpired					VARCHAR(1), --是否過期(Y(已過期)/N(未過期))
		Borrower				    NVARCHAR(100), --借貸人
		IouType						VARCHAR(10), --借貸類(SO(股本)/IO(IOU)/CIO(公司U)
		Outstanding					NUMERIC(18,4) NOT NULL, --尚欠
		Penalty						NUMERIC(18,4) NOT NULL, --罰息
		IouAmount					NUMERIC(18,4) NOT NULL, --借款
		PassedDays					INT NOT NULL, --已簽天數
		RefNo						VARCHAR(15), --單號
		CreditDays					INT NOT NULL, --天數
		CompNo						INT NOT NULL, --公司編號
		CompCName					NVARCHAR(30), --公司名稱
		UpdByCName					NVARCHAR(30), --經手人
		Remark						NVARCHAR(1500), --備註
		ExpiryDate					DATETIME2(7)
	)

	--FOR DBML 
	 
	  --SELECT * FROM @sRtnList
	  --RETURN
	

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME;

	--------------------------------------------------------------------------------------------------------------------

	SET @sAgentCodeIn = @pAgentCodeIn
	SET @sCutOffDate = CONVERT(DATE, GETDATE());
	SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);

	--------------------------------------------------------------------------------------------------------------------

	DECLARE @sAgentCode NVARCHAR(20),
		    @sType		VARCHAR(10);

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
		  ) AND
		  (
			(@pIncludeDown = 'S' AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn) OR
			(@pIncludeDown = 'D' AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn) OR
            (@pIncludeDown = 'A')
		  )
		  
	---------------------------------------------------------------------------------------------------
    --匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	---------------------------------------------------------------------------------------------------------------------
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')
	
	---------------------------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')

	--------------------------------------------------------------------------------------------------------------------

	;WITH cteIOUPenalty AS(
		--罰息
		SELECT eip.wAgentCodeIn, eip.wRefNo, eip.wMType, SUM(eip.wCurPenalty - eip.wTotSettleAmt) as wPenalty				
		FROM  Rollsmary.dbo.eIOUPenalty eip
		INNER JOIN @sCompList scl ON scl.wCompNo = eip.wCompNo
		INNER JOIN #sSubAgentCodeIn al ON eip.wAgentCodeIn = al.wAgentCodeIn 
		WHERE ISNULL(eip.wRefNo,'') <> '' AND
			  eip.wActionType = '' AND
			  eip.wDisable_Current <> 1 AND
			  eip.wDisable_Permanent <> 1 AND
			  eip.wStatus = 'O'
		GROUP BY eip.wAgentCodeIn, eip.wRefNo, eip.wMType 
	), cteIOU AS(
		SELECT 
			'I' AS MarkerType,
			e.wAgentCodeIn AS AgentCodeIn,
			ag.wAgentCode_Display AS AgentCode_Display,
			ag.wCName AS AgentCName, 
        	e.wCurrCode AS wCurrCode,
			e.wCurDateTime AS CurDateTime,
			CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END AS IsExpired,
			ISNULL(mc.wCustCName,'') AS Borrower,
			e.wTranType AS IouType,
			(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS Outstanding,
			ISNULL(cioup.wPenalty,0) as Penalty,	
			ISNULL(e.wAmount,0) AS IouAmount,
			DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS PassedDays,
			e.wRefNo AS RefNo,
			e.wCreditDay AS CreditDays,
			e.wCompNo AS CompNo,
			e.wUpdBy AS UpdBy,
			e.wRemark AS Remark,
			e.wCheckOutDateTime AS CheckOutDateTime
        FROM Rollsmary.dbo.eIOUTran e
		INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
		INNER JOIN #sSubAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN Rollsmary.dbo.mAgent ag ON ag.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN Rollsmary.dbo.mCustomer mc ON e.wCustomerRid = mc.RowID
		LEFT JOIN cteIOUPenalty cioup ON cioup.wRefNo = e.wRefNo AND e.wAgentCodeIn = cioup.wAgentCodeIn  AND cioup.wMType = 'IOU'
        WHERE e.wTranType IN ('SO','IO','CIO') AND
			  (@pCurrCode = '' OR @pCurrCode = e.wCurrCode OR @pAppType = 'MACAU') AND
		      CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
		      (
				 e.wStatus = 'O' OR
				 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
			  ) AND
			  (
				(@pShowType = 'MARKER') OR
				(@pShowType = 'OVERDUE' AND (DATEADD(d, e.wCreditDay-1, CONVERT(DATE,ISNULL(e.wCheckOutDateTime,e.wCurDateTime))) < @sCutOffDate))
			  )

		UNION ALL

		SELECT (CASE WHEN e.wType = 'Y' THEN 'O' WHEN e.wType = 'F' THEN 'F' ELSE '' END) AS MarkerType,
				e.wAgentCodeIn AS AgentCodeIn,
				ag.wAgentCode_Display AS AgentCode_Display,
				ag.wCName AS AgentCName, 
        		e.wCurrCode AS wCurrCode,
				e.wCurDateTime AS CurDateTime,
				CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END AS IsExpired,
				ISNULL(mc.wCustCName,'') AS Borrower,
				e.wTranType AS IouType,
				(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS Outstanding,
				ISNULL(cioup.wPenalty,0) as Penalty,	
				ISNULL(e.wAmount,0) AS IouAmount,
				DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS PassedDays,
				e.wRefNo AS RefNo,
				e.wCreditDay AS CreditDays,
				e.wCompNo AS CompNo,
				e.wUpdBy AS UpdBy,
				e.wRemark AS Remark		,
				e.wCheckOutDateTime AS wCheckOutDateTime
		FROM Rollsmary.dbo.eSpecialIOUTran e 
		INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
		INNER JOIN #sSubAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN Rollsmary.dbo.mAgent ag ON ag.wAgentCodeIn = e.wAgentCodeIn 
        LEFT JOIN Rollsmary.dbo.mCustomer mc ON e.wCustomerRid = mc.RowID
		LEFT JOIN cteIOUPenalty cioup ON cioup.wRefNo = e.wRefNo AND e.wAgentCodeIn = cioup.wAgentCodeIn  AND cioup.wMType IN ('Y','F')
		WHERE e.wTranType IN ('SO','IO','CIO') AND 
			  e.wType IN ('Y','F') AND
			  (@pCurrCode = '' OR @pCurrCode = e.wCurrCode OR @pAppType = 'MACAU') AND
			  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
			  (
				 e.wStatus = 'O' OR
				 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
			  ) AND
			  (
				(@pShowType = 'MARKER') OR
				(@pShowType = 'OVERDUE' AND (DATEADD(d, e.wCreditDay-1, CONVERT(DATE,ISNULL(e.wCheckOutDateTime,e.wCurDateTime))) < @sCutOffDate))
			  )
	)

	INSERT INTO @sRtnList
	(
	    TotalIouAmount,
	    MarkerType,
	    MarkerTypeTotalIouAmt,
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    CurDateTime,
	    IsExpired,
	    Borrower,
	    IouType,
	    Outstanding,
	    Penalty,
	    IouAmount,
	    PassedDays,
	    RefNo,
	    CreditDays,
	    CompNo,
	    CompCName,
	    UpdByCName,
	    Remark,
		ExpiryDate
	)
	SELECT 0,
		   ci.MarkerType,
		   0,
		   ci.AgentCodeIn,
		   ci.AgentCode_Display,
		   ci.AgentCName,
		   ci.CurDateTime,
		   ci.IsExpired,
		   ci.Borrower,
		   ci.IouType,
		   IIF(@pAppType = 'MACAU', ci.Outstanding * (1 / tcr.wFxRate), ci.Outstanding),
		   IIF(@pAppType = 'MACAU', ci.Penalty * (1 / tcr.wFxRate), ci.Penalty),
		   IIF(@pAppType = 'MACAU', ci.IouAmount * (1 / tcr.wFxRate), ci.IouAmount),
		   ci.PassedDays,
		   ci.RefNo,
		   ci.CreditDays,
		   ci.CompNo,
		   mc.wCName,
		   mu.wCName,
		   ci.Remark,
		   DateAdd(DAY, ci.CreditDays, CONVERT(date, ISNULL(ci.CheckOutDateTime, ci.CurDateTime)))
	FROM cteIOU ci
	INNER JOIN #tmpCurrRate tcr ON tcr.wToCurrCode = ci.wCurrCode
	INNER JOIN Rollsmary.dbo.mCompany mc ON mc.wCompNo = ci.CompNo
	LEFT JOIN Rollsmary.dbo.mUsr mu ON mu.RowID = ci.UpdBy
	WHERE (ci.IsExpired = (CASE WHEN @pShowType = 'OVERDUE' THEN 'Y' ELSE '' END) OR @pShowType = 'MARKER')

	;WITH cteMarkerTypeTotalIouAmt AS(
		SELECT srl.MarkerType, SUM(srl.Outstanding) AS MarkerTypeTotalIouAmt
		FROM @sRtnList srl
		GROUP BY srl.MarkerType
	),cteTotalIouAmount AS(
		SELECT SUM(srl.Outstanding) AS TotalIouAmount
		FROM @sRtnList srl
	)
	UPDATE srl
	SET srl.MarkerTypeTotalIouAmt = cmttia.MarkerTypeTotalIouAmt, srl.TotalIouAmount = ctia.TotalIouAmount
	FROM @sRtnList srl
	INNER JOIN cteMarkerTypeTotalIouAmt cmttia ON cmttia.MarkerType = srl.MarkerType
	INNER JOIN cteTotalIouAmount ctia ON 1 = 1

	SELECT *	
	FROM @sRtnList srl
	ORDER BY (CASE WHEN srl.MarkerType = 'I' THEN 1
				   WHEN srl.MarkerType = 'O' THEN 2
				   WHEN srl.MarkerType = 'F' THEN 3 END), 
			  srl.CurDateTime DESC
	
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	   DROP TABLE #tmpCurrRate;

END



GO
