SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetRoomAllotmentByRoomID]
    (
      @wRoomRid BIGINT ,
      @wIsSpecialDate CHAR(1)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

    -- Insert statements for procedure here
        SELECT  wStartDate ,
                wEndDate
        FROM    eAllotmentHotel
        WHERE   wRoomRid = @wRoomRid
                AND wIsSpecialDate = @wIsSpecialDate;                
    END;





GO
