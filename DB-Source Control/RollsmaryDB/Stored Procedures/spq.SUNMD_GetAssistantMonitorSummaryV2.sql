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
        -- 直接或者間接跟進的戶口
        CREATE TABLE #tmpFollowAgent (wADAccount VARCHAR(40), wAgentCodeIn VARCHAR(14), PRIMARY KEY (wADAccount, wAgentCodeIn));

        -- 不包含已讀
        DECLARE @pIncludeReaded CHAR(1) = 'N';
        -- 新記錄開始計算時間
        DECLARE @pStartDt DATETIME2(7) = '2019-04-26';

        -----------------------------------
        CREATE TABLE #tmpUser (wADAccount VARCHAR(40) NOT NULL, wUserRID BIGINT NOT NULL, wIsGlobalManager CHAR(1) NOT NULL, PRIMARY KEY(wADAccount, wUserRID));

        INSERT INTO #tmpUser ( wADAccount, wUserRID, wIsGlobalManager )
        SELECT DISTINCT tmp.wADAccount, mu.RowID, wIsGlobalManager = IIF(gm.RowID IS NOT NULL, 'Y', 'N')
        FROM (
            SELECT wADAccount = T.tmp.value('@wADAccount',  'VARCHAR(40)')
            FROM @pUserXML.nodes('/DataSet/Record') T(tmp)
        ) tmp 
        INNER JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.wADAccount = tmp.wADAccount
        LEFT JOIN SUNERP.dbo.HierarchyGlobalManager gm WITH(NOLOCK) ON gm.UserRID = mu.RowID AND gm.RecStatus = 'A'
        WHERE tmp.wADAccount IS NOT NULL AND tmp.wADAccount <> '';

        -----------------------------------
        CREATE TABLE #tmpFigure (wFunction NVARCHAR(100) PRIMARY KEY);

        INSERT INTO #tmpFigure ( wFunction )
        SELECT tmp.wFunction FROM (
            SELECT wFunction = T.tmp.value('@wFunction', 'NVARCHAR(100)')
            FROM @pFigureXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wFunction IS NOT NULL AND tmp.wFunction <> '' 
        GROUP BY tmp.wFunction;

        -- 需求/投訴
        IF EXISTS (SELECT 1 FROM #tmpUser) AND EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction IN ('COMPLAINT', 'ADVICE', 'REQUEST', 'ROOM', 'APPROVAL'))
        BEGIN
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction <> 'APPROVAL')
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
            END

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
                SELECT DISTINCT ISNULL(va.wADAccount, vu.wADAccount), a.RowID
                FROM CRM.dbo.eAdvice a
                CROSS JOIN #tmpFigure f
                LEFT JOIN #tmpFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn -- 戶口跟進人 - 本人 & 上級
                LEFT JOIN #tmpUser vu ON vu.wUserRID = a.wFollowBy OR vu.wIsGlobalManager = 'Y' -- 記錄相關跟進人員、公司管理層
                WHERE a.wStatus = 'A'
                    AND ( ( a.wType = '01' AND f.wFunction = 'ADVICE' )
                       OR ( a.wType = '02' AND f.wFunction = 'REQUEST' )
                    )
                    AND ( va.wADAccount IS NOT NULL
                       OR vu.wADAccount IS NOT NULL
                    );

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
                -- 投訴場面主管
                CREATE TABLE #tmpComplaintCompany ( wADAccount VARCHAR(40), wCompNo INT, PRIMARY KEY(wADAccount, wCompNo));

                INSERT INTO #tmpComplaintCompany ( wADAccount, wCompNo )
                SELECT vu.wADAccount, gtc.CompNo
                FROM SUNERP.dbo.HierarchyGroupTeamCompany gtc WITH(NOLOCK)
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = gtc.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                INNER JOIN #tmpUser vu ON vu.wUserRID = gtm.UserRID
                WHERE gtc.RecStatus = 'A'
                    AND gtm.RecStatus = 'A'
                    AND gt.RecStatus = 'A'
                    AND g.RecStatus = 'A'
                GROUP BY vu.wADAccount, gtc.CompNo;

                -- 投訴人員層級（上級要睇到下級被投訴人員的情況）
                CREATE TABLE #tmpComplaintMemberHierarchyMapping ( wADAccount VARCHAR(40), wComplaintUserRID BIGINT, PRIMARY KEY(wADAccount, wComplaintUserRID));

                INSERT INTO #tmpComplaintMemberHierarchyMapping ( wADAccount, wComplaintUserRID )
                SELECT  vu.wADAccount, gtm.UserRID
                FROM SUNERP.dbo.HierarchyGroupTeamMember gtm_lvl WITH(NOLOCK) -- 上層員工
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK) ON gtl.UpLvlTeamRID = gtm_lvl.TeamRID -- 下層組別
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = gtl.TeamRID -- 下層組別員工
                INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                INNER JOIN #tmpUser vu ON vu.wUserRID = gtm_lvl.UserRID
                WHERE gtm_lvl.RecStatus = 'A'
                    AND gtl.RecStatus = 'A'
                    AND gtm.RecStatus = 'A'
                    AND gt.RecStatus = 'A'
                    AND g.RecStatus = 'A'
                    AND (gtm_lvl.UserRID = gtm.UserRID OR gtl.TeamRID <> gtl.UpLvlTeamRID) -- 本人 & 下級
                GROUP BY vu.wADAccount, gtm.UserRID;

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
                ;WITH cteResult AS (
                    SELECT cfu.wADAccount, c.RowID
                    FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                    INNER JOIN CRM.dbo.eComplaintFollow cf WITH(NOLOCK) ON cf.wComplaintRid = c.RowID AND cf.wStatus = 'A' AND c.wStatus = 'A'
                    INNER JOIN #tmpUser cfu ON cfu.wUserRID = cf.wFollowBy -- 記錄相關跟進人員
                    UNION
                    SELECT va.wADAccount, c.RowID
                    FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                    INNER JOIN #tmpFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A' -- 戶口跟進人 - 本人 & 上級
                    UNION
                    SELECT vu.wADAccount, c.RowID
                    FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                    INNER JOIN #tmpUser vu ON (vu.wUserRID = c.wComplainBy OR vu.wIsGlobalManager = 'Y') AND c.wStatus = 'A' -- 被投訴人員、公司管理層
                    UNION
                    SELECT cc.wADAccount, c.RowID
                    FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                    INNER JOIN #tmpComplaintCompany cc ON cc.wCompNo = c.wComplainCompNo AND c.wType = 'CASINO' AND c.wStatus = 'A' -- 場面主管
                    UNION
                    SELECT cm.wADAccount, c.RowID
                    FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                    INNER JOIN #tmpComplaintMemberHierarchyMapping cm ON cm.wComplaintUserRID = c.wComplainBy AND c.wStatus = 'A' -- 被投訴人員 - 上級
                )

                INSERT INTO #tmpResult( wADAccount, RowID ) -- eComplaint.RowID
                SELECT wADAccount, RowID FROM cteResult GROUP BY wADAccount, RowID;
                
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
            IF EXISTS (SELECT 1 FROM #tmpFigure WHERE wFunction = 'APPROVAL')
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
                WHERE f.wFunction IN ('APPROVAL');

                -- 未讀信息
                ---------------------------------------------------------------
                DELETE FROM #tmpResult;
                DELETE FROM #tmpReadActionLogResult;
                DECLARE @sPermittedUser TABLE(wADAccount VARCHAR(40), ApproverType VARCHAR(20))
                INSERT INTO 
                    @sPermittedUser
                SELECT 
                    wADAccount, a.ApproverType
                FROM 
                    SUNERP.dbo.Approver a
                INNER JOIN mUsr mu
                ON a.UserID = mu.RowID
                WHERE 
                    GroupType = 'CREDITAPPLICATION' 
                AND 
                    RecStatus = 'A'
                AND 
                    mu.wStatus <> 'DELETED'
                AND 
                    NULLIF(mu.wADAccount, '') IS NOT NULL

                -- 跟進戶口相關的Credit Application記錄
                INSERT INTO #tmpResult( wADAccount, RowID ) -- eComplaint.RowID
                SELECT va.wADAccount, c.RowID
                FROM SUNERP.dbo.CreditApplication c
                INNER JOIN 
					#tmpUser va 
				ON 
					va.wUserRID = c.CreatedBy
				WHERE
					RecStatus = 'W'
				UNION
                SELECT reviewer.wADAccount, c.RowID
                FROM 
                    (SELECT RowID FROM SUNERP.dbo.CreditApplication WHERE RecStatus = 'W') c
                CROSS APPLY 
					@sPermittedUser reviewer 
				WHERE
					reviewer.ApproverType = 'REVIEWER'
                UNION
                SELECT nonReviewer.wADAccount, c.RowID
                FROM 
                    (SELECT RowID FROM SUNERP.dbo.CreditApplication WHERE RecStatus = 'P') c
                CROSS APPLY 
					@sPermittedUser nonReviewer 
				WHERE
					nonReviewer.ApproverType IN ('APPROVER', 'READONLY');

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

                --UPDATE r
                --Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- CreditApplication瀏覽后最後一次修改
                --                        FROM SUNERP.dbo.CreditApplicationActionLog c_log 
                --                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.CreditApplicationRID AND r_log.wADAccount = r.wADAccount
                --                        WHERE c_log.CreditApplicationRID = r.RowID
                --                            AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                --    wOldActionLogRid = (SELECT MAX(c_log.RowID) -- CreditApplication瀏覽前最後一次修改
                --                        FROM SUNERP.dbo.CreditApplicationActionLog c_log 
                --                        LEFT JOIN #tmpReadActionLogResult r_log ON r_log.RowID = c_log.CreditApplicationRID AND r_log.wADAccount = r.wADAccount
                --                        WHERE c_log.CreditApplicationRID = r.RowID
                --                            AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
                --FROM #tmpResult r;

                -- 沒有寫到ActionLog的記錄不顯示
                --DELETE FROM #tmpResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #tmpRequestResult (
                    wADAccount,
                    RowID,
                    wType
                )
                SELECT  r.wADAccount,
                        c.RowID,
                        wType = 'APPROVAL'
                FROM SUNERP.dbo.CreditApplication c 
                INNER JOIN #tmpResult r ON r.RowID = c.RowID
                --WHERE ( @pIncludeReaded = 'Y' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.UpdDt >= @pStartDt) );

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

        IF OBJECT_ID('tempdb..#tmpComplaintCompany') IS NOT NULL
            DROP TABLE #tmpComplaintCompany;

        IF OBJECT_ID('tempdb..#tmpComplaintMemberHierarchyMapping') IS NOT NULL
            DROP TABLE #tmpComplaintMemberHierarchyMapping;

        IF OBJECT_ID('tempdb..#tmpRequestResult') IS NOT NULL
            DROP TABLE #tmpRequestResult;

        IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
            DROP TABLE #tmpResult;

        IF OBJECT_ID('tempdb..#tmpReadActionLogResult') IS NOT NULL
            DROP TABLE #tmpReadActionLogResult;
    END
GO
