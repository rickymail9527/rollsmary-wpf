SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_AmountByCurrCode] (
	/*		
		版面: 信貸V4LIST POPUP  (結存)
		exec [spq].[GetCreditControl_AmountByCurrCode] '1000010180'
		exec [spq].[GetCreditControl_AmountByCurrCode] '1000010205'



	*/
	@pAgentCodeIn AS VARCHAR(14)	
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sAgentCodeIn VARCHAR(14)  = @pAgentCodeIn
	/*
	DECLARE @sRtnList TABLE (
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		CurrCName NVARCHAR(40),
		BAmount NUMERIC(18, 4) DEFAULT 0,
		MacauAmount NUMERIC(18, 4) DEFAULT 0,
		PhilipAmount NUMERIC(18, 4) DEFAULT 0,
		--wManilaAmount NUMERIC(18, 4) DEFAULT 0,--OP#20646, 信貸監控修改全球結存地區,菲律賓區和馬尼拉區已經合並為菲律賓區
		KoreaAmount NUMERIC(18, 4) DEFAULT 0,
		AustAmount NUMERIC(18, 4) DEFAULT 0,
		VietAmount NUMERIC(18, 4) DEFAULT 0,
		CambAmount NUMERIC(18, 4) DEFAULT 0
	)
	SELECT * FROM @sRtnList return;
	--*/

	--DECLARE @sTmpRtnList TABLE (
	--	CurrCode VARCHAR(3),
	--	BAmount NUMERIC(18, 4) DEFAULT 0,
	--	MacauAmount NUMERIC(18, 4) DEFAULT 0,
	--	PhilipAmount NUMERIC(18, 4) DEFAULT 0,
	--	--wManilaAmount NUMERIC(18, 4) DEFAULT 0,
	--	KoreaAmount NUMERIC(18, 4) DEFAULT 0,
	--	AustAmount NUMERIC(18, 4) DEFAULT 0,
	--	VietAmount NUMERIC(18, 4) DEFAULT 0,
	--	CambAmount NUMERIC(18, 4) DEFAULT 0
	--)
	CREATE TABLE #sTmpRtnList (
		CurrCode VARCHAR(3),
		BAmount NUMERIC(18, 4) DEFAULT 0,
		MacauAmount NUMERIC(18, 4) DEFAULT 0,
		PhilipAmount NUMERIC(18, 4) DEFAULT 0,
		--wManilaAmount NUMERIC(18, 4) DEFAULT 0,
		KoreaAmount NUMERIC(18, 4) DEFAULT 0,
		AustAmount NUMERIC(18, 4) DEFAULT 0,
		VietAmount NUMERIC(18, 4) DEFAULT 0,
		CambAmount NUMERIC(18, 4) DEFAULT 0
	);

	CREATE TABLE #sCurrRate (
		wCurrCode	VARCHAR(3),
		wToCurrCode	VARCHAR(3),
		wFxRate		NUMERIC(12,6),
		wRateType	CHAR(1)
	);

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	INSERT INTO #sCurrRate
	(
	    wCurrCode,
	    wToCurrCode,
	    wFxRate,
	    wRateType
	)
	SELECT  
		wCurr AS wCurrCode,
		wToCurr AS wToCurrCode,
		wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) 



	--------------------------------------------------------------------------------------------------------------------------------
		
	;WITH cteBalAmount AS (
	SELECT  
            mab.wCurrCode AS wCurrCode,
            SUM(mab.wStoreCashChip) AS wBAmount,
			SUM(CASE WHEN mc.wLocationGrp = 'mac01' THEN mab.wStoreCashChip ELSE 0 END) AS wMacauAmount,
			SUM(CASE WHEN mc.wLocationGrp IN ('philip01','philip02') THEN mab.wStoreCashChip ELSE 0 END) AS wPhilipAmount, --OP#20646, 信貸監控修改全球結存地區,菲律賓區和馬尼拉區已經合並為菲律賓區
			--SUM(CASE WHEN mc.wLocationGrp = 'philip02' THEN mab.wStoreCashChip ELSE 0 END) AS wManilaAmount, --OP#20646, 信貸監控修改全球結存地區,菲律賓區和馬尼拉區已經合並為菲律賓區
			SUM(CASE WHEN mc.wLocationGrp = 'kor01' THEN mab.wStoreCashChip ELSE 0 END) AS wKoreaAmount,
			SUM(CASE WHEN mc.wLocationGrp = 'aust01' THEN mab.wStoreCashChip ELSE 0 END) AS wAustAmount,
			SUM(CASE WHEN mc.wLocationGrp = 'viet01' THEN mab.wStoreCashChip ELSE 0 END) AS wVietAmount,
			SUM(CASE WHEN mc.wLocationGrp = 'camb01' THEN mab.wStoreCashChip ELSE 0 END) AS wCambAmount
        FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN RollsMary.dbo.mCompany mc
			ON mc.wCompNo = mab.wCompNo
        WHERE 
			mab.wAgentCodeIn = @sAgentCodeIn			
        GROUP BY 
			mab.wCurrCode
	),
	cteTotalHKDAmount AS (
		SELECT 
				'' AS wCurrCode,
				SUM(wBAmount * mcp.wFxRate) AS wBAmount,
				SUM(wMacauAmount * mcp.wFxRate) AS wMacauAmount,
				SUM(wPhilipAmount * mcp.wFxRate) AS wPhilipAmount,
				--SUM(wManilaAmount * mcp.wFxRate) AS wManilaAmount,
				SUM(wKoreaAmount * mcp.wFxRate) AS wKoreaAmount,
				SUM(wAustAmount * mcp.wFxRate) AS wAustAmount,
				SUM(wVietAmount * mcp.wFxRate) As wVietAmount,
				SUM(wCambAmount * mcp.wFxRate) As wCambAmount
		FROM cteBalAmount rl
		LEFT JOIN #sCurrRate mcp 
			ON rl.wCurrCode = mcp.wCurrCode
	)
	INSERT INTO #sTmpRtnList ( CurrCode ,
	                           BAmount ,
	                           MacauAmount ,
	                           PhilipAmount ,
	                           KoreaAmount ,
	                           AustAmount ,
	                           VietAmount ,
	                           CambAmount )
	SELECT cta.wCurrCode,
           cta.wBAmount,
           cta.wMacauAmount,
           cta.wPhilipAmount,
           --cta.wManilaAmount,
           cta.wKoreaAmount,
           cta.wAustAmount,
		   cta.wVietAmount,
		   cta.wCambAmount
	FROM cteTotalHKDAmount cta
	UNION
    SELECT cba.wCurrCode ,
           cba.wBAmount ,
           cba.wMacauAmount ,
           cba.wPhilipAmount ,
           --cba.wManilaAmount ,
           cba.wKoreaAmount ,
           cba.wAustAmount ,
		   cba.wVietAmount ,
		   cba.wCambAmount
	FROM cteBalAmount cba
	 
	SELECT 
		ROW_NUMBER() OVER (ORDER BY trl.CurrCode) AS RowID,
		@sAgentCodeIn AS AgentCodeIn,
		trl.CurrCode,
		CASE WHEN trl.CurrCode = '' THEN N'折算港幣總和' ELSE mcc.wCName END AS CurrCName,
		ISNULL(trl.BAmount, 0) AS BAmount,
		ISNULL(trl.MacauAmount, 0) AS MacauAmount,
		ISNULL(trl.PhilipAmount, 0) AS PhilipAmount,
		--trl.wManilaAmount,
		ISNULL(trl.KoreaAmount, 0) AS KoreaAmount,
		ISNULL(trl.AustAmount, 0) AS AustAmount,
		ISNULL(trl.VietAmount, 0 ) AS VietAmount,
		ISNULL(trl.CambAmount, 0 ) AS CambAmount
	FROM #sTmpRtnList trl
	LEFT JOIN RollsMary.dbo.mCurrency mcc 
		ON mcc.wCurrCode = trl.CurrCode

	IF OBJECT_ID('tempdb..#sTmpRtnList') IS NOT NULL
		DROP TABLE #sTmpRtnList;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
		
END

SET ANSI_NULLS ON



GO
