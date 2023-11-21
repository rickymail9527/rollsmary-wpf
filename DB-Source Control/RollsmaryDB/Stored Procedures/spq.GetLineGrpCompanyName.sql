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
SELECT clg.RowID, clg.wCompNo, clg.wCageCodeIn, clg.wLineGrp, clg.wEffectYearMth, clg.wExpireYearMth, clg.wSettleExcludeLineGrp, clg.wSettleSetCopyTo, 
       clg.wInstantComm, clg.wHaveCounter, clg.wCounterExcludeLineGrp, clg.wSwitchSiteTo, clg.wLineGrpCompCName, clg.wPlaceExcludeLineGrp, clg.wLineGrpCompEName, 
       clg.wIsTelbSite, clg.wCompCName_IOU, clg.wCompCName_Agent, clg.wIsExternalLineGrp, wShift = (SELECT TOP 1 wShift FROM dbo.eCompShift WHERE wCompNo =  clg.wCompNo AND wCageCodeIn = clg.wCageCodeIn ORDER BY wStartDateTime DESC)
FROM  dbo.mCompanyLineGrp clg
WHERE clg.wCompNo = @pCompNo
		AND clg.wExpireYearMth = ''
		AND clg.wLineGrp = @pLineGrp
END
GO
