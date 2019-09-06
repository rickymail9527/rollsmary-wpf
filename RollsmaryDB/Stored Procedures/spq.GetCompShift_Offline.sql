SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompShift_Offline] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pPeriodCodeIn CHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @dbml AS TABLE(
		[RowID] bigint, 
		[wCompNo] int, 
		[wCageCodeIn] varchar(14), 
		[wDate] date, 
		[wShift] char(1), 
		[wStartDateTime] datetime2(7), 
		[wEndDateTime] datetime2(7), 
		[wComplete] tinyint, 
		[wUpdBy] bigint, 
		[wUpdDt] datetime2(7), 
		[wPeriodCodeIn] varchar(14), 
		[wYear] varchar(4), 
		[wMonth] varchar(2), 
		[wPeriod] varchar(2), 
		[wCompCName] nvarchar(30), 
		[wCompEName] nvarchar(40), 
		[wCompSeq] int, 
		[wCageCName] nvarchar(30), 
		[wCageEName] nvarchar(40), 
		[wUpdCName] nvarchar(30), 
		[wUpdEName] nvarchar(40), 
		[wCnt] int
	)
	--SELECT * FROM @dbml; RETURN;

	--tmp fix PeriodCodeIn
	DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2)

	IF	ISNULL(@pPeriodCodeIn,'') != ''
	BEGIN
		SET @sYear = SUBSTRING(@pPeriodCodeIn,4,4)
		SET @sMonth = SUBSTRING(@pPeriodCodeIn,8,2)
	END
	--SELECT @sYear as sYear,@sMonth as sMonth return

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCompShift VARCHAR(1);

	SET @sTable = 'eCompShift';
	SET @sDateTime = CONCAT(@sYear, @sMonth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCompShift OUTPUT; 	

	;WITH cteAllWriteCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt 
		FROM RollsMary_Offline.dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt  
		FROM RollsMary_Offline.arch.vwCompShift AS vct WITH (nolock) WHERE @sUseArcheCompShift = 'Y'
	), cteAllReadCompShift
	AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wShift, ect.wStartDateTime, ect.wEndDateTime, ect.wComplete, ect.wUpdBy, ect.wUpdDt 
		FROM RollsMary.dbo.eCompShift AS ect WITH (nolock)
		LEFT JOIN cteAllWriteCompShift AS wct ON wct.wCompNo = ect.wCompNo 
		AND wct.wCageCodeIn = ect.wCageCodeIn 
		AND wct.wDate = ect.wDate 
		AND wct.wShift = ect.wShift
		WHERE wct.wCompNo IS NULL
		AND wct.wCageCodeIn IS NULL
		AND wct.wDate IS NULL
		AND wct.wShift IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wDate, vct.wShift, vct.wStartDateTime, vct.wEndDateTime, vct.wComplete, vct.wUpdBy, vct.wUpdDt 
		FROM RollsMary.arch.vwCompShift AS vct WITH (nolock) 
		LEFT JOIN cteAllWriteCompShift AS wct ON wct.wCompNo = vct.wCompNo 
		AND wct.wCageCodeIn = vct.wCageCodeIn 
		AND wct.wDate = vct.wDate 
		AND wct.wShift = vct.wShift
		WHERE wct.wCompNo IS NULL
		AND wct.wCageCodeIn IS NULL
		AND wct.wDate IS NULL
		AND wct.wShift IS NULL
		AND @sUseArcheCompShift = 'Y'
	), cteAllCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt 
		FROM cteAllWriteCompShift
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt  
		FROM cteAllReadCompShift
	), cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wPeriodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	), cteData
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
		FROM cteAllCompShift s
		LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
			ON c.wCompNo = s.wCompNo
		LEFT JOIN RollsMary.dbo.mCage cg WITH (NOLOCK)
			ON cg.wCompNo = s.wCompNo
				AND cg.wCageCodeIn = s.wCageCodeIn
		LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK)
			ON p.RowId = s.wUpdBy
		LEFT JOIN cteAllSettlePeriod sp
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
GO
