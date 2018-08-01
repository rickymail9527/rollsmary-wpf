SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetGift_ByGiftType]
(
	@pGiftType VARCHAR(10)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @pGiftType = ISNULL(@pGiftType, '');


	SELECT g.RowID, g.wName, g.wCurDateTime, g.wValue, g.wGiftType, g.wRemark, g.wStatus
	FROM mGift g
	
	WHERE (@pGiftType = '' OR g.wGiftType = @pGiftType) AND
			(g.wStatus = 'A')


END
GO
