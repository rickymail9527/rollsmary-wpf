SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNMD_GetAssistantMonitorSummary]
    @pADAccount VARCHAR(40),
    @pFigureXML XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------
        DECLARE @vResult TABLE ( wFunction NVARCHAR(100) NOT NULL, wCount INT NOT NULL );
        -- SELECT * FROM @vResult;
        -----------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pADAccount = NULLIF(@pADAccount, '');

        DECLARE @vLatestTime DATETIME2(7);

        DECLARE @vFigure TABLE ( wFunction NVARCHAR(100), wLatestTime DATETIME2(7));

        IF @pFigureXML IS NOT NULL 
        BEGIN
            INSERT INTO @vFigure ( wFunction, wLatestTime )
            SELECT DISTINCT tmp.wFunction, tmp.wLatestTime FROM (
                SELECT wFunction = T.tmp.value('@wFunction', 'NVARCHAR(100)'),
                       wLatestTime = T.tmp.value('@wLatestTime', 'DATETIME2(7)')
                FROM @pFigureXML.nodes('/DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wFunction, '') IS NOT NULL;

            -- UTC時間轉成系統時間
            UPDATE @vFigure SET wLatestTime = DATEADD(HOUR, DATEDIFF(HOUR, GETUTCDATE(), GETDATE()), wLatestTime);
        END

        IF NULLIF(@pErrMsg, '') IS NULL AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF NULLIF(@pErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.mUsr WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI) -- 區分大小寫
            SET @pErrMsg = N'adAccount doesn''t exist.'

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vFigure WHERE wLatestTime IS NULL)
            SET @pErrMsg = N'latestTime is null.';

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
                    AND tm.wRole <> 'MEMBER'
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
                    wRefNo                VARCHAR(30),
                    wStatus               NVARCHAR(30)
                );

                -- 需求
                IF EXISTS (SELECT 1 FROM @vFigure WHERE wFunction = 'REQUEST')
                BEGIN
                    SET @vLatestTime = (SELECT MAX(wLatestTime) FROM @vFigure WHERE wFunction = 'REQUEST' )

                    -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wRefNo,
                        wStatus
                    )
                    SELECT wAgentCodeIn = '', 
                           RowID = NULL,
                           wType = 'REQUEST',
                           wRefNo = '',
                           wStatus = '';

                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wRefNo,
                        wStatus
                    )
                    SELECT a.wAgentCodeIn,
		                   a.RowID,
                           wType = 'REQUEST',
                           a.wRefNo,
		                   wStatus = a.wAdviceStatus
	               FROM CRM.dbo.eAdvice a
	               INNER JOIN #vFollowAgent fa ON fa.wAgentCodeIn = a.wAgentCodeIn
	               WHERE a.wStatus = 'A' 
                     AND a.wAdviceStatus != 'CANCEL'
                     AND a.wCrtDt > @vLatestTime;
               END

               -- 投訴
               IF EXISTS (SELECT 1 FROM @vFigure WHERE wFunction = 'COMPLAINT')
               BEGIN
                    SET @vLatestTime = (SELECT MAX(wLatestTime) FROM @vFigure WHERE wFunction = 'COMPLAINT' )

                    -- 始終保持有一條數據, 只是wValue = 0， 要Count(RowID)
                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wRefNo,
                        wStatus
                    )
                    SELECT wAgentCodeIn = '',
                           RowID = NULL,
                           wType = 'COMPLAINT',
                           wRefNo = '',
                           wStatus = '';

                    INSERT INTO #vRequestResult (
                        wAgentCodeIn,
                        RowID,
                        wType,
                        wRefNo,
                        wStatus
                    )
                    SELECT c.wAgentCodeIn,
                            c.RowID,
                            wType = 'COMPLAINT',
                            c.wRefNo,
                            wStatus = c.wComplaintStatus
                    FROM CRM.dbo.eComplaint c 
                    INNER JOIN #vFollowAgent fa ON fa.wAgentCodeIn = c.wAgentCodeIn
                    WHERE c.wStatus = 'A' 
                        AND c.wComplaintStatus != 'CANCEL'
                        AND c.wCrtDt > @vLatestTime;
                END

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
    END
GO
