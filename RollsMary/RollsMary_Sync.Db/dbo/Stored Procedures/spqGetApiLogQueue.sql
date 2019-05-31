

CREATE PROCEDURE [dbo].[spqGetApiLogQueue]
(
	/*
		exec dbo.spqGetApiLogQueue '',''
		exec dbo.spqGetApiLogQueue 'SYNC','Q'
		exec dbo.spqGetApiLogQueue 'SYNC','V'
	*/
	@pType		VARCHAR(10) = '',
	@pSyncLineGrp VARCHAR(10)=''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sNow			AS DATETIME2,
		@sFailCnt	AS INT = 0,
		@sApiName		AS NVARCHAR(50);

	SET @sNow = DATEADD(HOUR, 8, GETUTCDATE());
	set @sApiName=''
	IF @pSyncLineGrp='Q'     -- Cali sync
		set @sApiName='CALI_API%'
	ELSE IF @pSyncLineGrp='V'
		set @sApiName='SMART_API%'

--	Select @pType, @sApiName

	SET @pType = ISNULL(@pType, '');
    --EDMX
    --SELECT * FROM eApiLog WHERE 1=0
    --RETURN;
    --END EDMX

	SELECT * INTO #sRtn FROM eApiLog WHERE 1=0
	
	IF isnull(@pSyncLineGrp, '') != '' BEGIN 
			IF @pSyncLineGrp='Q'
				SELECT @sFailCnt = COUNT(*) FROM eAPILog WITH (NOLOCK) WHERE (wApiName LIKE @sApiName) AND wStatus = 'O' 
						AND wTranType = 'O' AND wFailCnt > 0 AND wFailCnt < 50
						AND wQueryStr not like '%http://192.168.155.43:5152%'
			ELSE
				SET @sFailCnt=0
			
			IF @sFailCnt = 0 BEGIN
				INSERT INTO
					#sRtn
				SELECT
					TOP 10
					api.*
				FROM
					eApiLog api WITH (NOLOCK) 
				WHERE
					wTranType = 'O' AND wStatus = 'O'
				AND
					api.wUpdDt <= DATEADD(SECOND, -1 * POWER(ISNULL(wFailCnt, 0),3), @sNow)
				AND
					isnull(wType, '') = @pType
				AND
					wApiName LIKE @sApiName
				AND
					wFailCnt < 50
				AND 
					wQueryStr not like '%http://192.168.155.43:5152%'				
				ORDER BY
					wCurDateTime
			END
			--Select * from #sRtn
	END
	
	-- Suncity Others API Logs.
	IF @pType='' 
	BEGIN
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
			api.wUpdDt <= DATEADD(SECOND, -1 * POWER(ISNULL(wFailCnt, 0),3), @sNow)
		AND		
			isnull(wType, '') = @pType
	--	AND
	--		(wApiName NOT LIKE @sApiName)
		AND
			(wActionDt IS NULL OR wActionDt <= DATEADD(HOUR, 8, @sNow))
		AND
    		wFailCnt < 50
		ORDER BY
			CASE WHEN wApiName IN ('sms','sms_internal') THEN 0 ELSE 1 END, wCurDateTime
	END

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
        WHERE 
			al.wApiName NOT LIKE 'Smart%';		
		
		INSERT INTO 
			eAPILogDoneVLine(wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, wReferRID, wStatus, wType, wUpdDt)
		SELECT 
			al.wCurDateTime, al.wApiName, al.wQueryStr, al.wPostData, al.wTranType, 
            al.wSrc, al.wResponse, al.wFailCnt, al.wReferRID, al.wStatus, wType, al.wUpdDt
		FROM 
			eApiLog al WITH (NOLOCK)
        INNER JOIN
        	#sMoveTableSet fil ON al.rowid = fil.rowid
        WHERE 
			al.wApiName LIKE 'Smart%';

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