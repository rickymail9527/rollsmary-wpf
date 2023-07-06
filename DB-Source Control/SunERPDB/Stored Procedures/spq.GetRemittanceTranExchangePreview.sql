SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRemittanceTranExchangePreview] (
	@pFmAgentCodeIn VARCHAR(14),
	@pFmCurrCode VARCHAR(3),
	@pFmAmt NUMERIC(18,4),
	@pToAgentCodeIn VARCHAR(14),
	@pToCurrCode VARCHAR(3),
	@pToAmt NUMERIC(18,4),
	@pIsCrossStoreCard CHAR(1),
	@pCrossStoreCardFxRate NUMERIC(12,6)
	
)
AS

--DECLARE 
--	@pFmAgentCodeIn VARCHAR(14) = '1000010180',
--	@pFmCurrCode VARCHAR(3) = 'HKD',
--	@pFmAmt NUMERIC(18,4) = '100000',
--	@pToAgentCodeIn VARCHAR(14) = '1000010109',
--	@pToCurrCode VARCHAR(3) = 'CNY',
--	@pToAmt NUMERIC(18,4) = '100001',
--	@pIsCrossStoreCard CHAR(1) = 'Y'

BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sFmAgentCodeIn VARCHAR(14) = @pFmAgentCodeIn,
			@sFmCurrCode VARCHAR(3) = @pFmCurrCode,
			@sFmAmt NUMERIC(18,4) = @pFmAmt,
			@sToAgentCodeIn VARCHAR(14) = @pToAgentCodeIn,
			@sToCurrCode VARCHAR(3) = @pToCurrCode,
			@sToAmt NUMERIC(18,4) = @pToAmt,
			@sIsCrossStoreCard CHAR(1) = @pIsCrossStoreCard,
			@sCrossStoreCardFxRate NUMERIC(12,6) = @pCrossStoreCardFxRate
	DECLARE @sCrossAgentCode NVARCHAR(20) = N'人3',
			@sCrossAgentCodeIn VARCHAR(14) = '',
			@sFxRate NUMERIC(18,4)

	SELECT @sFxRate = wFxRate FROM RollsMary.dbo.fnGetCurrList_All('CNY','HKD','','') fgcla
						

	DECLARE @sResult TABLE (
		AgentCodeIn VARCHAR(14), 
		AgentCode_Display NVARCHAR(50),
		CName NVARCHAR(50),
		TranType VARCHAR(5),
		CurrCode VARCHAR(3),
		Amt NUMERIC,
		Remark NVARCHAR(2000)
	)

	IF	@sIsCrossStoreCard = 'N'
	BEGIN
		WITH cteAgentA AS (
			SELECT * FROM RollsMary.dbo.mAgent ma1 WHERE ma1.wAgentCodeIn = @sFmAgentCodeIn
		),cteAgentB AS (
			SELECT * FROM RollsMary.dbo.mAgent ma1 WHERE ma1.wAgentCodeIn = @sToAgentCodeIn
		)
		

		INSERT INTO @sResult
		SELECT aa.wAgentCodeIn, aa.wAgentCode_Display, aa.wCName, 'CR' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentA aa
		INNER JOIN  cteAgentB ab
		ON 1=1		
		
		UNION ALL
        
		SELECT ab.wAgentCodeIn, ab.wAgentCode_Display, aa.wCName, 'CS' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentA aa
		INNER JOIN  cteAgentB ab
		ON 1=1		
		
				
	END
	ELSE
	BEGIN

		--OP#39417
		SET @sFxRate = @sCrossStoreCardFxRate

		SET @sFmCurrCode = 'HKD'
		SET @sFmAmt = @sToAmt * @sFxRate

		SELECT @sCrossAgentCodeIn = ma.wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sCrossAgentCode AND ma.wType = 'STORE'

		;WITH cteAgentA AS (
			SELECT * FROM RollsMary.dbo.mAgent ma1 WHERE ma1.wAgentCodeIn = @sFmAgentCodeIn
		),cteAgentB AS (
			SELECT * FROM RollsMary.dbo.mAgent ma1 WHERE ma1.wAgentCodeIn = @sToAgentCodeIn
		),cteAgentC AS (
			SELECT * FROM RollsMary.dbo.mAgent ma1 WHERE ma1.wAgentCodeIn = @sCrossAgentCodeIn
		)
		

		INSERT INTO @sResult
		SELECT aa.wAgentCodeIn, aa.wAgentCode_Display, aa.wCName, 'CR' AS TranType, @sFmCurrCode, @sFmAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sFmAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sFmCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入] @', @sFxRate)
		FROM cteAgentA aa
		INNER JOIN  cteAgentC ab
		ON 1=1		
		
		UNION ALL
        
		SELECT ab.wAgentCodeIn, ab.wAgentCode_Display, ab.wCName, 'CS' AS TranType, @sFmCurrCode, @sFmAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sFmAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sFmCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入] @', @sFxRate)
		FROM cteAgentA aa
		INNER JOIN  cteAgentC ab
		ON 1=1		

		UNION ALL

		SELECT aa.wAgentCodeIn, aa.wAgentCode_Display, aa.wCName, 'CR' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentC aa
		INNER JOIN  cteAgentA ab
		ON 1=1		
		
		UNION ALL
        
		SELECT ab.wAgentCodeIn, ab.wAgentCode_Display, ab.wCName, 'CS' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentC aa
		INNER JOIN  cteAgentA ab
		ON 1=1		

		UNION ALL

		SELECT aa.wAgentCodeIn, aa.wAgentCode_Display, aa.wCName, 'CR' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentA aa
		INNER JOIN  cteAgentB ab
		ON 1=1		
		
		UNION ALL
        
		SELECT ab.wAgentCodeIn, ab.wAgentCode_Display, ab.wCName, 'CS' AS TranType, @sToCurrCode, @sToAmt, CONCAT(CONVERT(VARCHAR(30),CONVERT(FLOAT,@sToAmt / 10000), 128) , N'萬 ', (SELECT wCName FROM RollsMary.dbo.mCurrency mc WHERE mc.wCurrCode = @sToCurrCode), N'轉帳至[', ab.wAgentCode_Display, ab.wCName, '] '
		, N'從[' , aa.wAgentCode_Display, aa.wCName, N'轉入]')
		FROM cteAgentA aa
		INNER JOIN  cteAgentB ab
		ON 1=1	

	END


	SELECT * FROM @sResult sr	

END




























GO
