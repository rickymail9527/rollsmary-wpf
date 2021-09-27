CREATE PROCEDURE [spq].[GetGiftTran_ByAgentCodeIn]
/*BTM Visa卡申請管理*/
	@pAgentCodeIn varchar(14),
	@pEventDtlRid bigint = 0
AS
BEGIN
	SET NOCOUNT ON;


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
		dbo.eGiftTran egt
	INNER JOIN 
		dbo.eEventDtl eed ON egt.wEventDtlRid = eed.RowID
	INNER JOIN 
		dbo.eEvent ee ON eed.wEventRid = ee.RowID
	INNER JOIN
		mAgent a ON a.wAgentCodeIn = egt.wAgentCodeIn
	WHERE 
		egt.wEventDtlRid = @pEventDtlRid
	AND 
		egt.wAgentCodeIn = @pAgentCodeIn
			
END