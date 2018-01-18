CREATE PROCEDURE [spq].[GetAgentSummary_RollingMonthLst]
(
	/*
		版面:查數易-->轉碼概況-->戶口有轉碼月份

		EXEC [spq].[GetAgentSummary_RollingMonthLst] '1000010180',2015,10,''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLocationGrp VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SELECT ertd.wMonth
	FROM dbo.eRollTran ert
	LEFT JOIN dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
	LEFT JOIN dbo.mCompany mcom
		ON ertd.wCompNo = mcom.wCompNo
	LEFT JOIN dbo.mChip mc
		ON ertd.wCompNo = mc.wCompNo
			AND ert.wChipCode = mc.wChipCode
			AND mc.wStatus = 'A'
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = ertd.wCurrCode
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
		AND ertd.wYear = @pYear
		--AND ertd.wMonth = @sMonth
		AND (
			mcom.wLocationGrp = @pLocationGrp
			OR @pLocationGrp = ''
			)
		AND (
			ertd.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
	GROUP BY ertd.wMonth
END
