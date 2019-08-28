SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNMD_GetAssistantMonitorSummaryV2]
    @pADAccount VARCHAR(40),
    @pFigureXML XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------
        -- DECLARE @vResult TABLE ( wFunction NVARCHAR(100) NOT NULL, wCount INT NOT NULL );
        -- SELECT * FROM @vResult;
        -----------------------------------

        -- 不包含已讀
        -- DECLARE @pIncludeReaded CHAR(1) = 'N';
        -- 新記錄開始計算時間
        -- DECLARE @pStartDt DATETIME2(7) = '2019-04-26';

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pADAccount = NULLIF(@pADAccount, '');

        -- 2019-05-09: OP#28719
        --------------------------------------------------------------------------------------
        CREATE TABLE #vResult (
            wADAccount  VARCHAR(40), 
            wFunction   NVARCHAR(100), 
            wCount      INT NOT NULL,
            PRIMARY KEY(wADAccount, wFunction)
        );
        
        IF NULLIF(@pErrMsg, '') IS NULL AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF NULLIF(@pErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.mUsr WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI) -- 區分大小寫
            SET @pErrMsg = N'adAccount doesn''t exist.'

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            DECLARE @vUserXML   XML,
                    @vResultXML XML;

            SET @vUserXML = ( SELECT wADAccount = @pADAccount FOR XML RAW('Record'), ROOT('DataSet') );
            
            EXEC spq.SUNMD_GetAssistantMonitorSummaryV2 @vUserXML, @pFigureXML, @vResultXML OUTPUT;
            
            INSERT INTO #vResult (
                wADAccount,
                wFunction,
                wCount
            )
            SELECT  wADAccount  = T.tmp.value('@wADAccount',    'VARCHAR(40)') ,
                    wFunction   = T.tmp.value('@wFunction',     'NVARCHAR(100)'), 
                    wCount      = T.tmp.value('@wCount',        'INT')
            FROM @vResultXML.nodes('DataSet/Record') T(tmp)
        END

        SELECT wFunction, wCount FROM #vResult WHERE wADAccount = @pADAccount;

        IF OBJECT_ID('temp..#vResult') IS NOT NULL
            DROP TABLE #vResult;
        --------------------------------------------------------------------------------------

        -- 2019-05-09：SQL沒有問題，只是OP#28719加佐一個多ADAccount的sp，改用同一個sp
        --------------------------------------------------------------------------------------
        /*
        DECLARE @vFigure TABLE ( wFunction NVARCHAR(100));

        IF @pFigureXML IS NOT NULL 
        BEGIN
            INSERT INTO @vFigure ( wFunction)
            SELECT DISTINCT tmp.wFunction FROM (
                SELECT wFunction = T.tmp.value('@wFunction', 'NVARCHAR(100)')
                FROM @pFigureXML.nodes('/DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wFunction, '') IS NOT NULL;
        END

        IF NULLIF(@pErrMsg, '') IS NULL AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF NULLIF(@pErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.mUsr WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI) -- 區分大小寫
            SET @pErrMsg = N'adAccount doesn''t exist.'

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;
        
        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            -- 需求/投訴
            IF EXISTS (SELECT 1 FROM @vFigure WHERE wFunction IN ('COMPLAINT', 'REQUEST'))
            BEGIN
                -- 戶口跟進人
                -------------------------------------------------------------------------------
                CREATE TABLE #vTeam (RowID BIGINT PRIMARY KEY);
                CREATE TABLE #vAgentFollowUsr( wTeamRid BIGINT, wUsrRid BIGINT, PRIMARY KEY(wTeamRid, wUsrRid) );
            
                -- 如果wRole=MEMBER，只可以查看自己跟進戶口的情況
                -- 如果wRole<>MEMBER，可以查看組的所有成員跟進戶口的情況
                -- 此處tTeam用來判斷是否可以查看整個組的情況，如果沒有組，那只能查看自己的跟進情況
                INSERT INTO #vTeam( RowID )
                SELECT tm.wTeamRID
                FROM dbo.eTeamMembers tm
                INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
                WHERE tm.wStatus = 'A'
                    AND tm.wYearMth = ''
                    AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')
                    AND mu.wStatus <> 'DELETED'
                    AND mu.wADAccount = @pADAccount
                GROUP BY tm.wTeamRID;

                INSERT INTO #vAgentFollowUsr( wTeamRid, wUsrRid )
                SELECT tm.wTeamRID, tm.wUsrRID
                FROM dbo.eTeamMembers tm
                INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
                LEFT JOIN  #vTeam t ON t.RowID = tm.wTeamRID
                WHERE tm.wStatus = 'A'
                    AND tm.wYearMth = ''
                    AND mu.wStatus <> 'DELETED'
                    AND (mu.wADAccount = @pADAccount OR t.RowID IS NOT NULL) -- 如果ADAccount只是普通員工，t.RowID IS NULL
                GROUP BY tm.wTeamRID, tm.wUsrRID;
                ---------------------------------------------------------------------------------
            
                -- 員工跟進戶口
                -------------------------------------------------------------------------------
                CREATE TABLE #vFollowAgent (wAgentCodeIn VARCHAR(14) PRIMARY KEY );

                INSERT INTO #vFollowAgent(wAgentCodeIn)
                SELECT af.wAgentCodeIn
                FROM dbo.mAgentFollow af
                INNER JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
                INNER JOIN dbo.mDepartment md ON md.RowID = af.wDeptRid AND md.wActive = 'A'
                INNER JOIN #vAgentFollowUsr mu ON mu.wTeamRid = af.wTeamRid AND mu.wUsrRid = afd.wUsrRid
                WHERE af.wStatus = 'A' AND af.wYearMth = ''
                    AND afd.wStatus = 'A' AND afd.wYearMth = ''
                GROUP BY af.wAgentCodeIn;
                -------------------------------------------------------------------------------

                -- 投訴/需求
                CREATE TABLE #vRequestResult (
                    wAgentCodeIn          VARCHAR(14),
                    RowID                 BIGINT,
                    wType                 VARCHAR(30),
                    wActionLogRid         BIGINT
                );

                -- 投訴/需求
                CREATE TABLE #vResult ( RowID BIGINT PRIMARY KEY, wNewActionLogRid BIGINT, wOldActionLogRid BIGINT);

                -- 已讀訊息
                CREATE TABLE #vReadActionLogResult(RowID BIGINT PRIMARY KEY, wLatestActionLogRid BIGINT, wLatestDt DATETIME2(7));

                -- 需求
                -----------------------------------------------------------------------
                IF EXISTS (SELECT 1 FROM @vFigure WHERE wFunction = 'REQUEST')
                BEGIN
                    -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wActionLogRid
                    )
                    SELECT wAgentCodeIn = '', 
                           RowID = NULL,
                           wType = 'REQUEST',
                           wActionLogRid = NULL;

                    -- 未讀信息
                    ---------------------------------------------------------------
                    DELETE FROM #vResult;
                    DELETE FROM #vReadActionLogResult;

                    -- 跟進戶口相關的意見記錄
                    INSERT INTO #vResult( RowID ) -- eAdvice.RowID
                    SELECT a.RowID
	                FROM CRM.dbo.eAdvice a
	                INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn
	                WHERE a.wStatus = 'A';
            
                    -- 最近瀏覽歷史
                    INSERT INTO #vReadActionLogResult (
                        RowID,
                        wLatestActionLogRid,
                        wLatestDt
                    )
                    SELECT  r_log.wTableRid,    -- eAdvice.RowID
                            r_log.wLatestLogRid,
                            r_log.wLatestDt
                    FROM CRM.dbo.eUserReadLog r_log
                    INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
                    WHERE r_log.wTable = 'eAdvice'
                        AND r_log.wADAccount = @pADAccount;

                    UPDATE r
                    Set wNewActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽后最後一次修改
                                            FROM CRM.dbo.eAdviceActionLog a_log 
                                            LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                            WHERE a_log.wRecStatus = 'A'
                                                AND a_log.wAdviceRid = r.RowID
                                                AND (r_log.RowID IS NULL OR a_log.RowID >= r_log.wLatestActionLogRid)),
                        wOldActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽前最後一次修改
                                            FROM CRM.dbo.eAdviceActionLog a_log 
                                            LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                            WHERE a_log.wRecStatus = 'A'
                                                AND a_log.wAdviceRid = r.RowID
                                                AND (r_log.RowID IS NOT NULL AND a_log.RowID <= r_log.wLatestActionLogRid))
                    FROM #vResult r;
            
                    -- 沒有寫到ActionLog的記錄不顯示
                    DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wActionLogRid
                    )
                    SELECT a.wAgentCodeIn,
		                   a.RowID,
                           wType = 'REQUEST',
                           r.wNewActionLogRid
	               FROM CRM.dbo.eAdvice a
	               INNER JOIN #vResult r ON r.RowID = a.RowID
                   WHERE (@pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND a.wUpdDt >= @pStartDt) );
               END
               -----------------------------------------------------------------------

               -- 投訴
               -----------------------------------------------------------------------
               IF EXISTS (SELECT 1 FROM @vFigure WHERE wFunction = 'COMPLAINT')
               BEGIN
                    -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wActionLogRid
                    )
                    SELECT wAgentCodeIn = '',
                           RowID = NULL,
                           wType = 'COMPLAINT',
                           wActionLogRid = NULL;

                    -- 未讀信息
                    ---------------------------------------------------------------
                    DELETE FROM #vResult;
                    DELETE FROM #vReadActionLogResult;

                    -- 跟進戶口相關的投訴記錄
                    INSERT INTO #vResult( RowID ) -- eComplaint.RowID
                    SELECT c.RowID
	                FROM CRM.dbo.eComplaint c
	                INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn
	                WHERE c.wStatus = 'A';
            
                    -- 最近瀏覽歷史
                    INSERT INTO #vReadActionLogResult (
                        RowID,
                        wLatestActionLogRid,
                        wLatestDt
                    )
                    SELECT  r_log.wTableRid,    -- eComplaint.RowID
                            r_log.wLatestLogRid,
                            r_log.wLatestDt
                    FROM CRM.dbo.eUserReadLog r_log
                    INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
                    WHERE r_log.wTable = 'eComplaint'
                        AND r_log.wADAccount = @pADAccount;

                    UPDATE r
                    Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽后最後一次修改
                                            FROM CRM.dbo.eComplaintActionLog c_log 
                                            LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                            WHERE c_log.wRecStatus = 'A'
                                                AND c_log.wComplaintRid = r.RowID
                                                AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                        wOldActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽前最後一次修改
                                            FROM CRM.dbo.eComplaintActionLog c_log 
                                            LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                            WHERE c_log.wRecStatus = 'A'
                                                AND c_log.wComplaintRid = r.RowID
                                                AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
                    FROM #vResult r;
            
                    -- 沒有寫到ActionLog的記錄不顯示
                    DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wActionLogRid
                    )
                    SELECT c.wAgentCodeIn,
                           c.RowID,
                           wType = 'COMPLAINT',
                           r.wNewActionLogRid
                    FROM CRM.dbo.eComplaint c 
                    INNER JOIN #vResult r ON r.RowID = c.RowID
                    WHERE ( @pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.wUpdDt >= @pStartDt) );
                END

               -----------------------------------------------------------------------
               INSERT INTO @vResult (
                    wFunction,
                    wCount
               )
               SELECT wFunction = wType,
                       wCount = COUNT(RowID) 
               FROM #vRequestResult
               GROUP BY wType;
            END
        END

        SELECT * FROM @vResult;

        IF OBJECT_ID('tempdb..#vTeam') IS NOT NULL
            DROP TABLE #vTeam;

        IF OBJECT_ID('tempdb..#vAgentFollowUsr') IS NOT NULL
            DROP TABLE #vAgentFollowUsr;

        IF OBJECT_ID('tempdb..#vFollowAgent') IS NOT NULL
            DROP TABLE #vFollowAgent;

        IF OBJECT_ID('tempdb..#vRequestResult') IS NOT NULL
            DROP TABLE #vRequestResult;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

        IF OBJECT_ID('tempdb..#vReadActionLogResult') IS NOT NULL
            DROP TABLE #vReadActionLogResult;
        --------------------------------------------------------------------------------------
        */
    END
GO
