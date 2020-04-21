SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelAllotmentDailyLst]
    @pHotelRid          BIGINT,
    @pFromDate          DATE,
    @pToDate            DATE,
    @pRoomRid           BIGINT,
    @pAllotmentGroupRid BIGINT,
    @pServiceCounterRid BIGINT,
    @pStatus            CHAR(1),
    @pPageSize          INT,
    @pPageNum           INT,
    @pLangCd            VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;   

        SET @pHotelRid          = IIF(@pHotelRid <= 0, NULL, @pHotelRid);
        SET @pRoomRid           = IIF(@pRoomRid <= 0, NULL, @pRoomRid);
        SET @pAllotmentGroupRid = IIF(@pAllotmentGroupRid <= 0, NULL, @pAllotmentGroupRid);
        SET @pServiceCounterRid = IIF(@pServiceCounterRid <= 0, NULL, @pServiceCounterRid);
        SET @pPageSize          = IIF(@pPageSize <= 0, 999, @pPageSize);
        SET @pPageNum           = IIF(@pPageNum <= 0, 1, @pPageNum);
        SET @pLangCd            = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pStatus            = NULLIF(@pStatus, '');

        WITH tResult AS (
            SELECT  ahd.RowId ,
                    ahd.wAllotmentGroupRid ,
                    wHotelName  = h.wName,
                    wHotelRoomName  = hr.wName,
                    wAllotmentGroupName = ag.wName,
                    ahd.wDate ,
                    ahd.wCurrCode ,
                    ahd.wRoomPrice ,
                    ahd.wBreakfastPrice ,
                    ahd.wRoomCost ,
                    ahd.wExtraBedPrice,
                    ahd.wIsCustomized ,
                    ahd.wStatus ,
                    wAllotmentStatus = IIF(ahd.wStatus = 'A', 'P', 'C'),
                    ahd.wCrtDt ,
                    ahd.wCrtBy ,
                    ahd.wUpdDt ,
                    ahd.wUpdBy ,
                    ahd.wAllotmentQty ,
                    ahd.wBookedQty ,
                    ahd.wExtraQty,
                    ahd.wOnHoldQty, -- 停用數量
                    wRoomsLeft = ( ahd.wAllotmentQty + ahd.wExtraQty ) - ahd.wOnHoldQty - ahd.wBookedQty, -- 剩餘房額 = 房間配額 + 額外房 - 停用 - 已訂
                    wUpdByCName = IIF(@pLangCd = 'en-GB', upd_u.wName, upd_u.wCName),
                    wCreatedByCName = IIF(@pLangCd = 'en-GB', crt_u.wName, crt_u.wCName)
            FROM dbo.eAllotmentHotelDaily ahd WITH(NOLOCK)
            INNER JOIN dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = ahd.wRoomRid
            INNER JOIN dbo.mHotel h WITH(NOLOCK) ON h.RowID = hr.wHotelRid
            INNER JOIN dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ahd.wAllotmentGroupRid
            LEFT JOIN dbo.mAllotmentGroupDtl agd WITH(NOLOCK) ON (@pServiceCounterRid IS NOT NULL AND agd.wAllotmentGroupRid = ag.RowID) -- 如果@pServiceCounterRid IS NULL，不Join dbo.mAllotmentGroupDtl
            LEFT JOIN RollsMary.dbo.mUsr upd_u WITH(NOLOCK) ON upd_u.RowID = ahd.wUpdBy
            LEFT JOIN RollsMary.dbo.mUsr crt_u WITH(NOLOCK) ON crt_u.RowID = ahd.wCrtBy
            WHERE ( @pStatus IS NULL OR @pStatus = ahd.wStatus )
                AND ( @pRoomRid IS NULL OR @pRoomRid = ahd.wRoomRid  )
                AND ( @pHotelRid IS NULL OR @pHotelRid = hr.wHotelRid )
                AND ( @pAllotmentGroupRid IS NULL OR @pAllotmentGroupRid = ahd.wAllotmentGroupRid )
                AND ( @pServiceCounterRid IS NULL OR @pServiceCounterRid = agd.wCounterRid )
                AND ( @pFromDate IS NULL OR @pFromDate <= ahd.wDate )
                AND ( @pToDate IS NULL OR @pToDate >= ahd.wDate )
        ),
        tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )
        
        SELECT  tResult.* ,
                wRecordCount
        FROM tResult , tCount
        ORDER BY wDate DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);
    END;
GO
