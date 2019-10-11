SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SUNMD_GetAssistantMonitorSummaryV2]
    @pUserXML       XML,
    @pFigureXML     XML,
    @pResultXML     XML OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        
        -- dbml
        -----------------------------------
        CREATE TABLE #tmpSummaryResult (
            wADAccount  VARCHAR(40), 
            wFunction   NVARCHAR(100), 
            wCount      INT NOT NULL,
            PRIMARY KEY(wADAccount, wFunction)
        );
        -----------------------------------

        -- 不包含已讀
        DECLARE @pIncludeReaded CHAR(1) = 'N';
        -- 新記錄開始計算時間
        DECLARE @pStartDt DATETIME2(7) = '2019-04-26';

        CREATE TABLE #tmpUser (wADAccount VARCHAR(40) NOT NULL, wUserRID BIGINT NOT NULL, PRIMARY KEY(wADAccount, wUserRID));
        CREATE TABLE #tmpFigure (wFunction NVARCHAR(100) PRIMARY KEY);

        INSERT INTO #tmpUser ( wADAccount, wUserRID )
        SELECT tmp.wADAccount, mu.RowID
        FROM (
            SELECT wADAccount = T.tmp.value('@wADAccount',  'VARCHAR(40)')
            FROM @pUserXML.nodes('/DataSet/Record') T(tmp)
        ) tmp 
        INNER JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.wADAccount = tmp.wADAccount
        WHERE tmp.wADAccount IS NOT NULL AND tmp.wADAccount <> '' GROUP BY tmp.wADAccount, mu.RowID;

        INSERT INTO #tmpFigure ( wFunction )
        SELECT DISTINCT tmp.wFunction FROM (
            SELECT wFunction = T.tmp.value('@wFunction', 'NVARCHAR(100)')
            FROM @pFigureXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wFunction IS NOT NULL AND tmp.wFunction <> '' GROUP BY tmp.wFunction;
        
        -- 需求/投訴
        IF EXISTS (SELECT 1 FROM #tmpUser) AND EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction IN ('COMPLAINT', 'ADVICE', 'REQUEST', 'ROOM', 'CA_STATE_UPDATE'))
        BEGIN
            -- 戶口跟進人
            -------------------------------------------------------------------------------
            -- 管理員
            CREATE TABLE #tmpTeamManager (wTeamRid BIGINT, wADAccount VARCHAR(40), PRIMARY KEY(wTeamRid, wADAccount));
            -- 跟進人
            CREATE TABLE #tmpAgentFollowUsr( wADAccount VARCHAR(40), wTeamRid BIGINT, wUsrRid BIGINT PRIMARY KEY(wADAccount, wTeamRid, wUsrRid) );

            -- 如果wRole=MEMBER，只可以查看自己跟進戶口的情況
            -- 如果wRole<>MEMBER，可以查看組的所有成員跟進戶口的情況
            -- #tmpTeamManager用來判斷是否可以查看整個組的情況，如果不是管理員，那只能查看自己的跟進情況
            INSERT INTO #tmpTeamManager( wTeamRid, wADAccount )
            SELECT tm.wTeamRID, mu.wADAccount
            FROM dbo.eTeamMembers tm
            INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            INNER JOIN #tmpUser vu ON vu.wADAccount = mu.wADAccount -- 管理員ADAccount有哪些
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')
                AND mu.wStatus <> 'DELETED'
            GROUP BY tm.wTeamRID, mu.wADAccount;
            
            INSERT INTO #tmpAgentFollowUsr( wADAccount, wTeamRid, wUsrRid ) -- ADAccount相關的員工（管理員關聯組所有員工，一般員工僅關聯自己）
            SELECT wADAccount = usr.wADAccount, -- 本人（非管理員）
                   tm.wTeamRID, 
                   tm.wUsrRID
            FROM dbo.eTeamMembers tm
            INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            INNER JOIN #tmpUser usr ON usr.wADAccount = mu.wADAccount      
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND mu.wStatus <> 'DELETED'
            GROUP BY usr.wADAccount, tm.wTeamRID, tm.wUsrRID
            UNION
            SELECT wADAccount = manager.wADAccount, -- 管理員可以查看組所有成員跟進戶口，相當于間接跟進
                   tm.wTeamRID, 
                   tm.wUsrRID
            FROM dbo.eTeamMembers tm
            INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            INNER JOIN #tmpTeamManager manager ON manager.wTeamRid = tm.wTeamRID
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND mu.wStatus <> 'DELETED'
            GROUP BY manager.wADAccount, tm.wTeamRID, tm.wUsrRID;
            -------------------------------------------------------------------------------
            
            -- 員工跟進戶口
            -------------------------------------------------------------------------------
            CREATE TABLE #tmpFollowAgent (wADAccount VARCHAR(40), wAgentCodeIn VARCHAR(14), PRIMARY KEY (wADAccount, wAgentCodeIn));

            INSERT INTO #tmpFollowAgent(wADAccount, wAgentCodeIn)
            SELECT afu.wADAccount, 
                   af.wAgentCodeIn
            FROM dbo.mAgentFollow af
            INNER JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
            INNER JOIN dbo.mDepartment md ON md.RowID = af.wDeptRid AND md.wActive = 'A'
            INNER JOIN #tmpAgentFollowUsr afu ON afu.wTeamRid = af.wTeamRid AND afu.wUsrRid = afd.wUsrRid
            WHERE af.wStatus = 'A' AND af.wYearMth = ''
                AND afd.wStatus = 'A' AND afd.wYearMth = ''
            GROUP BY afu.wADAccount, af.wAgentCodeIn;
            -------------------------------------------------------------------------------
            
            -- 投訴/需求
            CREATE TABLE #tmpRequestResult (
                wADAccount      VARCHAR(40),
                RowID           BIGINT,
                wType           VARCHAR(30),
                wActionLogRid   BIGINT
            );

            -- 投訴/需求
            CREATE TABLE #tmpResult ( 
                wADAccount       VARCHAR(40),
                RowID            BIGINT, 
                wNewActionLogRid BIGINT, 
                wOldActionLogRid BIGINT,
                PRIMARY KEY (wADAccount, RowID)
            );

            -- 已讀訊息
            CREATE TABLE #tmpReadActionLogResult(
                wADAccount          VARCHAR(40),
                RowID               BIGINT, 
                wLatestActionLogRid BIGINT, 
                wLatestDt           DATETIME2(7),
                PRIMARY KEY (wADAccount, RowID)
            );
            
            -- 意見/需求
            -----------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction IN ( 'ADVICE', 'REQUEST'))
            BEGIN
                -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  wADAccount = vu.wADAccount,
                        RowID = NULL,
                        wType = f.wFunction,
                        wActionLogRid = NULL
                FROM #tmpUser vu
                CROSS JOIN #tmpFigure f
                WHERE f.wFunction IN ( 'ADVICE', 'REQUEST');

                -- 未讀信息
                ---------------------------------------------------------------
                DELETE FROM #tmpResult;
                DELETE FROM #tmpReadActionLogResult;

                -- 跟進戶口相關的意見記錄
                INSERT INTO #tmpResult( wADAccount, RowID ) -- eAdvice.RowID
                SELECT va.wADAccount, a.RowID
	            FROM CRM.dbo.eAdvice a
	            INNER JOIN #tmpFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn
                CROSS JOIN #tmpFigure f
	            WHERE a.wStatus = 'A'
                    AND ( ( a.wType = '01' AND f.wFunction = 'ADVICE' )
                       OR ( a.wType = '02' AND f.wFunction = 'REQUEST' )
                    )
                GROUP BY va.wADAccount, a.RowID;
            
                -- 最近瀏覽歷史
                INSERT INTO #tmpReadActionLogResult (
                    wADAccount,
                    RowID,
                    wLatestActionLogRid,
                    wLatestDt
                )
                SELECT  r_log.wADAccount,
                        r_log.wTableRid,    -- eAdvice.RowID
                        r_log.wLatestLogRid,
                        r_log.wLatestDt
                FROM CRM.dbo.eUserReadLog r_log
                INNER JOIN #tmpResult r ON r.RowID = r_log.wTableRid AND r.wADAccount = r_log.wADAccount
                WHERE r_log.wTable = 'eAdvice';

                UPDATE r
                Set wNewActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽后最後一次修改
                                        FROM CRM.dbo.eAdviceActionLog a_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid AND r_log.wADAccount = r.wADAccount
                                        WHERE a_log.wRecStatus = 'A'
                                            AND a_log.wAdviceRid = r.RowID
                                            AND (r_log.RowID IS NULL OR a_log.RowID >= r_log.wLatestActionLogRid)),
                    wOldActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽前最後一次修改
                                        FROM CRM.dbo.eAdviceActionLog a_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid AND r_log.wADAccount = r.wADAccount 
                                        WHERE a_log.wRecStatus = 'A'
                                            AND a_log.wAdviceRid = r.RowID
                                            AND (r_log.RowID IS NOT NULL AND a_log.RowID <= r_log.wLatestActionLogRid))
                FROM #tmpResult r;
            
                -- 沒有寫到ActionLog的記錄不顯示
                DELETE FROM #tmpResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  r.wADAccount,
		                a.RowID,
                        wType = CASE a.wType WHEN '01' THEN 'ADVICE' WHEN '02' THEN 'REQUEST' ELSE '' END,
                        r.wNewActionLogRid
	            FROM CRM.dbo.eAdvice a
	            INNER JOIN #tmpResult r ON r.RowID = a.RowID
                WHERE (@pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND a.wUpdDt >= @pStartDt) );
            END
            -----------------------------------------------------------------------

            -- 投訴
            -----------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction = 'COMPLAINT')
            BEGIN
                -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  wADAccount = vu.wADAccount,
                        RowID = NULL,
                        wType = f.wFunction,
                        wActionLogRid = NULL
                FROM #tmpUser vu
                CROSS JOIN #tmpFigure f
                WHERE f.wFunction IN ('COMPLAINT');

                -- 未讀信息
                ---------------------------------------------------------------
                DELETE FROM #tmpResult;
                DELETE FROM #tmpReadActionLogResult;

                -- 跟進戶口相關的投訴記錄
                INSERT INTO #tmpResult( wADAccount, RowID ) -- eComplaint.RowID
                SELECT va.wADAccount, c.RowID
	            FROM CRM.dbo.eComplaint c
	            INNER JOIN #tmpFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn
	            WHERE c.wStatus = 'A'
                GROUP BY va.wADAccount, c.RowID;
            
                -- 最近瀏覽歷史
                INSERT INTO #tmpReadActionLogResult (
                    wADAccount,
                    RowID,
                    wLatestActionLogRid,
                    wLatestDt
                )
                SELECT  r_log.wADAccount,
                        r_log.wTableRid,    -- eComplaint.RowID
                        r_log.wLatestLogRid,
                        r_log.wLatestDt
                FROM CRM.dbo.eUserReadLog r_log
                INNER JOIN #tmpResult r ON r.RowID = r_log.wTableRid AND r.wADAccount = r_log.wADAccount
                WHERE r_log.wTable = 'eComplaint';

                UPDATE r
                Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽后最後一次修改
                                        FROM CRM.dbo.eComplaintActionLog c_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid AND r_log.wADAccount = r.wADAccount
                                        WHERE c_log.wRecStatus = 'A'
                                            AND c_log.wComplaintRid = r.RowID
                                            AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                    wOldActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽前最後一次修改
                                        FROM CRM.dbo.eComplaintActionLog c_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid AND r_log.wADAccount = r.wADAccount
                                        WHERE c_log.wRecStatus = 'A'
                                            AND c_log.wComplaintRid = r.RowID
                                            AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
                FROM #tmpResult r;
            
                -- 沒有寫到ActionLog的記錄不顯示
                DELETE FROM #tmpResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  r.wADAccount,
		                c.RowID,
                        wType = 'COMPLAINT',
                        r.wNewActionLogRid
                FROM CRM.dbo.eComplaint c 
                INNER JOIN #tmpResult r ON r.RowID = c.RowID
                WHERE ( @pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.wUpdDt >= @pStartDt) );
            END
            -----------------------------------------------------------------------
            
            -- 部門酒店訂房
            -----------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction = 'ROOM')
            BEGIN
                -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  wADAccount = vu.wADAccount,
                        RowID = NULL,
                        wType = f.wFunction,
                        wActionLogRid = NULL
                FROM #tmpUser vu
                CROSS JOIN #tmpFigure f
                WHERE f.wFunction IN ('ROOM');

                -- 跟進戶口相關的部門酒店訂房
                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  mu.wADAccount,
		                rep.RowID,
                        wType = 'ROOM',
                        wNewActionLogRid = 0
                FROM CRM.dbo.eDeptReqRoom req WITH(NOLOCK)
                INNER JOIN CRM.dbo.eDeptRespRoom rep WITH(NOLOCK) ON rep.wDeptReqRoomRid = req.RowID
                INNER JOIN #tmpUser mu ON mu.wUserRID = req.wApplyStaffRid
                WHERE req.wStatus = 'A'
                    AND rep.wStatus = 'A'
                    AND rep.wDeptStatus = 'CS_RC'; -- CS確認;
            END
            -----------------------------------------------------------------------

            -- Credit Application state update
            -----------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction IN ( 'CA_STATE_UPDATE'))
            BEGIN
               -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  wADAccount = vu.wADAccount,
                        RowID = NULL,
                        wType = f.wFunction,
                        wActionLogRid = NULL
                FROM #tmpUser vu
                CROSS JOIN #tmpFigure f
                WHERE f.wFunction IN ('CA_STATE_UPDATE');

                -- 未讀信息
                ---------------------------------------------------------------
                DELETE FROM #tmpResult;
                DELETE FROM #tmpReadActionLogResult;

                -- 跟進戶口相關的Credit Application記錄
                INSERT INTO #tmpResult( wADAccount, RowID ) -- eComplaint.RowID
                SELECT va.wADAccount, c.RowID
	            FROM SUNERP.dbo.CreditApplication c
	            INNER JOIN #tmpFollowAgent va ON va.wAgentCodeIn = c.AgentCodeIn
                GROUP BY va.wADAccount, c.RowID;
            
                -- 最近瀏覽歷史
                INSERT INTO #tmpReadActionLogResult (
                    wADAccount,
                    RowID,
                    wLatestActionLogRid,
                    wLatestDt
                )
                SELECT  r_log.wADAccount,
                        r_log.wTableRid,    -- eComplaint.RowID
                        r_log.wLatestLogRid,
                        r_log.wLatestDt
                FROM CRM.dbo.eUserReadLog r_log
                INNER JOIN #tmpResult r ON r.RowID = r_log.wTableRid AND r.wADAccount = r_log.wADAccount
                WHERE r_log.wTable = 'CreditApplication';

                UPDATE r
                Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- CreditApplication瀏覽后最後一次修改
                                        FROM SUNERP.dbo.CreditApplicationActionLog c_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.CreditApplicationRID AND r_log.wADAccount = r.wADAccount
                                        WHERE c_log.CreditApplicationRID = r.RowID
                                            AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                    wOldActionLogRid = (SELECT MAX(c_log.RowID) -- CreditApplication瀏覽前最後一次修改
                                        FROM SUNERP.dbo.CreditApplicationActionLog c_log 
                                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.CreditApplicationRID AND r_log.wADAccount = r.wADAccount
                                        WHERE c_log.CreditApplicationRID = r.RowID
                                            AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
                FROM #tmpResult r;
            
                -- 沒有寫到ActionLog的記錄不顯示
                DELETE FROM #tmpResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType,
                    wActionLogRid
                )
                SELECT  r.wADAccount,
		                c.RowID,
                        wType = 'CA_STATE_UPDATE',
                        r.wNewActionLogRid
                FROM SUNERP.dbo.CreditApplication c 
                INNER JOIN #tmpResult r ON r.RowID = c.RowID
                WHERE ( @pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.UpdDt >= @pStartDt) );
            END
            -----------------------------------------------------------------------

            INSERT INTO #tmpSummaryResult (
                wADAccount,
                wFunction,
                wCount
            )
            SELECT  wADAccount,
                    wFunction = wType,
                    wCount = COUNT(RowID) 
            FROM #tmpRequestResult
            GROUP BY wADAccount, wType;
        END
        
        SET @pResultXML = (SELECT wADAccount, wFunction, wCount FROM #tmpSummaryResult FOR XML RAW('Record'), ROOT('DataSet'));

        IF OBJECT_ID('tempdb..#tmpSummaryResult') IS NOT NULL
            DROP TABLE #tmpSummaryResult;

        IF OBJECT_ID('tempdb..#tmpUser') IS NOT NULL
            DROP TABLE #tmpUser;

        IF OBJECT_ID('tempdb..#tmpFigure') IS NOT NULL
            DROP TABLE #tmpFigure;

        IF OBJECT_ID('tempdb..#tmpTeamManager') IS NOT NULL
            DROP TABLE #tmpTeamManager;

        IF OBJECT_ID('tempdb..#tmpAgentFollowUsr') IS NOT NULL
            DROP TABLE #tmpAgentFollowUsr;

        IF OBJECT_ID('tempdb..#tmpFollowAgent') IS NOT NULL
            DROP TABLE #tmpFollowAgent;

        IF OBJECT_ID('tempdb..#tmpRequestResult') IS NOT NULL
            DROP TABLE #tmpRequestResult;

        IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
            DROP TABLE #tmpResult;

        IF OBJECT_ID('tempdb..#tmpReadActionLogResult') IS NOT NULL
            DROP TABLE #tmpReadActionLogResult;
    END
GO
