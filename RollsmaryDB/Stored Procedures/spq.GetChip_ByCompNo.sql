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
		STUFF((SELECT DISTINCT ',' + wCurrCode FROM dbo.mRollCombo WHERE (wChipCode=mch.wChipCode AND mrc.wLocationGrp = mc.wLocationGrp) FOR XML PATH ('')),1,1,'') AS wCurrCodeRelate,
		STUFF((SELECT DISTINCT ',' + wPlayType FROM dbo.mRollCombo WHERE (wChipCode=mch.wChipCode AND mrc.wLocationGrp = mc.wLocationGrp) FOR XML PATH ('')),1,1,'') AS wPlayTypeRelate
	FROM dbo.mChip mch 
	INNER JOIN dbo.mCompany mc ON mch.wCompNo = mc.wCompNo
	INNER JOIN dbo.mRollCombo mrc ON mrc.wChipCode = mch.wChipCode AND mrc.wLocationGrp = mc.wLocationGrp 
	WHERE mch.wStatus = 'A' AND mc.wCompNo = @pCompNo AND mrc.wShowType IN ('', 'E', 'BX', 'BE')
		AND (mrc.wCompNoAvailable = '' OR CHARINDEX(CAST(mc.wCompNo AS VARCHAR(2)),mrc.wCompNoAvailable) > 0 )
	ORDER BY mch.wChipCode
END



GO
