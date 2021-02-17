SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAllotmentHotel]
    @pXML                 XML ,
    @pActionType          CHAR(1) , -- I/U/D
    @pMainCompNo          INT ,
    @pReturnResult        CHAR(1) ,
    @pAllotmentHotelRID   BIGINT OUTPUT ,
    @pErrCode             INT OUTPUT ,
    @pErrMsg              NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;		
		
        -- dbml
        ---------------------------------------------
		-- SELECT * from dbo.eAllotmentHotel;
        ---------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'eAllotmentHotel' , -- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();			
	    
        SELECT  wRowNum         = ROW_NUMBER() OVER ( ORDER BY @sNow ),
                RowID           = T.tmp.value('@RowID',             'BIGINT'),
                wHotelRid       = T.tmp.value('@wHotelRid',         'BIGINT'),
                wRoomRid        = T.tmp.value('@wRoomRid',          'BIGINT'),
                wIsSpecialDate  = T.tmp.value('@wIsSpecialDate',    'CHAR(1)'),
                wStartDate      = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(10)'), ''),
                wEndDate        = NULLIF(T.tmp.value('@wEndDate',   'VARCHAR(10)'), ''),
                wStatus         = T.tmp.value('@wStatus',           'CHAR(1)'),
                wSeqNo          = T.tmp.value('@wSeqNo',            'INT'),
                wUpdBy          = T.tmp.value('@wUpdBy',            'BIGINT')
        INTO #vAllotmentHotel_DataSet
        FROM @pXML.nodes('DataSet/SetAllotmentHotelResult') T(tmp);

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            -- INSERT
            ------------------------------------------------------------
            IF @pActionType = 'I'
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = ( SELECT COUNT(1) FROM #vAllotmentHotel_DataSet );

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                    UPDATE #vAllotmentHotel_DataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.eAllotmentHotel ( 
                    RowID ,
                    wHotelRid ,
                    wRoomRid ,
                    wIsSpecialDate ,
                    wStartDate ,
                    wEndDate ,
                    wStatus ,
                    wSeqNo ,
                    wCrtBy ,
                    wCrtDt ,
                    wUpdBy ,
                    wUpdDt		
                )
                SELECT  RowID ,
                        wHotelRid ,
                        wRoomRid ,
                        wIsSpecialDate ,
                        wStartDate ,
                        wEndDate ,
                        wStatus ,
                        wSeqNo ,
                        wUpdBy ,
                        @sNow,
                        wUpdBy ,
                        @sNow
                FROM #vAllotmentHotel_DataSet;
            END; 

            -- UPDATE
            ------------------------------------------------------------
            IF @pActionType = 'U'
            BEGIN
                UPDATE ah
                SET wHotelRid   = tmp.wHotelRid ,
                    wRoomRid    = tmp.wRoomRid ,
                    wStartDate  = tmp.wStartDate ,
                    wEndDate    = tmp.wEndDate ,
                    wStatus     = tmp.wStatus ,
                    wSeqNo      = tmp.wSeqNo ,
                    wUpdBy      = tmp.wUpdBy ,
                    wUpdDt      = @sNow
                FROM dbo.eAllotmentHotel ah
                INNER JOIN #vAllotmentHotel_DataSet tmp ON tmp.RowID = ah.RowID; 
            END;

            -- DELETE
            ------------------------------------------------------------
            IF @pActionType = 'D'
            BEGIN                     
                UPDATE ah
                SET wStatus = 'T' , 
                    wUpdBy = tmp.wUpdBy,
                    wUpdDt = @sNow
                FROM dbo.eAllotmentHotel ah
                INNER JOIN #vAllotmentHotel_DataSet tmp ON tmp.RowID = ah.RowID;
            END;    

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;  
				
            SET @pAllotmentHotelRID = (SELECT TOP(1) RowID FROM #vAllotmentHotel_DataSet);

            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vAllotmentHotel_DataSet;
        END TRY
        BEGIN CATCH
            DECLARE @vErrorNum          INT ,
                    @vCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @vProcedureName     VARCHAR(100) ,
                    @vRtnCodeLog        INT ,
                    @vErrMessageLog     NVARCHAR(4000);
	        
            SET @vErrorNum              = ERROR_NUMBER();
            SET @vCatchErrorMessage     = ERROR_MESSAGE();
            SET @xstate                 = XACT_STATE();
            SET @vProcedureName         = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ', @vCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
                ROLLBACK;
            ELSE
                THROW;

            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
        END CATCH

        IF OBJECT_ID('tempdb..#vAllotmentHotel_DataSet') IS NOT NULL
            DROP TABLE #vAllotmentHotel_DataSet;
    END
GO
