SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateCompLst]
/*
版面:	營運公司管理,營運公司管理Dtl,營運管理Dtl->詳情,營運公司保證金Dtl
Remark:  用於初始化數據		@LoadData,@LoadOpComp,@LoadOpCompLst,   function
*/
(
	@pRowID			BIGINT,
	@pCompCName		NVARCHAR(50),
	@pStatus		VARCHAR(1),
	@pIsSystem		VARCHAR(1),
	@pIsOutSide     VARCHAR(1),
	@pIsOperateComp   VARCHAR(1),-- ''/'Y'/'N' '是否營運公司'  
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT,
	@pPageSize		AS INT
)
AS
BEGIN
	SET NOCOUNT ON;
	--	p.wCName as wUpdCName, p.wName as wUpdEName,
	SET @pRowID		= ISNULL(@pRowID, -1);
	SET @pCompCName = ISNULL(@pCompCName, '');
	SET @pStatus	= ISNULL(@pStatus, '');
	SET @pIsSystem	= ISNULL(@pIsSystem, '');
	SET @pIsOutSide	= ISNULL(@pIsOutSide, '');
	SET @pIsOperateComp = ISNULL(@pIsOperateComp,'');
	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);
	;WITH cteData AS(
			SELECT 
				oc.RowID, oc.wCName AS wCompCName, oc.wStatus, oc.wCreateDateTime, oc.wRemark, 
				oc.wTerminatedDateTime, oc.wMain, oc.wCompGrp, oc.wCompGrpMain, oc.wCommRate, 
				oc.wAppBidTakeRest, oc.wIsOutside, oc.wUpdBy, oc.wUpdDt, oc.wCredit, 
				oc.wCompGroup, oc.wIsCheckCredit, oc.wIsCheckCreditAddCapital, oc.wCreditHoldMultiple,
				wCreditBalHKD = CAST(0 AS DECIMAL(18,4)), oc.wIsSystem, oc.wIsMainComp,ISNULL(oc.wIsOperateComp,'Y') AS wIsOperateComp
				FROM 
    				mOperateComp oc
				--WHERE oc.wCName <> N'管理層'
				--LEFT JOIN
					--eOperateCompCredit occ ON oc.RowID = occ.wOperateCompRID AND occ.wStatus = 'O'   --保證金移除eOperateCompCredit相關的Table不用
			
			--營運部和海外部已經放到mOperateComp裡面了,wIsSystem = 'Y'來區分
			--UNION ALL
			--Select 
			--	99998, N'營運部', 'O', getdate(), '' as wRemark, 
			--	wTerminatedDateTime = null, wMain = isnull(convert(bit, 1), convert(bit,0)), wCompGrp = '', wCompGrpMain = isnull(convert(bit, 1), convert(bit,0)), 0 as wCommRate, 
			--	wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
			--	wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
			--	wCreditBalHKD = 0,
			--	 'Y' as wIsSystem, 'N' AS wIsMainComp
			--UNION ALL
			--Select 
			--	99999, N'海外部', 'O', getdate(), '' as wRemark, 
			--	wTerminatedDateTime = null, isnull(convert(bit, 1), convert(bit,0)) as wMain, '' as wCompGrp, isnull(convert(bit, 1), convert(bit,0)) as wCompGrpMain, 0 as wCommRate, 
			--	wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
			--	wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
			--	wCreditBalHKD = 0,
			--	 'Y' as wIsSystem, 'N' AS wIsMainComp 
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
			,[wIsSystem]
			,[wIsMainComp]
			,[wIsOperateComp]
		FROM cteData
		WHERE (@pRowID = -1 OR @pRowID = RowID)
		AND (@pCompCName = '' OR wCompCName LIKE '%'+ @pCompCName +'%')
		AND (@pIsSystem = '' OR @pIsSystem = wIsSystem)
		AND (@pStatus = '' OR @pStatus = wStatus)
		AND (@pIsOutSide = '' OR @pIsOutSide = wIsOutside)
		AND (@pIsOperateComp = '' OR @pIsOperateComp = wIsOperateComp)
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
