SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBirthday]
	@pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;	  	
				
    SELECT 
        RowID,
        wVIPPersonRid,
        wYear,
        wIsLeapMonth,
        wGiftType,
        wRegion,
        wFollowDeptRid,
        wFollowTeamRid,
        wFollowUsrRid,
        wIsPushWeChat,
        wIsRefusedContact,
        wPresetGiftDt,
        wCreditAmt,
        wApprovedStatus,
        wGiftStatus,
        wSMSStatus,
        wStatus,
        wCrtBy,
        wCrtDt,
        wUpdBy,
        wUpdDt
    FROM dbo.eBirthday
    WHERE @pRowID = RowID                                                 
END;
GO
