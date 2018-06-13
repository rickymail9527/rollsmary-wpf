
CREATE PROCEDURE [spq].[GetPropsChipTran] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pDate DATE,
	@pShift CHAR(1),
	@pChipCode VARCHAR(10),
	@pCurrCode VARCHAR(3)
	)
AS
BEGIN
	SELECT etpct.RowID ,
           etpct.wCompNo ,
           etpct.wCageCodeIn ,
		   mc.wCName AS wCageCName,
           etpct.wType ,
           etpct.wDate ,
           etpct.wCurDateTime ,
           etpct.wShift ,
           etpct.wChipCode ,
           etpct.wCurrCode ,
           etpct.wAmount ,
           etpct.wRemark ,
           etpct.wUpdBy ,
		   mu.wCName AS wUpdByCName,
           etpct.wUpdDt
	FROM dbo.ePropsChipTran etpct
	LEFT JOIN dbo.mCage mc
		ON mc.wCageCodeIn = etpct.wCageCodeIn
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = etpct.wUpdBy
	WHERE (
			etpct.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			etpct.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
		AND (
			etpct.wDate = @pDate
			OR @pDate IS NULL
			)
		AND (
			etpct.wShift = @pShift
			OR @pShift = ' '
			)
		AND (
			etpct.wChipCode = @pChipCode
			OR @pChipCode = ''
			)
		AND (
			etpct.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
			)
END