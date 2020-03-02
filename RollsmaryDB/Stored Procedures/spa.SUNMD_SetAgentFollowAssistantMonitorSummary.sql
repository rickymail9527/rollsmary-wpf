SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUNMD_SetAgentFollowAssistantMonitorSummary]
    @pOldAgentFollowUsrXML XML
AS
    BEGIN
        SET NOCOUNT ON;

        BEGIN TRY
            DECLARE @vTimeStamp     DATETIME2(7),
                    @vUserXML       XML,
                    @vFigureXML     XML;
            
            DECLARE @vTeamMembers TABLE (wADAccount VARCHAR(40) PRIMARY KEY);

            DECLARE @vAgentFollowUsr TABLE (wUsrRid BIGINT PRIMARY KEY);
            
            DECLARE @vOldAgentFollow TABLE (
                wAgentCodeIn    VARCHAR(14) NOT NULL,
                wUsrRid         BIGINT NOT NULL
            )
            
            DECLARE @vNewAgentFollow TABLE(
                wAgentCodeIn    VARCHAR(14) NOT NULL,
                wUsrRid         BIGINT NOT NULL
            );

            -- 變動前的跟進人
            IF @pOldAgentFollowUsrXML IS NOT NULL
            BEGIN
                INSERT INTO @vOldAgentFollow
                SELECT DISTINCT tmp.wAgentCodeIn, wUsrRid = ISNULL(tmp.wUsrRid, 0) FROM (
                    SELECT wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
                           wUsrRid = T.tmp.value('@wUsrRid', 'BIGINT')
                    FROM @pOldAgentFollowUsrXML.nodes('/AgentFollowUsers/User') T(tmp)
                ) tmp WHERE NULLIF(tmp.wAgentCodeIn, '') IS NOT NULL;
            END

            -- 跟進人變動后
            IF EXISTS (SELECT 1 FROM @vOldAgentFollow)
            BEGIN
                INSERT INTO @vNewAgentFollow
                SELECT DISTINCT af.wAgentCodeIn, afd.wUsrRid
                FROM (SELECT DISTINCT wAgentCodeIn FROM @vOldAgentFollow) vaf
                INNER JOIN dbo.mAgentFollow af ON af.wAgentCodeIn = vaf.wAgentCodeIn
                INNER JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
                WHERE af.wStatus = 'A' AND NULLIF(af.wYearMth, '') IS NULL
                  AND afd.wStatus = 'A' AND NULLIF(afd.wYearMth, '') IS NULL;
            END

            DELETE FROM @vOldAgentFollow WHERE wUsrRid <= 0;

            --  Old: 有投訴/需求的戶口
            DELETE old
            FROM @vOldAgentFollow old
            LEFT JOIN CRM.dbo.eAdvice a ON a.wAgentCodeIn = old.wAgentCodeIn
            LEFT JOIN CRM.dbo.eComplaint c ON c.wAgentCodeIn = old.wAgentCodeIn
            WHERE a.RowID IS NULL AND c.RowID IS NULL;

            -- New: 有投訴/需求的戶口
            DELETE new
            FROM @vNewAgentFollow new
            LEFT JOIN CRM.dbo.eAdvice a ON a.wAgentCodeIn = new.wAgentCodeIn
            LEFT JOIN CRM.dbo.eComplaint c ON c.wAgentCodeIn = new.wAgentCodeIn
            WHERE a.RowID IS NULL AND c.RowID IS NULL;

            -- 變動跟進人
            INSERT INTO @vAgentFollowUsr(wUsrRid)
            SELECT DISTINCT ISNULL(old.wUsrRid, new.wUsrRid)
            FROM @vOldAgentFollow old
            FULL JOIN @vNewAgentFollow new ON new.wAgentCodeIn = old.wAgentCodeIn AND new.wUsrRid = old.wUsrRid
            WHERE old.wAgentCodeIn IS NULL
               OR new.wAgentCodeIn IS NULL;

            -- 跟進人所在組
            WITH tTeam AS (
                SELECT DISTINCT wTeamRID
                FROM RollsMary.dbo.eTeamMembers tm
                INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = tm.wUsrRID
                INNER JOIN @vAgentFollowUsr afu ON afu.wUsrRid = mu.RowID
                WHERE tm.wStatus = 'A'
                    AND tm.wYearMth = ''
                    AND mu.wStatus <> 'DELETED'
            )

            -- 更改數據會影響到： 跟進人 + 跟進人所在組Leader
            INSERT INTO @vTeamMembers( wADAccount )
            SELECT DISTINCT mu.wADAccount
            FROM RollsMary.dbo.eTeamMembers tm
            INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            LEFT JOIN @vAgentFollowUsr afu ON afu.wUsrRid = mu.RowID
            LEFT JOIN  tTeam t ON t.wTeamRID = tm.wTeamRID
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND mu.wStatus <> 'DELETED'
                AND NULLIF(mu.wADAccount, '') IS NOT NULL
                AND (afu.wUsrRid IS NOT NULL OR (t.wTeamRID IS NOT NULL AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')));
            -------------------------------------------------------------------------------
                
            -- Write api log to call sunpeople api
            IF EXISTS (SELECT 1 FROM @vTeamMembers)
            BEGIN
                SET @vTimeStamp = GETDATE();
                SET @vUserXML = (SELECT wADAccount FROM @vTeamMembers FOR XML RAW('Record'), ROOT('DataSet'));
                SET @vFigureXML = '<DataSet><Record wFunction="COMPLAINT"/><Record wFunction="ADVICE"/><Record wFunction="REQUEST"/><Record wFunction="ROOM"/><Record wFunction="CA_STATE_UPDATE"/></DataSet>';

                EXEC RollsMary.spa.SUNMD_SetAssistantMonitorSummary @pUserXML   = @vUserXML,
                                                                    @pFigureXML = @vFigureXML,
                                                                    @pTimeStamp = @vTimeStamp;
            END
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum		  INT,
		            @sCatchErrorMessage NVARCHAR(4000),
		            @xstate			  INT,
		            @sProcedureName	  VARCHAR(100),
		            @sRtnCodeLog		  INT,
		            @sErrMessageLog	  NVARCHAR(4000);

            SELECT  @sErrorNum = ERROR_NUMBER(),
		            @sCatchErrorMessage = ERROR_MESSAGE(),
		            @xstate = XACT_STATE(),
		            @sProcedureName = OBJECT_NAME(@@PROCID);

            PRINT @sProcedureName;
            PRINT @sCatchErrorMessage;

            EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    END
GO
