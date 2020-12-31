SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[schCheckInternalProcessStatus]
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@vDataChangeDt DATETIME2,
		@vSignalRDt	DATETIME2,
		@vFromDt DATETIME2 = DATEADD(DAY, -1, GETDATE()),
		@vToDt	DATETIME2 = DATEADD(SECOND, -80, GETDATE()),
		@vEmailContent NVARCHAR(MAX) = '',
		@vDummyTable XML = '';

	-- API pool, 檢查 ApiLog
	SELECT 
		* 
	INTO
		#tApiLog	
	FROM (
		SELECT
			api.RowID, DB = 'ROLLSMARY', wCurDateTime, wApiName, wQueryStr, wPostData, wResponse, wFailCnt, api.wReferRID, wUpdDt
		FROM
			RollsMary_Sync.dbo.eAPILog api (NOLOCK)
		WHERE
			api.wCurDateTime BETWEEN @vFromDt AND @vToDt
		AND
			api.wStatus <> 'C'
		AND
			api.wQueueType NOT IN ('CALI_API','LUCKY_DRAW')
		UNION
		SELECT
			api.RowID, DB = 'SUNERP', CurDateTime, ApiName, QueryStr, PostData, Response, FailCnt, api.ReferRID, UpdDT 
		FROM
			SUNERP_SyncLog.dbo.APILog api (NOLOCK)
		WHERE
			api.CurDateTime BETWEEN @vFromDt AND @vToDt
		AND
			api.RecStatus <> 'C'
	) AS t
	ORDER BY
		wCurDateTime DESC

	-- SMS Generation, 檢查SMS Queue
	SELECT
		q.RowID, q.ReferRID, ActionDT, SMSType, Response, UpdDT 
	INTO
		#tSmsLog
	FROM
		sunerp.dbo.SMSQueProcs q (NOLOCK)
	WHERE
		q.ActionDT BETWEEN @vFromDt AND @vToDt
	AND
		q.RecStatus NOT IN ('H')
	ORDER BY
		q.ActionDT DESC

	-- QueProcs Pool, 檢查eQueProcs
	SELECT
		q.RowID, q.wCrtDt, q.wProcsType, q.wSpName, q.wSpParam, q.wResponse, q.wUpdDt 
	INTO
		#tQueProcs
	FROM
		Rollsmary.dbo.eQueProcs AS q (NOLOCK)
	WHERE
		q.wCrtDt BETWEEN @vFromDt AND @vToDt
	AND
		q.wProcsType IN ('SMSPITTRAN_10MLOSS','SMSIOUFOROVEROUTSTANDINGHALF')
	ORDER BY
		q.wCrtDt DESC

	-- SignalR, 檢查 eSqlDependencyNotice 與 mQueryNotification 的時間相差有沒有超過 10s
	SELECT 
		@vDataChangeDt = last_user_update 
	FROM 
		sys.dm_db_index_usage_stats us 
	INNER JOIN 
		sys.tables t ON t.object_id = us.object_id
	WHERE
		DB_NAME(database_id) = 'Rollsmary' AND OBJECT_NAME(t.OBJECT_ID) = 'eSqlDependencyNotice'

	SELECT
		@vSignalRDt = wLastestUpdateTime
	FROM 
		dbo.mQueryNotification qn (NOLOCK)
	WHERE 
		qn.wStatus = 'A' AND qn.wQueryName = 'CounterRolling'

	IF EXISTS(SELECT TOP 1 1 FROM #tApiLog) BEGIN
		SET @vEmailContent = N'<h3>eApiLog 工作未完成</h3><p />';
		SET @vDummyTable = util.CreateHTMLTable((SELECT * FROM #tApiLog FOR XML RAW,ELEMENTS XSINIL));
		SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');
	END

	IF EXISTS(SELECT TOP 1 1 FROM #tQueProcs) BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>eQueProcs 工作未完成</h3><p />');
		SET @vDummyTable = util.CreateHTMLTable((SELECT * FROM #tQueProcs FOR XML RAW,ELEMENTS XSINIL));
		SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');
	END

	IF EXISTS(SELECT TOP 1 1 FROM #tSmsLog) BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>SMSQueProcs 訊息生成工作未完成</h3><p />');
		SET @vDummyTable = util.CreateHTMLTable((SELECT * FROM #tSmsLog FOR XML RAW,ELEMENTS XSINIL));
		SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');
	END

	IF @vSignalRDt <= DATEADD(SECOND, -10, @vDataChangeDt) BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>SignalR 不正常</h3><p />');
		SET @vEmailContent = CONCAT(@vEmailContent, N'最後數據改變時間', FORMAT(@vDataChangeDt, 'yyyy-MM-dd HH:mm:ss.fff'), N'最後推送時間約為: ', FORMAT(@vSignalRDt, 'yyyy-MM-dd HH:mm:ss.fff'));
	END

	IF (SELECT COUNT(1) FROM Rollsmary.sys.dm_broker_queue_monitors qm JOIN 
		Rollsmary.sys.service_queues qs ON qm.queue_id = qs.object_id) > 3 
	BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>Service Broker in Rollsmary DB 多於 2 個</h3><p />');
	END

	IF (SELECT COUNT(1) FROM CRM.sys.dm_broker_queue_monitors qm JOIN 
		CRM.sys.service_queues qs ON qm.queue_id = qs.object_id) > 2 BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>Service Broker in CRM DB 多於 2 個</h3><p />');
	END

	IF (SELECT COUNT(1) FROM SUNERP.sys.dm_broker_queue_monitors qm JOIN 
		SUNERP.sys.service_queues qs ON qm.queue_id = qs.object_id) > 3 BEGIN
		SET @vEmailContent = CONCAT(@vEmailContent, N'<h3>Service Broker in SUNERP DB 多於 3 個</h3><p />');
	END

	IF @vEmailContent <> '' 
		EXEC msdb.dbo.sp_send_dbmail @profile_name = 'SUNCITY', 
									@recipients= 'it.ba@suncity-group.com;jay@alliance.hk;marco@alliance.hk;jacky.yeung@acsdev.net;mark.yau@acsdev.net;nick.chow@acsdev.net;carey.chan@acsdev.net;david.tsang@acsdev.net;',
									@subject = 'Rollsmary Jobs pool alert',
									@body = @vEmailContent,
									@body_format = 'HTML';

	DROP TABLE IF EXISTS #tApiLog;
	DROP TABLE IF EXISTS #tSmsLog;
END
GO
