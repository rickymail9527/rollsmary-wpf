SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateCompLst]
(
	@pRowID			bigint,
	@pCompCName		nvarchar(50),
	@pStatus		varchar(1),
	@pIsSystem		varchar(1),

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pRowID		= ISNULL(@pRowID, -1);
	SET @pCompCName = ISNULL(@pCompCName, '');
	SET @pStatus	= ISNULL(@pStatus, '');
	SET @pIsSystem	= ISNULL(@pIsSystem, '');
	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);
	;WITH cteAllOperateCompCredit AS (
	   SELECT wCreditBalHKD, wOperateCompRID, wStatus FROM dbo.eOperateCompCredit AS eocc
	   --UNION ALL
	   --SELECT wCreditBalHKD, wOperateCompRID, wStatus FROM arch.vwOperateCompCredit AS vocc
	),
	cteData AS(
			select 
				oc.RowID, oc.wCName as wCompCName, oc.wStatus, oc.wCreateDateTime, oc.wRemark, 
				oc.wTerminatedDateTime, oc.wMain, oc.wCompGrp, oc.wCompGrpMain, oc.wCommRate, 
				oc.wAppBidTakeRest, oc.wIsOutside, oc.wUpdBy, oc.wUpdDt, oc.wCredit, 
				oc.wCompGroup, oc.wIsCheckCredit, oc.wIsCheckCreditAddCapital, oc.wCreditHoldMultiple,
				wCreditBalHKD = ISNULL(occ.wCreditBalHKD, 0),
				p.wCName as wUpdCName, p.wName as wUpdEName, 'N' as wIsSystem, oc.wIsMainComp
				From 
    				mOperateComp oc
				LEFT JOIN
					cteAllOperateCompCredit occ ON oc.RowID = occ.wOperateCompRID AND occ.wStatus = 'O'
				Left Join 
    				mUsr p on p.RowId = oc.wUpdBy
			UNION ALL
			Select 
				99998, N'營運部', 'O', getdate(), '' as wRemark, 
				wTerminatedDateTime = null, wMain = isnull(convert(bit, 1), convert(bit,0)), wCompGrp = '', wCompGrpMain = isnull(convert(bit, 1), convert(bit,0)), 0 as wCommRate, 
				wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
				wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
				wCreditBalHKD = 0,
				wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp
			UNION ALL
			Select 
				99999, N'海外部', 'O', getdate(), '' as wRemark, 
				wTerminatedDateTime = null, isnull(convert(bit, 1), convert(bit,0)) as wMain, '' as wCompGrp, isnull(convert(bit, 1), convert(bit,0)) as wCompGrpMain, 0 as wCommRate, 
				wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
				wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
				wCreditBalHKD = 0,
				wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp 
	),tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wCreateDateTime DESC)
			END AS wRowNum
			,[RowID]
			,[wCompCName]
			,[wStatus]
			,[wCreateDateTime]
			,[wRemark]
			,[wTerminatedDateTime]
			,[wMain]
			,[wCompGrp]
			,[wCompGrpMain]
			,[wCommRate]
			,[wAppBidTakeRest]
			,[wIsOutside]
			,[wUpdBy]
			,[wUpdDt]
			,[wCredit]
			,[wCompGroup]
			,[wIsCheckCredit]
			,[wIsCheckCreditAddCapital]
			,[wCreditHoldMultiple]
			,[wCreditBalHKD]
			,[wUpdCName]
			,[wUpdEName]
			,[wIsSystem]
			,[wIsMainComp]
		FROM cteData
		WHERE (@pRowID = -1 OR @pRowID = RowID)
		AND (@pCompCName = '' OR wCompCName LIKE '%'+ @pCompCName +'%')
		AND (@pIsSystem = '' OR @pIsSystem = wIsSystem)
		AND (@pStatus = '' OR @pStatus = wStatus)
		), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
	FROM tResult,tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
