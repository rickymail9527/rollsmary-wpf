SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunctionFilter_ByAgentCodeIn]
/*
	Description:
	************
	This SP gets the filter/tag generated a day for GetCreditControlAgentListV4

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetFunctionFilter_ByAgentCodeIn] '1000010317'

	*/
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID      BIGINT,
		FilterName	NVARCHAR(100),
		SeqNo      INT
	)
	*/

	DECLARE
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sMaxTagDate  DATE;

	SELECT
	@sMaxTagDate = MAX(ccts.TagDate)
	FROM dbo.CreditControlTagSnapshot ccts
	-- WHERE ccts.AgentCodeIn = @sAgentCodeIn removed on 12/04/20
	-- 拎既係TABLE 最大個個 = 最上一次CALL SetDailyCreditControlTagSnapshot SET 到既DATE, 唔係淨係or個Agent最上次個個. 
	-- e.g. aa1 12 號 有label 但13 號冇 (但13 有CALL SetDailyCreditControlTagSnapshot) , TAGDATE 應該係13 NOT 12

	SELECT 
		ff.RowID,
		ff.FilterName,
		ff.SeqNo
	FROM dbo.CreditControlTagSnapshot ccts
	INNER JOIN dbo.FunctionFilter ff ON ccts.FunctionFilterRid = ff.RowID 
	WHERE 
		ccts.TagDate = @sMaxTagDate
		AND
		ccts.AgentCodeIn = @sAgentCodeIn
		AND 
		ff.IsGenTag = 'Y'
	ORDER BY ff.SeqNo


END
GO
