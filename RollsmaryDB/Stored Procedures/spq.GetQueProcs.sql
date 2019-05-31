SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetQueProcs]
/*
	版面：Queue
	下次執行時，會將上次@pCurrDateTime的值傳給@pPrevDateTime
*/
	@pPrevDateTime DATETIME2,
	@pCurrDateTime DATETIME2 OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	--For return
	--SELECT * FROM eQueProcs;
	--Return;

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	SET @pCurrDateTime = dbo.fnUTC8Now();

	CREATE TABLE #sRtn
	(
		[RowID]      BIGINT         NOT NULL,
		[wCompNo]    INT            NULL,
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

	INSERT INTO #sRtn(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wPriority)
		SELECT RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, @pCurrDateTime, wUpdBy, wPriority
		FROM [dbo].[eQueProcs] WITH (NOLOCK)
		WHERE wStatus = 'O' AND (
								(wUpdDt > @pPrevDateTime) OR 
								(@pPrevDateTime IS NULL) OR 
								(wUpdDt = wCrtDt) OR 
								(wUpdDt < DATEADD(MINUTE,-100,dbo.fnUTC8Now()))) 
							AND wProcsType <> 'MTHENDBPOINTPAY'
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
		FROM [dbo].[eQueProcs]
		WHERE wStatus = 'C';


	INSERT INTO [dbo].[eQueProcsDone](wOrigRowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wResponse, wPriority)
		SELECT RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtDt, wCrtBy, wUpdDt, wUpdBy, wResponse, wPriority
		FROM [dbo].[eQueProcs]
		WHERE RowID IN(SELECT RowID FROM #sMoveTableSet);

	DELETE [dbo].[eQueProcs]
		WHERE RowID IN (SELECT RowID FROM #sMoveTableSet);

	COMMIT;

	SELECT * FROM #sRtn ORDER BY wPriority, wCrtDt;

	DROP TABLE #sRtn;
    DROP TABLE #sMoveTableSet;
END
GO
