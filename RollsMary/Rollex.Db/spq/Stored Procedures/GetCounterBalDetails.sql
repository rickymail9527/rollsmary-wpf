
CREATE PROCEDURE [spq].[GetCounterBalDetails] (
	@wLineGrp AS NVARCHAR(10),
	@wCompNo AS INT,
	@wCageCodeIn As Varchar(14),
	@wYearMth AS VARCHAR(6),
	@wCounterChipCode AS VARCHAR(10),
	@wShowType AS VARCHAR(3)
	/*
	   spq.GetCounterBalDetails '', 37, '206106', 'PHPB', 'B'
	*/
	)
AS
SET NOCOUNT ON;

SELECT cbt.RowID,
	cbt.wCompNo,
	cbt.wCageCodeIn,
	cbt.wTranNo,
	cbt.wCurDateTime,
	cbt.wItemCode,
	cbt.wChipCode,
	cbt.wAmount,
	cbt.wUpdBy,
	cbt.wUpdDt,
	cbt.wPeriodCodeIn,
	cb.wShift,
	cbt.wCurrCode
FROM [dbo].[eCounterBal] cb
INNER JOIN [dbo].[eCounterBalDtl] cbt
	ON cb.wTranNo = cbt.wTranNo
		AND cbt.wChipCode = cb.wChipCode
INNER JOIN dbo.mSettlePeriod msp
	ON msp.wPeriodCodeIn = cb.wPeriodCodeIn
WHERE cb.wCompNo = @wCompNo
	AND cb.wCageCodeIn = @wCageCodeIn
	AND cb.wLineGrp = @wLineGrp
	--AND cb.wPeriodCodeIn LIKE '%' + @wYearMth + '%'
	AND msp.wYear + msp.wMonth = @wYearMth
	AND (
		cb.wCounterChipCode = @wCounterChipCode
		OR @wCounterChipCode = ''
		)
	AND (
		(
			(
				(cb.wShowType = '')
				OR (cb.wShowType IS NULL)
				)
			AND @wShowType = ''
			)
		OR (
			cb.wShowType = @wShowType
			AND @wShowType != ''
			)
		)
ORDER BY cb.wUpdDt;

RETURN 0