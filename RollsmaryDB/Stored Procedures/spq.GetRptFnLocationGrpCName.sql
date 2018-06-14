SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptFnLocationGrpCName]
	@pLocationGrp VARCHAR(15),
	@pLocation NVARCHAR(50) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteView
	AS
	(
		SELECT 
			mc.wCurrCode, wTitle = ISNULL(ml.wTitle,mc.wLocation),mc.wLocation , wLocationGrp = ISNULL(mc.wLocationGrp, ''),
			(CASE WHEN mc.wLocationGrp ='mac01'  THEN 'N' ELSE 'Y' END) as wIsOverseaLocation

		FROM 
			mCompany mc 
		LEFT JOIN 
			mLookUp ml on mc.wLocation=ml.wCode 
		WHERE 
			ml.wType='COUNTRY' 
		and 
			ml.wActive='Y'
		and
			mc.wStatus= 'A'
		GROUP BY 
			mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp
		)
	SELECT TOP 1 @pLocation = wTitle
	FROM cteView
	WHERE ISNULL(@pLocationGrp,'') = '' OR
		  wLocationGrp = @pLocationGrp
END
GO
