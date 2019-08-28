SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetFundTran] (
	/*
		exec [spq].[GetTelebetFundTran] '', '', '', '', '2015-01-20 16:52:56.6630000', '2015-09-21 10:29:35.2100000', 7, 1
	*/
	@pAgentCodeIn VARCHAR(14),
	@pUpLvlCustomerRid BIGINT,
	@pTelbCustomerID VARCHAR(30),
	@pFundType VARCHAR(20),
	@pFundActionType VARCHAR(20),
	@pFromDate DATETIME2(7),
	@pToDate DATETIME2(7),
	@pPlatform varchar(20),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @recCnt AS INT
	DECLARE @sTotCustWinLossAmt AS NUMERIC(18, 4)
	DECLARE @sTotAgentWinLossAmt AS NUMERIC(18, 4)

 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTelebetFundTran VARCHAR(1);

		SET @sTable = 'eTelebetFundTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetFundTran OUTPUT;	--varchar(1)

	;WITH cteAllTelebetFundTran AS (
		SELECT RowID, wCustomerRid, wAmount, wTelbBPlayRatio, wCurrCode, wType, wActionType, wCurDateTime
		FROM dbo.eTelebetFundTran AS etft WITH (nolock)
		UNION ALL
		SELECT RowID, wCustomerRid, wAmount, wTelbBPlayRatio, wCurrCode, wType, wActionType, wCurDateTime 
		FROM arch.vwTelebetFundTran AS vtft WITH (nolock) WHERE @sUseArchTelebetFundTran = 'Y'
	)
	SELECT @recCnt = COUNT(*),
		@sTotCustWinLossAmt = sum(etft.wAmount),
		@sTotAgentWinLossAmt = sum((etft.wAmount * etft.wTelbBPlayRatio) / 100)
	FROM cteAllTelebetFundTran etft
	INNER JOIN dbo.mCustomer mc
		ON etft.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlu
		ON mlu.wType = 'TelbFundType'
			AND etft.wType = mlu.wCode
	LEFT JOIN dbo.mLookUp mlu2
		ON mlu2.wType = 'TelbFundActType'
			AND etft.wActionType = mlu2.wCode
	LEFT JOIN dbo.mCurrency mc2
		ON mc2.wCurrCode = etft.wCurrCode
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			etft.wType = @pFundType
			OR @pFundType = ''
			)
		AND (
			etft.wActionType = @pFundActionType
			OR @pFundActionType = ''
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wGameOpUserId LIKE '%' + @pTelbCustomerID + '%'
			)
		AND etft.wCurDateTime BETWEEN @pFromDate AND @pToDate
		AND (
				mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
				OR @pUpLvlCustomerRid = 0
				)
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

	;WITH cteAllTelebetFundTran AS (
		SELECT RowID, wType, wActionType, wCurDateTime, wCustomerRid, wCurrCode, wAmount, wTotSetAmt, wCompanyCode, wSessionID,
		wTranNo, wRemark, wUpdDt, wTelbBPlayRatio
		FROM dbo.eTelebetFundTran AS etft WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wActionType, wCurDateTime, wCustomerRid, wCurrCode, wAmount, wTotSetAmt, wCompanyCode, wSessionID,
		wTranNo, wRemark, wUpdDt, wTelbBPlayRatio
		FROM arch.vwTelebetFundTran AS vtft WITH (nolock) WHERE @sUseArchTelebetFundTran = 'Y'
	)
	SELECT @recCnt AS RecCnt,
		@sTotCustWinLossAmt AS wTotCustWinLossAmt,
		@sTotAgentWinLossAmt AS wTotAgentWinLossAmt,
		etft.RowID,
		etft.wType,
		mlu.wTitle AS wTypeCName,
		etft.wActionType,
		mlu2.wTitle AS wActionTypeCName,
		etft.wCurDateTime,
		mc.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName AS wAgentCName,
		ma.wEName AS wAgentEName,
		etft.wCustomerRid,
		mc.wTelbCustomerID,
		mc.wCustCName,
		mc.wCustEName,
		etft.wCurrCode,
		mc2.wCName AS wCurrCName,
		etft.wAmount,
		etft.wTotSetAmt,
		etft.wCompanyCode,
		etft.wSessionID,
		etft.wTranNo,
		etft.wRemark,
		etft.wUpdDt,
		etft.wTelbBPlayRatio,
		cast((etft.wAmount * etft.wTelbBPlayRatio) / 100 AS NUMERIC(18, 4)) AS wAgentWinLossAmt
	FROM cteAllTelebetFundTran etft
	INNER JOIN dbo.mCustomer mc
		ON etft.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlu
		ON mlu.wType = 'TelbFundType'
			AND etft.wType = mlu.wCode
	LEFT JOIN dbo.mLookUp mlu2
		ON mlu2.wType = 'TelbFundActType'
			AND etft.wActionType = mlu2.wCode
	LEFT JOIN dbo.mCurrency mc2
		ON mc2.wCurrCode = etft.wCurrCode
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			etft.wType = @pFundType
			OR @pFundType = ''
			)
		AND (
			etft.wActionType = @pFundActionType
			OR @pFundActionType = ''
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wGameOpUserId LIKE '%' + @pTelbCustomerID + '%'
			)
		AND etft.wCurDateTime BETWEEN @pFromDate AND @pToDate
		AND (
				mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
				OR @pUpLvlCustomerRid = 0
				)
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

	ORDER BY etft.wCurDateTime DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END TRY

BEGIN CATCH
	ROLLBACK;
		/* 
	SELECT
		ERROR_NUMBER() AS ErrorNumber,
		ERROR_SEVERITY() AS ErrorSeverity,
		ERROR_STATE() AS ErrorState,
		ERROR_PROCEDURE() AS ErrorProcedure,
		ERROR_LINE() AS ErrorLine,
		ERROR_MESSAGE() AS ErrorMessage
	--*/
END CATCH
GO
