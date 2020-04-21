SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_AmountByCurrCode] (
	/*		
		exec [spq].[GetCreditControl_AmountByCurrCode] '1000010180', '2014', '10', '', 'Y', '',0			-- AA1
		exec [spq].[GetCreditControl_AmountByCurrCode] '1000048718', '2014', '06', '', 'N', '',0

	*/
	@pAgentCodeIn AS VARCHAR(14)	
	)
AS
BEGIN
	SET NOCOUNT ON

	/*
	DECLARE @sRtnList TABLE (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(40),
		wBAmount NUMERIC(18, 4) DEFAULT 0,
		wMacauAmount NUMERIC(18, 4) DEFAULT 0,
		wPhilipAmount NUMERIC(18, 4) DEFAULT 0,
		--wManilaAmount NUMERIC(18, 4) DEFAULT 0,--OP#20646, 信貸監控修改全球結存地區,菲律賓區和馬尼拉區已經合並為菲律賓區
		wKoreaAmount NUMERIC(18, 4) DEFAULT 0,
		wAustAmount NUMERIC(18, 4) DEFAULT 0,
		wVietAmount NUMERIC(18, 4) DEFAULT 0,
		wCambAmount NUMERIC(18, 4) DEFAULT 0
	)
	SELECT * FROM @sRtnList return;
	--*/

	DECLARE @sTmpRtnList TABLE (
		wCurrCode VARCHAR(3),
		wBAmount NUMERIC(18, 4) DEFAULT 0,
		wMacauAmount NUMERIC(18, 4) DEFAULT 0,
		wPhilipAmount NUMERIC(18, 4) DEFAULT 0,
		--wManilaAmount NUMERIC(18, 4) DEFAULT 0,
		wKoreaAmount NUMERIC(18, 4) DEFAULT 0,
		wAustAmount NUMERIC(18, 4) DEFAULT 0,
		wVietAmount NUMERIC(18, 4) DEFAULT 0,
		wCambAmount NUMERIC(18, 4) DEFAULT 0
	)


	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT  wCurr AS wCurrCode ,
			wToCurr AS wToCurrCode ,
			wFxRate ,
			'D' AS wRateType
	INTO    #sCurrRate
	FROM    dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) 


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
        FROM dbo.mAgentBal mab
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mab.wCompNo
        WHERE 
			mab.wAgentCodeIn = @pAgentCodeIn			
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
	INSERT INTO @sTmpRtnList (wCurrCode, wBAmount, wMacauAmount, wPhilipAmount, wKoreaAmount, wAustAmount, wVietAmount, wCambAmount)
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
		ROW_NUMBER() OVER (ORDER BY trl.wCurrCode) AS RowID,
		@pAgentCodeIn AS wAgentCodeIn,
		trl.wCurrCode,
		CASE WHEN trl.wCurrCode = '' THEN N'折算港幣總和' ELSE mcc.wCName END AS wCurrCName,
		trl.wBAmount,
		trl.wMacauAmount,
		trl.wPhilipAmount,
		--trl.wManilaAmount,
		trl.wKoreaAmount,
		trl.wAustAmount ,
		trl.wVietAmount,
		trl.wCambAmount
	FROM @sTmpRtnList trl
	LEFT JOIN dbo.mCurrency mcc 
		ON mcc.wCurrCode = trl.wCurrCode


	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
END

SET ANSI_NULLS ON



GO
