
CREATE PROCEDURE [spq].[GetIOUTran_ByGuid]
	/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸

	EXEC [spq].[GetIOUTran_ByGuid] '20160714181806397_2900_STC'
*/
	@pGuid VARCHAR(30)
AS
BEGIN
	--dbml
	--DECLARE @GetIOUTran_ByGuid_Result TABLE (
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[RowID] BIGINT not null,
	--	[wRefNo] VARCHAR(15),
	--	[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
	--	[wAmount] NUMERIC(18, 4) NOT NULL,
	--	[wPendingAmount] NUMERIC(18, 4) NOT NULL,		
	--	[wMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,   
	--	[wPenaltyRtnAmount] NUMERIC(18, 4) NOT NULL,
	--	[wPenaltyAmount] NUMERIC(18, 4) NOT NULL,		     
	--	[wTranType] VARCHAR(5),
	--	[wRollSource] VARCHAR(15),
	--	[wContractNo] NVARCHAR(50),
	--	[wTTLPendingAmount] NUMERIC(18, 4) NOT NULL,
	--	[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,
	--	[wTTLPenalty] NUMERIC(18, 4) NOT NULL,
	--	[wCreditDay] INT NOT NULL,
	--	[wPenaltyRate] NUMERIC(18, 4),
	--	[wBadDebt] VARCHAR(1),
	--	[wConditionType] VARCHAR(10)         
	--	)

	--SELECT *
	--FROM @GetIOUTran_ByGuid_Result

	--RETURN

	CREATE TABLE #GetIOUTran_ByGuid_Result (
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[RowID] BIGINT,
		[wRefNo] VARCHAR(15),
		[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
		[wAmount] NUMERIC(18, 4),
		[wPendingAmount] NUMERIC(18, 4),
		[wMaxIOUHoldAmt] NUMERIC(18,4),
		[wPenaltyRtnAmount] NUMERIC(18, 4),
		[wPenaltyAmount] NUMERIC(18, 4),		
		[wTranType] VARCHAR(5),
		[wRollSource] VARCHAR(15),
		[wContractNo] NVARCHAR(50),
		[wTTLPendingAmount] NUMERIC(18, 4),
		[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,
		[wTTLPenalty] NUMERIC(18, 4),
		[wCreditDay] INT NOT NULL,
		[wPenaltyRate] NUMERIC(18, 4),
		[wBadDebt] VARCHAR(1),
		[wConditionType] VARCHAR(10)
		)

	DECLARE @pIOUType VARCHAR(5) = 'IOU',
			@pGuid_O VARCHAR(30),
			@pTTLPendingAmount NUMERIC(18, 4) = 0,
			@pTTLMaxIOUHoldAmt NUMERIC(18, 4) = 0,
			@pTTLPenalty NUMERIC(18, 4) = 0

	SELECT @pIOUType = 'SPIOU'
	FROM dbo.eSpecialIOUTran
	WHERE wGuid = @pGuid

	IF @pIOUType = 'IOU'
	BEGIN

		SELECT @pGuid_O = iouO.wGuid FROM 		
		dbo.eIOUTran iou
		INNER JOIN eIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM dbo.eIOUTran iou WHERE iou.wGuid = @pGuid_O

		SELECT @pTTLPenalty = SUM(ioup.wInAmt - ioup.wTotSettleAmt) FROM dbo.eIOUTran iou
		INNER JOIN dbo.eIOUPenalty ioup
		ON iou.RowID = ioup.wIOURid
		AND iou.wRefNo = ioup.wRefNo
		WHERE iou.wGuid = @pGuid_O
		AND ioup.wStatus = 'O'
		AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0

		;WITH ctePenalty AS (
			SELECT iou.wRefNo, SUM(ioup.wInAmt - ioup.wTotSettleAmt) AS wPenalty FROM dbo.eIOUTran iou
			INNER JOIN dbo.eIOUPenalty ioup
			ON iou.RowID = ioup.wIOURid
			AND iou.wRefNo = ioup.wRefNo
			WHERE iou.wGuid = @pGuid_O
			AND ioup.wStatus = 'O'
			AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0
			GROUP BY iou.wRefNo
		)

		INSERT INTO #GetIOUTran_ByGuid_Result
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			iouO.wMaxIOUHoldAmt * ((iouO.wAmount - iouO.wTotSetAmt) / iouO.wAmount) AS wMaxIOUHoldAmt,
			iou.wPenaltyRtnAmount,
			ISNULL(cp.wPenalty,0) AS wPenaltyAmount,			
			iou.wTranType,
			iou.wRollSource,
			ISNULL(CASE WHEN iou.wIOUType = 'CH' THEN iou.wCashIOUContractNo ELSE iou.wIOUContractNo END, '') AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt,
			ISNULL(@pTTLPenalty,0) AS wTTLPenalty,			
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wBadDebt,
			iou.wConditionType
		FROM dbo.eIOUTran iou
		INNER JOIN dbo.eIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN ctePenalty cp
		ON iou.wRefNo = cp.wRefNo		
		WHERE iou.wGuid = @pGuid
	END
	ELSE
	BEGIN

		SELECT @pGuid_O = iouO.wGuid FROM 
		dbo.eSpecialIOUTran iou
		INNER JOIN dbo.eSpecialIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM dbo.eSpecialIOUTran iou WHERE iou.wGuid = @pGuid_O

		SELECT @pTTLPenalty = SUM(ioup.wInAmt - ioup.wTotSettleAmt) FROM dbo.eSpecialIOUTran iou
		INNER JOIN dbo.eIOUPenalty ioup
		ON iou.RowID = ioup.wIOURid
		AND iou.wRefNo = ioup.wRefNo
		WHERE iou.wGuid = @pGuid_O
		AND ioup.wStatus = 'O'
		AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0

		;WITH ctePenalty AS (
			SELECT iou.wRefNo, SUM(ioup.wInAmt - ioup.wTotSettleAmt) AS wPenalty FROM dbo.eSpecialIOUTran iou
			INNER JOIN dbo.eIOUPenalty ioup
			ON iou.RowID = ioup.wIOURid
			AND iou.wRefNo = ioup.wRefNo
			WHERE iou.wGuid = @pGuid_O
			AND ioup.wStatus = 'O'
			AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0
			GROUP BY iou.wRefNo
		)

		INSERT INTO #GetIOUTran_ByGuid_Result
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			iouO.wMaxIOUHoldAmt * ((iouO.wAmount - iouO.wTotSetAmt) / iouO.wAmount) AS wMaxIOUHoldAmt,
			iou.wPenaltyRtnAmount,
			ISNULL(cp.wPenalty,0) AS wPenaltyAmount,			
			iou.wTranType,
			iou.wRollSource,
			'' AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt,
			ISNULL(@pTTLPenalty,0) AS wTTLPenalty,			
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wBadDebt,
			iou.wConditionType
		FROM dbo.eSpecialIOUTran iou
		INNER JOIN dbo.eSpecialIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN ctePenalty cp
		ON iou.wRefNo = cp.wRefNo
		WHERE iou.wGuid = @pGuid
	END
	

	SELECT * FROM #GetIOUTran_ByGuid_Result

	IF OBJECT_ID('tempdb..#GetIOUTran_ByGuid_Result') IS NOT NULL
		DROP TABLE #GetIOUTran_ByGuid_Result
END