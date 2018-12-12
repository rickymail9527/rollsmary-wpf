
CREATE PROCEDURE [spq].[GetPlaceShift] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT s.RowID,
			s.wCompNo,
			s.wCageCodeIn,
			s.wDate,
			s.wEndDateTime,
			wComplete,
			s.wUpdBy,
			s.wUpdDt,
			sp.wPeriodCodeIn,
			sp.wYear,
			sp.wMonth,
			sp.wPeriod,
			c.wCName AS wCompCName,
			c.wEName AS wCompEName,
			c.wSortSeq AS wCompSeq,
			cg.wCName AS wCageCName,
			cg.wEName AS wCageEName,
			p.wCName AS wUpdCName,
			p.wName AS wUpdEName
		FROM ePlaceShift s
		LEFT JOIN mCompany c
			ON c.wCompNo = s.wCompNo
		LEFT JOIN mCage cg
			ON cg.wCompNo = s.wCompNo
				AND cg.wCageCodeIn = s.wCageCodeIn
		LEFT JOIN mUsr p
			ON p.RowId = s.wUpdBy
		LEFT JOIN mSettlePeriod sp
			ON sp.wCompNo = s.wCompNo
				AND s.wDate BETWEEN wStartDate AND wEndDate
		WHERE 
			s.wCompNo = @pCompNo
			AND s.wCageCodeIn = @pCageCodeIn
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
END