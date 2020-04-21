SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzOneTimeUpdateCustWinLossBatchNo]
AS
BEGIN

WITH cte AS (
SELECT
	wRollTranNo, wRealStartTime, MIN(rowID) AS wMinRID
FROM
	eCustWinLossTran
GROUP BY 
	wRollTranNo, wRealStartTime
HAVING 
	COUNT(*) > 1
)

UPDATE
	cwt
SET
	cwt.wBatchNo = a.wMinRID
FROM
	eCustWinLossTran cwt
INNER JOIN
	cte a ON cwt.wRollTranNo = a.wRollTranNo AND cwt.wRealStartTime = a.wRealStartTime

END


GO
