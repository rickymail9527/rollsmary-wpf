SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetTerminateAllotmentRoom]
    @pXML           XML,
    @pUpdBy         BIGINT,
    @pMainCompNo    INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        
        DECLARE @sBeginTranCount        INT,
                @sRecCount              INT,
                @sRuningIndex           INT,
                @sAllotmentHotelRID     BIGINT,
                @sNow                   DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sActionType            CHAR(1),
                @vXML                   XML,
                @vAllotmentHotelXML     XML,
                @vAllotmentHotelDtlXML  XML;

        DECLARE @vTerminateAllotmentRoom_DataSet TABLE (RowID BIGINT PRIMARY KEY);

        INSERT INTO @vTerminateAllotmentRoom_DataSet ( RowID )
        SELECT tmp.RowID FROM (
            SELECT  RowID = T.tmp.value('@RowID', 'BIGINT')
            FROM @pXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        -- T掉未中止的房間
        DELETE tmp 
        FROM @vTerminateAllotmentRoom_DataSet tmp 
        INNER JOIN dbo.mHotelRoom hr ON hr.RowID = tmp.RowID AND hr.wStatus = 'A';

        -- 無參數
        IF NOT EXISTS (SELECT 1 FROM @vTerminateAllotmentRoom_DataSet)
            RETURN;
            
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            -- 房價設定
            ----------------------------------------------------------------------------
            SET @vXML = (
                SELECT hrp.RowID,
                       hrp.wHotelRoomRid,
                       hrp.wIsSpecialDate,
                       hrp.wStartDate,
                       hrp.wEndDate,
                       hrp.wCurrCode,
                       hrp.wSunRoomPrice,
                       hrp.wMonRoomPrice,
                       hrp.wTueRoomPrice,
                       hrp.wWedRoomPrice,
                       hrp.wThuRoomPrice,
                       hrp.wFriRoomPrice,
                       hrp.wSatRoomPrice,
                       hrp.wSunRoomCost,
                       hrp.wMonRoomCost,
                       hrp.wTueRoomCost,
                       hrp.wWedRoomCost,
                       hrp.wThuRoomCost,
                       hrp.wFriRoomCost,
                       hrp.wSatRoomCost,
                       hrp.wSunBreakfastPrice,
                       hrp.wMonBreakfastPrice,
                       hrp.wTueBreakfastPrice,
                       hrp.wWedBreakfastPrice,
                       hrp.wThuBreakfastPrice,
                       hrp.wFriBreakfastPrice,
                       hrp.wSatBreakfastPrice,
                       hrp.wMonExtraBedPrice,
                       hrp.wTueExtraBedPrice,
                       hrp.wWedExtraBedPrice,
                       hrp.wThuExtraBedPrice,
                       hrp.wFriExtraBedPrice,
                       hrp.wSatExtraBedPrice,
                       hrp.wSunExtraBedPrice,
                       hrp.wSeqNo,
                       wStatus  = 'T',
                       wUpdDt   = @sNow,
                       wUpdBy   = @pUpdBy
                FROM dbo.eHotelRoomPricing hrp WITH(NOLOCK)
                INNER JOIN @vTerminateAllotmentRoom_DataSet tmp ON tmp.RowID = hrp.wHotelRoomRid
                WHERE hrp.wStatus = 'A'
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF @vXML IS NOT NULL
            BEGIN
                EXEC spa.SetHotelRoomPricing @pXML          = @vXML,
                                             @pActionType   = 'U',
                                             @pMainCompNo   = @pMainCompNo,
                                             @pReturnResult = 'N',
                                             @pErrCode      = @pErrCode OUTPUT,
                                             @pErrMsg       = @pErrMsg OUTPUT;
            END
            ----------------------------------------------------------------------------

            -- 房數設定
            ----------------------------------------------------------------------------
            DECLARE @vTerminateAllotmentHotel_DataSet TABLE ( RowNum INT, RowID BIGINT);

            INSERT INTO @vTerminateAllotmentHotel_DataSet (
                RowNum,
                RowID
            )
            SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY ah.RowID),
                    ah.RowID
            FROM dbo.eAllotmentHotel ah WITH(NOLOCK)
            INNER JOIN @vTerminateAllotmentRoom_DataSet tmp ON tmp.RowID = ah.wRoomRid
            WHERE ah.wStatus = 'A'
            GROUP BY ah.RowID;
            
            SET @sRuningIndex = 1;
            SET @sRecCount = ( SELECT COUNT(1) FROM @vTerminateAllotmentHotel_DataSet );

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SET @sAllotmentHotelRID = (SELECT TOP(1) RowID FROM @vTerminateAllotmentHotel_DataSet WHERE RowNum = @sRuningIndex);

                SET @vAllotmentHotelXML = (
                    SELECT  RowID,
                            wHotelRid,
                            wRoomRid,
                            wIsSpecialDate,
                            wStartDate,
                            wEndDate,
                            wStatus,
                            wSeqNo,
                            wUpdDt = @sNow,
                            wUpdBy = @pUpdBy
                    FROM dbo.eAllotmentHotel WITH(NOLOCK)
                    WHERE RowID = @sAllotmentHotelRID
                    FOR XML RAW('SetAllotmentHotelResult')
                );

                SET @sActionType = IIF(@vAllotmentHotelDtlXML IS NULL, 'D', 'U');
                SET @vXML = CONVERT(XML, CONCAT('<DataSet>', CONVERT(NVARCHAR(MAX), @vAllotmentHotelXML), CONVERT(NVARCHAR(MAX), @vAllotmentHotelDtlXML), '</DataSet>') );

                DECLARE @pAllotmentHotelRid BIGINT;
                
                EXEC [spa].[SetAllotmentHotel] @vXML, @sActionType, @pMainCompNo, 'N', @pAllotmentHotelRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
                EXEC [spa].[SetAllotmentHotelDtl] @vXML, 'U', @pMainCompNo, 'N', @pAllotmentHotelRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
            
                SET @sRuningIndex = @sRuningIndex + 1;
            END

            -- 停掉每日房間配置
            UPDATE daily
            SET wStatus = 'T', 
                wUpdDt = @sNow, 
                wUpdBy = @pUpdBy 
            FROM dbo.eAllotmentHotelDaily daily
            INNER JOIN @vTerminateAllotmentRoom_DataSet tmp ON tmp.RowID = daily.wRoomRid
            WHERE daily.wStatus = 'A';
            ----------------------------------------------------------------------------

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT TRAN;
            END;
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
                ROLLBACK TRAN;
            ELSE
                THROW;

            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
        END CATCH
    END
GO
