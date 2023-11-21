SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetFreezeMarkerDtl]
(	
	/*
		Finance App 
		3.3 Get Freeze Marker Detail  戶口貸款-凍結貸款明細

		exec apiGet.Finance_GetFreezeMarkerDtl '10000000015857', 'HKD', 'S'
		exec apiGet.Finance_GetFreezeMarkerDtl '10000000015857', 'CNY', 'S'
		exec apiGet.Finance_GetFreezeMarkerDtl '10000000015857', 'HKD', 'D'
		exec apiGet.Finance_GetFreezeMarkerDtl '10000000015857', 'CNY', 'A'
		exec apiGet.Finance_GetFreezeMarkerDtl '1000010180', '', 'A'
		exec apiGet.Finance_GetFreezeMarkerDtl '1000010180', 'HKD', 'A'
	*/

	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pIncludeDown VARCHAR(1), --包下線類型(S(自己)/D(只是下線)/A(自己+下線)
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnList TABLE( 
		TotalFreezeAmount			NUMERIC(18,6) NOT NULL, --個人貸款
		MarkerType					VARCHAR(1), --貸款類型(I(下線貸款)/O(下線營運貸款),F(下線海外貸款)
		MarkerTypeTotalFreezeAmt	NUMERIC(18,6) NOT NULL, --戶口貸款
		TranType					CHAR(2), --動作(CS(存入)/CR(提取))
		FreezeDate					DATE, --凍結日期
		AgentCodeIn					VARCHAR(14), --代理
		AgentCode_Display			NVARCHAR(30), --戶口
		AgentCName					NVARCHAR(50), --戶口名稱 
		CompNo						INT NOT NULL, --公司編號
		CompCName					NVARCHAR(30), --公司名稱
		RefNo						VARCHAR(15), --單號
		IouType						VARCHAR(10), --借貸類(SO(股本)/IO(IOU)/CIO(公司U)
		FreezeAmount				NUMERIC(18,6) NOT NULL, --金額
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

	;WITH cteData AS(
		--罰息
		SELECT  ect.wCompNo,			
				ect.wAgentCodeIn,
				ect.wDate,
				ect.wTranType,
				ect.wIOURefNo,
				ect.wIOUType,
				IIF(@pAppType = 'MACAU', ect.wAmount * (1 / tcr.wFxRate), ect.wAmount) AS wAmount,
				ect.wRemark		
		FROM  Rollsmary.dbo.eCapitalTran ect
		INNER JOIN #tmpCurrRate tcr ON tcr.wToCurrCode = ect.wCurrCode
		INNER JOIN @sCompList scl ON scl.wCompNo = ect.wCompNo
		INNER JOIN #sSubAgentCodeIn al ON al.wAgentCodeIn = ect.wAgentCodeIn 
		WHERE ect.wType = 'F' AND
			  (ect.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '' OR @pAppType = 'MACAU')
	), cteIOU AS(
		SELECT e.wRefNo,
			   MAX(cd.wIOUType) AS wIOUType,
			   MAX(e.wAgentCodeIn) AS wAgentCodeIn,
			   MAX(e.wTranType) AS wTranType	
        FROM Rollsmary.dbo.eIOUTran e
		INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
		INNER JOIN cteData cd ON cd.wIOURefNo = e.wRefNo
		WHERE cd.wIOUType = 'IOU' AND
		      e.wTranType IN ('SO','IO','CIO')
		GROUP BY e.wRefNo
		
		UNION ALL

		SELECT 
			e.wRefNo,
			MAX(cd.wIOUType) AS wIOUType,
			MAX(e.wAgentCodeIn) AS wAgentCodeIn,
			MAX(e.wTranType) AS wTranType	
        FROM Rollsmary.dbo.eSpecialIOUTran e
		INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
		INNER JOIN cteData cd ON cd.wIOURefNo = e.wRefNo AND cd.wIOUType = e.wType
		WHERE cd.wIOUType IN ('F','Y') AND
		      e.wTranType IN ('SO','IO','CIO')
		GROUP BY e.wRefNo
	)

	INSERT INTO @sRtnList
	(
	    TotalFreezeAmount,
	    MarkerType,
	    MarkerTypeTotalFreezeAmt,
	    TranType,
	    FreezeDate,
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    CompNo,
	    CompCName,
	    RefNo,
	    IouType,
	    FreezeAmount,
	    Remark
	)
	SELECT 0,
		   CASE WHEN cd.wIOUType = 'IOU' THEN 'I'
			    WHEN cd.wIOUType = 'Y' THEN 'O'
				WHEN cd.wIOUType = 'F' THEN 'F'
				END,
		   0,
		   cd.wTranType,
		   cd.wDate,
		   cd.wAgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   cd.wCompNo,
		   mc.wCName,
		   cd.wIOURefNo,
		   ci.wTranType,
		   cd.wAmount,
		   cd.wRemark
	FROM cteData cd
	INNER JOIN cteIOU ci ON ci.wRefNo = cd.wIOURefNo AND ci.wIOUType = cd.wIOUType
	LEFT JOIN Rollsmary.dbo.mCompany mc ON mc.wCompNo = cd.wCompNo 
	LEFT JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = cd.wAgentCodeIn

	;WITH cteMarkerTypeTotalFreezeAmt AS(
		SELECT srl.MarkerType, SUM(IIF(srl.TranType = 'CR' OR　srl.IouType = 'CR'　,srl.FreezeAmount* -1, srl.FreezeAmount)) AS MarkerTypeTotalFreezeAmt
		FROM @sRtnList srl
		GROUP BY srl.MarkerType
	),cteTotalFreezeAmount AS(
		SELECT SUM(IIF(srl.TranType = 'CR' OR　srl.IouType = 'CR'　, srl.FreezeAmount * -1, srl.FreezeAmount)) AS TotalIouAmount
		FROM @sRtnList srl
	)
	UPDATE srl
	SET srl.MarkerTypeTotalFreezeAmt = cmttfa.MarkerTypeTotalFreezeAmt, srl.TotalFreezeAmount = ctfa.TotalIouAmount
	FROM @sRtnList srl
	INNER JOIN cteMarkerTypeTotalFreezeAmt cmttfa ON cmttfa.MarkerType = srl.MarkerType
	INNER JOIN cteTotalFreezeAmount ctfa ON 1 = 1

	
	SELECT *
	FROM @sRtnList srl
	ORDER BY (CASE WHEN srl.MarkerType = 'I' THEN 1
				   WHEN srl.MarkerType = 'O' THEN 2
				   WHEN srl.MarkerType = 'F' THEN 3 END), 
			  srl.FreezeDate DESC
	
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn

END


GO
