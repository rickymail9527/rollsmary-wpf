SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysRetryProcess]
	/*
		版面:RollsMary.RetryProcess
		備註：RollsMary.RetryProcess是用於類似網絡中斷等原因，比如RollsMary調用不了RollsMary_Operate,
			 或者RollsMary_Operate調用不了RollsMary，不想影響當前操作，先保存到表eSysRetryProcess中，再Retry

		DECLARE @pCurrDateTime DATETIME2
		EXEC [spq].[GetSysRetryProcess] NULL,NULL,'2016-12-1 10:00',@pCurrDateTime OUTPUT
	*/
	@pInclusive  VARCHAR(100),
	@pExclusive  VARCHAR(100),
	@pPrevDateTime DATETIME2,
	@pCurrDateTime DATETIME2 OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	/*
		DECLARE @sRtn TABLE 
		(
			[RowID] [BIGINT] NOT NULL,
			[wCurDateTime] [DATETIME2](7) NULL,
			[wType] [VARCHAR](15) NOT NULL,
			[wProcessName] [VARCHAR](50) NULL,
			[wState] [VARCHAR](10) NULL,
			[wTranNo] [VARCHAR](14) NOT NULL,
			[wRefNo] [VARCHAR](200) NOT NULL,
			[wQueryStr] [NVARCHAR](MAX) NULL,
			[wPostData] [NVARCHAR](MAX) NULL,
			[wResponse] [NVARCHAR](MAX) NULL,
			[wFailCnt] [INT] NULL,
			[wStatus] [CHAR](1) NULL,
			[wUpdDt] [DATETIME2](7) NULL
		);
		SELECT * FROM @sRtn
		RETURN;
	*/

	SET @pCurrDateTime = SYSDATETIME();
	CREATE TABLE #sRtn
	(
		[RowID] [BIGINT] NOT NULL,
		[wCurDateTime] [DATETIME2](7) NULL,
		[wType] [VARCHAR](15) NOT NULL,
		[wProcessName] [VARCHAR](50) NULL,
		[wState] [VARCHAR](10) NULL,
		[wTranNo] [VARCHAR](14) NOT NULL,
		[wRefNo] [VARCHAR](200) NOT NULL,
		[wQueryStr] [NVARCHAR](MAX) NULL,
		[wPostData] [NVARCHAR](MAX) NULL,
		[wResponse] [NVARCHAR](MAX) NULL,
		[wFailCnt] [INT] NULL,
		[wStatus] [CHAR](1) NULL,
		[wUpdDt] [DATETIME2](7) NULL
	);

	CREATE TABLE #sMoveTableSet
	(
		[RowID] [BIGINT] NOT NULL
	);

	DECLARE @inc TABLE
	(
		wType VARCHAR(20)
	)
	DECLARE @exc TABLE
	(
		wType VARCHAR(20)
	)

	SET @pInclusive = ISNULL(@pInclusive,'')
	SET @pExclusive = ISNULL(@pExclusive,'')

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
		INSERT INTO @inc(wType)
		SELECT CONVERT(VARCHAR(20),item) FROM fnSplit(@pInclusive, ',') WHERE item > ''
		INSERT INTO @exc(wType)
		SELECT CONVERT(VARCHAR(20),item) FROM fnSplit(@pExclusive, ',') WHERE item > ''
	
		INSERT INTO #sRtn(RowID, wCurDateTime, wType, wProcessName, wState, wTranNo, wRefNo, wQueryStr, wPostData, 
				 wResponse, wFailCnt, wStatus, wUpdDt)
			SELECT  RowID, wCurDateTime, wType, wProcessName, wState, wTranNo, wRefNo, wQueryStr, wPostData, 
				 wResponse, wFailCnt, wStatus, @pCurrDateTime
				FROM [dbo].[eSysRetryProcess]
				WHERE (@pPrevDateTime IS NULL OR wUpdDt > @pPrevDateTime OR (wUpdDt = wCurDateTime AND wUpdDt < DATEADD(MINUTE,-100,SYSDATETIME()) AND wUpdDt > DATEADD(MINUTE,-200,SYSDATETIME())))
					AND	  	
						(ISNULL(@pInclusive,'') = '' OR wType IN (SELECT wType FROM @inc))
					AND 
						(ISNULL(@pExclusive,'') = '' OR wType NOT IN (SELECT wType FROM @exc))
					AND
    					wFailCnt < 10 and isnull(wType,'') <> ''
                     /* 在此Update時間，如果同時有新增eSysRetryProcess(等於@pCurrDateTime)，會出現漏掉的情況，加上以下這句是為了防止漏掉(wUpdDt = wCurDateTime)，而同時又避免Load到重覆的DATEADD.
					 OR (wUpdDt = wCurDateTime AND wUpdDt < DATEADD(MINUTE,-100,SYSDATETIME()) AND wUpdDt > DATEADD(MINUTE,-200,SYSDATETIME())
					 */
 
		--Update UpdDt
		UPDATE api SET wUpdDt = @pCurrDateTime 
			FROM eSysRetryProcess api
			WHERE api.RowID IN(SELECT RowID FROM #sRtn);
    	
	
		INSERT INTO #sMoveTableSet(RowID)
		SELECT
       		RowID
			FROM
				eSysRetryProcess WITH (NOLOCK)
			WHERE
				wStatus = 'C';
		/*
			-- 2014-09-02: Marco suggest dun move failure records
			OR 
				wFailCnt >= 50
		*/        
			--SELECT * FROM #sMoveTableSet

		INSERT INTO 
			eSysRetryProcessDone(wCurDateTime, wType, wProcessName, wState, wTranNo, wRefNo, wQueryStr, wPostData, wResponse, wFailCnt, wStatus, wUpdDt)
		SELECT 
			srp.wCurDateTime, srp.wType, srp.wProcessName, srp.wState, srp.wTranNo, srp.wRefNo, srp.wQueryStr, srp.wPostData, srp.wResponse, 
			srp.wFailCnt, srp.wStatus, srp.wUpdDt
		FROM 
			eSysRetryProcess srp WITH (NOLOCK)
		INNER JOIN
        	#sMoveTableSet fil ON srp.rowid = fil.rowid
			
		DELETE
			eSysRetryProcess
		WHERE
			RowID IN (SELECT RowID FROM #sMoveTableSet)	
	COMMIT;

	SELECT * FROM #sRtn
	DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;
END
GO
