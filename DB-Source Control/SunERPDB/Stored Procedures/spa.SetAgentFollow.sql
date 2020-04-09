SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentFollow]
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
        
        DECLARE @sThisTableName  VARCHAR(50)  = 'AgentFollow' ,
                @sBeginTranCount INT          = 0,
                @sRecordCount    INT          = 0 ,
                @sRuningIndex    INT          = 1 ,
                @sRowID          BIGINT       = 0 ,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vAgentFollow_DataSet TABLE(
            RowNum          INT,
            RowID           BIGINT,
            CurDateTime     DATETIME2(7),
            AgentCodeIn     VARCHAR(14),
            DeptRid         BIGINT,
            TeamRid         BIGINT,
            OrgRID          BIGINT,
            YearMth         VARCHAR(6),
            CrtBy           BIGINT,
            CrtDt           DATETIME2(7),
            UpdBy           BIGINT,
            UpdDt           DATETIME2(7),
            RecordState     CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollow_DataSet(
                RowNum,
                RowID,
                CurDateTime,
                AgentCodeIn,
                DeptRid,
                TeamRid,
                OrgRID,
                YearMth,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt,
                RecordState
            )
            SELECT RowNum       = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@RowID', 'BIGINT')),
                   RowID        = T.tmp.value('@RowID',         'BIGINT'),
                   CurDateTime  = T.tmp.value('@CurDateTime',   'DATETIME2(7)'),
                   AgentCodeIn  = T.tmp.value('@AgentCodeIn',   'VARCHAR(14)'),
                   DeptRid      = T.tmp.value('@DeptRid',       'BIGINT'),
                   TeamRid      = T.tmp.value('@TeamRid',       'BIGINT'),
                   OrgRID       = T.tmp.value('@OrgRID',        'BIGINT'),
                   YearMth      = T.tmp.value('@YearMth',       'VARCHAR(6)'),
                   CrtBy        = T.tmp.value('@CrtBy',         'BIGINT'),
                   CrtDt        = @sNow,
                   UpdBy        = T.tmp.value('@UpdBy',         'BIGINT'),
                   UpdDt        = @sNow,
                   RecordState  = T.tmp.value('@RecordState',   'CHAR(1)')   
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;

        -- 如果"沒有"傳rowid => insert
        -- 如果"有"傳rowid => update
        UPDATE @vAgentFollow_DataSet SET RecordState = IIF(ISNULL(RowID, 0) <= 0, 'I', 'U') WHERE NULLIF(RecordState, '') IS NULL;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0 
            BEGIN
        	    BEGIN TRAN
            END

            -- Insert
            IF EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecordCount = (SELECT COUNT(1) FROM @vAgentFollow_DataSet);

                WHILE @sRuningIndex <= @sRecordCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                        UPDATE @vAgentFollow_DataSet
                        SET    RowID = @sRowID
                        WHERE  RowNum = @sRuningIndex;
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.AgentFollow(
                    RowID,
                    CurDateTime,
                    AgentCodeIn,
                    DeptRid,
                    TeamRid,
                    OrgRID,
                    YearMth,
                    [Status],
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                )
                SELECT 
                    RowID,
                    CurDateTime,
                    AgentCodeIn,
                    DeptRid,
                    TeamRid,
                    OrgRID = RowID,
                    YearMth,
                    [Status] = 'A',
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt
                FROM @vAgentFollow_DataSet
                WHERE RecordState = 'I';
            END;

            -- Update
            IF EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE af
                SET CurDateTime = vaf.CurDateTime,
                    AgentCodeIn = vaf.AgentCodeIn,
                    DeptRid     = vaf.DeptRid,
                    TeamRid     = vaf.TeamRid,
                    OrgRID      = vaf.OrgRID,
                    YearMth     = vaf.YearMth,
                    UpdBy       = vaf.UpdBy,
                    UpdDt       = vaf.UpdDt
                FROM dbo.AgentFollow af
                INNER JOIN @vAgentFollow_DataSet vaf ON vaf.RowID = af.RowID
                WHERE vaf.RecordState = 'U';
            END;

            -- Delete
            IF EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE af
                SET [Status]        = 'T',
                    UpdBy           = vaf.UpdBy,
                    UpdDt           = vaf.UpdDt
                FROM dbo.AgentFollow af
                INNER JOIN @vAgentFollow_DataSet vaf ON vaf.RowID = af.RowID
                WHERE af.[Status] = 'A' AND vaf.RecordState = 'D';
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK
                ELSE
                    COMMIT;
            END;
            
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vAgentFollow_DataSet;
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
