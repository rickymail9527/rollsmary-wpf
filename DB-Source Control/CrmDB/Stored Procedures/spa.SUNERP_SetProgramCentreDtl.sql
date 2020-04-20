SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUNERP_SetProgramCentreDtl]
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
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = ae.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND ae.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND ae.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> ae.wTotalAmt OR pcd.TranType <> IIF(ae.wBookingStatus = 'C', 'CR', 'CS'))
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
                        CurrCode         = bat.wCurrCode,
                        Amount           = bat.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bat.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingAirTicket bat
                INNER JOIN dbo.eBooking eb ON eb.RowID = bat.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bat.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bat.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND bat.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bat.wTotalAmt OR pcd.TranType <> IIF(bat.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 房間
        ----------------------------------------------
        IF @sTableName = 'eBookingRoom'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = br.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(br.wBookingStatus <> 'RF', 'CR', 'CS'),
                        CurrCode         = br.wCurrCode,
                        Amount           = br.wTotalAmount,
                        RecStatus        = 'A',
                        UpdBy            = br.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingRoom br
                INNER JOIN dbo.eBooking eb ON eb.RowID = br.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = br.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND br.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND br.wBookingStatus IN ('C', 'CI', 'CO', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> br.wTotalAmount OR pcd.TranType <> IIF(br.wBookingStatus <> 'RF', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 更改入住日期
        ----------------------------------------------
        IF @sTableName = 'eHotelChange'
        BEGIN
            SET @sTableName = 'eBookingRoom';

            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = br.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(br.wBookingStatus <> 'RF', 'CR', 'CS'),
                        CurrCode         = br.wCurrCode,
                        Amount           = br.wTotalAmount,
                        RecStatus        = 'A',
                        UpdBy            = hc.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eHotelChange hc
                INNER JOIN dbo.eBookingRoom br ON br.RowID = hc.wRoomBookingRid
                INNER JOIN dbo.eBooking eb ON eb.RowID = br.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = br.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE hc.wBookingRid = @pBookingRID
                    AND br.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND br.wBookingStatus IN ('C', 'CI', 'CO', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> br.wTotalAmount OR pcd.TranType <> IIF(br.wBookingStatus <> 'RF', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 流動登機
        ----------------------------------------------
        IF @sTableName = 'eBookingCheckInService'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = svc.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(svc.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = svc.wCurrCode,
                        Amount           = svc.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = svc.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingCheckInService svc
                INNER JOIN dbo.eBooking eb ON eb.RowID = svc.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = svc.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND svc.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND svc.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> svc.wTotalAmt OR pcd.TranType <> IIF(svc.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 船票
        ----------------------------------------------
        IF @sTableName = 'eBookingFerry'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = bf.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(bf.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = bf.wCurrCode,
                        Amount           = bf.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bf.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingFerry bf
                INNER JOIN dbo.eBooking eb ON eb.RowID = bf.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bf.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bf.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND bf.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bf.wTotalAmt OR pcd.TranType <> IIF(bf.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END
        
        -- 直升機
        ----------------------------------------------
        IF @sTableName = 'eBookingHeli'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = heli.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(heli.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = heli.wCurrCode,
                        Amount           = heli.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = heli.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingHeli heli
                INNER JOIN dbo.eBooking eb ON eb.RowID = heli.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = heli.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND heli.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND heli.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> heli.wTotalAmt OR pcd.TranType <> IIF(heli.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 警察開路
        ----------------------------------------------
        IF @sTableName = 'eBookingLeading'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = bl.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(bl.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = bl.wCurrCode,
                        Amount           = bl.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bl.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingLeading bl
                INNER JOIN dbo.eBooking eb ON eb.RowID = bl.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bl.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bl.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND bl.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bl.wTotalAmt OR pcd.TranType <> IIF(bl.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 機場貴賓服務
        ----------------------------------------------
        IF @sTableName = 'eBookingPickUpService'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = bpu.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(bpu.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = bpu.wCurrCode,
                        Amount           = bpu.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bpu.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingPickUpService bpu
                INNER JOIN dbo.eBooking eb ON eb.RowID = bpu.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bpu.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bpu.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND bpu.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bpu.wTotalAmt OR pcd.TranType <> IIF(bpu.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 私人飛機
        ----------------------------------------------
        IF @sTableName = 'eBookingPrivatePlane'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = pp.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(pp.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = pp.wCurrCode,
                        Amount           = pp.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = pp.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingPrivatePlane pp
                INNER JOIN dbo.eBooking eb ON eb.RowID = pp.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = pp.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND pp.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND pp.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> pp.wTotalAmt OR pcd.TranType <> IIF(pp.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 門票
        ----------------------------------------------
        IF @sTableName = 'eBookingShow'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = bs.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(bs.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = bs.wCurrCode,
                        Amount           = bs.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = bs.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingShow bs
                INNER JOIN dbo.eBooking eb ON eb.RowID = bs.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = bs.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND bs.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND bs.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> bs.wTotalAmt OR pcd.TranType <> IIF(bs.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 導遊
        ----------------------------------------------
        IF @sTableName = 'eBookingTourGuide'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = btg.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(btg.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = btg.wCurrCode,
                        Amount           = btg.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = btg.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingTourGuide btg
                INNER JOIN dbo.eBooking eb ON eb.RowID = btg.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = btg.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND btg.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND btg.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> btg.wTotalAmt OR pcd.TranType <> IIF(btg.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 旅遊套票
        ----------------------------------------------
        IF @sTableName = 'eBookingTravelPackage'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = pkg.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(pkg.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = pkg.wCurrCode,
                        Amount           = pkg.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = pkg.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingTravelPackage pkg
                INNER JOIN dbo.eBooking eb ON eb.RowID = pkg.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = pkg.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND pkg.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND pkg.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> pkg.wTotalAmt OR pcd.TranType <> IIF(pkg.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
        END

        -- 簽證
        ----------------------------------------------
        IF @sTableName = 'eBookingVisa'
        BEGIN
            SET @vJson = (
                SELECT  RowID            = ISNULL(pcd.RowID, 0),
                        CrtTimestamp     = @sNow,
                        ProgramCentreRID = eb.wProgramCentreRid,
                        UUID             = eb.[GUID],
                        RefRID           = visa.RowID,
                        RefNo            = eb.wRefNo,
                        RefTable         = @sTableName,
                        RecType          = 'BOOKING',
                        TranType         = IIF(visa.wBookingStatus = 'C', 'CR', 'CS'),
                        CurrCode         = visa.wCurrCode,
                        Amount           = visa.wTotalAmt,
                        RecStatus        = 'A',
                        UpdBy            = visa.wUpdBy,
                        UpdDT            = @sNow,
                        RecordState      = IIF(pcd.RowID IS NULL, 'I', 'U')
                FROM dbo.eBookingVisa visa
                INNER JOIN dbo.eBooking eb ON eb.RowID = visa.wBookingRid
                LEFT JOIN SUNERP.dbo.ProgramCentreDtl pcd ON pcd.RefRID = visa.RowID AND pcd.RecStatus = 'A' AND pcd.RefTable = @sTableName
                WHERE eb.RowID = @pBookingRID
                    AND visa.wPaymentMethod = 'PR' -- 付款方式： Program
                    AND visa.wBookingStatus IN ('C', 'RF')
                    AND (pcd.RowID IS NULL OR pcd.Amount <> visa.wTotalAmt OR pcd.TranType <> IIF(visa.wBookingStatus = 'C', 'CR', 'CS'))
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            );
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

            ----------------------------------------------
            IF @vJson IS NOT NULL
            BEGIN
                EXEC SUNERP.spa.SetProgramCentreDtl @pBaseJson    = @vBaseJson,
                                                    @pJson        = @vJson,
                                                    @pMainCompNo  = @pMainCompNo,
                                                    @pIsReturnRID = 'N',
                                                    @pErrCode     = @pErrCode OUTPUT,
                                                    @pErrMsg      = @pErrMsg OUTPUT;
            END

            ----------------------------------------------
            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE
                    COMMIT TRAN;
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
