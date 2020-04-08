SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBooking]
    @pBookingRid BIGINT 
AS
    BEGIN
        SET NOCOUNT ON;
	
        SELECT  RowID ,
                wBookingType ,
                wRefNo ,
                wGUID = [GUID],
                wReqCounterRid ,
                wDebitCounterRid ,
                wReqAgentCodeIn ,
                wDebitAgentCodeIn ,
                wReqCustomerRid ,
                wDebitCustomerRid ,
                wReqDepartment ,
                wReqUserRid ,
                wAsstBooker ,
                wAssBookerTel ,
                wApprovalAgentCodeIn ,
                wDebitDt ,
                wExpDt ,
                wCancelDebitDt ,
                wCancelReasonCd ,
                wOtherReason ,
                wCancelBy ,
                wCancelDt ,
                wCrtDt ,
                wCrtBy ,
                wUpdDt ,
                wUpdBy ,
                wUseTravelPkg,
                wTravePkgRid ,
                wEventCodeRid ,
                wAsstBookerEmail ,
                wDeptFollwedCd ,
                wStaffFollwedRid ,
                wStaffTelephone ,
                wOwnerAuthTelephone ,
                wDepositAmt ,
                wGiftReasonCd,
                wDepositDebitDt, -- 按金扣數日期
                wBookingStatus,
                wCoordinator,
                wIsUser,
                wUser,
                wProgramCentreRid
        FROM    dbo.eBooking
        WHERE   @pBookingRid = RowID
    END;
GO
