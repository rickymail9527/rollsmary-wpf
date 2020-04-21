SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUNERP_ProgramCentreDtl]
    @pBookingRID    BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount    INT = 0,
                @sTableName         VARCHAR(50),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vJson      NVARCHAR(MAX),
                @vBaseJson  NVARCHAR(1024);

        SET @pBookingRID = IIF(@pBookingRID <= 0, NULL, @pBookingRID);
        SET @sTableName = (
            SELECT  wTableName = CASE wBookingType WHEN 'ADDITIONALEXPENSES'    THEN 'eAdditionalExpense'
                                                   WHEN 'AIRTICKET'             THEN 'eBookingAirTicket'
                                                   WHEN 'CHANGEHOTEL'           THEN 'eHotelChange'
                                                   WHEN 'CHK_IN_SVC'            THEN 'eBookingCheckInService'
                                                   WHEN 'FERRY'                 THEN 'eBookingFerry'
                                                   WHEN 'HELI'                  THEN 'eBookingHeli'
                                                   WHEN 'LEADING_SERVICE'       THEN 'eBookingLeading'
                                                   WHEN 'PickUp_SERVICE'        THEN 'eBookingPickUpService'
                                                   WHEN 'PP'                    THEN 'eBookingPrivatePlane'
                                                   WHEN 'ROOM'                  THEN 'eBookingRoom'
                                                   WHEN 'SHOWTICKET'            THEN 'eBookingShow'
                                                   WHEN 'TOUR'                  THEN 'eBookingTourGuide'
                                                   WHEN 'TRAVEL_PACKAGE'        THEN 'eBookingTravelPackage'
                                                   WHEN 'Visa'                  THEN 'eBookingVisa'
                                                   ELSE NULL END
            FROM dbo.eBooking 
            WHERE RowID = @pBookingRID
        );
        
        IF @pBookingRID IS NULL OR @sTableName IS NULL
            RETURN;

        SET @vBaseJson = (SELECT TestMode = @pTestMode, NonceToken=NEWID() FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);

        -- 其他消費
        ----------------------------------------------
        IF @sTableName = 'eAdditionalExpense'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = ae.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(ae.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = ae.wCurrcode,
                        Amount           = ae.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = ae.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eAdditionalExpense ae
                INNER JOIN dbo.eBooking eb ON eb.RowID = ae.wBookingRefRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = ae.RowID AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND ae.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> ae.wTotalAmt)
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 機票
        ----------------------------------------------
        IF @sTableName = 'eBookingAirTicket'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = bat.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(bat.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = bat.wCurrcode,
                        Amount           = bat.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bat.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingAirTicket bat
                INNER JOIN dbo.eBooking eb ON eb.RowID = bat.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bat.RowID AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bat.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bat.wTotalAmt)
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 房間
        ----------------------------------------------
        IF @sTableName = 'eBookingRoom'
        BEGIN
            SET @vJson = '';
        END

        -- 更改入住日期
        ----------------------------------------------
        IF @sTableName = 'eHotelChange'
        BEGIN
            SET @sTableName = 'eBookingRoom';

            SET @vJson = '';
        END

        -- 流動登機
        ----------------------------------------------
        IF @sTableName = 'eBookingCheckInService'
        BEGIN
            SET @vJson = '';
        END

        -- 船票
        ----------------------------------------------
        IF @sTableName = 'eBookingFerry'
        BEGIN
            SET @vJson = '';
        END

        -- 直升機
        ----------------------------------------------
        IF @sTableName = 'eBookingHeli'
        BEGIN
            SET @vJson = '';
        END

        -- 警察開路
        ----------------------------------------------
        IF @sTableName = 'eBookingLeading'
        BEGIN
            SET @vJson = '';
        END

        -- 機場貴賓服務
        ----------------------------------------------
        IF @sTableName = 'eBookingPickUpService'
        BEGIN
            SET @vJson = '';
        END

        -- 私人飛機
        ----------------------------------------------
        IF @sTableName = 'eBookingPrivatePlane'
        BEGIN
            SET @vJson = '';
        END

        -- 門票
        ----------------------------------------------
        IF @sTableName = 'eBookingShow'
        BEGIN
            SET @vJson = '';
        END

        -- 導遊
        ----------------------------------------------
        IF @sTableName = 'eBookingTourGuide'
        BEGIN
            SET @vJson = '';
        END

        -- 旅遊套票
        ----------------------------------------------
        IF @sTableName = 'eBookingTravelPackage'
        BEGIN
            SET @vJson = '';
        END

        -- 簽證
        ----------------------------------------------
        IF @sTableName = 'eBookingVisa'
        BEGIN
            SET @vJson = '';
        END

        ----------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @vJson IS NOT NULL
            BEGIN
                EXEC SUNERP.spa.SetProgramCentreDtl @pBaseJson    = @vBaseJson,
                                                    @pJson        = @vJson,
                                                    @pMainCompNo  = @pMainCompNo,
                                                    @pIsReturnRID = 'N',
                                                    @pErrCode     = @pErrCode OUTPUT,
                                                    @pErrMsg      = @pErrMsg OUTPUT;
            END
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
    END
GO
