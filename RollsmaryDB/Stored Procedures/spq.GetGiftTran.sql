SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	WITH cteAllGiftTran AS (
	   SELECT egt.RowID, egt.wCurDateTime, egt.wEventDtlRid, egt.wGotValue, egt.wUsedValue, egt.wGiftType, egt.wGiftRid, egt.wStatus, 
	   egt.wUpdDt, egt.wLastUpdDt, egt.wAgentCodeIn FROM dbo.eGiftTran AS egt
	--    UNION ALL
	--    SELECT vgt.RowID, vgt.wCurDateTime, vgt.wEventDtlRid, vgt.wGotValue, vgt.wUsedValue, vgt.wGiftType, vgt.wGiftRid, vgt.wStatus, 
	--    vgt.wUpdDt, vgt.wLastUpdDt, vgt.wAgentCodeIn FROM arch.vwGiftTran AS vgt
	),
	cteAllEvent AS (
	   SELECT ee.wName, ee.wGiftExpireDt, ee.RowID FROM dbo.eEvent AS ee
	   UNION ALL
	   SELECT ve.wName, ve.wGiftExpireDt, ve.RowID FROM arch.vwEvent AS ve
	),
	cteAllEventDtl AS (
		  SELECT eed.wEventRid, eed.RowID FROM dbo.eEventDtl AS eed
		  UNION ALL
		  SELECT ved.wEventRid, ved.RowID FROM arch.vwEventDtl AS ved
	),
	cteData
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
			cteAllGiftTran egt
		INNER JOIN 
			cteAllEventDtl eed ON egt.wEventDtlRid = eed.RowID
		INNER JOIN 
			cteAllEvent ee ON eed.wEventRid = ee.RowID
		INNER JOIN
			dbo.mAgent a ON a.wAgentCodeIn = egt.wAgentCodeIn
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
	SELECT cd.*, cc.wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY cd.wCurDateTime DESC, cd.wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END
GO
