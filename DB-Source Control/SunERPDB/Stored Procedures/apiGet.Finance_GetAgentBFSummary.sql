SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE  [apiGet].[Finance_GetAgentBFSummary]
(	
	/*
		Finance App
		2.10 Get Agent B/F Point Detail Summary  戶口概況-戶口(累計)積分狀況明細
		2.11 Get Agent B/F Expense Detail Summary  戶口概況-戶口欠前消費明細 
	*/

	-- exec  [apiGet].[Finance_GetAgentBFSummary] '1000010180', 'DRINK', '', 0, 'N', '201405'
	-- exec  [apiGet].[Finance_GetAgentBFSummary] '1000010180', 'DRINK', '', 0, 'C', '201405'
	-- exec  [apiGet].[Finance_GetAgentBFSummary] '1000010180', 'DRINK', '', 1, 'N'
	-- exec  [apiGet].[Finance_GetAgentBFSummary] '1000010180', 'BFEXP', '', 0, '', '201405',''
	
	@pAgentCodeIn		VARCHAR(14),
	@pItemType			VARCHAR(10),	
	@pCurrCode			VARCHAR(3),
	@pExpireType		VARCHAR(1),		--C=Current Month, N=Not in Current Month Expiry
	@pYearMth			VARCHAR(6)='',
	@pExpType			VARCHAR(10)='', -- BFCardExp:卡消費,BFExp:消費  --把欠前消費拆開前累欠費和前累卡欠費顯示 API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180223
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	--FOR DBML
	DECLARE @sRtnLst AS TABLE (
		wTotalExp  NUMERIC(18, 4),
		wTotalBFExp  NUMERIC(18, 4),
		wTotalBFCardExp  NUMERIC(18, 4),
		wAgentCodeIn   VARCHAR(14), -- 戶口
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wYearMth       VARCHAR(6),
		wCurrCode      VARCHAR(3),  -- 貨幣
		wBal           NUMERIC(18, 4),
		wExpirePeriod  VARCHAR(6),
		wItemType      VARCHAR(10),
		wDrinkGrp      INT,
		wExpireType    VARCHAR(1),
		wExpType		VARCHAR(10) -- 返回wExpType 20180313
	);
	SELECT * FROM @sRtnLst; 
	RETURN;
	--*/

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
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------------------------
	
	DECLARE @sTempDataLst AS TABLE
	( 
		wAgentCodeIn		VARCHAR(14),
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wYearMth			VARCHAR(6),
		wExpirePeriod		VARCHAR(6),
		wCurrCode			VARCHAR(3),
		wAmt					NUMERIC(18, 4),
		wExpType			VARCHAR(10)
	);
	---------------------------------------------------------------------------------------------------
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

	---------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)
	DECLARE @sExpType VARCHAR(2);

	-- Get Current Date of Shift
	if isnull(@pYearMth,'') =''	
		SET @sYearMth = CONVERT(varchar(6), getdate(),112)
	ELSE
		SET @sYearMth = @pYearMth

	SET @sYear = LEFT(@sYearMth, 4)
	SET @sMonth = RIGHT(@sYearMth, 2)
	SET @sExpType = CASE WHEN @pExpType = 'BFCardExp' THEN 'UO'  ELSE '' END

	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--END			

	-- 本月到期積分/未到期積分
	IF (@pItemType ='DRINK')
	BEGIN
		--;WITH cteSettle AS (
		--	SELECT 
		--		e.RowID,
		--		SUM(r.wAmount) AS wSettleAmt
		--	FROM 
		--		RollsMary.dbo.eBFTranSettle r WITH (NOLOCK)
		--	INNER JOIN 
		--		RollsMary.dbo.eBFTran e WITH (NOLOCK) ON e.RowID =r.wBFRID
		--	INNER JOIN 
		--		RollsMary.dbo.eBFTran s WITH (NOLOCK) ON s.RowID =r.wSettleRID
		--	INNER JOIN
		--		RollsMary.dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =s.wPeriodCodeIn
		--	INNER JOIN
		--		RollsMary.dbo.mSettlePeriod m2 WITH (NOLOCK) ON m2.wPeriodCodeIn =s.wPeriodCodeIn_Process
		--	INNER JOIN @sCompList scl
		--		ON scl.wCompNo = e.wCompNo
		--	WHERE
		--		(m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
		--		AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
		--		AND e.wAgentCodeIn=@pAgentCodeIn 
		--		AND e.wItemGrp =@pItemType
		--	GROUP BY
		--		e.RowID
		--)
		INSERT INTO @sTempDataLst
		(
		    wAgentCodeIn,
		    wCompNo,
		    wCageCodeIn,
		    wYearMth,
		    wExpirePeriod,
		    wCurrCode,
		    wAmt,
			wExpType
		)
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCageCodeIn
			,p.wYear+ p.wMonth AS wYearMth
			,e.wExpirePeriod
			,e.wCurrCode       
			,SUM(e.wInAmt-e.wTotSetAmt) 
			,''
		FROM RollsMary.dbo.eBFTran e WITH (NOLOCK)
		INNER JOIN @sCompList scl
			ON scl.wCompNo = e.wCompNo
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod p WITH (NOLOCK) ON p.wPeriodCodeIn =e.wPeriodCodeIn 
		INNER JOIN
			RollsMary.dbo.mSettlePeriod m2 WITH (NOLOCK) ON m2.wPeriodCodeIn =e.wPeriodCodeIn_Process
		WHERE 
			e.wAgentCodeIn =@pAgentCodeIn
			AND (p.wYear < @sYear Or (p.wYear = @sYear And p.wMonth<=@sMonth))
			AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
			AND e.wItemGrp=@pItemType 
			--and wOutAmt=0 and e.wStatus='O'
			AND ISNULL(e.wExpirePeriod,'') <>''
			AND e.wInAmt <>0 
			AND e.wOutAmt = 0
			AND (e.wCurrCode =@pCurrCode OR @pCurrCode = '' OR @pAppType = 'MACAU')
			AND e.wExpirePeriod >= @sYearMth
			AND (e.wExpirePeriod = @sYearMth OR @pExpireType = 'N')
			AND (e.wExpirePeriod > @sYearMth OR @pExpireType = 'C')
		GROUP BY 
			e.wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth , e.wCurrCode, e.wExpirePeriod, e.wPeriodCodeIn_Process
		HAVING 
			SUM(e.wInAmt-e.wTotSetAmt)<>0
	END
	 -- 欠前消費
	ELSE IF (@pItemType ='BFEXP')
	BEGIN
		;WITH cteSettle AS (
			SELECT 
				e.RowID,
				SUM(r.wAmount) AS wSettleAmt
			FROM 
				RollsMary.dbo.eBFTranSettle r WITH (NOLOCK)
			INNER JOIN 
				RollsMary.dbo.eBFTran e WITH (NOLOCK) ON e.RowID =r.wBFRID
			INNER JOIN 
				RollsMary.dbo.eBFTran s WITH (NOLOCK) ON s.RowID =r.wSettleRID
			INNER JOIN
				RollsMary.dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =s.wPeriodCodeIn
			INNER JOIN @sCompList scl
				ON scl.wCompNo = e.wCompNo
			WHERE
				m.wYear+m.wMonth <=@sYearMth
				AND e.wAgentCodeIn=@pAgentCodeIn 
				AND e.wItemGrp =@pItemType
				AND ((@pExpType = 'BFCardExp' AND ISNULL(e.wExpGroup,'') = @sExpType) OR (@pExpType = 'BFExp' AND ISNULL(e.wExpGroup,'') <> 'UO') OR ISNULL(@pExpType,'') = '')
			GROUP BY
				e.RowID
		)
		INSERT INTO @sTempDataLst
		(
		    wAgentCodeIn,
		    wCompNo,
		    wCageCodeIn,
		    wYearMth,
		    wExpirePeriod,
		    wCurrCode,
		    wAmt,
		    wExpType
		)
		SELECT e.wAgentCodeIn 
				,e.wCompNo
				,e.wCageCodeIn
				,p.wYear+ p.wMonth
				,''
				,e.wCurrCode       
				,SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0)) 
				,(CASE WHEN ISNULL(e.wExpGroup,'') = 'UO' THEN 'BFCardExp' ELSE  'BFExp' END)	 AS wExpType  -- 返回wExpType 20180313
		FROM 
			RollsMary.dbo.eBFTran e WITH (NOLOCK)
		INNER JOIN @sCompList scl
			ON scl.wCompNo = e.wCompNo
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod p WITH (NOLOCK) ON p.wPeriodCodeIn =e.wPeriodCodeIn 
		LEFT JOIN 
			cteSettle s ON s.RowID=e.RowID
		--AppType kim
		WHERE 
			wAgentCodeIn =@pAgentCodeIn
			AND p.wYear+p.wMonth <=@sYearMth
			AND wItemGrp= @pItemType
			--and wOutAmt=0 and e.wStatus='O'	
			AND e.wInAmt <>0 
			AND e.wOutAmt = 0
			AND (e.wCurrCode =@pCurrCode OR @pCurrCode='' OR @pAppType = 'MACAU')
			AND ((@pExpType = 'BFCardExp' AND ISNULL(e.wExpGroup,'') = @sExpType) OR (@pExpType = 'BFExp' AND ISNULL(e.wExpGroup,'') <> 'UO') OR ISNULL(@pExpType,'') = '')
		GROUP BY 
			wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth ,e.wCurrCode, e.wExpirePeriod,e.wExpGroup 
		HAVING 
			SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0))<>0
	END
	
	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.wCurrCode = 'HKD', 
			stdl.wAmt = stdl.wAmt * tcr.wFxRate
		--SELECT * 
		FROM @sTempDataLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.wCurrCode
		WHERE stdl.wCurrCode <> 'HKD'
	END

	-- Return.
	DECLARE @sTotalExp NUMERIC(18, 4),
			@sTotalBFExp NUMERIC(18, 4),
			@sTotalBFCardExp NUMERIC(18, 4);


	SET @sTotalExp = (SELECT (CASE WHEN ISNULL(@pCurrCode,'') = ''
									THEN SUM(rl.wAmt * curr.wFxRate)
									ELSE SUM(rl.wAmt)
								 END)
						FROM @sTempDataLst rl
						LEFT JOIN #tmpCurrRate curr ON rl.wCurrCode = curr.wCurrCode
					  )

	SET @sTotalBFExp = (SELECT (CASE WHEN ISNULL(@pCurrCode,'') = ''
									THEN SUM(rl.wAmt * curr.wFxRate)
									ELSE SUM(rl.wAmt)
								 END)
						FROM @sTempDataLst  rl
						LEFT JOIN #tmpCurrRate curr ON rl.wCurrCode = curr.wCurrCode 
						WHERE wExpType = 'BFExp')

	SET @sTotalBFCardExp= (SELECT 
								(CASE WHEN ISNULL(@pCurrCode,'') = ''
									THEN SUM(rl.wAmt * curr.wFxRate)
									ELSE SUM(rl.wAmt)
								 END)
							FROM @sTempDataLst rl
							LEFT JOIN #tmpCurrRate curr ON rl.wCurrCode = curr.wCurrCode 
							WHERE wExpType = 'BFCardExp')
		
	SELECT 
		ISNULL(@sTotalExp,0) AS wTotalExp,
		ISNULL(@sTotalBFExp,0) AS wTotalBFExp,
		ISNULL(@sTotalBFCardExp,0) AS wTotalBFCardExp,
		stdl.wAgentCodeIn, 
		stdl.wCompNo, 
		mc.wCName AS wCompCName,
		stdl.wCageCodeIn, 
		mce.wCName AS wCageCName,
		stdl.wYearMth, 
		stdl.wCurrCode,
		SUM(stdl.wAmt) AS wBal, 
		stdl.wExpirePeriod, 
		@pItemType AS wItemType,
		0 AS wDrinkGrp,
		@pExpireType AS wExpireType,
		stdl.wExpType
	FROM @sTempDataLst stdl
	INNER JOIN RollsMary.dbo.mCompany mc
		ON mc.wCompNo = stdl.wCompNo
	INNER JOIN RollsMary.dbo.mCage AS mce WITH (NOLOCK) 
		ON mce.wCageCodeIn = stdl.wCageCodeIn
	GROUP BY stdl.wAgentCodeIn, 
		stdl.wCompNo, 
		mc.wCName,
		stdl.wCageCodeIn, 
		mce.wCName,
		stdl.wYearMth, 
		stdl.wExpirePeriod, 
		stdl.wCurrCode, 
		stdl.wExpType 

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

END






GO
