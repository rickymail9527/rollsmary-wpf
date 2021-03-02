
CREATE PROCEDURE [spq].[GetBFTran] (
	/*
		版面：消費-->欠前消費管理, 月結-->積分累數管理

		EXEC [spq].[GetBFTran] 'macau','mac01','HKD',10,'1000000001','DRINK','ADJ','','',NULL,0,'A',N'',NULL,1,20,NULL
	*/
	@pCompLocation VARCHAR(50),
	@pCompLocationGrp VARCHAR(15),
	@pCurrCode VARCHAR(3),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pItemGrp VARCHAR(15),
	@pActionType VARCHAR(5),
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pYearMth_Process VARCHAR(6),
	@pIsShowCurrentMth BIT,
	@pShowType VARCHAR(2), --A,S,O(所有，已歸還，尚欠費)
	@pLineGrp NVARCHAR(10),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT,
	@pExpirePeriod VARCHAR(6) = NULL
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	WITH cteView
	AS (
		SELECT b.RowID,
			c.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			substring(b.wPeriodCodeIn, 4, 6) AS wYearMth,
			b.wCurDateTime,
			a.wAgentCode AS wAgentCode,
			b.wAgentCodeIn,
			a.wCName AS wAgentCName,
			b.wCurrCode,
			b.wInAmt,
			(b.wInAmt - b.wTotSetAmt) AS wOutstandAmt,
			substring(b.wPeriodCodeIn_Process, 4, 6) AS wYearMth_Process,
			b.wRemark,
			p.wCName AS wUpdCName,
			b.wOutAmt,
			(CASE WHEN b.wBFRID IS NULL THEN NULL ELSE '*' END) AS wBF_IndivdualSet,
			c.wCompNo,
			c.wLocationGrp AS wCompLocationGrp,
			b.wCageCodeIn,
			b.wItemGrp,
			b.wActionType,
			a.wLineGrp,
			c.wLocation AS wCompLocation,
			b.wExpirePeriod,
			a.wViewGrp,
			b.wPointType,
			a.wAgentCode_Display,
			b.wIsTransfer
		FROM eBFTran b
		LEFT JOIN mCompany c
			ON c.wCompNo = b.wCompNo
		LEFT JOIN dbo.mCage mca
			ON b.wCageCodeIn = mca.wCageCodeIn
		LEFT JOIN mUsr p
			ON p.RowId = b.wUpdBy
		LEFT JOIN mAgent a
			ON a.wAgentCodeIn = b.wAgentCodeIn
				AND upper(a.wType) = 'AGENT'
		),
	tResult
	AS (
		SELECT CASE @pSort WHEN 'DEFAULT' THEN ROW_NUMBER() OVER (
							ORDER BY wCurDateTime DESC
							) END AS wRowNum,
			cteView.*
		FROM cteView
		WHERE (
				ISNULL(@pCompLocation, '') = ''
				OR wCompLocation = @pCompLocation
				)
			AND (
				ISNULL(@pCompLocationGrp, '') = ''
				OR wCompLocationGrp = @pCompLocationGrp
				)
			AND (
				ISNULL(@pCurrCode, '') = ''
				OR wCurrCode = @pCurrCode
				)
			AND (
				@pCompNo = 0
				OR wCompNo = @pCompNo
				)
			AND (
				@pCageCodeIn = '0'
				OR @pCageCodeIn = ''
				OR wCageCodeIn = @pCageCodeIn
				)
			AND (
				ISNULL(@pItemGrp, '') = ''
				OR wItemGrp = @pItemGrp
				)
			AND wActionType = @pActionType
			AND (
				ISNULL(@pAgentCodeIn, '') = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				ISNULL(@pYearMth, '') = ''
				OR wYearMth = @pYearMth
				)
			AND (
				ISNULL(@pYearMth_Process, '') = ''
				OR (
					@pIsShowCurrentMth = 1
					AND wYearMth_Process = @pYearMth_Process
					)
				OR (
					@pIsShowCurrentMth = 0
					AND wYearMth_Process <= @pYearMth_Process
					)
				)
			AND (
				@pShowType = 'A'
				OR (
					@pShowType = 'S'
					AND wOutstandAmt = 0
					)
				OR (
					@pShowType = 'O'
					AND wOutstandAmt <> 0
					)
				)
			AND (
				@pLineGrp = ''
				OR wLineGrp = @pLineGrp
				OR wViewGrp = @pLineGrp
				)
			AND (
				ISNULL(@pExpirePeriod, '') = ''
				OR wExpirePeriod >= @pExpirePeriod
				)
		),
	tCount
	AS (
		SELECT COUNT(*) AS wRecordCount
		FROM tResult
		)
	SELECT tResult.*,
		wRecordCount
	FROM tResult,
		tCount
	ORDER BY wRowNum OFFSET(@pPageNum - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END