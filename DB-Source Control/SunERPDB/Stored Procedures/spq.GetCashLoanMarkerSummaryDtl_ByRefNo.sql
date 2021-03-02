SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetCashLoanMarkerSummaryDtl_ByRefNo]
(
	/*
		現金借貸 -> 還款記錄 - 詳細

		EXEC [spq].[GetCashLoanMarkerSummaryDtl_ByRefNo] 'H138373','2013-12-10','HKD'
	*/
	
	@pRefNo				VARCHAR(15),
	@pDate				DATE,
	@pCurrCode			VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
	@sRefNo				VARCHAR(15) = @pRefNo,
	@sDate				DATE = @pDate,
	@sCurrCode			VARCHAR(3) = @pCurrCode

	/*
    DECLARE @sRtnLst TABLE
    (
    	IOUDate						DATE,
		RefNo						VARCHAR(15),
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4),
		Penalty						NUMERIC (18,4),
		TtlReturn					NUMERIC (18,4),
		ReturnType					varchar(10)
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	SELECT
		wDate AS IOUDate,
		ISNULL(eit.wRefNo, '') AS RefNo,
		ISNULL(eit.wCurrCode, '') AS CurrCode,
		ISNULL(eit.wAmount, 0) AS Amount,
		ISNULL(eit.wPenaltyRtnAmount,0) AS Penalty,
		ISNULL(wAmount, 0) + ISNULL(wPenaltyRtnAmount, 0) AS TtlReturn, 
		ISNULL(eit.wReturnType, '') AS ReturnType
	FROM RollsMary.dbo.eIOUTran AS eit
	WHERE 
		eit.wIOUType = 'CH'
	AND
		RIGHT(wTranType,1)='R'
	AND 
		ISNULL(wIsVoid,'N') != 'Y'
	AND 
		eit.wRefNo = @sRefNo
	AND 
		eit.wDate = @sDate
	AND 
		eit.wCurrCode = @sCurrCode

END






GO
