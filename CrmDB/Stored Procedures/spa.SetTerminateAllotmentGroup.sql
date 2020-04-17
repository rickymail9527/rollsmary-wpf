SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetTerminateAllotmentGroup]
    @pAllotmentGroupRID BIGINT,
    @pUpdBy             BIGINT,
    @pMainCompNo        INT,
    @pErrCode           INT OUTPUT,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount    INT,
                @sRecCount          INT,
                @sRuningIndex       INT,
                @sAllotmentHotelRID BIGINT,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sActionType            CHAR(1),
                @vXML                   XML,
                @vAllotmentHotelXML     XML,
                @vAllotmentHotelDtlXML  XML;

        SET @pAllotmentGroupRID = IIF(@pAllotmentGroupRID <= 0, NULL, @pAllotmentGroupRID);

        -- 無參數
        -- 房額未中止
        IF @pAllotmentGroupRID IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.mAllotmentGroup WITH(NOLOCK) WHERE RowID = @pAllotmentGroupRID AND wStatus = 'T')
            RETURN;

        -- 與房額相關的設定
        ----------------------------------------------------------------------------
        DECLARE @vTerminateAllotmentHotel_DataSet TABLE ( RowNum INT, RowID BIGINT);

        INSERT INTO @vTerminateAllotmentHotel_DataSet (
            RowNum,
            RowID
        )
        SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY ah.wCrtDt),
                ah.RowID
        FROM dbo.eAllotmentHotelDtl ahd WITH(NOLOCK)
        INNER JOIN dbo.eAllotmentHotel ah WITH(NOLOCK) ON ah.RowID = ahd.wAllotmentHotelRid
        WHERE ah.wStatus = 'A'
            AND ahd.wAllotmentGroupRid = @pAllotmentGroupRID
        GROUP BY ah.RowID, ah.wCrtDt;
        ----------------------------------------------------------------------------

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM @vTerminateAllotmentHotel_DataSet);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SET @sAllotmentHotelRID = (SELECT TOP(1) RowID FROM @vTerminateAllotmentHotel_DataSet WHERE RowNum = @sRuningIndex);

                SET @vAllotmentHotelDtlXML = (
                    SELECT  RowID,
                            wAllotmentHotelRid,
                            wAllotmentGroupRid,
                            wSunQty,
                            wMonQty,
                            wTueQty,
                            wWedQty,
                            wThuQty,
                            wFriQty,
                            wSatQty,
                            wSeqNo,
                            wUpdDt = @sNow,
                            wUpdBy = @pUpdBy
                    FROM dbo.eAllotmentHotelDtl WITH(NOLOCK)
                    WHERE wAllotmentHotelRid = @sAllotmentHotelRID
                        AND wAllotmentGroupRid <> @pAllotmentGroupRID
                    FOR XML RAW('SetAllotmentHotelDtlResult')
                );

                SET @vAllotmentHotelXML = (
                    SELECT  RowID,
                            wHotelRid,
                            wRoomRid,
                            wIsSpecialDate,
                            wStartDate,
                            wEndDate,
                            wStatus = IIF(@vAllotmentHotelDtlXML IS NOT NULL, 'A', 'T'),
                            wSeqNo,
                            wUpdDt = @sNow,
                            wUpdBy = @pUpdBy
                    FROM dbo.eAllotmentHotel WITH(NOLOCK)
                    WHERE RowID = @sAllotmentHotelRID
                    FOR XML RAW('SetAllotmentHotelResult')
                );

                SET @vXML = CONVERT(XML, CONCAT('<DataSet>', CONVERT(NVARCHAR(MAX), @vAllotmentHotelXML), CONVERT(NVARCHAR(MAX), @vAllotmentHotelDtlXML), '</DataSet>') );

                DECLARE @pAllotmentHotelRid BIGINT;

                EXEC [spa].[SetAllotmentHotel] @vXML, 'U', @pMainCompNo, 'N', @pAllotmentHotelRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                EXEC [spa].[SetAllotmentHotelDtl] @vXML, 'U', @pMainCompNo, 'N', @pAllotmentHotelRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
            
                SET @sRuningIndex = @sRuningIndex + 1;
            END

            -- 停掉每日房間配置
            UPDATE daily 
            SET wStatus = 'T', 
                wUpdDt = @sNow, 
                wUpdBy = @pUpdBy 
            FROM dbo.eAllotmentHotelDaily daily 
            WHERE daily.wStatus = 'A'
                AND daily.wAllotmentGroupRid = @pAllotmentGroupRID;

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
