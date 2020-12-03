SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelRoomPricing]
    @pHotelRid      BIGINT ,
    @pHotelRoomRid  BIGINT ,
    @pIsSpecialDate CHAR(1) ,
    @pCurrCode      VARCHAR(6) ,
    @pStartDate     DATE ,
    @pEndDate       DATE ,
    @pStatus        CHAR(1) ,
    @pCrtDt         DATE ,
    @pSort          VARCHAR(200) ,
    @pLangCd        VARCHAR(10) ,
    @pPageSize      INT ,
    @pPageNum       INT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @vFromCrtDt DATE,
                @vToCrtDt   DATE;

        SET @pHotelRid      = NULLIF(@pHotelRid, 0);
        SET @pHotelRoomRid  = NULLIF(@pHotelRoomRid, 0);
        SET @pIsSpecialDate = NULLIF(@pIsSpecialDate, ' ');
        SET @pCurrCode      = NULLIF(@pCurrCode, '');
        SET @pStartDate     = NULLIF(@pStartDate, '0001-01-01');
        SET @pEndDate       = NULLIF(@pEndDate, '0001-01-01');
        SET @pStatus        = NULLIF(@pStatus, ' ');
        SET @pSort          = ISNULL(NULLIF(@pSort, ''), '||');
        SET @pLangCd        = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pPageSize      = IIF(@pPageSize <= 0, 20, @pPageSize);
        SET @pPageNum       = IIF(@pPageNum <= 0, 1, @pPageNum);

        IF @pCrtDt IS NOT NULL
        BEGIN
            SET @vFromCrtDt = @pCrtDt;
            SET @vToCrtDt = DATEADD(DAY, 1, @pCrtDt);
        END;

        ;WITH tResult AS ( 
            SELECT  hrp.RowID ,
                    hr.wHotelRid ,
                    hrp.wHotelRoomRid ,
                    wHotelName = h.wName ,
                    wHotelRoomName = hr.wName ,
                    hrp.wIsSpecialDate ,
                    wStartDt = hrp.wStartDate ,
                    wEndDt = hrp.wEndDate ,
                    hrp.wCurrCode ,
                    hrp.wSunRoomPrice ,
                    hrp.wMonRoomPrice ,
                    hrp.wTueRoomPrice ,
                    hrp.wWedRoomPrice ,
                    hrp.wThuRoomPrice ,
                    hrp.wFriRoomPrice ,
                    hrp.wSatRoomPrice ,
                    hrp.wSunRoomCost ,
                    hrp.wMonRoomCost ,
                    hrp.wTueRoomCost ,
                    hrp.wWedRoomCost ,
                    hrp.wThuRoomCost ,
                    hrp.wFriRoomCost ,
                    hrp.wSatRoomCost ,
                    hrp.wSunBreakfastPrice ,
                    hrp.wMonBreakfastPrice ,
                    hrp.wTueBreakfastPrice ,
                    hrp.wWedBreakfastPrice ,
                    hrp.wThuBreakfastPrice ,
                    hrp.wFriBreakfastPrice ,
                    hrp.wSatBreakfastPrice ,
                    hrp.wMonExtraBedPrice,
                    hrp.wTueExtraBedPrice,
                    hrp.wWedExtraBedPrice,
                    hrp.wThuExtraBedPrice,
                    hrp.wFriExtraBedPrice,
                    hrp.wSatExtraBedPrice,
                    hrp.wSunExtraBedPrice,
                    hrp.wSeqNo ,
                    hrp.wCrtDt ,
                    hrp.wCrtBy ,
                    hrp.wUpdDt ,
                    hrp.wUpdBy ,
                    hrp.wStatus ,
                    wUpdByCName = CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END ,
                    wCreatedByCName = CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END
            FROM dbo.eHotelRoomPricing hrp
            INNER JOIN dbo.mHotelRoom hr ON hrp.wHotelRoomRid = hr.RowID
            INNER JOIN dbo.mHotel h ON h.RowID = hr.wHotelRid
            INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = hrp.wUpdBy
            INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = hrp.wCrtBy
            WHERE ( @pStatus IS NULL OR @pStatus = hrp.wStatus )
                AND ( @pHotelRid IS NULL OR @pHotelRid = hr.wHotelRid )
                AND ( @pHotelRoomRid IS NULL OR @pHotelRoomRid = hrp.wHotelRoomRid )
                AND ( @pIsSpecialDate IS NULL OR @pIsSpecialDate = hrp.wIsSpecialDate )
                AND ( @pCurrCode IS NULL OR @pCurrCode = hrp.wCurrCode )
                AND ( @pStartDate IS NULL OR @pStartDate = hrp.wStartDate )
                AND ( @pEndDate IS NULL OR @pEndDate = hrp.wEndDate )
                AND ( @pCrtDt IS NULL OR (@vFromCrtDt <= hrp.wCrtDt AND hrp.wCrtDt < @vToCrtDt))
        ),
        tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )
            
        SELECT  tResult.* ,
                wRecordCount
        FROM    tResult ,
                tCount
        ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt END DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);
    END;
GO
