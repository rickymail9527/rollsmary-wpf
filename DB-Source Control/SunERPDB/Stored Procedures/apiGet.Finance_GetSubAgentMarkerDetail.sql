SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentMarkerDetail]
(
	/*
		Finance App
		4.1 Get Sub Agent Marker 下線管理-下線貸款
	   
		EXEC [apiGet].[Finance_GetSubAgentMarkerDetail] '97000000010016','CNY','S'

	*/
    @pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pIncludeDown VARCHAR(1), --包下線類型(S(自己)/D(只是下線)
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
		MarkerTypeTotalPenalty		NUMERIC(18,4) NOT NULL, --戶口罰息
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
		Remark						NVARCHAR(1500) --備註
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
			(@pIncludeDown = 'D' AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn)
		  )

	--------------------------------------------------------------------------------------------------------------------

	CREATE TABLE #sRtnIOUList(
		MType VARCHAR(1),
		RefNo VARCHAR(15),
		UNIQUE(MType,RefNo)
	)

	--未完成的借貸單
	;WITH cteIOU AS(
		SELECT 'I' AS MType,
			   e.wRefNo AS RefNo
		FROM Rollsmary.dbo.eIOUTran e
		INNER JOIN #sSubAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		WHERE e.wTranType IN ('SO','IO','CIO') AND
			  (@pCurrCode = '' OR @pCurrCode = e.wCurrCode) AND
		      CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND --這個條件暫時先跟[apiGet].[UEApps_GetAgentMarkerDetail]保持一致，應該沒影響
		      (
				e.wStatus = 'O' OR
				CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate --這個條件暫時先跟[apiGet].[UEApps_GetAgentMarkerDetail]保持一致，應該沒影響		
			  )

		UNION ALL

		SELECT e.wType AS MType,
			   e.wRefNo AS RefNo
		FROM Rollsmary.dbo.eSpecialIOUTran e 
		INNER JOIN #sSubAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		WHERE e.wTranType IN ('SO','IO','CIO') AND 
			  e.wType IN ('Y','F') AND
			  (@pCurrCode = '' OR @pCurrCode = e.wCurrCode) AND
			  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND --這個條件暫時先跟[apiGet].[UEApps_GetAgentMarkerDetail]保持一致，應該沒影響
			  (
				 e.wStatus = 'O' OR
				 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate --這個條件暫時先跟[apiGet].[UEApps_GetAgentMarkerDetail]保持一致，應該沒影響		
			  )
	)
	INSERT INTO #sRtnIOUList
	(
	    MType,
	    RefNo
	)
	SELECT ci.MType,
		   ci.RefNo
	FROM cteIOU ci

	--如果借貸單只有罰息，也需要return相關單罰息
	;WITH cteIOUPenalty AS(
		--罰息
		SELECT IIF(eip.wMType = 'IOU','I',eip.wMType) AS MType,
			   eip.wRefNo AS RefNo
		FROM  Rollsmary.dbo.eIOUPenalty eip
		INNER JOIN #sSubAgentCodeIn al ON eip.wAgentCodeIn = al.wAgentCodeIn 
		WHERE ISNULL(eip.wRefNo,'') <> '' AND
			  eip.wActionType = '' AND
			  eip.wDisable_Current <> 1 AND
			  eip.wDisable_Permanent <> 1 AND
			  eip.wStatus = 'O' AND
			  eip.wRefNo NOT IN (SELECT RefNo FROM #sRtnIOUList) AND
			  eip.wMType IN ('IOU','Y','F')
		GROUP BY eip.wAgentCodeIn, eip.wRefNo, eip.wMType
		HAVING SUM(eip.wCurPenalty - eip.wTotSettleAmt) <> 0
	)
	INSERT INTO #sRtnIOUList
	(
	    MType,
	    RefNo
	)
	SELECT cip.MType,
		   cip.RefNo
	FROM cteIOUPenalty cip

	;WITH cteIOUPenalty AS(
		--罰息
		SELECT eip.wAgentCodeIn, eip.wRefNo, eip.wMType, SUM(eip.wCurPenalty - eip.wTotSettleAmt) as wPenalty				
		FROM  Rollsmary.dbo.eIOUPenalty eip
		INNER JOIN #sSubAgentCodeIn al ON eip.wAgentCodeIn = al.wAgentCodeIn 
		WHERE ISNULL(eip.wRefNo,'') <> '' AND
			  eip.wActionType = '' AND
			  eip.wDisable_Current <> 1 AND
			  eip.wDisable_Permanent <> 1 AND
			  eip.wStatus = 'O'
		GROUP BY eip.wAgentCodeIn, eip.wRefNo, eip.wMType 
	),cteIOU AS(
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
			e.wRemark AS Remark	
        FROM Rollsmary.dbo.eIOUTran e
		INNER JOIN #sRtnIOUList sril ON sril.MType = 'I' AND sril.RefNo = e.wRefNo
		INNER JOIN Rollsmary.dbo.mAgent ag ON ag.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN Rollsmary.dbo.mCustomer mc ON e.wCustomerRid = mc.RowID
		LEFT JOIN cteIOUPenalty cioup ON cioup.wRefNo = e.wRefNo AND e.wAgentCodeIn = cioup.wAgentCodeIn  AND cioup.wMType = 'IOU'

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
				e.wRemark AS Remark		
		FROM Rollsmary.dbo.eSpecialIOUTran e 
		INNER JOIN #sRtnIOUList sril ON sril.MType = e.wType AND sril.RefNo = e.wRefNo
		INNER JOIN Rollsmary.dbo.mAgent ag ON ag.wAgentCodeIn = e.wAgentCodeIn 
        LEFT JOIN Rollsmary.dbo.mCustomer mc ON e.wCustomerRid = mc.RowID
		LEFT JOIN cteIOUPenalty cioup ON cioup.wRefNo = e.wRefNo AND e.wAgentCodeIn = cioup.wAgentCodeIn  AND cioup.wMType IN ('Y','F')
	)
	INSERT INTO @sRtnList
	(
	    TotalIouAmount,
	    MarkerType,
	    MarkerTypeTotalIouAmt,
		MarkerTypeTotalPenalty,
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
	    Remark
	)
	SELECT 0,
		   ci.MarkerType,
		   0,
		   0,
		   ci.AgentCodeIn,
		   ci.AgentCode_Display,
		   ci.AgentCName,
		   ci.CurDateTime,
		   ci.IsExpired,
		   ci.Borrower,
		   ci.IouType,
		   ci.Outstanding,
		   ci.Penalty,
		   ci.IouAmount,
		   ci.PassedDays,
		   ci.RefNo,
		   ci.CreditDays,
		   ci.CompNo,
		   mc.wCName,
		   mu.wCName,
		   ci.Remark
	FROM cteIOU ci
	INNER JOIN Rollsmary.dbo.mCompany mc ON mc.wCompNo = ci.CompNo
	LEFT JOIN Rollsmary.dbo.mUsr mu ON mu.RowID = ci.UpdBy
	WHERE (@pCurrCode = '' OR @pCurrCode = ci.wCurrCode)

	;WITH cteMarkerTypeTotalIouAmt AS(
		SELECT srl.MarkerType, 
			   SUM(srl.Outstanding) AS MarkerTypeTotalIouAmt,
			   SUM(srl.Penalty) AS MarkerTypeTotalPenalty
		FROM @sRtnList srl
		GROUP BY srl.MarkerType
	),cteTotalIouAmount AS(
		SELECT SUM(srl.Outstanding) AS TotalIouAmount
		FROM @sRtnList srl
	)
	UPDATE srl
	SET srl.TotalIouAmount = ctia.TotalIouAmount,
		srl.MarkerTypeTotalIouAmt = cmttia.MarkerTypeTotalIouAmt, 
		srl.MarkerTypeTotalPenalty = cmttia.MarkerTypeTotalPenalty
	FROM @sRtnList srl
	INNER JOIN cteMarkerTypeTotalIouAmt cmttia ON cmttia.MarkerType = srl.MarkerType
	INNER JOIN cteTotalIouAmount ctia ON 1 = 1

	SELECT *
	FROM @sRtnList
	ORDER BY MarkerType, CurDateTime DESC
	
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn

	IF OBJECT_ID('tempdb..#sRtnIOUList') IS NOT NULL
		DROP TABLE #sRtnIOUList
END


GO
