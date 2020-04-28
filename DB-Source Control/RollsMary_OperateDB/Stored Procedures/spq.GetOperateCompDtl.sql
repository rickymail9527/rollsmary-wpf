SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateCompDtl]
/*
版面:	營運公司管理,營運公司管理Dtl,營運公司管理Dtl->營運公司股東記錄,營運管理Dtl->詳情
Remark:  用於初始化數據		@LoadData,@LoadOpCompDtlLst,@LoadAllShareByCompRID   function
*/

(
	@pRowID			  AS BIGINT,
	@pOperateCompRID  AS BIGINT = -1,
	@pAgentCodeIn	  AS VARCHAR(14) = '',
	@pStatus          AS CHAR(1),

	@pSort			  AS VARCHAR(20),
	@pPageNum		  AS INT,
	@pPageSize		  AS INT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS INT,
			@dLastRow	AS INT;

	SET @pOperateCompRID	= ISNULL(@pOperateCompRID, -1);
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pRowID = ISNULL(@pRowID, '');
	SET @pStatus = ISNULL(@pStatus, '');

	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);

	;WITH cteData AS(
		SELECT oc.RowID, oc.wOperateCompRID,oc.wCurDateTime,oc.wAgentCodeIn,oc.wCName,oc.wTelSMS, oc.wRemark,oc.wShare, 
			oc.wCreateDateTime,	oc.wTerminatedDateTime,oc.wStatus, oc.wIsSMSShowAgent, oc.wIsSMSShowAllRatio, oc.wIsManagement, c.wMain, oc.wUpdBy, oc.wUpdDt,
		   oc.wUseAppNotify, oc.wSendSMS
		FROM mOperateCompDtl oc
		LEFT JOIN mOperateComp c ON c.RowID = oc.wOperateCompRID		
	 ),tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wCreateDateTime DESC)
			END AS wRowNum
			,[RowID]
			,[wOperateCompRID]
			,[wCurDateTime]
			,[wAgentCodeIn]
			,[wCName]
			,[wTelSMS]
			,[wRemark]
			,[wShare]
			,[wCreateDateTime]
			,[wTerminatedDateTime]
			,[wStatus]
			,[wIsSMSShowAgent]
			,[wIsSMSShowAllRatio]
			,[wIsManagement]
			,[wMain]
			,[wUpdBy]
			,[wUpdDt]
			,[wUseAppNotify]
			,[wSendSMS]		
		FROM cteData
		WHERE (@pOperateCompRID <= 0 OR @pOperateCompRID = wOperateCompRID)
		AND (@pRowID <= 0 OR @pRowID = RowID)
		AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND (wStatus = @pStatus OR @pStatus = '')
		), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
	FROM tResult,tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNum -1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END

GO
