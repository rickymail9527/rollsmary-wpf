
CREATE PROCEDURE [spq].[GetRemark_PLACE] (
	@pCustWinLossTranRID BIGINT,
	@pRemarkType VARCHAR(10),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT [RowID],
			[wCustWinLossTranRID],
			[wRemarkType],
			[wAction],
			[wAmt],
			[wAmtType],
			[wSeqNo],
			[wUpdDt],
			[wDate],
			[wIsAddCapital]
		FROM [eCustWinLossRemark] cwlr
		WHERE cwlr.wCustWinLossTranRID = @pCustWinLossTranRID
			AND cwlr.wCustWinLossTranRID != 0
			AND (cwlr.wRemarkType = @pRemarkType OR isnull(@pRemarkType,'') = '')
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate,
		wSeqNo DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END