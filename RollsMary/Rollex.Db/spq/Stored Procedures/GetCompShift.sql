
CREATE PROCEDURE [spq].[GetCompShift] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pPeriodCodeIn CHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;


	--tmp fix PeriodCodeIn
	DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2)

	IF	ISNULL(@pPeriodCodeIn,'') != ''
	BEGIN
		SET @sYear = SUBSTRING(@pPeriodCodeIn,4,4)
		SET @sMonth = SUBSTRING(@pPeriodCodeIn,8,2)
	END
	--SELECT @sYear,@sMonth

	;WITH cteData
	AS (
		SELECT s.RowID,
			s.wCompNo,
			s.wCageCodeIn,
			s.wDate,
			s.wShift,
			s.wStartDateTime,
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
		FROM eCompShift s
		LEFT JOIN mCompany c WITH (NOLOCK)
			ON c.wCompNo = s.wCompNo
		LEFT JOIN mCage cg WITH (NOLOCK)
			ON cg.wCompNo = s.wCompNo
				AND cg.wCageCodeIn = s.wCageCodeIn
		LEFT JOIN mUsr p WITH (NOLOCK)
			ON p.RowId = s.wUpdBy
		LEFT JOIN mSettlePeriod sp
			ON sp.wCompNo = s.wCompNo
				AND sp.wCageCodeIn = cg.wCageCodeIn
				AND s.wDate BETWEEN wStartDate AND wEndDate
		WHERE (
				s.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				s.wCageCodeIn = @pCageCodeIn
				OR @pCageCodeIn = ''
				)
			AND (
				--sp.wPeriodCodeIn = @pPeriodCodeIn
				(sp.wYear = @sYear AND sp.wMonth = @sMonth)
				OR @pPeriodCodeIn = ''
				)
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate DESC,
		wShift DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END