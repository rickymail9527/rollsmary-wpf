SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetTelebetFundTranRpt] (
	/*
		exec dbo.spqGetTelebetFundTranRpt '', '', '2015-01-20 16:52:56.6630000', '2015-08-21 10:29:35.2100000'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pTelbCustomerID VARCHAR(30),
	@pFromDate DATETIME2(7),
	@pToDate DATETIME2(7)
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT etft.RowID,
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
		etft.wUpdDt
	FROM dbo.eTelebetFundTran etft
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
			mc.wTelbCustomerID = @pTelbCustomerID
			OR @pTelbCustomerID = ''
			)
		AND etft.wCurDateTime BETWEEN @pFromDate AND @pToDate
	ORDER BY etft.wCurDateTime DESC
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
