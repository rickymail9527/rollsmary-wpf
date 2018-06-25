CREATE PROCEDURE [dbo].[spqGetApiLogQueue_Old]
(
	/*
		exec dbo.spqGetApiLogQueue ''
		exec dbo.spqGetApiLogQueue 'SYNC'
	*/
	@pType		VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	
    --EDMX
    --SELECT * FROM eApiLog WHERE 1=0
    --RETURN;
    --END EDMX

	SELECT * INTO #sRtn FROM eApiLog WHERE 1=0

    INSERT INTO
       	#sRtn
	SELECT
       	TOP 100
		api.*
	FROM
		eApiLog api WITH (NOLOCK) 
	WHERE
		wTranType = 'O' AND wStatus = 'O'
	AND
		api.wUpdDt <= DATEADD(SECOND, -1 * POWER(ISNULL(wFailCnt, 0),3), GETDATE())
	AND
		(@pType = ''  And Left(wApiName, 8) !='CALI_API')
		Or
		(@pType != '' And isnull(wType,'') = @pType)
	AND
		(wActionDt IS NULL OR wActionDt <= DATEADD(HOUR, 8, GETUTCDATE()))
    AND
    	wFailCnt < 50
	ORDER BY
		wCurDateTime

	SELECT
       	RowID
    INTO
    	#sMoveTableSet
	FROM
		eApiLog WITH (NOLOCK)
    WHERE
		wStatus = 'C'
/*
    -- 2014-09-02: Marco suggest dun move failure records
    OR 
    	wFailCnt >= 50
*/        
    --SELECT * FROM #sMoveTableSet

	BEGIN TRAN
		INSERT INTO 
			eAPILogDone(wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, wReferRID, wStatus, wType, wUpdDt)
		SELECT 
			al.wCurDateTime, al.wApiName, al.wQueryStr, al.wPostData, al.wTranType, 
            al.wSrc, al.wResponse, al.wFailCnt, al.wReferRID, al.wStatus, wType, al.wUpdDt
		FROM 
			eApiLog al WITH (NOLOCK)
        INNER JOIN
        	#sMoveTableSet fil ON al.rowid = fil.rowid
        	
		DELETE
			eApiLog
		WHERE
			RowID IN (SELECT RowID FROM #sMoveTableSet)
	COMMIT

	SELECT * FROM #sRtn
	--where wApiName = 'updateExpense'
	DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;

END