SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPlaceShift_Offline] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllPlaceShift AS (
	  SELECT eps.RowID,
		    eps.wCompNo,
		    eps.wCageCodeIn,
		    eps.wDate,
		    eps.wEndDateTime,
		    eps.wComplete,
		    eps.wUpdBy,
		    eps.wUpdDt FROM RollsMary.dbo.ePlaceShift AS eps
	  UNION ALL
	  SELECT vps.RowID,
		    vps.wCompNo,
		    vps.wCageCodeIn,
		    vps.wDate,
		    vps.wEndDateTime,
		    vps.wComplete,
		    vps.wUpdBy,
		    vps.wUpdDt FROM RollsMary.arch.vwPlaceShift AS vps
	  UNION ALL
	  SELECT eps.RowID,
		    eps.wCompNo,
		    eps.wCageCodeIn,
		    eps.wDate,
		    eps.wEndDateTime,
		    eps.wComplete,
		    eps.wUpdBy,
		    eps.wUpdDt FROM RollsMary_Offline.dbo.ePlaceShift AS eps
	  UNION ALL
	  SELECT vps.RowID,
		    vps.wCompNo,
		    vps.wCageCodeIn,
		    vps.wDate,
		    vps.wEndDateTime,
		    vps.wComplete,
		    vps.wUpdBy,
		    vps.wUpdDt FROM RollsMary_Offline.arch.vwPlaceShift AS vps
     ),
	cteData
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
		FROM cteAllPlaceShift s
		LEFT JOIN RollsMary.dbo.mCompany c
			ON c.wCompNo = s.wCompNo
		LEFT JOIN RollsMary.dbo.mCage cg
			ON cg.wCompNo = s.wCompNo
				AND cg.wCageCodeIn = s.wCageCodeIn
		LEFT JOIN RollsMary.dbo.mUsr p
			ON p.RowId = s.wUpdBy
		LEFT JOIN RollsMary.dbo.mSettlePeriod sp
			ON sp.wCompNo = s.wCompNo AND sp.wCageCodeIn = s.wCageCodeIn
				AND s.wDate BETWEEN wStartDate AND wEndDate
		WHERE 
			s.wCompNo = @pCompNo
			AND s.wCageCodeIn = @pCageCodeIn
		),
	cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END



GO
