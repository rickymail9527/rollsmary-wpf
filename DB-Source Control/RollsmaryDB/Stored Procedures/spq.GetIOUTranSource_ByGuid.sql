SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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

	;WITH cteAllSpecialIOUTranSource AS (
		SELECT RowID, wGuid FROM dbo.eSpecialIOUTranSource AS esits WITH (nolock)
		UNION ALL
		SELECT RowID, wGuid FROM arch.vwSpecialIOUTranSource AS vsits WITH (nolock)
	)
	SELECT @pIOUType = 'SPIOU'
	FROM cteAllSpecialIOUTranSource
	WHERE wGuid = @pGuid

	IF @pIOUType = 'IOU'
	BEGIN

	     WITH cteAllIOUTranSource AS (
		  SELECT wGuid, wRefNo, wTranType FROM dbo.eIOUTranSource AS eits
		  UNION ALL
		  SELECT wGuid, wRefNo, wTranType FROM arch.vwIOUTranSource AS vits
		)
		SELECT @pGuid_O = iouO.wGuid FROM 		
		cteAllIOUTranSource iou
		INNER JOIN cteAllIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid;

		WITH cteAllIOUTranSource AS (
		  SELECT wAmount, wTotSetAmt, wMaxIOUHoldAmt, wGuid FROM dbo.eIOUTranSource AS eits
		  UNION ALL
		  SELECT wAmount, wTotSetAmt, wMaxIOUHoldAmt, wGuid FROM arch.vwIOUTranSource AS vits
		)
		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM cteAllIOUTranSource iou WHERE iou.wGuid = @pGuid_O AND iou.wAmount > 0;

		WITH cteAllIOUTranSource AS (
		  SELECT wCreditAgentCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wMaxIOUHoldAmt, wTranType, wIOUSource, wIOUType, wCashIOUContractNo, wIOUContractNo, wGuid 
		  FROM dbo.eIOUTranSource AS eits
		  UNION ALL
		  SELECT wCreditAgentCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wMaxIOUHoldAmt, wTranType, wIOUSource, wIOUType, wCashIOUContractNo, wIOUContractNo, wGuid 
		  FROM arch.vwIOUTranSource AS vits
		)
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
		FROM cteAllIOUTranSource iou
		INNER JOIN cteAllIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND iou.wIOUSource = iouO.wIOUSource
		AND RIGHT(iouO.wTranType,1) = 'O'
		AND iouO.wAmount > 0
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		WHERE iou.wGuid = @pGuid
	END
	ELSE
	BEGIN

		;WITH cteAllSpecialIOUTranSource AS (
			SELECT RowID, wRefNo, wTranType, wGuid FROM dbo.eSpecialIOUTranSource AS esits WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wTranType, wGuid FROM arch.vwSpecialIOUTranSource AS vsits WITH (nolock)
		)
		SELECT @pGuid_O = iouO.wGuid FROM 
		cteAllSpecialIOUTranSource iou
		INNER JOIN cteAllSpecialIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		;WITH cteAllSpecialIOUTranSource AS (
			SELECT RowID, wGuid, wAmount, wTotSetAmt, wMaxIOUHoldAmt FROM dbo.eSpecialIOUTranSource AS esits WITH (nolock)
			UNION ALL
			SELECT RowID, wGuid, wAmount, wTotSetAmt, wMaxIOUHoldAmt FROM arch.vwSpecialIOUTranSource AS vsits WITH (nolock)
		)
		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount)) FROM cteAllSpecialIOUTranSource iou WHERE iou.wGuid = @pGuid_O AND iou.wAmount > 0

		;WITH cteAllSpecialIOUTranSource AS (
			SELECT RowID, wCreditAgentCodeIn, wRefNo, wAmount, wTotSetAmt, wMaxIOUHoldAmt, wTranType, wIOUSource, wGuid
			FROM dbo.eSpecialIOUTranSource AS esits WITH (nolock)
			UNION ALL
			SELECT RowID, wCreditAgentCodeIn, wRefNo, wAmount, wTotSetAmt, wMaxIOUHoldAmt, wTranType, wIOUSource, wGuid 
			FROM arch.vwSpecialIOUTranSource AS vsits WITH (nolock)
		)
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
		FROM cteAllSpecialIOUTranSource iou
		INNER JOIN cteAllSpecialIOUTranSource iouO
		ON iou.wRefNo = iouO.wRefNo
		AND iou.wIOUSource = iouO.wIOUSource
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

GO
