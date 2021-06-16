SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentFollowDtl]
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
        SET @pErrMsg = NULL;
        
        DECLARE @sThisTableName  VARCHAR(50)  = 'AgentFollowDtl' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();
        
        DECLARE @vAgentFollowDtl_DataSet TABLE(
            RowNum          INT,
            RowID           BIGINT,
            AgentFollowRid  BIGINT,
            UsrRid          BIGINT,
            OrgRID          BIGINT,
            IsComm          CHAR(1),
            IsMainInCharge  CHAR(1),
            YearMth         VARCHAR(6),
            CurDateTime     DATETIME2(7),
            CrtBy           BIGINT,
            CrtDt           DATETIME2(7),
            UpdBy           BIGINT,
            UpdDt           DATETIME2(7),
            RecordState     CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollowDtl_DataSet(
                RowNum,
                RowID,
                AgentFollowRid,
                UsrRid,
                OrgRID,
                IsComm,
                IsMainInCharge,
                YearMth,
                CurDateTime,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt,
                RecordState
            )
            SELECT RowNum           = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@RowID', 'BIGINT')),
                   RowID            = T.tmp.value('@RowID',             'BIGINT'),
                   AgentFollowRid   = T.tmp.value('@AgentFollowRid',    'BIGINT'),
                   UsrRid           = T.tmp.value('@UsrRid',            'BIGINT'),
                   OrgRID           = T.tmp.value('@OrgRID',            'BIGINT'),
                   IsComm           = T.tmp.value('@IsComm',            'CHAR(1)'),
                   IsMainInCharge   = T.tmp.value('@IsMainInCharge',    'CHAR(1)'),
                   YearMth          = T.tmp.value('@YearMth',           'VARCHAR(6)'),
                   CurDateTime      = T.tmp.value('@CurDateTime',       'DATETIME2(7)'),
                   CrtBy            = T.tmp.value('@CrtBy',             'BIGINT'),
                   CrtDt            = @sNow,
                   UpdBy            = T.tmp.value('@UpdBy',             'BIGINT'),
                   UpdDt            = @sNow,
                   RecordState      = T.tmp.value('@RecordState',       'CHAR(1)')
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;

        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid => update
        UPDATE @vAgentFollowDtl_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0, 'I', 'U') WHERE NULLIF(RecordState, '') IS NULL;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            -- Insert
            IF EXISTS (SELECT 1 FROM @vAgentFollowDtl_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM @vAgentFollowDtl_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vAgentFollowDtl_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                        UPDATE @vAgentFollowDtl_DataSet
                        SET    RowID = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.AgentFollowDtl(
                    RowID,
                    AgentFollowRid,
                    UsrRid,
                    OrgRID,
                    IsComm,
                    IsMainInCharge,
                    YearMth,
                    CurDateTime,
                    [Status],
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                )
                SELECT
                    RowID,
                    AgentFollowRid,
                    UsrRid,
                    OrgRID = RowID,
                    IsComm,
                    IsMainInCharge,
                    YearMth,
                    CurDateTime,
                    [Status] = 'A',
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                FROM @vAgentFollowDtl_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS (SELECT 1 FROM @vAgentFollowDtl_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE afd
                SET AgentFollowRid  = vafd.AgentFollowRid,
                    UsrRid          = vafd.UsrRid,
                    OrgRID          = vafd.OrgRID,
                    IsComm          = vafd.IsComm,
                    IsMainInCharge  = vafd.IsMainInCharge,
                    YearMth         = vafd.YearMth,
                    CurDateTime     = vafd.CurDateTime,
                    UpdBy           = vafd.UpdBy,
                    UpdDt           = vafd.UpdDt
                FROM dbo.AgentFollowDtl afd
                INNER JOIN @vAgentFollowDtl_DataSet vafd ON vafd.RowID = afd.RowID
                WHERE vafd.RecordState = 'U';
            END;

            -- Delete
            IF EXISTS (SELECT 1 FROM @vAgentFollowDtl_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE afd
                SET [Status]        = 'T',
                    UpdBy           = vafd.UpdBy,
                    UpdDt           = vafd.UpdDt
                FROM dbo.AgentFollowDtl afd
                INNER JOIN @vAgentFollowDtl_DataSet vafd ON vafd.RowID = afd.RowID
                WHERE afd.[Status]  = 'A' AND vafd.RecordState = 'D';
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK
                ELSE
                    COMMIT;
            END;
            
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vAgentFollowDtl_DataSet;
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
