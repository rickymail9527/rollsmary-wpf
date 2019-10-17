SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [telb].[SCMv3_GetSMSTelebetWallet] (
	/*
		版面：好E投錢包SMS _SCMv3

		exec [telb].[SCMv3_GetSMSTelebetWallet] 10,'1000000001','20180731095246230_1000_TWI'
	*/
	@pCompNo INT,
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

	SELECT @sAgentCodeIn = AgentCodeIn
	FROM SUNERP.dbo.TelebetWalletTran
	WHERE UUID = @pGuid
	
	--金額為0的貨幣也需要顯示
	INSERT INTO @sWalletBal (wRowNum, wCurrCode, wAmountMsg,wRatio)
	VALUES  (1,'HKD',N'',0),(2,'HKD',N'',50),(3,'HKD',N'',80),(4,'CNY',N'',0),(5,'CNY',N'',50),(6,'CNY',N'',85)

	;WITH cteWalletBalAmount AS(
		SELECT wb.wCurrCode,wb.wRatio, CONCAT(CONVERT(INT, wb.wRatio),'%: ', FORMAT(ISNULL(SUM(ISNULL(tawb.Amount,0)),0)/10000,N'#,##0.#### 萬點')) AS wAmountMsg, 
			   CONCAT(CONVERT(INT, wb.wRatio),'%: ',FORMAT(ISNULL(SUM(ISNULL(tawb.Amount,0)),0)/10000,N'#,##0.#### 萬')) AS wAmountCRMsg
		FROM @sWalletBal wb
		LEFT JOIN SUNERP.dbo.TelebetWalletBal tawb ON tawb.CurrCode = wb.wCurrCode AND tawb.AgentCodeIn = @sAgentCodeIn AND tawb.Ratio = wb.wRatio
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
	SELECT tawt.AgentCodeIn, @sLineGrpCompCName, ma.wAgentCode_Display, ma.wCName, tawt.TranType, SUM(tawt.Amount) AS wAmount, tawt.CurrCode, 
		   tawt.Remark, @sWalletBalStr, u.wCName, u.wUsrId, mu.wCName, mu.wUsrId, tawt.UpdDt, SUM(tawt.Amount * (1 - tawt.Ratio/100)), @sWalletTotalBalStr,CONCAT('- ',CONVERT(INT,tawt.Ratio),'%') AS wRatioStr
	FROM SUNERP.dbo.TelebetWalletTran tawt
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = tawt.AgentCodeIn
	LEFT JOIN dbo.mUsr u ON u.RowID = tawt.UpdBy
	LEFT JOIN dbo.mUsr mu ON mu.RowID = tawt.AuthBy
	WHERE tawt.UUID = @pGuid
	GROUP BY tawt.AgentCodeIn, ma.wAgentCode_Display, ma.wCName, tawt.TranType, 
			 tawt.CurrCode, tawt.Remark, u.wCName, u.wUsrId, mu.wCName, mu.wUsrId, tawt.UpdDt,tawt.Ratio

	
	SELECT wAgentCodeIn, wLineGrpCompCName, wAgentCode_Display, wAgentCName, wTranType, wAmount, wCurrCode, 
		   wRemark, wWalletBalStr, wUpdByCName, wUpdByUsrId, wAuthByCName, wAuthByUsrId, wUpdDt, wRealAmount, wWalletTotalBalStr,wRatioStr
	FROM @sRtnTable
	
END
GO
