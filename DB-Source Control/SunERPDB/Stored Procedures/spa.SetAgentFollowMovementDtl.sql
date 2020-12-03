SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentFollowMovementDtl]
    @pXML           XML,
    @pMainCompNo    INT,
    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pReturnResult  CHAR(1) = 'N',
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        -------------------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(RowID BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg  = NULL;
        
        DECLARE @sThisTableName  VARCHAR(50)  = 'AgentFollowMovementDtl' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vAgentFollowMovementDtl_DataSet TABLE(
            RowNum                  INT,
            RowID                   BIGINT,
            AgentFollowMovementRid  BIGINT,
            RefOrgRID               BIGINT,
            RefRID                  BIGINT,
            AgentCodeIn             VARCHAR(14),
            TeamRID                 BIGINT,
            UsrRID                  BIGINT,
            IsMainInCharge          CHAR(1),
            IsComm                  CHAR(1),
            RecAction               CHAR(1),
            ActionRemark            NVARCHAR(4000),
            CrtBy                   BIGINT,
            CrtDt                   DATETIME2(7),
            UpdBy                   BIGINT,
            UpdDt                   DATETIME2(7),
            RecordState             CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollowMovementDtl_DataSet(
                RowNum,
                RowID,
                AgentFollowMovementRid,
                RefOrgRID,
                RefRID,
                AgentCodeIn,
                TeamRID,
                UsrRID,
                IsMainInCharge,
                IsComm,
                RecAction,
                ActionRemark,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt,
                RecordState
            )
            SELECT RowNum                 = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@RowID', 'BIGINT')),
                   RowID                  = T.tmp.value('@RowID',                   'BIGINT'),
                   AgentFollowMovementRid = T.tmp.value('@AgentFollowMovementRid',  'BIGINT'),
                   RefOrgRID              = T.tmp.value('@RefOrgRID',               'BIGINT'),
                   RefRID                 = T.tmp.value('@RefRID',                  'BIGINT'),
                   AgentCodeIn            = T.tmp.value('@AgentCodeIn',             'VARCHAR(14)'),
                   TeamRID                = T.tmp.value('@TeamRID',                 'BIGINT'),
                   UsrRID                 = T.tmp.value('@UsrRID',                  'BIGINT'),
                   IsMainInCharge         = T.tmp.value('@IsMainInCharge',          'CHAR(1)'),
                   IsComm                 = T.tmp.value('@IsComm',                  'CHAR(1)'),
                   RecAction              = T.tmp.value('@RecAction',               'CHAR(1)'),
                   ActionRemark           = T.tmp.value('@ActionRemark',            'NVARCHAR(4000)'),
                   CrtBy                  = T.tmp.value('@CrtBy',                   'BIGINT'),
                   CrtDt                  = @sNow,
                   UpdBy                  = T.tmp.value('@UpdBy',                   'BIGINT'),
                   UpdDt                  = @sNow,
                   RecordState            = T.tmp.value('@RecordState',             'CHAR(1)') 
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;

        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid => update
        UPDATE @vAgentFollowMovementDtl_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0, 'I', 'U') WHERE NULLIF(RecordState, '') IS NULL;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            -- Insert
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovementDtl_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM @vAgentFollowMovementDtl_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vAgentFollowMovementDtl_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                        UPDATE @vAgentFollowMovementDtl_DataSet
                        SET    RowID = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.AgentFollowMovementDtl(
                    RowID, 
                    AgentFollowMovementRid, 
                    RefOrgRID, 
                    RefRID,
                    AgentCodeIn,
                    TeamRID,
                    UsrRID,
                    IsMainInCharge,
                    IsComm,
                    RecAction,
                    ActionRemark,
                    [Status],
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                )
                SELECT 
                    RowID, 
                    AgentFollowMovementRid, 
                    RefOrgRID, 
                    RefRID,
                    AgentCodeIn,
                    TeamRID,
                    UsrRID,
                    IsMainInCharge,
                    IsComm,
                    RecAction,
                    ActionRemark,
                    [Status] = 'A',
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                FROM @vAgentFollowMovementDtl_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovementDtl_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE afmd
                SET AgentFollowMovementRid  = afmd.AgentFollowMovementRid,
                    RefOrgRID               = vafmd.RefOrgRID,
                    RefRID                  = vafmd.RefRID,
                    AgentCodeIn             = vafmd.AgentCodeIn,
                    TeamRID                 = vafmd.TeamRID,
                    UsrRID                  = vafmd.UsrRID,
                    IsMainInCharge          = vafmd.IsMainInCharge,
                    IsComm                  = vafmd.IsComm,
                    RecAction               = vafmd.RecAction,
                    ActionRemark            = vafmd.ActionRemark,
                    UpdBy                   = vafmd.UpdBy,
                    UpdDt                   = vafmd.UpdDt
                FROM dbo.AgentFollowMovementDtl afmd
                INNER JOIN @vAgentFollowMovementDtl_DataSet vafmd ON vafmd.RowID = afmd.RowID
                WHERE vafmd.RecordState = 'U';
            END;

            -- Delete
            IF EXISTS (SELECT 1 FROM @vAgentFollowMovementDtl_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE afmd
                SET [Status]        = 'T',
                    UpdBy           = vafmd.UpdBy,
                    UpdDt           = vafmd.UpdDt
                FROM dbo.AgentFollowMovementDtl afmd
                INNER JOIN @vAgentFollowMovementDtl_DataSet vafmd ON vafmd.RowID = afmd.RowID
                WHERE afmd.[Status] = 'A' AND vafmd.RecordState = 'D';
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK
                ELSE
                    COMMIT;
            END;
            
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vAgentFollowMovementDtl_DataSet;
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
    END;
GO
