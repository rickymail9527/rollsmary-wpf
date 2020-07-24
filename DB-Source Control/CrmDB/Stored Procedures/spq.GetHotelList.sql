SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelList]
    @pOnlyBaseHotel   CHAR(1) ,
    @pBookingRid    BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        -- 只Select本館酒店
        SET @pOnlyBaseHotel = IIF(@pOnlyBaseHotel = 'Y', 'Y', 'N');
        SET @pBookingRid = IIF(@pBookingRid <= 0, NULL, @pBookingRid);

        IF @pBookingRid IS NOT NULL
        BEGIN 
            SELECT  mh.wSeqNo ,
                    mh.RowID ,
                    mh.wCode ,
                    mh.wName ,
                    mh.wEname ,
                    mh.wJname ,
                    mh.wThname ,
                    mh.wKname ,
                    mh.wRegion,
                    mh.wCurrCode ,
                    mh.wIsBase ,
                    mh.wStatus
            FROM  dbo.mHotel (NOLOCK) mh
            INNER JOIN dbo.eBookingHotel (NOLOCK) bh ON bh.wRegion =mh.wRegion
            WHERE  bh.wBookingRid = @pBookingRid
                AND ( mh.wIsBase = '1' -- 本館酒店
                    OR (@pOnlyBaseHotel = 'N' AND mh.wIsBase <> '1') -- 外館酒店
                )
        END
        ELSE
        BEGIN
            SELECT  mh.wSeqNo ,
                    mh.RowID ,
                    mh.wCode ,
                    mh.wName ,
                    mh.wEname ,
                    mh.wJname ,
                    mh.wThname ,
                    mh.wKname ,
                    mh.wRegion,
                    mh.wCurrCode ,
                    mh.wIsBase ,
                    mh.wStatus
            FROM dbo.mHotel (NOLOCK) mh
            WHERE mh.wIsBase = '1' -- 本館酒店
                OR (@pOnlyBaseHotel = 'N' AND mh.wIsBase <> '1') -- 外館酒店
        END
    END;
GO
