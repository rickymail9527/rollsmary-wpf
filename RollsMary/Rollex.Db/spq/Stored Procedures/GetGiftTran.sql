CREATE PROCEDURE [spq].[GetGiftTran]
/*BTM Visa卡申請管理*/
	@pAgentCodeIn varchar(14) = '',
	@pStatus	varchar(1) = '',
	@pGiftType varchar(10) = '',
	@pEventRid bigint = 0,
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT
			egt.RowID,
			a.wAgentCode,
			a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName AS wAgentCName,
			egt.wCurDateTime,
			egt.wEventDtlRid,
			eed.wEventRid,
			ee.wName AS wEventName,
			egt.wGiftType,
			ISNULL(egt.wGotValue,0) AS wGotValue,
			ISNULL(egt.wUsedValue,0) AS wUsedValue,
			ISNULL(egt.wGotValue,0) - ISNULL(egt.wUsedValue,0) AS wBalValue,
			egt.wGiftRid,
			egt.wStatus,
			egt.wUpdDt,
			egt.wLastUpdDt,
			ee.wGiftExpireDt
		FROM 
			dbo.eGiftTran egt
		INNER JOIN 
			dbo.eEventDtl eed ON egt.wEventDtlRid = eed.RowID
		INNER JOIN 
			dbo.eEvent ee ON eed.wEventRid = ee.RowID
		INNER JOIN
			mAgent a ON a.wAgentCodeIn = egt.wAgentCodeIn
		WHERE 
			(egt.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
			AND (egt.wStatus = @pStatus OR @pStatus = '')
			AND (@pGiftType = '' OR @pGiftType = egt.wGiftType)
			AND (ISNULL(@pEventRid,0) = 0 OR ee.RowID = @pEventRid)
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wCurDateTime DESC, wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END