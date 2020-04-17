SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEndPointByCageCodeIn](
@pCageCodeIn		VARCHAR(14)
) 
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE(
		wLocationGrp varchar(15),
		wValue nvarchar(3000)
	)

	INSERT INTO @sRtn
	(
	    wLocationGrp,
	    wValue
	)
	SELECT TOP 1 mc2.wLocationGrp, mst.wValue
	FROM dbo.mCage mc
	INNER JOIN dbo.mCompany mc2 ON mc2.wCompNo = mc.wCompNo
	INNER JOIN dbo.mSysTable mst ON mst.wLocationGrp = mc2.wLocationGrp AND mst.wItemCode = 'UPDATE_ENDPOINT'
	WHERE
		mc.wStatus = 'A' AND mc.wCageCodeIn = @pCageCodeIn

	IF (SELECT count(1) FROM @sRtn) < 1 AND ISNULL(@pCageCodeIn,'') <> '' BEGIN
		INSERT INTO @sRtn
		(
		    wLocationGrp,
		    wValue
		)
		SELECT TOP 1 mst.wLocationGrp, mst.wValue
		FROM dbo.mSysTable mst
		WHERE
			mst.wLocationGrp = ''
			AND mst.wItemCode = 'UPDATE_ENDPOINT'
	END

	SELECT wLocationGrp, wValue FROM @sRtn

END
GO
