SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[ActionHierarchyGroup]
    @pXML           XML,
    @pMainCompNo    INT,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ------------------------------------
        --DECLARE @vResult TABLE(RowID BIGINT NOT NULL);
        --SELECT * FROM @vResult;
        ------------------------------------

        DECLARE @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        CREATE TABLE #vDataSet (
            RowNum      INT,
            RowID       BIGINT,
            GroupXML    XML
        );
        
        INSERT INTO #vDataSet (RowNum, RowID, GroupXML)
        SELECT  RowNum      = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID       = 0,
                GroupXML    = T.tmp.query('.')
        FROM @pXML.nodes('DataSet/Record') T(tmp);
        
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            -- Checking
            ----------------------------------------------------------------------------------
            IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM #vDataSet WHERE GroupXML.query('count(Record/Record)').value('.', 'INT') = 0)
                SET @sErrMsg = N'Group''s Team is missing';

            IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM #vDataSet WHERE GroupXML.query('count(Record/Record)').value('.', 'INT') > 1)
                SET @sErrMsg = N'Multiple Group''s Team';

            IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM #vDataSet WHERE GroupXML.query('count(Record[@UpdBy>0])').value('.', 'INT') = 0)
                SET @sErrMsg = N'UpdBy is invalid';

            IF @sErrMsg IS NOT NULL
                THROW 50001, @sErrMsg, 1;
            ----------------------------------------------------------------------------------

            -- SetHierarchyGroup Result (HierarchyGroup.RowID)
            DECLARE @vResult TABLE (RowID BIGINT NOT NULL);

            DECLARE @vGroupXML      XML,
                    @vTeamXML       XML,
                    @sGroupRID      BIGINT,
                    @sRecordState   CHAR(1),
                    @sUpdBy         BIGINT;

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM #vDataSet);

            -- Multiple Group
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SET @vGroupXML = (SELECT GroupXML FROM #vDataSet WHERE RowNum = @sRuningIndex);

                -- dbo.HierarchyGroupTeam（轉<DataSet><Record ... /></DataSet>）
                SET @vTeamXML = CONCAT('<DataSet>', CONVERT(NVARCHAR(MAX), @vGroupXML.query('(Record/Record)[1]')), '</DataSet>');
                -- 刪除HierarchyGroupTeam Record節點
                SET @vGroupXML.modify('delete (Record/Record)');
                -- dbo.HierarchyGroup（轉<DataSet><Record ... /></DataSet>）
                SET @vGroupXML = CONCAT('<DataSet>', CONVERT(NVARCHAR(MAX), @vGroupXML), '</DataSet>');

                DELETE FROM @vResult;

                -- Write dbo.HierarchyGroup
                ----------------------------------------------------------------------------------
                INSERT INTO @vResult ( RowID )
                EXEC spa.SetHierarchyGroup @pXML            = @vGroupXML,
                                           @pMainCompNo     = @pMainCompNo,
                                           @pReturnResult   = 'Y',
                                           @pTestMode       = @pTestMode,
                                           @pErrCode        = @sErrCode OUTPUT,
                                           @pErrMsg         = @sErrMsg OUTPUT;
                
                -- return dbo.HierarchyGroup.[RowID]
                IF @sErrMsg = '' OR @sErrMsg IS NULL
                BEGIN
                    SET @sGroupRID = (SELECT TOP(1) RowID FROM @vResult);

                    IF ISNULL(@sGroupRID, 0) <= 0
                    BEGIN
                        SET @sErrCode = 50001;
                        SET @sErrMsg = N'Invalid Group.RowID';
                    END
                END

                -- Write db.HierarchyGroupTeam
                ----------------------------------------------------------------------------------
                IF @sErrMsg = '' OR @sErrMsg IS NULL
                BEGIN
                    -- 修正@vTeamXML.RecordState = @vGroupXML.RecordState
                    -- 修正@vTeamXML.UpdBy = @vGroupXML.wUpdBy
                    -- 修正@vTeamXML.GroupRID = @vGroupXML.RowID
                    --------------------------------------------------------------------------------------------------
                    -- 組織直接關聯的Team頂層必須是0
                    SET @vTeamXML.modify('delete (DataSet/Record/@UpLvlTeamRID)');

                    -- 組織的RecordState Set返到TeamXML
                    SET @sRecordState = @vGroupXML.value('(DataSet/Record/@RecordState)[1]', 'CHAR(1)');
                    SET @vTeamXML.modify('delete (DataSet/Record/@RecordState)');
                    SET @vTeamXML.modify('insert (attribute RecordState {sql:variable("@sRecordState")}) into (DataSet/Record)[1]');

                    -- 組織的UpdBy Set返到TeamXML
                    SET @sUpdBy = @vGroupXML.value('(DataSet/Record/@UpdBy)[1]', 'BIGINT');
                    SET @vTeamXML.modify('delete (DataSet/Record/@UpdBy)');
                    SET @vTeamXML.modify('insert (attribute UpdBy {sql:variable("@sUpdBy")}) into (DataSet/Record)[1]');

                    -- 關聯組織GroupRID頂層Team
                    SET @vTeamXML.modify('delete (DataSet/Record/@GroupRID)');
                    SET @vTeamXML.modify('insert (attribute GroupRID {sql:variable("@sGroupRID")}) into (DataSet/Record)[1]');
                    
                    -- Write db.HierarchyGroupTeam
                    ----------------------------------------------------------------------------------
                    EXEC spa.ActionHierarchyGroupTeam  @pXML          = @vTeamXML,
                                                       @pMainCompNo   = @pMainCompNo,
                                                       @pReturnResult = 'N',
                                                       @pTestMode     = @pTestMode,
                                                       @pErrCode      = @pErrCode OUTPUT,
                                                       @pErrMsg       = @pErrMsg OUTPUT;
                END

                -- 結束循環
                IF NOT (@sErrMsg = '' OR @sErrMsg IS NULL)
                    BREAK;

                -- return dbo.eReqBooking.[RowID]
                IF @pReturnResult = 'Y' AND ISNULL(@sGroupRID, 0) > 0 
                    UPDATE #vDataSet SET RowID = @sGroupRID WHERE RowNum = @sRuningIndex;

                SET @sRuningIndex = @sRuningIndex + 1;
            END

            --------------------------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NOT NULL
            BEGIN
                SET @sErrCode = ISNULL(IIF(@sErrCode <= 0, NULL, @sErrCode), 70001);
                THROW @sErrCode, @sErrMsg, 1;
            END

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN;
                ELSE
                    COMMIT TRAN;
            END;

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vDataSet;
        END TRY
        BEGIN CATCH
            DECLARE @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sCatchErrorCode    INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, 'DB', 'ERROR', @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH
        
        IF OBJECT_ID('tempdb..#vDataSet') IS NOT NULL
            DROP TABLE #vDataSet;
    END
GO
