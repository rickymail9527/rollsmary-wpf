SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spq].[GetTelebetCompanySiteList]
	
AS
BEGIN
	SET NOCOUNT ON;

		SELECT RowID,
		   wCompNo,
		   wCageCodeIn,
		   wLineGrp,
		   wEffectYearMth,
		   wExpireYearMth,
		   wSettleExcludeLineGrp,
		   wSettleSetCopyTo,
		   wInstantComm,
		   wHaveCounter,
		   wCounterExcludeLineGrp,
		   wSwitchSiteTo,
		   wLineGrpCompCName,
		   wPlaceExcludeLineGrp,
		   wLineGrpCompEName,
		   wIsTelbSite,
		   wCompCName_IOU,
		   wCompCName_Agent,
		   wIsExternalLineGrp 
		   FROM RollsMary.dbo.mCompanyLineGrp 
		   WHERE wExpireYearMth=''	AND wLineGrp=''	AND wIsTelbSite='Y'
   
END

GO
