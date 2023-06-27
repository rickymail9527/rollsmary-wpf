SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[setSMSMonitor2Que]
/*
	Description:
	************
	job to gen monitor SMS in SunPeople for IT admin
	
	
	Remarks: 
	********
	use by schedule and run per hour
	


	Example Execution:
	******************
	DECLARE @pErrCode INT = 0, @pErrMsg NVARCHAR(200) = N'';
	EXEC [spa].[setSMSMonitor2Que] @pErrCode, @pErrMsg 
	select @pErrCode, @pErrMsg 

*/
(
    @pErrCode INT OUTPUT, @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    --DECLARE @pErrCode INT = 0, @pErrMsg NVARCHAR(200) = N'';

    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;


    --config
    BEGIN
        -- for the QueueNotification version on/off
        DECLARE @showQNotif_v2 BIT = 1, @showQNotif_v3 BIT = 1, @showQNotif_Supreme BIT = 1;

        -- the target list for monitoring server
        CREATE TABLE #monServerLst
        (
            serverName VARCHAR(50)
        );
        INSERT INTO #monServerLst (serverName) VALUES ('RODB01');

        -- for multi layer sp
        DECLARE @sBeginTranCount INT = 0;
        SET @sBeginTranCount = @@trancount;
    END;

    --DECLARE 
    BEGIN
        DECLARE @sql VARCHAR(MAX);
        DECLARE @serverName VARCHAR(50), @serverId INT;

        DECLARE @sJsonSMSQueRequest     NVARCHAR(MAX),
                @sJsonSMSPendingRequest NVARCHAR(MAX),
                @sXML_SMSQue            XML,
                @sNow                   DATETIME2    = DATEADD( SECOND, 20, SUNERP.dbo.fnUTC8Now()), -- +20 秒 buffer
                @failQuota              INT          = 0,
                @pDtlName               VARCHAR(50),
                @poolingCmd             NVARCHAR(MAX),
                @query                  NVARCHAR(MAX),
                @selectQ                NVARCHAR(MAX),
                @having                 NVARCHAR(50);
        DECLARE @flag_tick  VARCHAR(20) = ':white_check_mark: ',
                @flag_alert VARCHAR(20) = ':warning: ',
                @flag_stop  VARCHAR(20) = ':no_entry: ',
                @flag_wait  VARCHAR(20) = ':hourglass: ';
        DECLARE @status_empty   VARCHAR(15) = 'Empty',
                @status_fail    VARCHAR(15) = 'FAIL',
                @status_stop    VARCHAR(15) = 'STOP',
                @status_alert   VARCHAR(15) = 'ALERT',
                @ststus_active  VARCHAR(15) = 'Active',
                @ststus_success VARCHAR(15) = 'Successful',
                @ststus_cancel  VARCHAR(15) = 'Cancelled',
                @ststus_process VARCHAR(15) = 'In Progress',
                @status_noOutst VARCHAR(15) = 'No Outstanding';

        DECLARE @datetimeLmt  DATETIME2 = DATEADD( DAY, -3, @sNow ),  -- only view within 3 day
                @holdAlertDt  DATETIME2 = DATEADD( HOUR, -2, @sNow ), -- 2 hour review timing
                @holdEAlertDt DATETIME2 = DATEADD( DAY, -2, @sNow );  -- 2 day review timing
        -- SELECT @sNow, @datetimeLmt; --testing
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000),
                @sErrorMessage      NVARCHAR(4000);
        -- create temp table
        BEGIN
            CREATE TABLE #processList
            (
                processName       VARCHAR(50) NOT NULL,
                serverName        VARCHAR(50),
                pType             VARCHAR(10),
                outstAmt          INT         DEFAULT 0,
                failAmt           INT         DEFAULT 0,
                isOnlyOutst       INT         DEFAULT 0,
                pStatus           VARCHAR(15),
                statusFlag        NVARCHAR(20),
                oldCrt_RunDt      DATETIME,
                lastUpd_NextRunDt DATETIME
            );

            CREATE TABLE #processDtlList
            (
                processName       VARCHAR(50)  NOT NULL,
                pDtlName          VARCHAR(50),
                serverName        VARCHAR(50),
                outstAmt          INT          DEFAULT 0,
                failAmt           INT          DEFAULT 0,
                isOnlyOutst       INT          DEFAULT 0,
                isAlert_Fail      INT          DEFAULT 0,
                pStatus           VARCHAR(15),
                statusFlag        NVARCHAR(20),
                oldCrt_RunDt      DATETIME,
                lastUpd_NextRunDt DATETIME,
                remark            NVARCHAR(MAX)
            );
            CREATE TABLE #tempQNotif
            (
                col1 VARCHAR(50),  --CompNo
                col2 VARCHAR(50),  --CageCodeIn
                col3 VARCHAR(50),  --UpdDT
                col4 VARCHAR(50),  --RecCount
                col5 VARCHAR(100), --RefreshType or RoutingKeySuffix may be
                col6 VARCHAR(100), --extra
            );
        END;

    END;


    --get the status
    BEGIN
        -- RollsMary.eQueProcs
        BEGIN
            INSERT INTO #processDtlList (processName, pDtlName, outstAmt, failAmt, pStatus, statusFlag, isAlert_Fail,
                                         oldCrt_RunDt, lastUpd_NextRunDt, remark)
            SELECT   'RollsMary.eQueProcs',
                     wProcsType,
                     SUM( CASE WHEN wStatus <> 'F' THEN 1 ELSE 0 END ) AS outstAmt,
                     SUM( CASE WHEN wStatus = 'F' THEN 1 ELSE 0 END ) AS failAmt,
                     --SUM( CASE WHEN RecStatus <> 'F' AND CrtDT < DATEADD( MINUTE, -30, @sNow ) THEN 1 ELSE NULL END ) AS overHHrAmt,
                     CASE WHEN SUM( CASE WHEN wStatus = 'F' THEN 1 ELSE 0 END ) > @failQuota THEN @status_fail ELSE
                                                                                                                   @ststus_active END,
                     CASE WHEN SUM( CASE WHEN wStatus = 'F' THEN 1 ELSE 0 END ) > @failQuota THEN @flag_alert ELSE
                                                                                                                  @flag_tick END,
                     CASE WHEN SUM( CASE WHEN wStatus = 'F' THEN 1 ELSE 0 END ) > @failQuota THEN 1 ELSE 0 END,
                     MIN( wCrtDt ) AS oldCrtDt,
                     MAX( wUpdDt ) AS lastUpDt,
                     MAX( CASE WHEN wStatus = 'F' THEN wResponse ELSE NULL END ) AS failMsg
            FROM     RollsMary.dbo.eQueProcs
            WHERE    wUpdDt >= @datetimeLmt
            GROUP BY wProcsType;

            IF (   SELECT COUNT( 1 )
                   FROM   #processDtlList
                   WHERE  processName = 'RollsMary.eQueProcs') = 0
            BEGIN
                INSERT INTO #processDtlList (processName, pStatus, statusFlag, remark)
                VALUES
                ('RollsMary.eQueProcs', @status_empty, @flag_tick, @status_noOutst);
            END;
        END;
        -- SMSQueProcs
        BEGIN
            INSERT INTO #processDtlList (processName, pDtlName, outstAmt, failAmt, pStatus, statusFlag, isAlert_Fail,
                                         oldCrt_RunDt, lastUpd_NextRunDt, remark)
            SELECT   'SUNERP.SMSQueProcs',
                     SMSType,
                     SUM( CASE WHEN RecStatus <> 'F' AND FailCount <= 1 THEN 1 ELSE 0 END ) AS outstAmt,
                     SUM( CASE WHEN RecStatus = 'F' OR FailCount > 1 THEN 1 ELSE 0 END ) AS failAmt,
                     --SUM( CASE WHEN RecStatus <> 'F' AND CrtDT < DATEADD( MINUTE, -30, @sNow ) THEN 1 ELSE NULL END ) AS overHHrAmt,
                     CASE WHEN SUM( CASE WHEN RecStatus = 'F' OR FailCount > 1 THEN 1 ELSE 0 END ) > @failQuota THEN @status_fail ELSE
                                                                                                                     @ststus_active END,
                     CASE WHEN SUM( CASE WHEN RecStatus = 'F'  OR FailCount > 1 THEN 1 ELSE 0 END ) > @failQuota THEN @flag_alert ELSE
                                                                                                                    @flag_tick END,
                     CASE WHEN SUM( CASE WHEN RecStatus = 'F' OR FailCount > 1 THEN 1 ELSE 0 END ) > @failQuota THEN 1 ELSE 0 END,
                     MIN( CrtDT ) AS oldCrtDt,
                     MAX( UpdDT ) AS lastUpDt,
                     MAX( CASE WHEN RecStatus = 'F' THEN Response ELSE NULL END ) AS failMsg
            FROM     SUNERP.dbo.SMSQueProcs
            WHERE    RecStatus NOT IN ( 'H', 'E' ) AND UpdDT >= @datetimeLmt
            GROUP BY SMSType;
            INSERT INTO #processDtlList (processName, pDtlName, outstAmt, oldCrt_RunDt, lastUpd_NextRunDt, pStatus,
                                         statusFlag, isAlert_Fail, remark)
            SELECT   'SUNERP.SMSQueProcs',
                     SMSType + ' - ' + RecStatus,
                     COUNT( 1 ) AS outstAmt,
                     MIN( ActionDT ) AS oldCrtDt, --use actionDT replace createDt
                     MAX( UpdDT ) AS lastUpDt,
                     @status_alert,
                     @flag_alert,
                     1,
                     'The first holding SMS is pending since '
                     + CASE WHEN DATEDIFF( MINUTE, MIN( ActionDT ), @sNow ) <= 180 THEN
                                CONVERT( VARCHAR(10), DATEDIFF( MINUTE, MIN( CrtDT ), @sNow )) + ' minute(s) ago'
                            WHEN DATEDIFF( HOUR, MIN( ActionDT ), @sNow ) <= 72 THEN
                                CONVERT( VARCHAR(10), DATEDIFF( HOUR, MIN( CrtDT ), @sNow )) + ' hour(s) ago' ELSE
                     (CONVERT( VARCHAR(10), DATEDIFF( DAY, MIN( ActionDT ), @sNow )) + ' day(s) ago') END
            FROM     SUNERP.dbo.SMSQueProcs
            --WHERE    (RecStatus = 'H' AND ActionDT >= @datetimeLmt) OR (RecStatus = 'E' AND ActionDT <= @holdEAlertDt)
            WHERE    (RecStatus = 'E' AND ActionDT < @sNow) --ignore H
            GROUP BY SMSType, RecStatus;
            IF (   SELECT COUNT( 1 )
                   FROM   #processDtlList
                   WHERE  processName = 'SUNERP.SMSQueProcs') = 0
            BEGIN
                INSERT INTO #processDtlList (processName, pStatus, statusFlag, remark)
                VALUES
                ('SUNERP.SMSQueProcs', @status_empty, @flag_tick, @status_noOutst);
            END;
        END;
        --APILog
        BEGIN
            --SUNERP.APILog
            BEGIN
                INSERT INTO #processDtlList (processName, pDtlName, outstAmt, failAmt, isAlert_Fail, pStatus,
                                             oldCrt_RunDt, lastUpd_NextRunDt, remark)
                SELECT   'SUNERP.APILog',
                         ApiName,
                         SUM( CASE WHEN RecStatus <> 'C' AND FailCnt = 0 THEN 1 ELSE 0 END ) AS outstAmt,
                         SUM( CASE WHEN FailCnt > 0 THEN 1 ELSE 0 END ) AS failAmt,
                         CASE WHEN SUM( CASE WHEN FailCnt > 0 THEN 1 ELSE 0 END ) > @failQuota THEN 1 ELSE 0 END,
                         CASE WHEN SUM( CASE WHEN FailCnt > 0 THEN 1 ELSE 0 END ) > @failQuota THEN @status_fail ELSE
                                                                                                                     @ststus_active END,
                         MIN( CurDateTime ) AS oldestCurDt,
                         MAX( UpdDT ) AS lastUpDt,
                         MAX( CASE WHEN FailCnt > 0 THEN Response ELSE NULL END ) AS failMsg
                FROM     SUNERP_SyncLog.dbo.[APILog]
                WHERE    RecStatus NOT IN ( 'C' ) AND UpdDT >= @datetimeLmt
                GROUP BY ApiName;
                IF (SELECT COUNT( 1 )FROM #processDtlList WHERE processName = 'SUNERP.APILog') = 0
                BEGIN
                    INSERT INTO #processDtlList (processName, pStatus, statusFlag, remark)
                    VALUES
                    ('SUNERP.APILog', @status_empty, @flag_tick, @status_noOutst);
                END;
            END;
            --Rollsmary.eAPILog'
            BEGIN
                INSERT INTO #processDtlList (processName, pDtlName, outstAmt, failAmt, isAlert_Fail, pStatus,
                                             oldCrt_RunDt, lastUpd_NextRunDt, remark)
                SELECT   'Rollsmary.eAPILog',
                         wApiName,
                         SUM( CASE WHEN wStatus <> 'C' AND wFailCnt = 0 THEN 1 ELSE 0 END ) AS outstAmt,
                         SUM( CASE WHEN wFailCnt > 0 THEN 1 ELSE 0 END ) AS failAmt,
                         CASE WHEN SUM( CASE WHEN wFailCnt > 0 THEN 1 ELSE 0 END ) > @failQuota THEN 1 ELSE 0 END,
                         CASE WHEN SUM( CASE WHEN wFailCnt > 0 THEN 1 ELSE 0 END ) > @failQuota THEN @status_fail ELSE
                                                                                                                      @ststus_active END,
                         MIN( wCurDateTime ) AS oldestCurDt,
                         MAX( wUpdDt ) AS lastUpDt,
                         MAX( CASE WHEN wFailCnt > 0 THEN wResponse ELSE NULL END ) AS failMsg
                FROM     RollsMary_Sync.dbo.eAPILog
                WHERE    wStatus NOT IN ( 'C' ) AND wUpdDt >= @datetimeLmt
                GROUP BY wApiName;
                IF (   SELECT COUNT( 1 )
                       FROM   #processDtlList
                       WHERE  processName = 'Rollsmary.eAPILog') = 0
                BEGIN
                    INSERT INTO #processDtlList (processName, pStatus, statusFlag, remark)
                    VALUES
                    ('Rollsmary.eAPILog', @status_empty, @flag_tick, @status_noOutst);
                END;
            END;
        END;
        -- sql schedule job
        BEGIN
            DECLARE s_cursor CURSOR FOR
                SELECT         s.[name], s.server_id
                FROM           msdb.sys.servers s
                    INNER JOIN #monServerLst m
                               ON (s.[name] = m.serverName OR s.server_id = 0)
                WHERE          (s.is_linked = 1) OR s.server_id = 0;
            OPEN s_cursor;

            FETCH NEXT FROM s_cursor
            INTO @serverName, @serverId;
            WHILE (@@FETCH_STATUS <> -1)
            BEGIN
                --SELECT @serverName, @serverId; --testing
                SET @sql
                    = 'exec ('';
            WITH
            Schedule AS
               (   SELECT        js.job_id,
                                 MAX(
                                     CASE WHEN s.enabled = 1 THEN
                                              DATETIMEFROMPARTS(
                                                  CASE WHEN js.next_run_date = 0 THEN NULL ELSE js.next_run_date / 10000 END,
                                                  CASE WHEN js.next_run_date = 0 THEN NULL ELSE js.next_run_date / 100 % 100 END,
                                                  CASE WHEN js.next_run_date = 0 THEN NULL ELSE js.next_run_date % 100 END,
                                                  CASE WHEN js.next_run_time = 0 THEN 0 ELSE js.next_run_time / 10000 END,
                                                  CASE WHEN js.next_run_time = 0 THEN 0 ELSE js.next_run_time / 100 % 100 END,
                                                  CASE WHEN js.next_run_time = 0 THEN 0 ELSE js.next_run_time % 100 END, 0 )ELSE
                                                                                                                                NULL END ) AS nextRunTime
                   FROM          ' + CASE WHEN @serverId = 0 THEN '' ELSE '[' + @serverName + '].' END
                      + 'msdb.dbo.sysschedules s
                       LEFT JOIN ' + CASE WHEN @serverId = 0 THEN '' ELSE '[' + @serverName + '].' END
                      + 'msdb.dbo.sysjobschedules js
                                 ON js.schedule_id = s.schedule_id
                   GROUP BY      js.job_id),
            History AS
               (   SELECT jh.job_id,
                          ROW_NUMBER() OVER (PARTITION BY jh.job_id ORDER BY jh.run_date DESC, jh.run_time DESC) AS rowID,
                          jh.message,
                          DATETIMEFROMPARTS(
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date / 10000 END,
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date / 100 % 100 END,
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date % 100 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time / 10000 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time / 100 % 100 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time % 100 END, 0 ) AS runTime,
                          jh.run_status,
                          CASE jh.run_status
                               WHEN 0 THEN ''''' + @status_fail
                      + '''''
                               WHEN 1 THEN ''''' + @ststus_success
                      + '''''
                               WHEN 3 THEN ''''' + @ststus_cancel
                      + '''''
                               WHEN 4 THEN ''''' + @ststus_process
                      + ''''' ELSE CONVERT( VARCHAR(5), run_status )END AS runStatus
                   FROM   ' + CASE WHEN @serverId = 0 THEN '' ELSE '[' + @serverName + '].' END
                      + 'msdb.dbo.sysjobhistory jh
                   WHERE  jh.step_id = 0
                      AND DATETIMEFROMPARTS(
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date / 10000 END,
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date / 100 % 100 END,
                              CASE WHEN jh.run_date = 0 THEN NULL ELSE jh.run_date % 100 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time / 10000 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time / 100 % 100 END,
                              CASE WHEN jh.run_time = 0 THEN 0 ELSE jh.run_time % 100 END, 0 ) >= '''''
                      + CONVERT( VARCHAR(19), @datetimeLmt )
                      + ''''')

            SELECT        DISTINCT
                          ''''SQLSchedule'''',
                          ''''' + @serverName
                      + ''''',
                          j.name AS JobName,
                          CASE WHEN h.runStatus = ''''' + @ststus_process
                      + ''''' THEN 1 ELSE 0 END,
                          CASE WHEN h.run_status IS NULL THEN 0
                               WHEN h.runStatus = ''''' + @status_fail
                      + ''''' THEN 1
                               WHEN h.runTime IS NULL OR js.nextRunTime IS NULL THEN 1 ELSE 0 END,
                          ISNULL( h.runStatus, ''''' + @status_empty
                      + ''''' ), 
                          CASE WHEN h.runStatus = ''''' + @status_fail + ''''' THEN ''''' + @flag_alert
                      + '''''
                               WHEN h.runStatus = ''''' + @ststus_process + ''''' THEN ''''' + @flag_wait
                      + '''''
                               WHEN js.nextRunTime IS NULL THEN ''''' + @flag_stop + ''''' ELSE ''''' + @flag_tick
                      + ''''' END,
                          CASE WHEN h.runStatus = ''''' + @status_fail
                      + ''''' OR (js.nextRunTime IS NULL) THEN 1 ELSE 0 END,
                          h.runTime,
                          js.nextRunTime,
                          h.message
            FROM          ' + CASE WHEN @serverId = 0 THEN '' ELSE '[' + @serverName + '].' END
                      + 'msdb.dbo.sysjobs j
                LEFT JOIN History h
                          ON j.job_id = h.job_id AND h.rowID = 1
                LEFT JOIN Schedule js
                          ON js.job_id = j.job_id
            WHERE         j.enabled <> 0 AND js.nextRunTime IS NOT NULL;'') ';
                -- SELECT @sql; --testing
                BEGIN TRY
                    INSERT #processDtlList (processName, serverName, pDtlName, outstAmt, failAmt, pStatus, statusFlag,
                                            isAlert_Fail, oldCrt_RunDt, lastUpd_NextRunDt, remark)
                    EXEC (@sql);
                    IF (SELECT COUNT( 1 )FROM #processDtlList WHERE serverName = @serverName) = 0
                    BEGIN
                        INSERT INTO #processDtlList (processName, serverName, pStatus, statusFlag, remark)
                        VALUES
                        ('SQLSchedule', @serverName, @status_empty, @flag_tick, @status_noOutst);
                    END;
                    FETCH NEXT FROM s_cursor
                    INTO @serverName, @serverId;
                END TRY
                BEGIN CATCH
                    INSERT INTO #processDtlList (processName, serverName, outstAmt, isOnlyOutst, isAlert_Fail, pStatus,
                                                 statusFlag, remark)
                    VALUES
                    ('SQLSchedule', @serverName, 0, 1, 1, @status_fail, @flag_alert,
                     ISNULL( ERROR_MESSAGE(), '' ) + ' error@sql:' + @sql + '; ');

                    PRINT (ERROR_MESSAGE());
                    PRINT ('error item:');
                    PRINT ('@serverName: ' + @serverName);
                    PRINT ('@sql: ' + @sql);
                    FETCH NEXT FROM s_cursor
                    INTO @serverName, @serverId;
                END CATCH;
            END;
            CLOSE s_cursor;
            DEALLOCATE s_cursor;
        END;
        -- QueryNotification
        BEGIN
            -- QueryNotificationV2
            IF (@showQNotif_v2 = 1)
            BEGIN
                DECLARE q_cursor CURSOR FOR
                    SELECT
                        --q.DBName + '.dbo.' + q.TableName AS tableName,
                          'SELECT ''SUNERP.QueryNotificationV2'' as processName, '
                          --+ ('''' + q.DBName + '.dbo.' + q.TableName + ''' as tableName, ' + '''')
                          + ('''' + q.QueryName + ''' as QueryName, ')
                          + ('COUNT(1) AS outstAmt, 1 as isOnlyOutst, 1 as isAlert_Fail, ')
                          + ('''' + @status_fail + ''', ') + ('''' + @flag_alert + ''', ')
                          + ('''' + CONVERT( VARCHAR, q.LatestUpdateTime, 120 ) + ''' as LatestUpdateTime ')
                          + ('From ' + q.DBName + '.dbo.' + q.TableName + ' m ')
                          + ('WHERE CONVERT( VARCHAR,' + CASE WHEN q.DBName = 'SUNERP' THEN 'UpdDT' ELSE 'wUpdDt' END
                             + (', 120 ) > ''' + CONVERT( VARCHAR, q.LatestUpdateTime, 120 ) + ''' ')) + q.ExtraCondition
                          + (' having COUNT(1) >0') AS query
                    --,q.LatestUpdateTime
                    FROM  SUNERP.dbo.QueryNotificationV2 q
                    WHERE q.RecStatus = 'A';
                --ORDER BY q.LatestUpdateTime DESC;
                --)
                OPEN q_cursor;

                FETCH NEXT FROM q_cursor
                INTO @query;

                WHILE (@@FETCH_STATUS <> -1)
                BEGIN
                    INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail, pStatus,
                                                 statusFlag, oldCrt_RunDt)
                    EXEC (@query);
                    FETCH NEXT FROM q_cursor
                    INTO @query;
                END;
                CLOSE q_cursor;
                DEALLOCATE q_cursor;

                IF (   SELECT COUNT( 1 )
                       FROM   #processDtlList
                       WHERE  processName = 'SUNERP.QueryNotificationV2') = 0
                BEGIN
                    INSERT INTO #processDtlList (processName, isOnlyOutst, pStatus, statusFlag, remark)
                    VALUES
                    ('SUNERP.QueryNotificationV2', 1, @status_empty, @flag_tick, @status_noOutst);
                END;
            END;

            -- SupremeQueryNotification
            IF (@showQNotif_Supreme = 1)
            BEGIN
                DECLARE qSp_cursor CURSOR FOR
                    SELECT q.QueryName,
                           CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN
                           (REPLACE(
                                q.AnalyseCmd, 'EXEC ',
                                'EXEC ' + CASE WHEN q.DBName = 'RM' THEN 'Rollsmary' ELSE q.DBName END + '.' )
                            + (' ''' + CONVERT( VARCHAR(28), q.LastestUpdateTime ) + ''';')) ELSE NULL END AS pollingCmd,
                           CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN '' ELSE
                           ('use ' + CASE WHEN q.DBName = 'RM' THEN 'Rollsmary' ELSE q.DBName END + '; ') END
                           + ('SELECT ''SUNERP.SupremeQueryNotification'' as processName, ')
                           + ('''' + q.QueryName + ''' as QueryName, ')
                           + ('COUNT(1) AS outstAmt, 1 AS isOnlyOutst, CASE WHEN COUNT(1) > 0 THEN 1 ELSE 0 END AS isAlert_Fail, ')
                           + (' CASE WHEN COUNT(1) > 0 THEN ''' + @status_fail + ''' ELSE ''' + @ststus_active
                              + ''' END, ')
                           + (' CASE WHEN COUNT(1) > 0 THEN ''' + @flag_alert + ''' ELSE ''' + @flag_tick + ''' END, ')
                           + ('''' + CONVERT( VARCHAR, q.LastestUpdateTime, 120 ) + ''' as LatestUpdateTime ')
                           + CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN 'from #tempQNotif ' ELSE
                           (REPLACE( q.ObserveCmd, 'SELECT 1', '' )
                            + (' WHERE ' + CASE WHEN q.DBName = 'SUNERP' THEN 'm.UpdDT' ELSE 'm.wUpdDt' END
                               + (' > ''' + CONVERT( VARCHAR(28), q.LastestUpdateTime ) + ''' '))
                            + ISNULL( q.ExtraCondition, '' )
                            + CASE WHEN q.LastRowID <> -1 THEN ' AND m.RowId = ' + CONVERT( VARCHAR(MAX), q.LastRowID )ELSE
                                                                                                                           '' END) END
                           + (' having COUNT(1) >0') AS query
                    --,q.LatestUpdateTime
                    FROM   SUNERP.dbo.SupremeQueryNotification q
                    WHERE  q.RecStatus = 'A';
                --ORDER BY q.LatestUpdateTime DESC;
                --)
                OPEN qSp_cursor;

                FETCH NEXT FROM qSp_cursor
                INTO @pDtlName, @poolingCmd, @query;

                WHILE (@@FETCH_STATUS <> -1)
                BEGIN
                    BEGIN TRY
                        IF (@poolingCmd IS NOT NULL)
                        BEGIN
                            SET @poolingCmd
                                = N'INSERT INTO #tempQNotif (col1, col2, col3, col4, col5, col6)' + @poolingCmd;
                            EXEC ('TRUNCATE TABLE #tempQNotif;');
                            EXEC (@poolingCmd);
                        END;
                        INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail,
                                                     pStatus, statusFlag, oldCrt_RunDt)
                        EXEC (@query);
                    END TRY
                    BEGIN CATCH

                        INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail,
                                                     pStatus, statusFlag, remark)
                        VALUES
                        ('SUNERP.SupremeQueryNotification', @pDtlName, 0, 1, 1, @status_fail, @flag_alert,
                         ISNULL( ERROR_MESSAGE(), '' ) + ' error@query:' + @query + '; error@poolingCmd:'
                         + ISNULL( @poolingCmd, 'Null' ));

                        PRINT (ERROR_MESSAGE());
                        PRINT ('error item:');
                        PRINT ('@poolingCmd: ' + @poolingCmd);
                        PRINT ('@query: ' + @query);
                    END CATCH;
                    FETCH NEXT FROM qSp_cursor
                    INTO @pDtlName, @poolingCmd, @query;
                END;
                CLOSE qSp_cursor;
                DEALLOCATE qSp_cursor;

                IF (   SELECT COUNT( 1 )
                       FROM   #processDtlList
                       WHERE  processName = 'SUNERP.SupremeQueryNotification') = 0
                BEGIN
                    INSERT INTO #processDtlList (processName, isOnlyOutst, pStatus, statusFlag, remark)
                    VALUES
                    ('SUNERP.SupremeQueryNotification', 1, @status_empty, @flag_tick, @status_noOutst);
                END;
            END;

            -- QueryNotificationV3
            IF (@showQNotif_v3 = 1)
            BEGIN
                DECLARE q3_cursor CURSOR FOR
                    SELECT q.QueryName,
                           --exec
                           CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN
                           (REPLACE(
                                q.AnalyseCmd, 'EXEC ',
                                'EXEC ' + CASE WHEN q.DBName = 'RM' THEN 'Rollsmary' ELSE q.DBName END + '.' )
                            + (' "' + CONVERT( VARCHAR(28), q.LatestDatetime2 ) + '" ')) ELSE NULL END AS pollingCmd,
                           -- select
                           CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN '' ELSE
                           ('use ' + CASE WHEN q.DBName = 'RM' THEN 'Rollsmary' ELSE q.DBName END + '; ') END
                           + (' SELECT ''SUNERP.QueryNotificationV3'' as processName, ')
                           + ('''' + q.QueryName + ''' as QueryName, ')
                           + ('COUNT(1) AS outstAmt, 1 AS isOnlyOutst, CASE WHEN COUNT(1) > 0 THEN 1 ELSE 0 END AS isAlert_Fail, ')
                           + (' CASE WHEN COUNT(1) > 0 THEN ''' + @status_fail + ''' ELSE ''' + @ststus_active
                              + ''' END, ')
                           + (' CASE WHEN COUNT(1) > 0 THEN ''' + @flag_alert + ''' ELSE ''' + @flag_tick + ''' END, ')
                           + ('''' + CONVERT( VARCHAR(25), q.LatestDatetime2, 120 ) + ''' as LatestUpdateTime ') AS selectQ,
                           --query
                           CASE WHEN q.PollingTimeIntervalMax IS NOT NULL THEN NULL ELSE
                           (REPLACE( q.ObserveCmd, 'SELECT 1', '' )
                            + (' WHERE ' + CASE WHEN q.DBName = 'SUNERP' THEN 'm.UpdDT' ELSE 'm.wUpdDt' END
                               + (' > ''' + CONVERT( VARCHAR(28), q.LatestDatetime2 ) + ''' '))
                            + ISNULL( q.ExtraCondition, '' )
                            + CASE WHEN q.LatestBigint <> -1 THEN
                                       ' AND m.RowId = ' + CONVERT( VARCHAR(MAX), q.LatestBigint )ELSE '' END) END
                           -- + (' having COUNT(1) >0') 
                           AS query
                    --,q.LatestUpdateTime
                    FROM   SUNERP.dbo.QueryNotificationV3 q
                    WHERE  q.RecStatus = 'A';
                --ORDER BY q.LatestUpdateTime DESC;
                --)
                SET @having = N' having COUNT(1) > 0';

                OPEN q3_cursor;

                FETCH NEXT FROM q3_cursor
                INTO @pDtlName, @poolingCmd, @selectQ, @query;

                WHILE (@@FETCH_STATUS <> -1)
                BEGIN
                    BEGIN TRY
                        IF (@poolingCmd IS NOT NULL)
                        BEGIN
                            SET @selectQ = @selectQ + N'from OPENQUERY(DB02,'' ';
                            INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail,
                                                         pStatus, statusFlag, oldCrt_RunDt)
                            EXEC (@selectQ + @poolingCmd + ' '' )' + @having);
                        END;
                        ELSE
                        BEGIN
                            INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail,
                                                         pStatus, statusFlag, oldCrt_RunDt)
                            EXEC (@selectQ + @query + @having);
                        END;
                    END TRY
                    BEGIN CATCH
                        INSERT INTO #processDtlList (processName, pDtlName, outstAmt, isOnlyOutst, isAlert_Fail,
                                                     pStatus, statusFlag, remark)
                        VALUES
                        ('SUNERP.QueryNotificationV3', @pDtlName, 0, 1, 1, @status_fail, @flag_alert,
                         ISNULL( ERROR_MESSAGE(), '' ) + '; error@poolingCmd:' + ISNULL( @poolingCmd, 'NULL' )
                         + ' error@query:' + ISNULL( @query, 'NULL' ) + '; error@selectQ: '
                         + ISNULL( @selectQ, 'NULL' ));

                        PRINT (ERROR_MESSAGE());
                        PRINT ('error item:');
                        PRINT ('@query: ' + ISNULL( @query, 'NULL' ));
                        PRINT ('@poolingCmd: ' + ISNULL( @poolingCmd, 'NULL' ));
                        PRINT ('@selectQ: ' + ISNULL( @selectQ, 'NULL' ));
                    END CATCH;
                    FETCH NEXT FROM q3_cursor
                    INTO @pDtlName, @poolingCmd, @selectQ, @query;
                END;
                CLOSE q3_cursor;
                DEALLOCATE q3_cursor;

                IF (   SELECT COUNT( 1 )
                       FROM   #processDtlList
                       WHERE  processName = 'SUNERP.QueryNotificationV3') = 0
                BEGIN
                    INSERT INTO #processDtlList (processName, isOnlyOutst, pStatus, statusFlag, remark)
                    VALUES
                    ('SUNERP.QueryNotificationV3', 1, @status_empty, @flag_tick, @status_noOutst);
                END;
            END;
        END;
    END;
    ------------------------------------------------------
    --process header
    BEGIN
        INSERT INTO #processList (processName, outstAmt, failAmt, isOnlyOutst, pStatus, statusFlag, oldCrt_RunDt,
                                  lastUpd_NextRunDt)
        SELECT   processName,
                 SUM( outstAmt ),
                 --SUM( doneInHrAmt ),
                 SUM( failAmt ),
                 CASE WHEN SUM( isOnlyOutst ) > 0 THEN 1 ELSE 0 END,
                 CASE WHEN SUM( isAlert_Fail ) > 0 THEN @status_fail ELSE @ststus_active END,
                 CASE WHEN SUM( isAlert_Fail ) > 0 THEN @flag_alert ELSE @flag_tick END,
                 MIN( oldCrt_RunDt ),
                 MAX( lastUpd_NextRunDt )
        FROM     #processDtlList
        WHERE    processName <> 'SQLSchedule'
        GROUP BY processName;
        INSERT INTO #processList (processName, serverName, outstAmt, failAmt, pStatus, statusFlag, oldCrt_RunDt,
                                  lastUpd_NextRunDt)
        SELECT   processName,
                 serverName,
                 SUM( CASE WHEN pStatus = @ststus_process THEN 1 ELSE 0 END ),
                 SUM( failAmt ),
                 CASE WHEN SUM( isAlert_Fail ) > 0 THEN @status_fail ELSE @ststus_active END,
                 CASE WHEN MAX( lastUpd_NextRunDt ) IS NULL THEN @flag_stop
                      WHEN SUM( isAlert_Fail ) > 0 THEN @flag_alert ELSE @flag_tick END,
                 MIN( CASE WHEN pStatus = @status_fail THEN NULL ELSE oldCrt_RunDt END ),
                 MAX( lastUpd_NextRunDt )
        FROM     #processDtlList
        WHERE    processName = 'SQLSchedule'
        GROUP BY processName, serverName;
    END;

    -- SELECT * FROM #processList; --testing
    -- SELECT * FROM #processDtlList ORDER BY 1, 3, 2; -- testing

    -- INSERT into SMS que
    BEGIN TRY
        IF @sBeginTranCount = 0
            BEGIN TRAN;
        SET @sJsonSMSQueRequest = (   SELECT 'SMS_MONITOR' AS pSMSType,
                                             @sNow AS genTime,
                                             (   SELECT   processName,
                                                          serverName,
                                                          outstAmt,
                                                          failAmt,
                                                          pStatus,
                                                          isOnlyOutst,
                                                          statusFlag,
                                                          oldCrt_RunDt,
                                                          lastUpd_NextRunDt
                                                 FROM     #processList h
                                                 ORDER BY h.failAmt DESC, h.lastUpd_NextRunDt, h.processName
                                                 FOR JSON PATH) AS Header,
                                             (   SELECT   processName,
                                                          serverName,
                                                          pDtlName,
                                                          SUM( outstAmt ) AS outstAmt,
                                                          SUM( failAmt ) AS failAmt,
                                                          MAX( d.isOnlyOutst ) AS isOnlyOutst,
                                                          MIN( oldCrt_RunDt ) AS oldCrt_RunDt,
                                                          MIN( lastUpd_NextRunDt ) AS lastUpd_NextRunDt,
                                                          CASE WHEN SUM( d.isAlert_Fail ) > 1 THEN @status_fail
                                                               WHEN MAX( d.pStatus ) = @status_empty THEN @status_empty
                                                               WHEN d.processName = 'SQLSchedule'
                                                                AND MAX( lastUpd_NextRunDt ) IS NULL THEN @status_stop ELSE
                                                                                                                           @ststus_active END AS pStatus,
                                                          CASE WHEN d.processName = 'SQLSchedule'
                                                                AND MAX( lastUpd_NextRunDt ) IS NULL THEN @flag_stop
                                                               WHEN SUM( d.isAlert_Fail ) > 0 THEN @flag_alert ELSE
                                                                                                                   @flag_tick END AS statusFlag,
                                                          CASE WHEN SUM( d.isAlert_Fail ) > 0 THEN
                                                                   LEFT(MAX( remark ), 100)ELSE NULL END AS remark --cut first 100 preview


                                                 FROM     #processDtlList d
                                                 GROUP BY processName, serverName, d.pDtlName
                                                 HAVING   SUM( d.isAlert_Fail ) > 0 ---only display fail process detail
                                                       OR SUM( d.outstAmt ) > 0 --display outstAmt
                                                 --    OR (d.processName = 'SUNERP.SQLSchedule'
                                                 --         AND MIN( d.lastUpd_NextRunDt ) IS NULL) -- enabled job without schedule
                                                 ORDER BY processName,
                                                          serverName,
                                                          SUM( d.failAmt ) DESC,
                                                          SUM( outstAmt ) DESC,
                                                          MIN( lastUpd_NextRunDt ),
                                                          pDtlName ASC
                                                 FOR JSON PATH) AS Detail
                                      FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);

        SET @sXML_SMSQue = (   SELECT 0 AS RowID,
                                      0 AS CompNo,
                                      'SMS_MONITOR' AS SMSType,
                                      '' AS ReferRID,
                                      '' AS UUID,
                                      @sJsonSMSQueRequest AS JsonRequest,
                                      '' AS JsonContent,
                                      'O' AS RecStatus,
                                      @sNow AS CrtDT,
                                      1000000000 AS CrtBy,
                                      @sNow AS UpdDT,
                                      1000000000 AS UpdBy,
                                      '' AS Response,
                                      5 AS Priority,
                                      @sNow AS ActionDT
                               FOR XML RAW( 'Record' ), ROOT( 'DataSet' ));


        --SELECT @sXML_SMSQue, @sJsonSMSQueRequest; --testing

        EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
                                @pActionType = 'I',
                                @pMainCompNo = 99,
                                @pTestMode = 0,
                                @pIsReturnRID = 'N',
                                @pNonceToken = '',
                                @pErrCode = @pErrCode OUTPUT,
                                @pErrMsg = @pErrMsg OUTPUT;
        IF (@pErrCode > 0)
        BEGIN
            SET @pErrMsg = 'Call SetSMSQueProcs fail : ' + @pErrMsg;
            RAISERROR( @pErrMsg, 16, 1 );
        END;
        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            COMMIT;
    END TRY
    BEGIN CATCH

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME( @@PROCID );

        IF ISNULL( @pErrCode, 0 ) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT( @pErrMsg, @sCatchErrorMessage );
        IF (@pErrMsg = '')
            SET @pErrMsg = CONCAT( @pErrMsg, @sCatchErrorMessage );

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog 99,
                                   99,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;

    DROP TABLE IF EXISTS #processList;
    DROP TABLE IF EXISTS #processDtlList;
    DROP TABLE IF EXISTS #tempQNotif;
    DROP TABLE IF EXISTS #monServerLst;

END;
GO
