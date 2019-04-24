SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGift]
(
	@pGiftType VARCHAR(10),
	@pName NVARCHAR(60),
	@pStatus VARCHAR(1)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @pGiftType = ISNULL(@pGiftType, '');
	SET @pName = ISNULL(@pName, '');
	SET @pStatus = ISNULL(@pStatus, '');


	SELECT g.RowID, g.wName, g.wCurDateTime, g.wValue, g.wGiftType, g.wRemark, g.wStatus, g.wUpdBy, mu.wCName AS wUpdByCName, g.wUpdDt FROM mGift g
	INNER JOIN dbo.mUsr mu
	ON g.wUpdBy = mu.RowID
	WHERE (@pGiftType = '' OR g.wGiftType = @pGiftType) AND
			(@pName = '' OR g.wName LIKE '%'+@pName+'%') AND
			(@pStatus = '' OR g.wStatus = @pStatus)


END
GO
