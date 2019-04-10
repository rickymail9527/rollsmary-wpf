SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetChip_ByCompNo] (
	@pCompNo INT
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT DISTINCT 
			mch.wChipCode,
			mch.wCName,
			mch.wEName,
			STUFF((SELECT DISTINCT ',' + wCurrCode FROM dbo.mRollCombo WHERE (
			wChipCode=mch.wChipCode AND dbo.mRollCombo.wLocationGrp = mc.wLocationGrp AND (wPlayType = 'LIVE' OR wPlayType = '')) FOR XML PATH ('')),1,1,'') AS wCurrCodeRelate
		FROM mChip mch 
		INNER JOIN dbo.mCompany mc ON mch.wCompNo = mc.wCompNo
		INNER JOIN dbo.mRollCombo mrc ON mrc.wChipCode = mch.wChipCode AND mrc.wLocationGrp = mc.wLocationGrp 
		WHERE mch.wStatus = 'A' AND mc.wCompNo = @pCompNo AND mrc.wShowType IN ('', 'E') AND (wPlayType = 'LIVE' OR wPlayType = '')
END



GO
