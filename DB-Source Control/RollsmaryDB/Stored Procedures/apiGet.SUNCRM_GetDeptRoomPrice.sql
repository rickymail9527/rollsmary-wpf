SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetDeptRoomPrice]
    @pDeptRespRoomRID   BIGINT,
    @pErrCode           INT OUTPUT ,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------
        --DECLARE @vResult TABLE (
        --    wDate       DATE NOT NULL,
        --    wCurrCode   VARCHAR(10) NOT NULL,
        --    wPrice      NUMERIC(18, 4) NOT NULL,
        --    wRoomQty    INT NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg = '';

        IF NOT EXISTS (SELECT 1 FROM CRM.dbo.eDeptRespRoom WITH(NOLOCK) WHERE RowID = @pDeptRespRoomRID AND wStatus = 'A')
            SET @pErrMsg = N'Request doesn''t exist';

        IF @pErrMsg <> '' 
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END

        DECLARE @pRoomRID   BIGINT,
                @pStartDate DATE,
                @pEndDate   DATE;

        DECLARE @sRoomQty   INT;

        SELECT  @pRoomRID   = IIF(wRepStatus IN ('NEW', 'P'), wRoomRid, NULL),
                @pStartDate = wStartDate,
                @pEndDate   = wEndDate,
                @sRoomQty   = wBigBedQty + wTwinBedQty +  wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty
        FROM CRM.dbo.eDeptRespRoom WITH(NOLOCK)
        WHERE RowID = @pDeptRespRoomRID;

        IF ISNULL(@pRoomRID, 0) > 0
        BEGIN
            CREATE TABLE #vHotelRoomDaily(
                wRoomRid        BIGINT, 
                wDate           DATE, 
                wCurrCode       VARCHAR(6), 
                wRoomCost       NUMERIC(18, 4), 
                wRoomPrice      NUMERIC(18, 4), 
                wBreakfastPrice NUMERIC(18, 4), 
                wExtraBedPrice  NUMERIC(18, 4)
            );

            INSERT INTO #vHotelRoomDaily EXEC CRM.spq.GetDeptReqRoomHotelDailyLst @pRoomRID, @pStartDate, @pEndDate;
        
            SELECT  wDate       = wDate,
                    wCurrCode   = wCurrCode,
                    wPrice      = wRoomPrice + wBreakfastPrice,
                    wRoomQty    = @sRoomQty 
            FROM #vHotelRoomDaily
            ORDER BY wDate;
        END
        ELSE
        BEGIN
            SELECT  wDate       = wBookDate,
                    wCurrCode   = wCurrCode,
                    wPrice      = wPrice + wBreakfastPrice,
                    wRoomQty    = @sRoomQty  
            FROM CRM.dbo.eDeptReqRoomCheckIn WITH(NOLOCK)
            WHERE wStatus = 'A'
                AND @pDeptRespRoomRID = wDeptRespRoomRID
            ORDER BY wDate;
        END

        IF OBJECT_ID('tempdb..#vHotelRoomDaily') IS NOT NULL
            DROP TABLE #vHotelRoomDaily;
    END
GO
