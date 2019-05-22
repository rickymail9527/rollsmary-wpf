SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetSMSTelebetAgentWallet] (
	/*
		版面：好E投錢包SMS（R#46126,OP#17393）

		exec telb.GetSMSTelebetAgentWallet '20180404104343607_1000_Telebet'
	*/
	@pGuid AS VARCHAR(30)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sWalletBalStr NVARCHAR(200) = N''

	DECLARE @sRtnTable TABLE(
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wLineGrpCompCName NVARCHAR(40),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wTranType VARCHAR(2) NOT NULL,
		wAmount NUMERIC(18,4) NOT NULL,
		wCurrCode VARCHAR(3) NOT NULL,
		wRemark NVARCHAR(1500) NOT NULL,
		wWalletBalStr NVARCHAR(200),
		wUpdByCName NVARCHAR(30),
		wAuthByCName NVARCHAR(30),
		wUpdDt DATETIME2(7) NOT NULL
	)

	DECLARE @sWalletBal TABLE(
		wRowNum INT,
		wCurrCode VARCHAR(3),
		wAmountMsg NVARCHAR(100)
	)

	SELECT @sAgentCodeIn = wAgentCodeIn
	FROM telb.eTelebetAgentWalletTran
	WHERE wGuid = @pGuid
	
	--金額為0的貨幣也需要顯示
	INSERT INTO @sWalletBal (wRowNum, wCurrCode, wAmountMsg)
	VALUES  (1,'HKD',N''),(2,'CNY',N'')

	;WITH cteWalletBalAmount AS(
		SELECT wb.wCurrCode, CONCAT(wb.wCurrCode, ': ', FORMAT(ISNULL(SUM(ISNULL(tawb.wAmount,0)),0)/10000,N'#,##0.#### 萬點')) AS wAmountMsg
		FROM @sWalletBal wb
		LEFT JOIN telb.eTelebetAgentWalletBal tawb ON tawb.wCurrCode = wb.wCurrCode AND tawb.wAgentCodeIn = @sAgentCodeIn
		GROUP BY wb.wCurrCode
	)
	UPDATE wb
	SET wAmountMsg = wba.wAmountMsg
	FROM @sWalletBal wb
	LEFT JOIN cteWalletBalAmount wba ON wba.wCurrCode = wb.wCurrCode

	SELECT @sWalletBalStr = CONCAT(@sWalletBalStr,IIF(wb.wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),wb.wAmountMsg)
	FROM @sWalletBal wb
	ORDER BY wb.wRowNum

	INSERT INTO @sRtnTable(wAgentCodeIn, wLineGrpCompCName, wAgentCode_Display, wAgentCName, wTranType, wAmount, wCurrCode, 
						  wRemark, wWalletBalStr, wUpdByCName, wAuthByCName, wUpdDt)
	SELECT tawt.wAgentCodeIn, cl.wLineGrpCompCName, ma.wAgentCode_Display, ma.wCName, tawt.wTranType, SUM(tawt.wAmount) AS wAmount, tawt.wCurrCode, 
		   tawt.wRemark, @sWalletBalStr, u.wCName, mu.wCName, tawt.wUpdDt
	FROM telb.eTelebetAgentWalletTran tawt
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = tawt.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp cl ON cl.wCompNo = tawt.wCompNo AND cl.wCageCodeIn = tawt.wCageCodeIn AND cl.wExpireYearMth = '' AND cl.wLineGrp = ''
	LEFT JOIN dbo.mUsr u ON u.RowID = tawt.wUpdBy
	LEFT JOIN dbo.mUsr mu ON mu.RowID = tawt.wAuthBy
	WHERE tawt.wGuid = @pGuid
	GROUP BY tawt.wAgentCodeIn, cl.wLineGrpCompCName, ma.wAgentCode_Display, ma.wCName, tawt.wTranType, 
			 tawt.wCurrCode, tawt.wRemark, u.wCName, mu.wCName, tawt.wUpdDt
	
	SELECT wAgentCodeIn, wLineGrpCompCName, wAgentCode_Display, wAgentCName, wTranType, wAmount, wCurrCode, 
		   wRemark, wWalletBalStr, wUpdByCName, wAuthByCName, wUpdDt
	FROM @sRtnTable
	
END
GO
