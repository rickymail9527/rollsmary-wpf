SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShiftAuthList]
	--exec spq.GetShiftAuthList null, '2000-01-01', '2018-01-01', '', null, null, 10, 'ROOM'
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pLineGrp NVARCHAR(10),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT,
	@pDept VARCHAR(15) = ''
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchShiftAuth VARCHAR(1);
	
		SET @sTable = 'eShiftAuth';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchShiftAuth OUTPUT;	--varchar(1)


	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

		;WITH cteAllShiftAuth AS (
			SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wAuthCompNo, wAuthCageCodeIn, wShift, wUpdBy, wUpdDt,
			wUserRID 
			FROM dbo.eShiftAuth AS esa WITH (nolock)
			UNION ALL
			SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wAuthCompNo, wAuthCageCodeIn, wShift, wUpdBy, wUpdDt,
			wUserRID  
			FROM arch.vwShiftAuth AS vsa WITH (nolock) WHERE @sUseArchShiftAuth = 'Y'
		),	tResult
				AS (
					SELECT
					CASE @pSort
						WHEN 'DEFAULT' THEN ROW_NUMBER() OVER ( ORDER BY wDate, wShift, sa.wCompNo DESC )
						WHEN 'RETURN' THEN ROW_NUMBER() OVER ( ORDER BY wDate DESC )
					END AS wRowNum,
					sa.RowID,
					sa.wCageCodeIn,
					sa.wCompNo,
					sa.wDate,
					sa.wLineGrp,
					sa.wAuthCompNo,
					sa.wAuthCageCodeIn,
					sa.wShift,
					sa.wUpdBy,
					sa.wUpdDt,
					sa.wUserRID,
					c.wCName AS wCompCName,
					c.wEName AS wCompEName,
					cc.wCName AS wAuthCompCName,
					cc.wEName AS wAuthCompEName,
					u.wUsrId AS wAuthUsrId,
					u.wCName AS wAuthCName,
					uu.wCName AS wUpdByCName,
					md.wCName AS wDeptTitle,
					mc.wCName AS wCageCName,
					mc2.wCName AS wAuthCageCName
					FROM
					cteAllShiftAuth sa
					LEFT JOIN mCompany c ON c.wCompNo = sa.wCompNo
					LEFT JOIN mCompany cc ON sa.wAuthCompNo = cc.wCompNo
					LEFT JOIN dbo.mCage AS mc ON mc.wCageCodeIn = sa.wCageCodeIn
					LEFT JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = sa.wAuthCageCodeIn
					LEFT JOIN mUsr u WITH ( NOLOCK ) ON sa.wUserRID = u.RowID
					LEFT JOIN mUsr uu WITH ( NOLOCK ) ON sa.wUpdBy = uu.RowID
					LEFT JOIN dbo.mDepartment md WITH ( NOLOCK ) ON md.wCode = u.wDept
																	AND md.wUserLineGrp = u.wLineGrp
					WHERE
					( ISNULL(@pLineGrp, '') = ''
						OR sa.wLineGrp = @pLineGrp )
					AND ( ISNULL(@pCompNo, '') = ''
							OR sa.wAuthCompNo = @pCompNo )
					AND ( ISNULL(@pCageCodeIn, '') = ''
							OR sa.wAuthCageCodeIn = @pCageCodeIn )
					AND ( sa.wDate BETWEEN @pFmDate AND @pToDate
							OR ( @pFmDate IS NULL
								AND @pToDate IS NULL ) )
					AND ( ISNULL(@pDept, '') = ''
							OR u.wDept = @pDept )
					),
			tCount
				AS (
					SELECT
					COUNT(*) AS wRecordCount
					FROM
					tResult
					)
		SELECT
			tResult.*,
			wRecordCount
		FROM
			tResult,
			tCount
--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY
			wRowNum
			OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END;
GO
