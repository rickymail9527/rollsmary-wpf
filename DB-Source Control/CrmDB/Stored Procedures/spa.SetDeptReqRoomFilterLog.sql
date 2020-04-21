SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetDeptReqRoomFilterLog]
    @pXML           XML,
    @pResetResult   CHAR(1) = 'N',
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------------
        --DECLARE @vResult TABLE (RowID BIGINT);

        --SELECT * FROM @vResult;
        ----------------------------------------------------------

        DECLARE @pMainCompNo INT = 10;

        DECLARE @sThisTable         VARCHAR(50) = 'eDeptReqRoomFilterLog',
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sBeginTranCount    INT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sExpirationDate    DATETIME2(7) = DATEADD(MINUTE, 60, dbo.fnUTC8Now());

        DECLARE @vDeptReqRoomFilterLog_DataSet TABLE (
            RowNum      INT,
            RowID       BIGINT,
            wSPName     VARCHAR(255),
            wParams     NVARCHAR(4000),
            wResult     NVARCHAR(MAX),
            RecordState CHAR(1)
        );

        INSERT INTO @vDeptReqRoomFilterLog_DataSet(
            RowNum,
            RowID,
            wSPName,
            wParams,
            wResult,
            RecordState
        )
        SELECT  RowNum      = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID       = T.tmp.value('@RowID',         'BIGINT'),
                wSPName     = T.tmp.value('@wSPName',       'VARCHAR(255)'),
                wParams     = T.tmp.value('@wParams',       'NVARCHAR(4000)'),
                wResult     = T.tmp.value('@wResult',       'NVARCHAR(MAX)'),
                RecordState = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);
        
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END
            
            -- INSERT: RecordState = 'I'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vDeptReqRoomFilterLog_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vDeptReqRoomFilterLog_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vDeptReqRoomFilterLog_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spq.GetRowID @pMainCompNo, @sThisTable, @sRowID OUTPUT;
                        
                        UPDATE @vDeptReqRoomFilterLog_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END

                INSERT INTO dbo.eDeptReqRoomFilterLog (
                    RowID,
                    wSPName,
                    wParams,
                    wMD5,
                    wResult,
                    wExpirationDate,
                    wUpdDt
                )
                SELECT RowID,
                        wSPName,
                        wParams,
                        wMD5 = RIGHT(sys.fn_sqlvarbasetostr(HASHBYTES('MD5', wParams)), 32),
                        wResult,
                        @sExpirationDate,
                        @sNow
                FROM @vDeptReqRoomFilterLog_DataSet
                WHERE RecordState = 'I';
            END

            -- UPDATE： RecordState = 'U'
            ----------------------------------------------------------------------------------
            IF EXISTS ( SELECT 1 FROM @vDeptReqRoomFilterLog_DataSet WHERE RecordState = 'U' )
            BEGIN
                UPDATE drfl
                SET wSPName         = tmp.wSPName,
                    wParams         = tmp.wParams,
                    wMD5            = RIGHT(sys.fn_sqlvarbasetostr(HASHBYTES('MD5', tmp.wParams)), 32),
                    wResult         = tmp.wResult,
                    wExpirationDate = @sExpirationDate,
                    wUpdDt          = @sNow
                FROM dbo.eDeptReqRoomFilterLog drfl
                INNER JOIN @vDeptReqRoomFilterLog_DataSet tmp ON tmp.RowID = drfl.RowID
                WHERE tmp.RecordState = 'U';
            END

            IF @pResetResult = 'Y'
            BEGIN
                UPDATE dbo.eDeptReqRoomFilterLog SET wResult = NULL WHERE wExpirationDate >= @sNow; -- 只需要Reset有效的記錄
            END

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
                SELECT RowID FROM @vDeptReqRoomFilterLog_DataSet;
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
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH
    END
GO
