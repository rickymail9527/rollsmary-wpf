
CREATE PROCEDURE [spq].[GetIOUTranSource_ByGuid]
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
	--DECLARE @GetIOUTranSource_ByGuid_Result TABLE (
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[RowID] BIGINT not null,
	--	[wRefNo] VARCHAR(15),
	--	[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
	--	[wAmount] NUMERIC(18, 4) NOT NULL,
	--	[wPendingAmount] NUMERIC(18, 4) NOT NULL,		
	--	[wMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,   
	--	[wTranType] VARCHAR(5),
	--	[wIOUSource] VARCHAR(15),
	--	[wContractNo] NVARCHAR(50),
	--	[wTTLPendingAmount] NUMERIC(18, 4) NOT NULL,
	--	[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL
	--	)

	--SELECT *
	--FROM @GetIOUTranSource_ByGuid_Result

	--RETURN

	CREATE TABLE #GetIOUTranSource_ByGuid_Result (
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[RowID] BIGINT,
		[wRefNo] VARCHAR(15),
		[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
		[wAmount] NUMERIC(18, 4),
		[wPendingAmount] NUMERIC(18, 4),
		[wMaxIOUHoldAmt] NUMERIC(18,4),
		[wTranType] VARCHAR(5),
		[wIOUSource] VARCHAR(15),
		[wContractNo] NVARCHAR(50),
		[wTTLPendingAmount] NUMERIC(18, 4),
		[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL
		)

	DECLARE @pIOUType VARCHAR(5) = 'IOU',
			@pGuid_O VARCHAR(30),
			@pTTLPendingAmount NUMERIC(18, 4) = 0,
			@pTTLMaxIOUHoldAmt NUMERIC(18, 4) = 0

	SELECT @pIOUType = 'SPIOU'
	FROM dbo.eSpecialIOUTranSource
	WHERE wGuid = @pGuid

	IF @pIOUType = 'IOU'
	BEGIN

		SELECT @pGuid_O = iouO.wGuid FROM 		
		dbo.eIOUTranSource iou
		INNER JOIN eIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM dbo.eIOUTranSource iou WHERE iou.wGuid = @pGuid_O AND iou.wAmount > 0


		INSERT INTO #GetIOUTranSource_ByGuid_Result
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			iouO.wMaxIOUHoldAmt * ((iouO.wAmount - iouO.wTotSetAmt) / iouO.wAmount) AS wMaxIOUHoldAmt,
			iou.wTranType,
			iou.wIOUSource,
			ISNULL(CASE WHEN iou.wIOUType = 'CH' THEN iou.wCashIOUContractNo ELSE iou.wIOUContractNo END, '') AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt
		FROM dbo.eIOUTranSource iou
		INNER JOIN dbo.eIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		AND iouO.wAmount > 0
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		WHERE iou.wGuid = @pGuid
	END
	ELSE
	BEGIN

		SELECT @pGuid_O = iouO.wGuid FROM 
		dbo.eSpecialIOUTranSource iou
		INNER JOIN dbo.eSpecialIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM dbo.eSpecialIOUTranSource iou WHERE iou.wGuid = @pGuid_O AND iou.wAmount > 0

		INSERT INTO #GetIOUTranSource_ByGuid_Result
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			iouO.wMaxIOUHoldAmt * ((iouO.wAmount - iouO.wTotSetAmt) / iouO.wAmount) AS wMaxIOUHoldAmt,
			iou.wTranType,
			iou.wIOUSource,
			'' AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt
		FROM dbo.eSpecialIOUTranSource iou
		INNER JOIN dbo.eSpecialIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		AND iouO.wAmount > 0
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		WHERE iou.wGuid = @pGuid
	END
	

	SELECT * FROM #GetIOUTranSource_ByGuid_Result

	IF OBJECT_ID('tempdb..#GetIOUTranSource_ByGuid_Result') IS NOT NULL
		DROP TABLE #GetIOUTranSource_ByGuid_Result
END