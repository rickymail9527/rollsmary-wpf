SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentFollowForCredit]
    @pXML       XML,
    @pUpdBy     BIGINT, -- 經手人
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pErrCode = 0;
        SET @pErrMsg  = NULL;

        DECLARE @pMainCompNo INT = 10;

        DECLARE @sBeginTranCount INT = 0,
                @sFollowDept     NVARCHAR(20) = 'CENTRALCREDIT', -- 中央信貸部
                @sXML            XML,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();

        -- DECLARE @vResult TABLE(AgentFollowRid BIGINT, RecAction CHAR(1));

        DECLARE @vAgentFollow_DataSet TABLE(
            AgentCode       NVARCHAR(100),
            UsrId           NVARCHAR(100),
            AgentCodeIn     VARCHAR(14),
            DeptCode        VARCHAR(50),
            TeamRID         BIGINT,
            UsrRID          BIGINT,
            IsMainInCharge  CHAR(1),
            IsComm          CHAR(1),
            AgentStatus     CHAR(1) -- 戶口狀態
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollow_DataSet(AgentCode, UsrId)
            SELECT AgentCode = NULLIF(T.tmp.value('@AgentCode',  'NVARCHAR(100)'), ''),
                   UsrId     = NULLIF(T.tmp.value('@UsrId',      'NVARCHAR(100)'), '')
            FROM @pXML.nodes('/DataSet/Record') T(tmp);

            DELETE FROM @vAgentFollow_DataSet WHERE AgentCode IS NULL AND UsrId IS NULL;
        END;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE AgentCode IS NULL)
                SET @pErrMsg = N'戶口不能為空.';
            
            -- 2019-01-17：跟進人可以為空，當跟進人為空時，刪掉戶口所有跟進人
            --IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE UsrId IS NULL)
            --    SET @pErrMsg = N'跟進人不能為空.';

            IF NULLIF(@pErrMsg, '') IS NULL
            BEGIN
                UPDATE vaf
                SET AgentCodeIn     = ma.wAgentCodeIn, -- NOT NULL
                    DeptCode        = IIF(vaf.UsrId IS NULL, @sFollowDept, mu.wDept), -- 如果戶口沒有設定跟進人，跟進部門 = “中央信貸部”
                                                                                      -- 如果戶口跟進人不存在，跟進部門 = NULL
                    TeamRID         = 0,
                    UsrRID          = IIF(vaf.UsrId IS NULL, 0, mu.RowID), -- 如果戶口沒有設定跟進人，跟進人 = 0
                                                                           -- 如果戶口跟進人不存在，跟進人 = NULL
                    IsMainInCharge  = 'N',
                    IsComm          = 'N',
                    AgentStatus     = ma.wStatus
                FROM @vAgentFollow_DataSet vaf
                LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCode_Old = vaf.AgentCode AND wType = 'AGENT' AND ma.wStatus <> 'T'
                LEFT JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId = vaf.UsrId;
            END;

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE AgentCodeIn IS NULL)
            BEGIN
                SET @pErrMsg = STUFF((SELECT ',' + AgentCode FROM @vAgentFollow_DataSet WHERE AgentCodeIn IS NULL FOR XML PATH('')), 1, 1, N'');

                SET @pErrMsg = N'戶口不存在' + '(' + @pErrMsg + ').';
            END

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE AgentStatus = 'T')
            BEGIN
                SET @pErrMsg = STUFF((SELECT ',' + AgentCode FROM @vAgentFollow_DataSet WHERE AgentStatus = 'T' FOR XML PATH('')), 1, 1, N'');

                SET @pErrMsg = N'戶口已停用' + '(' + @pErrMsg + ').';
            END

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE UsrRID IS NULL)
            BEGIN
                SET @pErrMsg = STUFF((SELECT ',' + UsrId FROM @vAgentFollow_DataSet WHERE UsrRID IS NULL FOR XML PATH('')), 1, 1, N'');

                SET @pErrMsg = N'跟進人不存在' + '(' + @pErrMsg + ').';
            END

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE DeptCode != 'CENTRALCREDIT')
            BEGIN
                SET @pErrMsg = STUFF((SELECT ',' + UsrId FROM @vAgentFollow_DataSet WHERE DeptCode != 'CENTRALCREDIT' FOR XML PATH('')), 1, 1, N'');

                SET @pErrMsg = N'只能設定信貸部的跟進人' + '(' + @pErrMsg + ').';
            END
            
            IF NULLIF(@pErrMsg, '') IS NOT NULL
                SET @pErrCode = 50001;

            IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet)
            BEGIN
                SET @sXML = (
                    SELECT AgentFollowDtlRid    = 0,
                           AgentCodeIn          = AgentCodeIn,
                           DeptCode             = DeptCode,
                           TeamRID_Old          = 0,
                           TeamRID_New          = 0,
                           UsrRID_Old           = 0,
                           UsrRID_New           = UsrRID,
                           IsComm_Old           = 'N',
                           IsComm_New           = 'N',
                           IsMainInCharge_Old   = 'N',
                           IsMainInCharge_New   = 'Y',
                           RecAction            = 'I',
                           ActionRemark         = N'',
                           CrtBy                = @pUpdBy,
                           CrtDt                = @sNow,
                           UpdBy                = @pUpdBy,
                           UpdDt                = @sNow 
                    FROM @vAgentFollow_DataSet 
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC spa.SetProcessAgentFollowMovement @sXML, @pUpdBy, @pMainCompNo, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
                IF NULLIF(@pErrMsg, '') IS NOT NULL
                    THROW @pErrCode, @pErrMsg, 1;
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum          INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;
                
            IF NULLIF(@pErrMsg, '') IS NULL
            BEGIN
                IF @sBeginTranCount = 0
                    SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
                ELSE
                    SET @pErrMsg = @sCatchErrorMessage;
			END;

            IF @sBeginTranCount = 0 AND @xstate <> 0
            BEGIN
                ROLLBACK;
            END;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        SET @pErrMsg = ISNULL(@pErrMsg, '');
    END;
GO
