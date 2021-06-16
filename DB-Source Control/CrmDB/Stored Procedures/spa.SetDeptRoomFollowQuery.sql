SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetDeptRoomFollowQuery]
    @pUserRID       BIGINT,
    @pUpdBy         BIGINT,
    @pFollowUser    VARCHAR(4000),
    @pMainCompNo    INT,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        --DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);
        --SELECT * FROM @vResult
        -------------------------------------------------

        DECLARE @sThisTable         VARCHAR(50) = 'eDeptRoomFollowQuery',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sErrMsg            NVARCHAR(200);
             
        DECLARE @pFollowUserXML XML;
        IF NULLIF(@pFollowUser, '') IS NOT NULL
            SET @pFollowUserXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pFollowUser, ',', '</Record><Record>') + '</Record></DataSet>');

        SELECT  DISTINCT RowNum          = ROW_NUMBER() OVER (ORDER BY @sNow),
                         RowID           = CONVERT(BIGINT, 0),
                         wUserRID        = @pUserRID,
                         wFollowUserRID  = T.tmp.value('.', 'BIGINT'),
                         wUpdBy          = @pUpdBy
        INTO #vDeptRoomFollowQuery_DataSet
        FROM @pFollowUserXML.nodes('/DataSet/Record') T(tmp)
        WHERE ISNULL(T.tmp.value('.', 'BIGINT'), 0) > 0;

        IF @sErrMsg IS NULL AND ISNULL(@pUserRID, 0) <= 0
            SET @sErrMsg = N'pUserRID is invalid';

        IF @sErrMsg IS NULL AND ISNULL(@pUpdBy, 0) <= 0
            SET @sErrMsg = N'pUpdBy is invalid';

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @sErrMsg IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            -- DELETE Old Follow Query Setting
            ----------------------------------------------------------------------------------
            UPDATE dbo.eDeptRoomFollowQuery
            SET wStatus = 'T',
                wUpdBy = @pUpdBy,
                wUpdDt = @sNow
            WHERE wUserRID = @pUserRID
                AND wStatus <> 'T';

            -- INSERT New Follow Query Setting
            ----------------------------------------------------------------------------------
            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM #vDeptRoomFollowQuery_DataSet);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                IF EXISTS (SELECT 1 FROM #vDeptRoomFollowQuery_DataSet WHERE RowNum = @sRuningIndex)
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTable, @sRowID OUTPUT;
                        
                    UPDATE #vDeptRoomFollowQuery_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                END

                SET @sRuningIndex = @sRuningIndex + 1;
            END

            INSERT INTO dbo.eDeptRoomFollowQuery (
                RowID,
                wUserRID,
                wFollowUserRID,
                wStatus,
                wCrtBy,
                wCrtDt,
                wUpdBy,
                wUpdDt
            )
            SELECT  RowID,
                    wUserRID,
                    wFollowUserRID,
                    wStatus = 'A',
                    wCrtBy = wUpdBy,
                    wCrtDt = @sNow,
                    wUpdBy = wUpdBy,
                    wUpdDt = @sNow
            FROM #vDeptRoomFollowQuery_DataSet;

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE 
                    COMMIT TRAN;
            END

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vDeptRoomFollowQuery_DataSet;
            ----------------------------------------------------------------------------------
        END TRY
        BEGIN CATCH
            DECLARE @xstate INT ,
                    @sProcedureName VARCHAR(100) ,
                    @sCatchErrorCode INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog INT ,
                    @sErrMessageLog NVARCHAR(4000);
            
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
            
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH

        IF OBJECT_ID('tempdb..#vDeptRoomFollowQuery_DataSet') IS NOT NULL
            DROP TABLE #vDeptRoomFollowQuery_DataSet;
    END
GO
