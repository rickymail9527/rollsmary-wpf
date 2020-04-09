SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- ALTER date: <ALTER Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetBPlayDiffDigit]
(	
	@pCompNo int
)
RETURNS @sList TABLE 
(
	wDiffDigit int,
	wDiffBase int
)
AS
BEGIN

	DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0

	SELECT @sDiffDigit = wValue * -1 FROM mSysTable mst WHERE mst.wItemCode = 'BPLAY_DIFFDIGIT' AND mst.wCompNo = 0

	SELECT @sDiffDigit = wValue * -1 FROM mSysTable mst WHERE mst.wItemCode = 'BPLAY_DIFFDIGIT' AND mst.wCompNo = @pCompNo

	SELECT @sDiffBase = LEFT(CAST('1' as NVARCHAR) + REPLICATE('0', ABS(@sDiffDigit) + 1), ABS(@sDiffDigit) + 1) 
	
	INSERT @sList
	SELECT @sDiffDigit,@sDiffBase

	RETURN;	
END



GO
