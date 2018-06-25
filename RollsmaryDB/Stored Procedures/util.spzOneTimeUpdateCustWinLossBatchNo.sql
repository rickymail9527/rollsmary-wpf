SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzOneTimeUpdateCustWinLossBatchNo]
AS
BEGIN

WITH cteAllCustWinLossTran AS (
    SELECT rowID, wRollTranNo, wRealStartTime FROM dbo.eCustWinLossTran AS ecwlt
    UNION ALL
    SELECT rowID, wRollTranNo, wRealStartTime FROM arch.vwCustWinLossTran AS vcwlt
), 
cte AS (
SELECT
	wRollTranNo, wRealStartTime, MIN(rowID) AS wMinRID
FROM
	cteAllCustWinLossTran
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
	dbo.eCustWinLossTran cwt
INNER JOIN
	cte a ON cwt.wRollTranNo = a.wRollTranNo AND cwt.wRealStartTime = a.wRealStartTime

END




GO
