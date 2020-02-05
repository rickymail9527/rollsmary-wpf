SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetReqBookingQty]
    @pUserRid BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sToday DATE = dbo.fnUTC8Now();

        SELECT wUserRid,
               wProgressQty = IIF(@sToday <= wExpirationDate, wProgressQty, 0)
        FROM dbo.eReqBookingFilterLog WITH(NOLOCK)
        WHERE wUserRid = @pUserRid;
    END
GO
