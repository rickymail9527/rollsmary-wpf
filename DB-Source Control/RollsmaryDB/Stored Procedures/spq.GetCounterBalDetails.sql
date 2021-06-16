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
	@wShowType AS VARCHAR(3) -- 	-- 2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')
	/*
    2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
	   exec spq.GetCounterBalDetails '', 37, '206106', 'PHPB', 'B',''
	*/
	)
AS
SET NOCOUNT ON;

IF @wShowType = 'EAB' OR @wShowType = 'TAB'
BEGIN
	SET @wShowType = 'BE'  --只Filter eCounterBal 的wShowType,所以直接在這里轉
END	

--DECLARE @sUseArch VARCHAR(1)
--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@wYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCounterBal VARCHAR(1);

	SET @sTable = 'eCounterBal';
	SET @sDateTime = CONCAT(@wYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCounterBal OUTPUT; 	

;WITH cteAllCounterBal AS (
	SELECT RowID, wShift, wTranNo, wChipCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wLineGrp,wCounterChipCode, wShowType, wUpdDt
	FROM dbo.eCounterBal AS ecb WITH (nolock)
	UNION ALL
	SELECT RowID, wShift, wTranNo, wChipCode, wPeriodCodeIn, wCompNo, wCageCodeIn, wLineGrp,wCounterChipCode, wShowType, wUpdDt
	FROM arch.vwCounterBal AS vcb WITH (nolock) WHERE @sUseArcheCounterBal = 'Y'
), cteAllCounterBalDtl AS (
	SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn
	FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
	UNION ALL
	SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn
	FROM arch.vwCounterBalDtl AS vcbd WITH (nolock) WHERE @sUseArcheCounterBal = 'Y'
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
		OR (cb.wCompNo = 26 AND ISNULL(@wCounterChipCode,'') = 'HKDA' AND cb.wCounterChipCode = 'HKDB') -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
		)
	AND (
		   ((cb.wShowType = '' OR cb.wShowType IS NULL) AND @wShowType = '')
		OR (cb.wShowType = @wShowType AND @wShowType != '')
		OR (@wShowType = '' AND cb.wCompNo = 26 AND cb.wShowType = 'B') -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
		)
ORDER BY cb.wUpdDt;

RETURN 0

GO
