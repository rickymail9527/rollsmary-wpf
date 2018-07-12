SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- ALTER date: <ALTER Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnReplaceTagString]
(
	@pContent NVARCHAR(4000)
	,@pTag NVARCHAR(100)
	,@pTagValue NVARCHAR(4000)
)
RETURNS NVARCHAR(4000)
AS
BEGIN
	IF CHARINDEX(@pTag,@pContent) > 0
	BEGIN
		SET @pContent = REPLACE(@pContent,@pTag,isnull(@pTagValue,''))
	END

	RETURN ISNULL(@pContent,'')

END


GO
