SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterBalDetails] (
	@wLineGrp AS NVARCHAR(10),
	@wCompNo AS INT,
	@wCageCodeIn As Varchar(14),
	@wYearMth AS VARCHAR(6),
	@wCounterChipCode AS VARCHAR(10),
	@wShowType AS VARCHAR(3)
	/*
	   exec spq.GetCounterBalDetails '', 37, '206106', 'PHPB', 'B'
	*/
	)
AS
SET NOCOUNT ON;

DECLARE @sUseArch VARCHAR(1)
SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@wYearMth, '01'))

;WITH cteAllCounterBal AS (
	SELECT RowID, wShift, wTranNo, wChipCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wLineGrp,wCounterChipCode, wShowType, wUpdDt
	FROM dbo.eCounterBal AS ecb WITH (nolock)
	UNION ALL
	SELECT RowID, wShift, wTranNo, wChipCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wLineGrp,wCounterChipCode, wShowType, wUpdDt
	FROM arch.vwCounterBal AS vcb WITH (nolock) WHERE @sUseArch = 'Y'
), cteAllCounterBalDtl AS (
	SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn
	FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
	UNION ALL
	SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn
	FROM arch.vwCounterBalDtl AS vcbd WITH (nolock) WHERE @sUseArch = 'Y'
)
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
FROM cteAllCounterBal cb
INNER JOIN cteAllCounterBalDtl cbt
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

GO
