/*賭場上下數管理*/
CREATE PROCEDURE [spq].[GetCompWinLossTran] (
	@pCompNo INT = 0,
	@pCageCodeIn VARCHAR(14),
	@pLocation VARCHAR(50) = '',
	@pFromDate date,
	@pToDate date,
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pToDate = ISNULL(@pToDate,GETDATE());

	WITH cteData AS (
		--SELECT ecwlt.RowID, ecwlt.wCompNo, mc.wCName, mc.wEName, mc.wLocation, ecwlt.wCurDateTime, ecwlt.wDate, ecwlt.wUpdBy, ecwlt.wUpdDt, mu.wCName AS wUpdCName
		SELECT Cast(0 AS bigint) AS RowID, Cast(0 AS int) AS wCompNo, Cast(N'所有' AS nvarchar(30)) AS wCageCName, Cast('ALL' AS nvarchar(40)) AS wCageEName, N'所有' AS wLocation, MIN(ecwlt.wCurDateTime) AS wCurDateTime, ecwlt.wDate, Cast(0 AS bigint) AS wUpdBy, MAX(ecwlt.wUpdDt) as wUpdDt, Cast('' AS nvarchar(30)) AS wUpdCName
		FROM dbo.eCompWinLossTran ecwlt 
		--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ecwlt.wCompNo
		--LEFT JOIN dbo.mUsr mu ON mu.RowID = ecwlt.wUpdBy
		WHERE 
		--	(ecwlt.wCompNo = @pCompNo OR @pCompNo = 0)
		--AND 
			((@pFromDate IS NULL AND ecwlt.wDate <= @pToDate) OR  (ecwlt.wDate BETWEEN @pFromDate AND @pToDate))
		--AND (mc.wLocation = @pLocation OR @pLocation = '')
		GROUP BY wDate
	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

	--ORDER BY ecwlt.wDate DESC
END