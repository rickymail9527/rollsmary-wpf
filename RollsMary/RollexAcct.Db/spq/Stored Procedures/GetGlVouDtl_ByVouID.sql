CREATE PROCEDURE [spq].[GetGlVouDtl_ByVouID](
	/*
	  exec [spq].[GetGlVouDtl_ByVouID] 101
	*/
    @pVouID	int
)
AS
	SET NOCOUNT ON;
	SELECT RowID, wVouId, wCompNo, wDeptCode, wAcctCode, wShare,
	       wRefNo, wVouDesc, wBalType, wVouAmt, wCurrCode, wCurrRate,
		   wVouAmtMain, wVouDtlId, wEventCode
		FROM [dbo].[GlVouDtl]
		WHERE wVouId = @pVouID;

RETURN 0
