SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetSMSTelebetAgentWallet] (
	/*
		版面：好E投錢包SMS（R#46126,OP#17393）

		exec telb.GetSMSTelebetAgentWallet 10,'1000000001','20180731095246230_1000_TWI'
	*/
	@pCompNo INT, --這個要用操作場館,即是LoginInfo.wCompNo
	@pCageCodeIn VARCHAR(14),
	@pGuid AS VARCHAR(30)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sWalletBalStr NVARCHAR(200) = N'',
			@sWalletTotalBalStr NVARCHAR(200),
			@sLineGrpCompCName NVARCHAR(40) = N''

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
		wUpdByUsrId VARCHAR(15),
		wAuthByCName NVARCHAR(30),
		wAuthByUsrId VARCHAR(15),
		wUpdDt DATETIME2(7) NOT NULL,

		--OP#20113,提取部分新修改
		wRealAmount NUMERIC(18,4),
		wWalletTotalBalStr NVARCHAR(200),

		wRatioStr NVARCHAR(20) --OP#21377, 代理存取錢包優化SMS
	)

	DECLARE @sWalletBal TABLE(
		wRowNum INT,
		wCurrCode VARCHAR(3),
		wAmountMsg NVARCHAR(100),
		wAmountCRMsg NVARCHAR(100),
		wRatio NUMERIC(18,4)
	)

	SELECT @sAgentCodeIn = wAgentCodeIn
	FROM telb.eTelebetAgentWalletTran
	WHERE wGuid = @pGuid
	
	--金額為0的貨幣也需要顯示
	INSERT INTO @sWalletBal (wRowNum, wCurrCode, wAmountMsg,wRatio)
	VALUES  (1,'HKD',N'',0),(2,'HKD',N'',50),(3,'HKD',N'',80),(4,'CNY',N'',0),(5,'CNY',N'',50),(6,'CNY',N'',85)

	;WITH cteWalletBalAmount AS(
		SELECT wb.wCurrCode,wb.wRatio, CONCAT(CONVERT(INT, wb.wRatio),'%: ', FORMAT(ISNULL(SUM(ISNULL(tawb.wAmount,0)),0)/10000,N'#,##0.#### 萬點')) AS wAmountMsg, 
			   CONCAT(CONVERT(INT, wb.wRatio),'%: ',FORMAT(ISNULL(SUM(ISNULL(tawb.wAmount,0)),0)/10000,N'#,##0.#### 萬')) AS wAmountCRMsg
		FROM @sWalletBal wb
		LEFT JOIN telb.eTelebetAgentWalletBal tawb ON tawb.wCurrCode = wb.wCurrCode AND tawb.wAgentCodeIn = @sAgentCodeIn AND tawb.wRatio = wb.wRatio
		GROUP BY wb.wCurrCode,wb.wRatio
	)
	UPDATE wb
	SET wAmountMsg = wba.wAmountMsg, wb.wAmountCRMsg = wba.wAmountCRMsg
	FROM @sWalletBal wb
	LEFT JOIN cteWalletBalAmount wba ON wba.wCurrCode = wb.wCurrCode AND wba.wRatio = wb.wRatio

	SELECT @sWalletBalStr = CONCAT(@sWalletBalStr,IIF(wb.wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),IIF(wb.wRowNum = 1 OR wb.wRowNum = 4,wb.wCurrCode + CONCAT(CHAR(13),CHAR(10)),'') ,wb.wAmountMsg),
		   @sWalletTotalBalStr = CONCAT(@sWalletTotalBalStr,IIF(wb.wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),IIF(wb.wRowNum = 1 OR wb.wRowNum = 4,wb.wCurrCode + CONCAT(CHAR(13),CHAR(10)),''),wb.wAmountCRMsg)
	FROM @sWalletBal wb
	ORDER BY wb.wRowNum

	SELECT @sLineGrpCompCName = cl.wLineGrpCompCName
	FROM dbo.mCompanyLineGrp cl 
	WHERE cl.wCompNo = @pCompNo AND 
		  cl.wCageCodeIn = @pCageCodeIn AND 
		  cl.wExpireYearMth = '' AND 
		  cl.wLineGrp = ''

	INSERT INTO @sRtnTable(wAgentCodeIn, wLineGrpCompCName, wAgentCode_Display, wAgentCName, wTranType, wAmount, wCurrCode, 
						  wRemark, wWalletBalStr, wUpdByCName, wUpdByUsrId, wAuthByCName, wAuthByUsrId, wUpdDt, wRealAmount, wWalletTotalBalStr,wRatioStr)
	SELECT tawt.wAgentCodeIn, @sLineGrpCompCName, ma.wAgentCode_Display, ma.wCName, tawt.wTranType, SUM(tawt.wAmount) AS wAmount, tawt.wCurrCode, 
		   tawt.wRemark, @sWalletBalStr, u.wCName, u.wUsrId, mu.wCName, mu.wUsrId, tawt.wUpdDt, SUM(tawt.wAmount * (1 - tawt.wRatio/100)), @sWalletTotalBalStr,CONCAT('- ',CONVERT(INT,tawt.wRatio),'%') AS wRatioStr
	FROM telb.eTelebetAgentWalletTran tawt
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = tawt.wAgentCodeIn
	LEFT JOIN dbo.mUsr u ON u.RowID = tawt.wUpdBy
	LEFT JOIN dbo.mUsr mu ON mu.RowID = tawt.wAuthBy
	WHERE tawt.wGuid = @pGuid
	GROUP BY tawt.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, tawt.wTranType, 
			 tawt.wCurrCode, tawt.wRemark, u.wCName, u.wUsrId, mu.wCName, mu.wUsrId, tawt.wUpdDt,tawt.wRatio

	
	SELECT wAgentCodeIn, wLineGrpCompCName, wAgentCode_Display, wAgentCName, wTranType, wAmount, wCurrCode, 
		   wRemark, wWalletBalStr, wUpdByCName, wUpdByUsrId, wAuthByCName, wAuthByUsrId, wUpdDt, wRealAmount, wWalletTotalBalStr,wRatioStr
	FROM @sRtnTable
	
END
GO
