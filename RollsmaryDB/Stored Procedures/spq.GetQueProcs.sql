SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetQueProcs]
/*
	版面：Queue
	下次執行時，會將上次@pCurrDateTime的值傳給@pPrevDateTime
	exec [spq].[GetQueProcs] NULL, NULL

	2019-06-13 Move的部分已經完成了, 可以不用Lock, 將dbo.fnUTC8Now()改爲 @pCurrDateTime
*/
	@pPrevDateTime DATETIME2,
	@pCurrDateTime DATETIME2 OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	--For dbml return
	--DECLARE  @sRtn AS TABLE
	--(
	--	[RowID]      BIGINT         NOT NULL,
	--	[wCompNo]    INT            NULL,
	--	[wGroupCode] VARCHAR(20)    NULL,
	--	[wProcsType] VARCHAR (50)   NULL,
	--	[wSpName]    VARCHAR (50)   NULL,
	--	[wSpParam]   NVARCHAR (MAX) NULL,
	--	[wStatus]    VARCHAR (1)    NULL,
	--	[wCrtDt]     DATETIME2 (7)  NULL,
	--	[wCrtBy]     BIGINT         NULL,
	--	[wUpdDt]     DATETIME2 (7)  NULL,
	--	[wUpdBy]     BIGINT         NULL,
	--	[wPriority]  INT			NULL
	--);
	--SELECT *  FROM @sRtn;
	--Return;
	--End for return

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

	DECLARE @sSkipTelebetExchange VARCHAR(1) = 'N' -- 防止每朝6點 Recal mAgentBal Error, 因為會暫停交收數
	IF (CAST(dbo.fnUTC8Now() AS TIME) BETWEEN '06:00:00' AND '06:05:00')
	BEGIN
		SET @sSkipTelebetExchange = 'Y'
	END

	BEGIN TRANSACTION;
	SET @pCurrDateTime = dbo.fnUTC8Now();

	CREATE TABLE #sRtn
	(
		[RowID]      BIGINT         NOT NULL,
		[wCompNo]    INT            NULL,
		[wGroupCode] VARCHAR(20)    NULL,
		[wProcsType] VARCHAR (50)   NULL,
		[wSpName]    VARCHAR (50)   NULL,
		[wSpParam]   NVARCHAR (MAX) NULL,
		[wStatus]    VARCHAR (1)    NULL,
		[wCrtDt]     DATETIME2 (7)  NULL,
		[wCrtBy]     BIGINT         NULL,
		[wUpdDt]     DATETIME2 (7)  NULL,
		[wUpdBy]     BIGINT         NULL,
		[wPriority]  INT			NULL
	);

	CREATE TABLE #sMoveTableSet
	(
		[RowID] [bigint] NOT NULL
	);

	INSERT INTO #sRtn(RowID, wCompNo,wGroupCode, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wPriority)
		SELECT RowID, wCompNo, qpg.wGroupCode, ep.wProcsType, wSpName, wSpParam, ep.wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs] ep WITH (ROWLOCK,UPDLOCK) LEFT JOIN --加上ROWLOCK和UPDLOCK防止死鎖
		     dbo.mQueProcsGroup qpg ON ep.wProcsType = qpg.wProcsType AND qpg.wStatus = 'A'
		WHERE ep.wStatus = 'O'
			AND 
			(
				(
				(
					(ep.wUpdDt > @pPrevDateTime)
					OR (@pPrevDateTime IS NULL)
					OR (ep.wUpdDt = wCrtDt)
					OR (ep.wUpdDt < DATEADD(MINUTE, -100, @pCurrDateTime)) --2019-06-13 將dbo.fnUTC8Now()改爲 @pCurrDateTime
					)
				AND ep.wProcsType NOT IN ('HOLDSMS', 'SCMV3_TELEBET_EXCHANGE')
				)
			OR (
				ep.wProcsType = 'HOLDSMS'
				AND (ep.wUpdDt < @pCurrDateTime) --2019-06-13 將dbo.fnUTC8Now()改爲 @pCurrDateTime
				)
			OR (
				ep.wProcsType = 'SCMV3_TELEBET_EXCHANGE'
				AND (@sSkipTelebetExchange = 'N')
				)
			)
								 
							--AND wProcsType <> 'MTHENDBPOINTPAY' --2018-07-03 sp: spa.SetMthEndInfo 插入數據到eQueProcs的參數錯誤已經修改
		/*
		SELECT RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType IN ('TELEBETEXIT')
		UNION ALL
		SELECT top 20 RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType IN ('RECALROLLDAY')
		UNION ALL
		SELECT top 20 RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType IN ('SETTLEGENUPDATE')
		UNION ALL
		SELECT top 20 RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType IN ('SYOTHGRP')
		UNION ALL
		SELECT top 20 RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType IN ('DEFAULT')
		UNION ALL
		SELECT top 20 RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
							AND wProcsType NOT IN ('TELEBETEXIT','RECALROLLDAY','SETTLEGENUPDATE','SYOTHGRP','DEFAULT')
		*/
							
		 /**********************
		 有出現超過400Minute才complete的Record, 加上以下特殊處理:
		 (1)wUpdDt = wCrtDt: 兩者時間相等，說明還沒Get過(另要處理一下[spa].[SetQueProcs]，使wUpdDt與wCrtDt一致).
		 (2)wUpdDt超過100 Minute的再處理
		 **********************/
		--WHERE (wUpdDt > @pPrevDateTime OR @pPrevDateTime IS NULL OR (wUpdDt = wCrtDt AND wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) AND wStatus = 'O'

	UPDATE [dbo].[eQueProcs] SET wUpdDt = @pCurrDateTime
	WHERE RowID IN(SELECT RowID FROM #sRtn)

	INSERT INTO #sMoveTableSet(RowID)
		SELECT RowID
		FROM [dbo].[eQueProcs] WITH (NOLOCK) --2019-06-13 Move的部分已經完成了, 可以不用Lock
		WHERE wStatus = 'C';


	INSERT INTO [dbo].[eQueProcsDone](wOrigRowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wResponse, wPriority)
		SELECT RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wResponse, wPriority
		FROM [dbo].[eQueProcs] WITH (NOLOCK) --2019-06-13 Move的部分已經完成了, 可以不用Lock
		WHERE RowID IN(SELECT RowID FROM #sMoveTableSet);

	DELETE [dbo].[eQueProcs]
		WHERE RowID IN (SELECT RowID FROM #sMoveTableSet);

	COMMIT;

	SELECT * FROM #sRtn ORDER BY wPriority, wCrtDt;

	DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;
END
GO
