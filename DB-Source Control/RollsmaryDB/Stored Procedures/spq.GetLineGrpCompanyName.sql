SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetLineGrpCompanyName]
(
  /*
    版面：Queue SMS
    exec [spq].[GetLineGrpCompanyName] 10,''
  */
  	@pCompNo INT,
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
SELECT RowID, wCompNo, wCageCodeIn, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, 
       wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, 
       wIsTelbSite, wCompCName_IOU, wCompCName_Agent, wIsExternalLineGrp
FROM dbo.mCompanyLineGrp
WHERE wCompNo = @pCompNo
		AND wExpireYearMth = ''
		AND wLineGrp = @pLineGrp

END
GO
