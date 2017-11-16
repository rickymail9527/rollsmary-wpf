
CREATE PROCEDURE [spq].[GetCustWinLossRemark] (
	@pTranRID BIGINT,
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT RowID,
			wCustWinLossTranRID,
			wRemarkType,
			wAction,
			wAmt,
			wAmtType,
			wSeqNo,
			wUpdDt,
			wDate,
			wIsAddCapital
		FROM dbo.eCustWinLossRemark
		WHERE wCustWinLossTranRID = @pTranRID
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wSeqNo OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END