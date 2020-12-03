SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetDeptReqRoomCheckIn]
    @pXML               XML ,
    @pActionType        CHAR(1) , -- I/U/D
    @pMainCompNo        INT ,
    @pReturnResult      CHAR(1) = 'N',
    @pTestMode          INT = 0,
    @pErrCode           INT = 0 OUTPUT ,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        --DECLARE @vResult TABLE ( RowID BIGINT PRIMARY KEY );

        --SELECT * FROM @vResult;
        -------------------------------------------------

        DECLARE @sThisTableName     VARCHAR(50) = 'eDeptReqRoomCheckIn' ,
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vDeptReqRoomCheckIn_DataSet TABLE (
            RowNum              INT,
            RowID               BIGINT,
            wDeptRespRoomRID    BIGINT,
            wHotelRID           BIGINT,
            wRoomRID            BIGINT,
            wBookDate           DATE,
            wCurrCode           VARCHAR(10),
            wCost               NUMERIC(18, 4),
            wPrice              NUMERIC(18, 4),
            wBreakfastPrice     NUMERIC(18, 4),
            wExtraBedPrice      NUMERIC(8, 4),
            wUpdBy              BIGINT,
            RecordState         CHAR(1) -- I/D
        );

        INSERT INTO @vDeptReqRoomCheckIn_DataSet (
            RowNum,
            RowID,
            wDeptRespRoomRID,
            wHotelRID,
            wRoomRID,
            wBookDate,
            wCurrCode,
            wCost,
            wPrice,
            wBreakfastPrice,
            wExtraBedPrice,
            wUpdBy,
            RecordState
        )
        SELECT  RowNum              = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID               = T.tmp.value('@RowID',             'BIGINT'),
                wDeptRespRoomRID    = T.tmp.value('@wDeptRespRoomRID',  'BIGINT'),
                wHotelRID           = T.tmp.value('@wHotelRID',         'BIGINT'),
                wRoomRID            = T.tmp.value('@wRoomRID',          'BIGINT'),
                wBookDate           = T.tmp.value('@wBookDate',         'DATE'),
                wCurrCode           = T.tmp.value('@wCurrCode',         'VARCHAR(10)'),
                wCost               = T.tmp.value('@wCost',             'NUMERIC(18, 4)'),
                wPrice              = T.tmp.value('@wPrice',            'NUMERIC(18, 4)'),
                wBreakfastPrice     = T.tmp.value('@wBreakfastPrice',   'NUMERIC(18, 4)'),
                wExtraBedPrice      = T.tmp.value('@wExtraBedPrice',    'NUMERIC(18, 4)'),
                wUpdBy              = T.tmp.value('@wUpdBy',            'BIGINT'),
                RecordState         = T.tmp.value('@RecordState',       'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            -- INSERT
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vDeptReqRoomCheckIn_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vDeptReqRoomCheckIn_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vDeptReqRoomCheckIn_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spq.GetRowID 10, @sThisTableName, @sRowID OUTPUT;

                        UPDATE @vDeptReqRoomCheckIn_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END
            END

            -- Delete Old Check In
            ----------------------------------------------------------------------------------
            ;WITH tCheckIn AS (
                SELECT  wDeptRespRoomRID,
                        wUpdBy
                FROM @vDeptReqRoomCheckIn_DataSet
                GROUP BY wDeptRespRoomRID, wUpdBy
            )

            UPDATE ci
            SET wStatus = 'T',
                wUpdBy = tmp.wUpdBy,
                wUpdDt = @sNow
            FROM dbo.eDeptReqRoomCheckIn ci
            INNER JOIN tCheckIn tmp ON tmp.wDeptRespRoomRID = ci.wDeptRespRoomRID;

            -- INSERT: 
            ----------------------------------------------------------------------------------
            INSERT INTO dbo.eDeptReqRoomCheckIn (
                RowID,
                wDeptRespRoomRID,
                wHotelRID,
                wRoomRID,
                wBookDate,
                wCurrCode,
                wCost,
                wPrice,
                wBreakfastPrice,
                wExtraBedPrice,
                wStatus,
                wUpdDt,
                wUpdBy
            )
            SELECT  RowID,
                    wDeptRespRoomRID,
                    wHotelRID,
                    wRoomRID,
                    wBookDate,
                    wCurrCode,
                    wCost,
                    wPrice,
                    wBreakfastPrice,
                    wExtraBedPrice,
                    wStatus = 'A',
                    wUpdDt = @sNow,
                    wUpdBy
            FROM @vDeptReqRoomCheckIn_DataSet 
            WHERE RecordState = 'I';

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
                SELECT RowID FROM @vDeptReqRoomCheckIn_DataSet;
            ----------------------------------------------------------------------------------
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
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH
    END
GO
