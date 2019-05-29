SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateCompDtl]
(
	@pRowID				bigint,
	@pOperateCompRID	bigint = -1,
	@pAgentCodeIn	varchar(14) = '',

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;

	SET @pOperateCompRID	= ISNULL(@pOperateCompRID, -1);
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pRowID = ISNULL(@pRowID, '');

	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);

	;WITH cteData AS(
		select oc.RowID, oc.wOperateCompRID,oc.wCurDateTime,oc.wAgentCodeIn,oc.wCName,oc.wTelSMS, oc.wRemark,oc.wShare, 
			oc.wCreateDateTime,	oc.wTerminatedDateTime,oc.wStatus, oc.wIsSMSShowAgent, oc.wIsSMSShowAllRatio, oc.wIsManagement, c.wMain, oc.wUpdBy, oc.wUpdDt,
		   oc.wUseAppNotify, oc.wSendSMS, 
		   p.wCName as wUpdCName, p.wName as wUpdEName,mg.wAgentCode_Display 
		From mOperateCompDtl oc
		left join mOperateComp c on c.RowID = oc.wOperateCompRID
		left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
		Left Join mUsr p on p.RowId = oc.wUpdBy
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
			,[wUpdCName]
			,[wUpdEName]
			,[wAgentCode_Display]
		FROM cteData
		WHERE (@pOperateCompRID <= 0 OR @pOperateCompRID = wOperateCompRID)
		AND (@pRowID <= 0 OR @pRowID = RowID)
		AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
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
