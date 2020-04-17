SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTran_ByAgentCodeIn]
/*BTM Visa卡申請管理*/
	@pAgentCodeIn varchar(14),
	@pEventDtlRid bigint = 0
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllGiftTran AS (
	   SELECT RowID, wCurDateTime, wEventDtlRid, wGiftType, wGotValue, wUsedValue, wGiftRid, wStatus, wUpdDt, wLastUpdDt, wAgentCodeIn 
	   FROM dbo.eGiftTran AS egt WITH (nolock)
	--    UNION ALL
	--    SELECT RowID, wCurDateTime, wEventDtlRid, wGiftType, wGotValue, wUsedValue, wGiftRid, wStatus, wUpdDt, wLastUpdDt, wAgentCodeIn   
	--    FROM arch.vwGiftTran AS vgt WITH (nolock)
	),
	cteAllEvent AS (
	   SELECT ee.wName, ee.wEndDate, ee.wGiftExpireDt, ee.wDeptRid, ee.RowID FROM dbo.eEvent AS ee
	   UNION ALL
	   SELECT ve.wName, ve.wEndDate, ve.wGiftExpireDt, ve.wDeptRid, ve.RowID FROM arch.vwEvent AS ve
	),
	cteAllEventDtl AS (
		  SELECT wEventRid, RowID FROM dbo.eEventDtl AS eed
		  UNION ALL
		  SELECT wEventRid, RowID FROM arch.vwEventDtl AS ved
	)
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
		ee.wEndDate,
		ee.wGiftExpireDt,
		ee.wDeptRid
	FROM 
		cteAllGiftTran egt
	INNER JOIN 
		cteAllEventDtl eed ON egt.wEventDtlRid = eed.RowID
	INNER JOIN 
		cteAllEvent ee ON eed.wEventRid = ee.RowID
	INNER JOIN
		dbo.mAgent a ON a.wAgentCodeIn = egt.wAgentCodeIn
	WHERE 
		egt.wEventDtlRid = @pEventDtlRid
	AND 
		egt.wAgentCodeIn = @pAgentCodeIn
			
END
GO
