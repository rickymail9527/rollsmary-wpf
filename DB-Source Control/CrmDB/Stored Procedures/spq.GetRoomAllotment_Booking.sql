SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRoomAllotment_Booking]
    @pServiceCounterRid BIGINT,
    @pHotelRid          BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pServiceCounterRid = IIF(@pServiceCounterRid <= 0, NULL, @pServiceCounterRid);
        SET @pHotelRid = IIF(@pHotelRid <= 0, NULL, @pHotelRid);

        ;WITH cteAllotmentGroupDtl AS (
            SELECT wAllotmentGroupRid 
            FROM dbo.mAllotmentGroupDtl (NOLOCK)
            WHERE @pServiceCounterRid IS NULL
                OR wCounterRid = @pServiceCounterRid
            GROUP BY wAllotmentGroupRid
        ),
        cteAllotmentHotelDtl AS (
            SELECT ahd.wAllotmentGroupRid
            FROM dbo.eAllotmentHotel ah WITH(NOLOCK)
            INNER JOIN dbo.eAllotmentHotelDtl ahd WITH(NOLOCK) ON ahd.wAllotmentHotelRid = ah.RowID
            WHERE @pHotelRid IS NULL
                OR ah.wHotelRid = @pHotelRid
            GROUP BY ahd.wAllotmentGroupRid
        )

        SELECT  ag.RowID ,
                ag.wCode ,
                ag.wName ,
                wStatus = IIF(ahd.wAllotmentGroupRid IS NULL, 'T', ag.wStatus)
        FROM dbo.mAllotmentGroup ag
        INNER JOIN cteAllotmentGroupDtl agd ON agd.wAllotmentGroupRid = ag.RowID
        LEFT JOIN cteAllotmentHotelDtl ahd ON ahd.wAllotmentGroupRid = ag.RowID;
    END;
GO
