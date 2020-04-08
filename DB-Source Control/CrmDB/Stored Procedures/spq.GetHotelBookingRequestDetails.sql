SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetHotelBookingRequestDetails] ( @RowID BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        SELECT  RowID ,
                [wRequestNo] ,
                [wReqCounterRid] ,
                [wDebitCounterRid] ,
                [wReqAgentCodeIn] ,
                [wDebitAgentCodeIn] ,
                [wReqCustomerRid] ,
                [wDebitCustomerRid] ,
                [wReqDepartment] ,
                [wReqUserRid] ,
                [wAsstBooker] ,
                [wAssBookerTel] ,
                [wApprovalAgentCodeIn] ,
                [wRegion] ,
                [wNumberOfRoom] ,
                [wStartDate] ,
                [wEndDate] ,
                [wDayOfStay] ,
                [wHotelCodeSCV] ,
                [wIsAgentHotel] ,
                [wBedType] ,
                [wLockCounterRid] ,
                [wStatus] ,
                [wRemark] ,
                [wCrtDt] ,
                [wCrtBy] ,
                [wUpdDt] ,
                [wUpdBy]
        FROM    eHotelRequest
        WHERE   RowID = @RowID;
    END;




GO
