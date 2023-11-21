SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetCustSummaryByCage](
	/*
	2023-03-10 add @pAgentCode param by Osborn 
	*/
	@pAgentCode NVARCHAR(30)='',
	@pSearchStr NVARCHAR(100),
	@pStatus VARCHAR(1),
	@pPlatform VARCHAR(20),
	@pPageNumber INT = 1,
	@pPageSize INT = 20

	/*
	EXEC apiGet.SCM_GetCustSummaryByAgent @pAgentCodeIn = '1000010180', -- varchar(14)
	                                      @pSearchStr = N'',  -- nvarchar(100)
	                                      @pStatus = '',      -- varchar(1)
	                                      @pPlatform = '',    -- varchar(20)
	                                      @pPageNumber = 1,   -- int
	                                      @pPageSize = 2      -- int
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sTotRecCnt INT = 0;
	/*
	DECLARE @rtn TABLE (
		RowID BIGINT,
		TotRec INT,
		AgentCodeIn VARCHAR(14),
		AgentCode_Old VARCHAR(40),
		TelbCustomerID VARCHAR(30),
		TelbCustomerNumID VARCHAR(30),
		TelbCurrCode VARCHAR(3),
		TelbSMS VARCHAR(200),
		CustCName VARCHAR(30),
		SysStatus CHAR(1),
		AmountPoint NUMERIC(18, 4),
		AmountWinLoss NUMERIC(18, 4),
		AmountGameOp NUMERIC(18, 4),
		TotAmount NUMERIC(18, 4),
		TelbCustWallet NUMERIC(18,4),
		CreateDateTime DATETIME2,
		UpdDT DATETIME2,
		TelbWrittenLang VARCHAR(10) NULL,
		TelbNotifyAgent VARCHAR(10) NULL,
		TelbCreditType	VARCHAR(10) NULL,
		TelbBPlayRatio NUMERIC(18, 4),
		GameOpUserId VARCHAR(30) NULL,
		Remark NVARCHAR(200) NULL,
		IsTelbPremiumAcc CHAR(1),
		UpLvlCustomerRid BIGINT,
		UpLvlCustomerID VARCHAR(30)	,
		CurrentActiveRatio NUMERIC(18,4)
	)
	SELECT * FROM @rtn r
	RETURN;
	*/	

	CREATE TABLE #sCustomer (
		[RowID] [BIGINT] NOT NULL,
		[wAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wTelbCustomerID] [VARCHAR](30) NULL,
		[wTelbCustomerNumID] [VARCHAR](30) NULL,
		[wTelbCurrCode] [VARCHAR](3) NULL,
		[wCustCName] [NVARCHAR](30) NULL,
		[wStatus] [CHAR](1) NOT NULL,
		[wCreateDateTime] [DATETIME2](7) NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wTelbWrittenLang] [VARCHAR](10) NULL,
		[wTelbNotifyAgent] [VARCHAR](10) NULL,
		[wTelbCreditType] [VARCHAR](10) NULL,
		[wTelbBPlayRatio] NUMERIC(18,4) NULL,
		[wGameOpUserId] [VARCHAR](30) NULL,
		[wRemark] [NVARCHAR](200) NULL,
		[wIsTelbPremiumAcc] [CHAR](1) NOT NULL,
		[wUpLvlCustomerRid] [BIGINT] NOT NULL
		)

	INSERT INTO #sCustomer
	(
		RowID,
	    wAgentCodeIn,
	    wTelbCustomerID,
	    wTelbCustomerNumID,
	    wTelbCurrCode,
	    wCustCName,
	    wStatus,
	    wCreateDateTime,
		wUpdDt,
	    wTelbWrittenLang,
	    wTelbNotifyAgent,
	    wTelbCreditType,
		wTelbBPlayRatio,
	    wGameOpUserId,
	    wRemark,
	    wIsTelbPremiumAcc,
	    wUpLvlCustomerRid
	)
	SELECT 
		mc.RowID,
		mc.wAgentCodeIn,
		mc.wTelbCustomerID,
		mc.wTelbCustomerNumID,
		mc.wTelbCurrCode,
		mc.wCustCName,
		mc.wStatus,
		mc.wCreateDateTime,
		mc.wUpdDt,
		mc.wTelbWrittenLang,
		mc.wTelbNotifyAgent,
		mc.wTelbCreditType,
		mc.wTelbBPlayRatio,
		mc.wGameOpUserId,
		mc.wRemark,
		wIsTelbPremiumAcc,
		wUpLvlCustomerRid
	FROM RollsMary.dbo.mCustomer mc
	WHERE (
			mc.wTelbCustomerID LIKE '%' + @pSearchStr + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pSearchStr + '%'
			OR mc.wCustCName LIKE N'%' + @pSearchStr + N'%'
			OR mc.wGameOpUserId LIKE '%' + @pSearchStr + '%'
			)
		AND (
			mc.wStatus = @pStatus
			OR @pStatus = ' '
			)
		AND mc.wIsTelbet = 'Y'
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')
		AND mc.wCreateDateTime > '2022-01-01'
		
	SELECT @sTotRecCnt = COUNT(1) FROM #sCustomer

	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(CASE WHEN etcb.CreditType = 'POINT' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountPoint,
			SUM(CASE WHEN etcb.CreditType = 'WIN_LOSS' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountWinLoss,
			SUM(CASE WHEN etcb.CreditType = 'LIVE_WIN_LOSS' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountLiveWinLoss,
			SUM(CASE WHEN etcb.CreditType = 'GAME_OPERATOR' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountGameOp,
			CASE WHEN (SUM(CASE WHEN etcb.CreditType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN etcb.Amount * cl.wFxRate ELSE 0 END) < 0) 
				 THEN 0 
				 ELSE SUM(CASE WHEN etcb.CreditType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN etcb.Amount * cl.wFxRate ELSE 0 END) 
			END AS CustWallet,
			SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
		FROM dbo.TelebetCreditBal etcb
		LEFT JOIN #sCustomer mc
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		GROUP BY etcb.AgentCodeIn,
			etcb.CustomerRID
	), cteCurAdmissionInfo AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS UsedCredit
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
		GROUP BY tt.CustomerRID
	), cteCustTelbSMS AS (
		SELECT eust.wCustomerRid, MAX(eust.RowID) RowID -- Get last one SMS Number
		FROM #sCustomer mc
		INNER JOIN RollsMary.dbo.eUsrSMSTel eust
			ON eust.wCustomerRid = mc.RowID 
		WHERE eust.wStatus = 'A'
		GROUP BY eust.wCustomerRid
	),cteGrpCustomerRatio AS(
		SELECT ROW_NUMBER() OVER(PARTITION BY tt.CustomerRID ORDER BY tt.CrtTimestamp ASC) AS RowNum, 
			tt.CustomerRID, 
			tt.Ratio
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O' 
			AND ttd.ActionType IN ('FUND_IN_REQUEST', 'FUND_IN')
			AND ttd.SysStatus = 'C'		
	)
	SELECT mc.RowID,
		@sTotRecCnt AS TotRec,
		ma.wAgentCodeIn AS AgentCodeIn,
		IIF(ma.wAgentCode_Old = N'', ma.wAgentCode, ma.wAgentCode_Old) AS AgentCode_Old,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wTelbCustomerNumID AS TelbCustomerNumID,
		mc.wTelbCurrCode AS TelbCurrCode,
		CONCAT('+', eust.wDialCode, '-', eust.wTel) AS TelbSMS,
		mc.wCustCName AS CustCName,
		isnull(mc.wStatus, 'T') AS SysStatus,
		isnull(cp.AmountPoint, 0) AS AmountPoint,
		isnull(cp.AmountWinLoss, 0) AS AmountWinLoss,
		isnull(cp.AmountLiveWinLoss, 0) AS AmountLiveWinLoss,
		isnull(cp.AmountGameOp, 0) AS AmountGameOp,
		isnull(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS TotAmount, 
		isnull(cp.CustWallet, 0) AS TelbCustWallet,
		ISNULL(mc.wCreateDateTime, ma.wCreateDate) AS CreateDateTime,
		mc.wUpdDt AS UpdDT,
		mc.wTelbWrittenLang AS TelbWrittenLang,
		mc.wTelbNotifyAgent AS TelbNotifyAgent,
		CASE WHEN (mc.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mc.wTelbCreditType END AS TelbCreditType,
		mc.wTelbBPlayRatio AS TelbBPlayRatio,
		ISNULL(mc.wGameOpUserId,'') AS GameOpUserId,
		ISNULL(mc.wRemark, '') AS Remark,
		mc.wIsTelbPremiumAcc AS IsTelbPremiumAcc,
		ISNULL(mc.wUpLvlCustomerRid, '') AS UpLvlCustomerRid,
		ISNULL(mc2.wTelbCustomerID, '') AS UpLvlCustomerID,
		ctegcr.Ratio CurrentActiveRatio
	FROM #sCustomer mc
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN cteCustTelbSMS ccts
		ON ccts.wCustomerRid = mc.RowID
	LEFT JOIN RollsMary.dbo.eUsrSMSTel eust
		ON eust.RowID = ccts.RowID
	LEFT JOIN RollsMary.dbo.mCustomer mc2
		ON mc.wUpLvlCustomerRid = mc2.RowID
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.AgentCodeIn
			AND mc.RowID = cp.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai
		ON ccai.CustomerRID = mc.RowID	   		
	LEFT JOIN  cteGrpCustomerRatio ctegcr ON ctegcr.CustomerRID=mc.RowID AND ctegcr.RowNum=1	
	ORDER BY ISNULL(mc.wCreateDateTime, ma.wCreateDate) DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY

	
	IF OBJECT_ID('tempdb..#sCustomer') IS NOT NULL
		DROP TABLE #sCustomer
END




GO
