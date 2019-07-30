SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--EXEC [spq].[GetRemoteOperationWhereStatusAndType] 10, 1, 100
CREATE PROCEDURE [spq].[GetRemoteOperationWhereStatusAndType]
( 
	@pCompNo		int,
	@pPageNum		INT = 1,
	@pPageSize		INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pPageSize = ISNULL(@pPageSize, 0);

	WITH t1 AS (
		SELECT [RowID], [wRequestID], [wType], [wAgentCodeIn], [wCompNo], [wData], [wStatus], [wRequestUpdBy], [wRequestDt], [wUpdBy], [wUpdDt], [wRefRID] 
		, (SELECT TOP 1 wAgentCode FROM mAgent a WHERE a.wAgentCodeIn = w.wAgentCodeIn) AS wAgentCode
		--,(SELECT TOP 1 wAgentCode FROM mAgent a2 
		--	INNER JOIN eRollTran r ON r.wAgentCodeIn = a2.wAgentCodeIn AND r.wStatus = 'O' AND r.wRolling > 0
		--	WHERE wType = 'AGENT' AND w.wAgentCodeIn = a2.wAgentCodeIn ) AS wAny
		, (SELECT TOP 1 wCName FROM mCompany c WHERE c.wCompNo = w.wCompNo) AS wCompName
		, (SELECT TOP 1 wCName FROM mUsr u WHERE u.RowID = w.wRequestUpdBy) AS wRequestUpdByName
		FROM [dbo].[eRemoteOperation] w
		WHERE (w.wType = 'ROLL' OR w.wType = 'ROLL_C' OR w.wType = 'STORE_M' OR w.wType = 'CHIP_B' OR w.wType = 'COMM') 
		AND w.wCompNo = @pCompNo AND w.wStatus = 'A'
	), cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wStatus, wRolling from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wStatus, wRolling from dbo.eRollTran WITH (nolock)
	), t1_5 AS (
		SELECT w.*, (SELECT TOP 1 wAgentCode FROM mAgent a2 
			INNER JOIN cteAllRollTran r ON r.wAgentCodeIn = a2.wAgentCodeIn AND r.wStatus = 'O' AND r.wRolling > 0
			WHERE wType = 'AGENT' AND w.wAgentCode = a2.wAgentCode ) AS wAny
		FROM t1 w
	)
	 ,
	t2 AS (
		SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum
			,[RowID], [wRequestID], [wType], [wAgentCodeIn], [wCompNo], [wData], [wStatus]
			, [wRequestUpdBy], [wRequestDt], [wUpdBy], [wUpdDt], [wRefRID]
			, ISNULL(wAgentCode, '') AS wAgentCode
			, ISNULL(wCompName, '') AS wCompName
			, ISNULL(wRequestUpdByName, '') AS wRequestUpdByName
			, CAST((CASE WHEN wAny IS NULL THEN 1 ELSE 0 END) AS BIT) AS wIsNeededAddCapital
		FROM t1_5
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM t1
	)
	SELECT t2.*, wRecordCount  FROM t2, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNum -1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY
END
GO
