SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptRoomEventLst]
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  RowID,
                wName ,
                wCode,
                wStartDate,
                wEndDate,
                wBookingStartDate,
                wBookingEndDate,
                wType ,
                wColorRGB,
                wStatus
        FROM dbo.mEvent
        WHERE wStatus = 'A';
    END;
GO
