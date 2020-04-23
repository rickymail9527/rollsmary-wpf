SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNMD_GetComplaintRequestListV3]
    @pXML       XML,
    @pPageSize  INT,
    @pPageNum   INT,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------
        --DECLARE @vResult TABLE ( wValue XML );
        --SELECT * FROM @vResult;
        -----------------------------------

        -- 新記錄開始計算時間
        DECLARE @pStartDt DATETIME2(7) = '2019-04-26';

        DECLARE @pUserRID   BIGINT,
                @pADAccount VARCHAR(40),
                @pType      VARCHAR(30),
                @pKeyword   NVARCHAR(100), -- 搜索關鍵字
                @pStatus    VARCHAR(100);

        SELECT  @pADAccount = T.tmp.value('@pADAccount',    'VARCHAR(40)'),
                @pType      = T.tmp.value('@pType',         'VARCHAR(30)'),
                @pKeyword   = T.tmp.value('@pKeyword',      'NVARCHAR(100)'),
                @pStatus    = T.tmp.value('@pStatus',       'VARCHAR(100)')
        FROM @pXML.nodes('Filter') T(tmp);

        SET @pErrCode   = 0;
        SET @pErrMsg    = '';
        SET @pADAccount = NULLIF(@pADAccount, ''); -- dbo.mUser.wADAccount 區分大小寫
        SET @pType      = NULLIF(@pType, ''); -- NEWEST/COMPLAINT/ADVICE/REQUEST
        SET @pKeyword   = IIF(@pType = 'NEWEST' OR NULLIF(@pKeyword, '') IS NULL, NULL, '%' + @pKeyword + '%'); -- 如果type = 'NEWEST'，忽略keyword
        SET @pStatus    = IIF(@pType = 'NEWEST', NULL, NULLIF(@pStatus, '')); -- 如果type='NEWEST'，忽略status
        SET @pPageSize  = IIF(@pType = 'NEWEST', (POWER(CAST(2 AS BIGINT), 31) - 1), ISNULL(@pPageSize, 0)); -- 如果type='NEWEST', pageSize = MAX(int)
        SET @pPageNum   = IIF(@pType = 'NEWEST', 1, ISNULL(@pPageNum, 0)); -- 如果type='NEWEST', pageNum=1，不用分頁
        SET @pUserRID = ( SELECT TOP(1) RowID FROM dbo.mUsr WITH(NOLOCK) WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI ); -- 員工dbo.mUser.RowID
        
        -- 類型
        DECLARE @vFilterType TABLE ( wCode VARCHAR(30) PRIMARY KEY, wSeqNo INT ); 
        INSERT INTO @vFilterType (wCode, wSeqNo) VALUES ('NEWEST', 1), ('COMPLAINT', 2), ('ADVICE', 3), ('REQUEST', 4); -- 最新/投訴/意見/需求

        -- 篩選狀態
        DECLARE @vFilterStatus TABLE ( wCode VARCHAR(30) PRIMARY KEY );
        -- 投訴/意見/需求狀態
        DECLARE @vOrgStatus TABLE ( wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50) );

        -- 篩選狀態
        IF @pStatus IS NOT NULL
        BEGIN
            DECLARE @vStatusXML XML;

            SET @vStatusXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pStatus, ',', '</Record><Record>') + '</Record></DataSet>')

            INSERT INTO @vFilterStatus( wCode )
            SELECT tmp.wCode FROM (
                SELECT wCode = T.tmp.value('.', 'VARCHAR(10)') 
                FROM @vStatusXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wCode, '') IS NOT NULL GROUP BY tmp.wCode;
        END

        -- 投訴狀態
        IF @pType = 'COMPLAINT'
        BEGIN
            INSERT INTO @vOrgStatus ( wCode, wTitle )
            SELECT wCode, wTitle 
            FROM CRM.dbo.mLookUp WITH(NOLOCK) 
            WHERE wType = 'OTHER_COMPLAINT' 
                AND wLangCd = 'zh-TW';
        END

        -- 意見/需求狀態
        IF @pType = 'ADVICE' OR @pType = 'REQUEST'
        BEGIN
            INSERT INTO @vOrgStatus ( wCode, wTitle )
            SELECT wCode, wTitle 
            FROM CRM.dbo.mLookUp WITH(NOLOCK) 
            WHERE wType = 'ADVICE_STATUS' 
                AND wLangCd = 'zh-TW';
        END

        -- checking
        --------------------------------------------------------------------------------------------
        IF @pErrMsg = '' AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF @pErrMsg = '' AND (@pUserRID IS NULL OR @pUserRID <= 0)
            SET @pErrMsg = N'adAccount doesn''t exist.'
            
        IF @pErrMsg = '' AND NOT EXISTS (SELECT 1 FROM @vFilterType WHERE wCode = @pType) 
            SET @pErrMsg = CONCAT(N'type should be in (', STUFF((SELECT ',' + '"' + wCode + '"' FROM @vFilterType ORDER BY wSeqNo FOR XML PATH('')), 1, 1, ''), ').');

        IF @pErrMsg = '' AND EXISTS (SELECT 1 FROM @vFilterStatus fs LEFT JOIN @vOrgStatus os ON os.wCode = fs.wCode WHERE os.wCode IS NULL)
            SET @pErrMsg = CONCAT(@pType, '''s ', N'status should be in (', STUFF((SELECT ',' + '"' + wCode + '"' FROM @vOrgStatus FOR XML PATH('')), 1, 1, ''), ').');

        IF @pErrMsg = '' AND @pPageSize <= 0
            SET @pErrMsg = N'pageSize is invalid.';

        IF @pErrMsg = '' AND @pPageNum <= 0
            SET @pErrMsg = N'pageNum is invalid.';

        IF @pErrMsg <> ''
            SET @pErrCode = 50001;
        --------------------------------------------------------------------------------------------

        IF @pErrMsg = ''
        BEGIN
            -- ADAccount喺公司管理層，可以查看所有記錄
            --------------------------------------------------------------------------------
            DECLARE @sIsGlobalManager CHAR(1);

            SELECT TOP(1) @sIsGlobalManager = 'Y'
            FROM SUNERP.dbo.HierarchyGlobalManager gm WITH(NOLOCK)
            WHERE gm.RecStatus = 'A'
                AND gm.UserRID = @pUserRID;

            SET @sIsGlobalManager = ISNULL(@sIsGlobalManager, 'N');
            --------------------------------------------------------------------------------

            -- 如果唔喺公司管理層，查看自己跟進戶口或下級員工記錄
            -------------------------------------------------------------------------------
            CREATE TABLE #vTeam (RowID BIGINT PRIMARY KEY);
            CREATE TABLE #vAgentFollowUsr( wTeamRid BIGINT, wUsrRid BIGINT, PRIMARY KEY(wTeamRid, wUsrRid) );
            CREATE TABLE #vFollowAgent (wAgentCodeIn VARCHAR(14) PRIMARY KEY );

            -- 如果wRole=MEMBER，只可以查看自己跟進戶口的情況
            -- 如果wRole<>MEMBER，可以查看組的所有成員跟進戶口的情況
            -- 此處Team用來判斷是否可以查看整個組的情況，如果沒有組，那只能查看自己的跟進情況
            IF @sIsGlobalManager <> 'Y' 
            BEGIN
                -- ADAccount是哪些組的管理層
                INSERT INTO #vTeam( RowID )
                SELECT tm.wTeamRID
                FROM dbo.eTeamMembers tm WITH(NOLOCK)
                WHERE tm.wStatus = 'A'
                    AND tm.wYearMth = ''
                    AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')
                    AND tm.wUsrRID = @pUserRID
                GROUP BY tm.wTeamRID;

                -- ADAccount可以看到那些跟進員工的情況
                INSERT INTO #vAgentFollowUsr( wTeamRid, wUsrRid )
                SELECT tm.wTeamRID, tm.wUsrRID
                FROM dbo.eTeamMembers tm WITH(NOLOCK)
                LEFT JOIN  #vTeam t ON t.RowID = tm.wTeamRID
                WHERE tm.wStatus = 'A'
                    AND tm.wYearMth = ''
                    AND (tm.wUsrRID = @pUserRID OR t.RowID IS NOT NULL) -- 如果ADAccount只是普通員工，t.RowID IS NULL
                GROUP BY tm.wTeamRID, tm.wUsrRID;

                -- 員工當前跟進的戶口
                INSERT INTO #vFollowAgent(wAgentCodeIn)
                SELECT af.wAgentCodeIn
                FROM dbo.mAgentFollow af WITH(NOLOCK)
                INNER JOIN dbo.mAgentFollowDtl afd WITH(NOLOCK) ON afd.wAgentFollowRid = af.RowID
                INNER JOIN dbo.mDepartment md WITH(NOLOCK) ON md.RowID = af.wDeptRid AND md.wActive = 'A'
                INNER JOIN #vAgentFollowUsr mu ON mu.wTeamRid = af.wTeamRid AND mu.wUsrRid = afd.wUsrRid
                WHERE af.wStatus = 'A' AND af.wYearMth = ''
                    AND afd.wStatus = 'A' AND afd.wYearMth = ''
                GROUP BY af.wAgentCodeIn;
            END
            -------------------------------------------------------------------------------

            -- 投訴場面主管
            -------------------------------------------------------------------------------
            CREATE TABLE #vComplaintCompany ( wCompNo INT PRIMARY KEY );

            IF @sIsGlobalManager <> 'Y' AND @pType = 'COMPLAINT'
            BEGIN
                INSERT INTO #vComplaintCompany ( wCompNo )
                SELECT gtc.CompNo
                FROM SUNERP.dbo.HierarchyGroupTeamCompany gtc WITH(NOLOCK)
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = gtc.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                WHERE gtc.RecStatus = 'A'
                    AND gtm.RecStatus = 'A'
                    AND gt.RecStatus = 'A'
                    AND g.RecStatus = 'A'
                    AND gtm.UserRID = @pUserRID
                GROUP BY gtc.CompNo;
            END
            -------------------------------------------------------------------------------

            -- 投訴人員層級（上級要睇到下級被投訴人員的情況）
            -------------------------------------------------------------------------------
            CREATE TABLE #vComplaintMemberHierarchyMapping (
                wUserRID            BIGINT,
                wComplaintUserRID   BIGINT,
                PRIMARY KEY (wUserRID, wComplaintUserRID)
            );

            IF @sIsGlobalManager <> 'Y'  AND @pType = 'COMPLAINT'
            BEGIN
                INSERT INTO #vComplaintMemberHierarchyMapping ( wUserRID, wComplaintUserRID )
                SELECT  gtm_lvl.UserRID, gtm.UserRID
                FROM SUNERP.dbo.HierarchyGroupTeamMember gtm_lvl WITH(NOLOCK) -- 上層員工
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK) ON gtl.UpLvlTeamRID = gtm_lvl.TeamRID -- 下層組別
                INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = gtl.TeamRID -- 下層組別員工
                INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                WHERE gtm_lvl.RecStatus = 'A'
                    AND gtl.RecStatus = 'A'
                    AND gtm.RecStatus = 'A'
                    AND gt.RecStatus = 'A'
                    AND g.RecStatus = 'A'
                    AND (gtm_lvl.UserRID = gtm.UserRID OR gtl.TeamRID <> gtl.UpLvlTeamRID) -- 本人 & 下級
                    AND gtm_lvl.UserRID = @pUserRID
                GROUP BY gtm_lvl.UserRID, gtm.UserRID;
            END
            -------------------------------------------------------------------------------

            -- 投訴/建議/需求
            CREATE TABLE #vComplaintRequestResult (
                wAgentCodeIn        VARCHAR(14),
                RowID               BIGINT,
                wLogRid             BIGINT,
                wType               VARCHAR(30),
                wRefNo              VARCHAR(30),
                wTitle              NVARCHAR(4000),
                wRemark             NVARCHAR(4000),
                wNewStatus          NVARCHAR(30),
                wOldStatus          NVARCHAR(30),
                wCrtDt              VARCHAR(30),
                wUpdDt              VARCHAR(30),
                wUpdUsrId           VARCHAR(30),
                wUpdUsrCName        NVARCHAR(50),
                wIsNew              CHAR(1)
            );

            -- 投訴/建議/需求數量統計
            CREATE TABLE #vComplaintRequestSummaryResult (
                wType       VARCHAR(30),
                wStatus     VARCHAR(30),
                wRecCount   INT
            );

            -- 投訴/建議/需求
            CREATE TABLE #vResult ( 
                RowID               BIGINT PRIMARY KEY, 
                wNewActionLogRid    BIGINT, 
                wOldActionLogRid    BIGINT
            );

            -- 已讀訊息
            CREATE TABLE #vReadActionLogResult(
                RowID               BIGINT PRIMARY KEY, 
                wLatestActionLogRid BIGINT, 
                wLatestDt           DATETIME2(7)
            );

            -- 意見/需求
            -------------------------------------------------------------------------------
            DELETE FROM #vResult;
            DELETE FROM #vReadActionLogResult;

            IF @pType = 'NEWEST' OR @pType = 'ADVICE' OR @pType = 'REQUEST'
            BEGIN
                INSERT INTO #vResult( RowID ) -- eAdvice.RowID
                SELECT a.RowID
                FROM CRM.dbo.eAdvice a WITH(NOLOCK)
                LEFT JOIN #vFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn
                WHERE a.wStatus = 'A'
                    AND ( @pType = 'NEWEST' -- 意見 & 需求
                       OR @pType = 'ADVICE' AND a.wType = '01' -- 意見
                       OR @pType = 'REQUEST' AND a.wType = '02' -- 需求
                    )
                    AND ( @sIsGlobalManager = 'Y'       -- 公司管理層
                       OR va.wAgentCodeIn IS NOT NULL   -- 戶口跟進人 - 本人 & 上級
                       OR a.wFollowBy = @pUserRID      -- 記錄相關跟進人員
                    )
                GROUP BY a.RowID;
                
                -- 最近瀏覽歷史
                INSERT INTO #vReadActionLogResult (
                    RowID,
                    wLatestActionLogRid,
                    wLatestDt
                )
                SELECT  r_log.wTableRid,    -- eAdvice.RowID
                        r_log.wLatestLogRid,
                        r_log.wLatestDt
                FROM CRM.dbo.eUserReadLog r_log WITH(NOLOCK)
                INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
                WHERE r_log.wTable = 'eAdvice'
                    AND r_log.wADAccount = @pADAccount;

                -- 最后一次修改、最近一次瀏覽
                UPDATE r
                Set wNewActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽后最後一次修改
                                        FROM CRM.dbo.eAdviceActionLog a_log WITH(NOLOCK)
                                        LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                        WHERE a_log.wRecStatus = 'A'
                                            AND a_log.wAdviceRid = r.RowID
                                            AND (r_log.RowID IS NULL OR a_log.RowID >= r_log.wLatestActionLogRid)),
                    wOldActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽前最後一次修改
                                        FROM CRM.dbo.eAdviceActionLog a_log WITH(NOLOCK)
                                        LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                        WHERE a_log.wRecStatus = 'A'
                                            AND a_log.wAdviceRid = r.RowID
                                            AND (r_log.RowID IS NOT NULL AND a_log.RowID <= r_log.wLatestActionLogRid))
                FROM #vResult r;

                -- 沒有寫到ActionLog的記錄不顯示
                DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #vComplaintRequestResult (
                    wAgentCodeIn,
                    RowID, 
                    wLogRid,
                    wType,
                    wRefNo,
                    wTitle,
                    wRemark,
                    wNewStatus,
                    wOldStatus,
                    wCrtDt,
                    wUpdDt,
                    wUpdUsrId,
                    wUpdUsrCName,
                    wIsNew
                )
                SELECT a.wAgentCodeIn,
		                a.RowID,
                        r.wNewActionLogRid,
                        wType = CASE a.wType WHEN '01' THEN 'ADVICE' WHEN '02' THEN 'REQUEST' ELSE '' END,
                        a.wRefNo,
                        wTitle = a.wAim,
                        wRemark = a.wContent,
		                wNewStatus = a.wAdviceStatus,
                        wOldStatus = ISNULL(old.wAdviceStatus, ''),
                        wCrtDt = FORMAT(a.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		                wUpdDt = FORMAT(a.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		                wUpdUsrId = mu.wUsrId,
                        wUpdUsrCName = mu.wCName,
                        wIsNew = IIF(r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND a.wUpdDt >= @pStartDt, 'Y', 'N')
                FROM #vResult r
                INNER JOIN CRM.dbo.eAdvice a WITH(NOLOCK) ON a.RowID = r.RowID
                INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = a.wAgentCodeIn
                LEFT JOIN CRM.dbo.eAdviceActionLog old WITH(NOLOCK) ON old.RowID = r.wOldActionLogRid
                LEFT JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = a.wUpdBy
                LEFT JOIN @vFilterStatus fs ON fs.wCode = a.wAdviceStatus
                WHERE ( @pType <> 'NEWEST' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND a.wUpdDt >= @pStartDt))
                    AND ( @pStatus IS NULL OR fs.wCode IS NOT NULL )
                    AND (  @pKeyword IS NULL
                        OR a.wAim LIKE @pKeyword
                        OR a.wContent LIKE @pKeyword
                        OR ma.wAgentCode_Old  LIKE @pKeyword
                        OR ma.wAgentCode_Display LIKE @pKeyword
                        OR ma.wCName LIKE @pKeyword
                        OR ma.wNickName LIKE @pKeyword
                    );

                -- 意見/需求記錄狀態數量統計
                INSERT INTO #vComplaintRequestSummaryResult (
                    wType,
                    wStatus,
                    wRecCount
                )
                SELECT  wType     = CASE a.wType WHEN '01' THEN 'Advice' WHEN '02' THEN 'Request' ELSE '' END,
                        wStatus   = a.wAdviceStatus,
                        wRecCount = COUNT(1)
                FROM #vResult r
                INNER JOIN CRM.dbo.eAdvice a WITH(NOLOCK) ON a.RowID = r.RowID
                WHERE a.wType IN ('01', '02')
                GROUP BY a.wType, a.wAdviceStatus;
            END
            -------------------------------------------------------------------------------

            -- 投訴
            -------------------------------------------------------------------------------
            DELETE FROM #vResult;
            DELETE FROM #vReadActionLogResult;

            IF @pType = 'NEWEST' OR @pType = 'COMPLAINT'
            BEGIN
                -- 跟進戶口相關的投訴記錄
                INSERT INTO #vResult( RowID ) -- eComplaint.RowID
                SELECT c.RowID
	            FROM CRM.dbo.eComplaint c WITH(NOLOCK)
                LEFT JOIN CRM.dbo.eComplaintFollow cf WITH(NOLOCK) ON cf.wComplaintRid = c.RowID AND cf.wStatus = 'A'
	            LEFT JOIN #vFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn
                LEFT JOIN #vComplaintCompany cc ON cc.wCompNo = c.wComplainCompNo AND c.wType = 'CASINO'
                LEFT JOIN #vComplaintMemberHierarchyMapping cm ON cm.wComplaintUserRID = c.wComplainBy
	            WHERE c.wStatus = 'A'
                    AND ( @pType = 'NEWEST' OR @pType = 'COMPLAINT' )
                    AND ( @sIsGlobalManager = 'Y'       -- 公司管理層                   
                       OR va.wAgentCodeIn IS NOT NULL   -- 戶口跟進人 - 本人 & 上級
                       OR cf.wFollowBy = @pUserRID      -- 記錄相關跟進人員
                       OR cc.wCompNo IS NOT NULL       -- 場面主管
                       OR (cm.wUserRID IS NOT NULL OR c.wComplainBy = @pUserRID) -- 被投訴人員 - 本人 & 上級
                    )
                GROUP BY c.RowID;
            
                -- 最近瀏覽歷史
                INSERT INTO #vReadActionLogResult (
                    RowID,
                    wLatestActionLogRid,
                    wLatestDt
                )
                SELECT  r_log.wTableRid,    -- eComplaint.RowID
                        r_log.wLatestLogRid,
                        r_log.wLatestDt
                FROM CRM.dbo.eUserReadLog r_log WITH(NOLOCK)
                INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
                WHERE r_log.wTable = 'eComplaint'
                    AND r_log.wADAccount = @pADAccount;

                -- 最后一次修改、最近一次瀏覽
                UPDATE r
                Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽后最後一次修改
                                        FROM CRM.dbo.eComplaintActionLog c_log WITH(NOLOCK)
                                        LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                        WHERE c_log.wRecStatus = 'A'
                                            AND c_log.wComplaintRid = r.RowID
                                            AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                    wOldActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽前最後一次修改
                                        FROM CRM.dbo.eComplaintActionLog c_log WITH(NOLOCK)
                                        LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                        WHERE c_log.wRecStatus = 'A'
                                            AND c_log.wComplaintRid = r.RowID
                                            AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
                FROM #vResult r;
            
                -- 沒有寫到ActionLog的記錄不顯示
                DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

                INSERT INTO #vComplaintRequestResult (
                    wAgentCodeIn,
                    RowID, 
                    wLogRid,
                    wType,
                    wRefNo,
                    wTitle,
                    wRemark,
                    wNewStatus,
                    wOldStatus,
                    wCrtDt,
                    wUpdDt,
                    wUpdUsrId,
                    wUpdUsrCName,
                    wIsNew
                )
                SELECT c.wAgentCodeIn,
                       c.RowID,
                       r.wNewActionLogRid,
                       wType = 'COMPLAINT',
                       c.wRefNo,
                       wTitle = c.wIntroduction,
                       wRemark = c.wContent,
                       wNewStatus = c.wComplaintStatus,   
                       wOldStatus = ISNULL(old.wComplaintStatus, ''),
                       wCrtDt = FORMAT(c.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                       wUpdDt = FORMAT(c.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                       wUpdUsrId = mu.wUsrId,
                       wUpdUsrCName = mu.wCName,
                       wIsNew = IIF(r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.wUpdDt >= @pStartDt, 'Y', 'N')
                FROM #vResult r
                INNER JOIN CRM.dbo.eComplaint c WITH(NOLOCK) ON c.RowID = r.RowID
                INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = c.wAgentCodeIn
                LEFT JOIN CRM.dbo.eComplaintActionLog old WITH(NOLOCK) ON old.RowID = r.wOldActionLogRid
                LEFT JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = c.wUpdBy
                LEFT JOIN @vFilterStatus fs ON fs.wCode = c.wComplaintStatus
                WHERE (@pType <> 'NEWEST' OR (r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.wUpdDt >= @pStartDt))
                    AND ( @pStatus IS NULL OR fs.wCode IS NOT NULL )
                    AND (  @pKeyword IS NULL
                        OR c.wIntroduction LIKE @pKeyword
                        OR c.wContent LIKE @pKeyword
                        OR ma.wAgentCode_Old  LIKE @pKeyword
                        OR ma.wAgentCode_Display LIKE @pKeyword
                        OR ma.wCName LIKE @pKeyword
                        OR ma.wNickName LIKE @pKeyword
                    );

                -- 投訴記錄狀態數量統計（最新不需求統計）
                INSERT INTO #vComplaintRequestSummaryResult (
                    wType,
                    wStatus,
                    wRecCount
                )
                SELECT  wType = 'Complaint',
                        wStatus = c.wComplaintStatus,
                        wRecCount = COUNT(1)
                FROM #vResult r
                INNER JOIN CRM.dbo.eComplaint c WITH(NOLOCK) ON r.RowID = c.RowID
                GROUP BY c.wComplaintStatus;
            END
            -------------------------------------------------------------------------------

            -- 分頁
            -------------------------------------------------------------------------------
            SELECT wAgentCodeIn,
                   RowID,
                   wLogRid,
                   wType,
                   wRefNo,
                   wTitle,
                   wRemark,
                   wNewStatus,
                   wOldStatus,
                   wCrtDt,
                   wUpdDt,
                   wUpdUsrId,
                   wUpdUsrCName,
                   wIsNew
            INTO #vPageResult
            FROM #vComplaintRequestResult r
            ORDER BY wUpdDt DESC
            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
            FETCH NEXT @pPageSize ROWS ONLY;
            -------------------------------------------------------------------------------

            -- 戶口級別
            --------------------------------------------------------------------------------
            DECLARE @vAgentLevelType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentLevelType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
	        --------------------------------------------------------------------------------

            -- 戶口類型
            --------------------------------------------------------------------------------
            DECLARE @vAgentType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentType('zh-TW');
            --------------------------------------------------------------------------------

            -- 戶口身份
            --------------------------------------------------------------------------------
            DECLARE @vAgentIdentityType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentIdentityType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentIdentityType('zh-TW');
            --------------------------------------------------------------------------------

            -- 戶口身份（只需要取有投訴/需求的戶口）
            -----------------------------------------------------------------------
            CREATE TABLE #vAgentIdentity (
                wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
                wShareLevel     INT,
                wAgentLevel     INT,
                wAgentType      VARCHAR(15),
                wDirectCredit   CHAR(1),
                wIsDownLevel    CHAR(1),
                wIsCapital      CHAR(1),
                wIsCredit       CHAR(1),
                wAgentIdentity  VARCHAR(20)
            );

            DECLARE @vXML XML;
            SET @vXML = (SELECT wAgentCodeIn FROM #vPageResult GROUP BY wAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet'));

            INSERT INTO #vAgentIdentity EXEC RollsMary.spq.GetAgentIdentity @pXML = @vXML;
            -----------------------------------------------------------------------

            CREATE TABLE #vAgentResult (
                wAgentCodeIn          VARCHAR(14) PRIMARY KEY,
                wAgentCode_Display    NVARCHAR(30),
                wAgentCName           NVARCHAR(50) ,
                wNickName             NVARCHAR(50),
                wMDBossCName          NVARCHAR(50),
                wMDBossNickName       NVARCHAR(50),
                wAgentLevel           NVARCHAR(50),
                wAgentLevelBgColor    VARCHAR(10),
                wAgentLevelFontColor  VARCHAR(10),
                wAgentType            NVARCHAR(50),
                wAgentTypeBgColor     VARCHAR(10),
                wAgentTypeFontColor   VARCHAR(10)
            );

            CREATE TABLE #vAgentIdentityResult (
                wAgentCodeIn          VARCHAR(14),
                wDept                 NVARCHAR(50),
                wType                 VARCHAR(50),
                wTypeName             NVARCHAR(50),
                wBgColor              VARCHAR(10),
                wFontColor            VARCHAR(10)
            );

            INSERT INTO #vAgentResult(
                wAgentCodeIn,
                wAgentCode_Display,
                wAgentCName,
                wNickName,
                wMDBossCName,
                wMDBossNickName,
                wAgentLevel,
                wAgentLevelBgColor,
                wAgentLevelFontColor,
                wAgentType,
                wAgentTypeBgColor,
                wAgentTypeFontColor
            )
            SELECT  wAgentCodeIn,
                    wAgentCode_Display,
                    wAgentCName,
                    wNickName,
                    wMDBossCName,
                    wMDBossNickName,
                    wAgentLevel,
                    wAgentLevelBgColor,
                    wAgentLevelFontColor,
                    wAgentType,
                    wAgentTypeBgColor,
                    wAgentTypeFontColor
            FROM ( -- 如果戶口下有多個MDBOSS，只取第一個，live時不時會出現多個的情況
                SELECT  RowNum = ROW_NUMBER() OVER (PARTITION BY ma.wAgentCodeIn ORDER BY ma.wAgentCodeIn),
                        ma.wAgentCodeIn, 
                        ma.wAgentCode_Display,
                        wAgentCName          = ma.wCName,
                        wNickName            = ma.wNickName,
                        wMDBossCName         = ISNULL(lvl.wCName, ''),
                        wMDBossNickName      = ISNULL(lvl.wNickName, ''),
                        wAgentLevel          = ISNULL(val.wTitle, ''),
                        wAgentLevelBgColor   = ISNULL(val.wBgColor, ''),
                        wAgentLevelFontColor = ISNULL(val.wFontColor, ''),
                        wAgentType           = ISNULL(vai.wTitle, ''),
                        wAgentTypeBgColor    = ISNULL(vai.wBgColor, ''),
                        wAgentTypeFontColor  = ISNULL(vai.wFontColor , '')
            FROM #vAgentIdentity ai -- 不Select那些沒有投訴/需求的戶口
            INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ai.wAgentCodeIn
            LEFT JOIN dbo.mAgent lvl WITH(NOLOCK) ON ma.wAgentCodeIn = lvl.wUpLvlAgentCodeIn AND lvl.wAuthIdentity = 'MDBOSS' AND lvl.wType = 'AUTH' AND lvl.wStatus = 'A'
            LEFT JOIN @vAgentLevelType val ON val.wCode = ma.wAccountType
            LEFT JOIN @vAgentType vai ON vai.wCode = ai.wAgentIdentity
            ) tmp WHERE tmp.RowNum = 1;

            -- 戶口身份
            INSERT INTO #vAgentIdentityResult(
                wAgentCodeIn,
                wDept,
                wType,
                wTypeName,
                wBgColor,
                wFontColor
            )
            SELECT  a.wAgentCodeIn,
                    wDept       = ISNULL(NULLIF(md.wDeptCode_CRM, ''), md.wCode),
                    wType       = mai.wType,
                    wTypeName   = ISNULL(vait.wTitle, ''),
                    wBgColor    = ISNULL(vait.wBgColor, ''),
                    wFontColor  = ISNULL(vait.wFontColor, '')
            FROM dbo.mAgentIdentity mai WITH(NOLOCK)
            INNER JOIN #vAgentResult a ON a.wAgentCodeIn= mai.wAgentCodeIn
            LEFT JOIN dbo.mDepartment md WITH(NOLOCK) ON md.RowID = mai.wDeptRid
            LEFT JOIN @vAgentIdentityType vait ON vait.wCode = mai.wType
            WHERE mai.wValue = 'Y';

            DECLARE @vDataSetXML XML;
            SET @vDataSetXML = (
                SELECT  pr.RowID,
                        pr.wLogRid,
                        pr.wType,
                        pr.wRefNo,
                        pr.wTitle,
                        pr.wRemark,
                        pr.wNewStatus,
                        pr.wOldStatus,
                        pr.wCrtDt,
                        pr.wUpdDt,
                        pr.wUpdUsrId,
                        pr.wUpdUsrCName,
                        pr.wIsNew,
                        a.wAgentCodeIn,
                        a.wAgentCode_Display,
                        a.wAgentCName,
                        a.wNickName,
                        a.wMDBossCName,
                        a.wMDBossNickName,
                        a.wAgentLevel,
                        a.wAgentLevelBgColor,
                        a.wAgentLevelFontColor,
                        a.wAgentType,
                        a.wAgentTypeBgColor,
                        a.wAgentTypeFontColor,
                        (SELECT ai.wDept,
                                ai.wType,
                                ai.wTypeName,
                                ai.wBgColor,
                                ai.wFontColor 
                        FROM #vAgentIdentityResult ai 
                        WHERE ai.wAgentCodeIn = a.wAgentCodeIn
                        FOR XML RAW('AgentIdentity'), TYPE, ROOT('AgentIdentityLst'))
                FROM #vPageResult pr 
                INNER JOIN #vAgentResult a ON a.wAgentCodeIn = pr.wAgentCodeIn
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            DECLARE @vSummaryXML XML;

            SET @vSummaryXML = (
                SELECT CONCAT(
                    '<Count>', 
                    REPLACE(
                        REPLACE(STUFF((
                            SELECT '<' + r.wType + STUFF((SELECT ' ' + CONCAT(sr.wStatus, '=', '"', CONVERT(VARCHAR, sr.wRecCount) ,'"') FROM #vComplaintRequestSummaryResult sr WHERE sr.wType = r.wType FOR XML PATH('')), 1, 0, N'') + ' />'
                            FROM #vComplaintRequestSummaryResult r
                            GROUP BY r.wType 
                            FOR XML PATH('')), 1, 0, N''),
                            '&lt;', '<'), 
                        '&gt;', '>'
                    ), 
                    '</Count>'
                )
            );
            
            SET @vXML = '<Result />';
            SET @vXML.modify('insert sql:variable("@vSummaryXML") into (Result)[1]');
            SET @vXML.modify('insert sql:variable("@vDataSetXML") into (Result)[1]');

            SELECT wValue = @vXML;
        END

        IF OBJECT_ID('tempdb..#vTeam') IS NOT NULL
            DROP TABLE #vTeam;

        IF OBJECT_ID('tempdb..#vAgentFollowUsr') IS NOT NULL
            DROP TABLE #vAgentFollowUsr;

        IF OBJECT_ID('tempdb..#vFollowAgent') IS NOT NULL
            DROP TABLE #vFollowAgent;

        IF OBJECT_ID('tempdb..#vComplaintCompany') IS NOT NULL
            DROP TABLE #vComplaintCompany;

        IF OBJECT_ID('tempdb..#vComplaintMemberHierarchyMapping') IS NOT NULL
            DROP TABLE #vComplaintMemberHierarchyMapping;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

        IF OBJECT_ID('tempdb..#vReadActionLogResult') IS NOT NULL
            DROP TABLE #vReadActionLogResult;

        IF OBJECT_ID('tempdb..#vComplaintRequestResult') IS NOT NULL
            DROP TABLE #vComplaintRequestResult;

        IF OBJECT_ID('tempdb..#vComplaintRequestSummaryResult') IS NOT NULL
            DROP TABLE #vComplaintRequestSummaryResult;

        IF OBJECT_ID('tempdb..#vPageResult') IS NOT NULL
            DROP TABLE #vPageResult;

        IF OBJECT_ID('tempdb..#vAgentIdentity') IS NOT NULL
            DROP TABLE #vAgentIdentity;

        IF OBJECT_ID('tempdb..#vAgentResult') IS NOT NULL
            DROP TABLE #vAgentResult;

        IF OBJECT_ID('tempdb..#vAgentIdentityResult') IS NOT NULL
            DROP TABLE #vAgentIdentityResult;
    END
GO
