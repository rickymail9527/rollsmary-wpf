--帳項資料圖 Lst
create PROCEDURE [spq].[GetGlCoaLst]
(
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
    SET NOCOUNT ON;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	WITH cteData
	AS (
		SELECT  g.RowID, g.wAcctCode, g.wParentAcctCode, g.wLevel, g.wAcctGrp, g.wBankAcct,
		        g.wAcctNo, g.wAcctName, g.wHidden, g.wAcctType, g.wRepType, g.wNormBal,
				g.wTotalLvl, g.wExtraLine, g.wSplAcct, g.wSysFlag, g.wCurrCode, g.wUpdBy,
				g.wUpdDt, g.wEffectYearMth, g.wExpireYearMth,g.wAcctEName
		FROM    GlCoa g
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)

	SELECT *
		FROM cteData cd
			    ,cteCnt cc
		ORDER BY ISNULL(wExpireYearMth,'20990101') DESC, ISNULL(wEffectYearMth,'19000101') DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
END
