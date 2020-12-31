CREATE PROCEDURE [dbo].[GetApiLogQueue]
(
	@pInclusive  VARCHAR(100),
	@pExclusive  VARCHAR(100),
	@pPrevDateTime DATETIME2,
	@pCurrDateTime DATETIME2 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
	@sDbName AS 		NVARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
	@sNow AS			DATETIME2;

	SET @pCurrDateTime = SYSDATETIME();
	CREATE TABLE #sRtn
	(
		[RowID] [bigint] NOT NULL,
		[wCurDateTime] [datetime2] NULL,
		[wApiName] [nvarchar](50) NULL,
		[wQueryStr] [nvarchar](max) NULL,
		[wPostData] [nvarchar](max) NULL,
		[wTranType] [varchar](1) NOT NULL,
		[wSrc] [varchar](10) NOT NULL,
		[wResponse] [nvarchar](max) NULL,
		[wFailCnt] [int] NULL,
		[wReferRID] [bigint] NULL,
		[wStatus] [varchar](1) NULL,
		[wUpdDt] [datetime2] NULL,
		[wActionDt] [datetime2](7) NULL,
		[wType] [varchar](10) NULL,
		[wQueueType] [varchar](20) NOT NULL,
		[wPriority] [int] NOT NULL
	);

	CREATE TABLE #sMoveTableSet
	(
		[RowID] [bigint] NOT NULL
	);

	DECLARE @inc TABLE
	(
		wQueueType VARCHAR(20)
	)
	DECLARE @exc TABLE
	(
		wQueueType VARCHAR(20)
	)

	SELECT @sDbName = db_name();
	SET @pInclusive = ISNULL(@pInclusive,'')
	SET @pExclusive = ISNULL(@pExclusive,'')

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
		INSERT INTO @inc(wQueueType)
		SELECT CONVERT(VARCHAR(20),item) FROM fnSplit(@pInclusive, ',') WHERE item > ''
		INSERT INTO @exc(wQueueType)
		SELECT CONVERT(VARCHAR(20),item) FROM fnSplit(@pExclusive, ',') WHERE item > ''
	
		INSERT INTO #sRtn(RowID, wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, 
				 wReferRID, wStatus, wUpdDt, wActionDt, wType, wQueueType, wPriority)
			SELECT  RowID, wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, 
				 wReferRID, wStatus, @pCurrDateTime, wActionDt, wType, wQueueType, wPriority
				FROM [dbo].[eAPILog]
				WHERE wTranType = 'O' AND wStatus = 'O'
					AND
						(@pPrevDateTime IS NULL OR wUpdDt > @pPrevDateTime OR (wUpdDt = wCurDateTime AND wUpdDt < DATEADD(MINUTE,-100,SYSDATETIME()) AND wUpdDt > DATEADD(MINUTE,-200,SYSDATETIME())))
					AND	  	
						(ISNULL(@pInclusive,'') = '' OR wQueueType IN (SELECT wQueueType FROM @inc))
					AND 
						(ISNULL(@pExclusive,'') = '' OR wQueueType NOT IN (SELECT wQueueType FROM @exc))
					AND
    					wFailCnt < 10 and isnull(wQueueType,'') <> ''
					ORDER BY (CASE WHEN wPriority is null THEN 10 ELSE wPriority END) + (wFailCnt/2), wCurDateTime;
                     /* 在此Update時間，如果同時有新增eApiLog(等於@pCurrDateTime)，會出現漏掉的情況，加上以下這句是為了防止漏掉(wUpdDt = wCurDateTime)，而同時又避免Load到重覆的DATEADD.
					 OR (wUpdDt = wCurDateTime AND wUpdDt < DATEADD(MINUTE,-100,SYSDATETIME()) AND wUpdDt > DATEADD(MINUTE,-200,SYSDATETIME())
					 */
 
		--Update UpdDt
		UPDATE api SET wUpdDt = @pCurrDateTime 
			FROM eAPILog api
			WHERE api.RowID IN(SELECT RowID FROM #sRtn);
    	
	
		INSERT INTO #sMoveTableSet(RowID)
		SELECT
       		RowID
			FROM
				eApiLog WITH (NOLOCK)
			WHERE
				wStatus = 'C';
		/*
			-- 2014-09-02: Marco suggest dun move failure records
			OR 
				wFailCnt >= 50
		*/        
			--SELECT * FROM #sMoveTableSet

		INSERT INTO 
			eAPILogDone(wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, wReferRID, wStatus, wUpdDt, wActionDt, wType, wQueueType, wPriority)
		SELECT 
			al.wCurDateTime, al.wApiName, al.wQueryStr, al.wPostData, al.wTranType, al.wSrc, al.wResponse, al.wFailCnt, al.wReferRID, 
			al.wStatus, al.wUpdDt, al.wActionDt, al.wType, al.wQueueType, al.wPriority
		FROM 
			eApiLog al WITH (NOLOCK)
		INNER JOIN
        	#sMoveTableSet fil ON al.rowid = fil.rowid
		WHERE 
			al.wApiName NOT LIKE 'Smart%';		
		
		INSERT INTO 
			eAPILogDoneVLine(wCurDateTime, wApiName, wQueryStr, wPostData, wTranType, wSrc, wResponse, wFailCnt, wReferRID, wStatus, wUpdDt,  wType)
		SELECT 
			al.wCurDateTime, al.wApiName, al.wQueryStr, al.wPostData, al.wTranType, al.wSrc, al.wResponse, al.wFailCnt, al.wReferRID, 
			al.wStatus, al.wUpdDt,  al.wType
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
	COMMIT;

	SELECT * FROM #sRtn
	DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;
END