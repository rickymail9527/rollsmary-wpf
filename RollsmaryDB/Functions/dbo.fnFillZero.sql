SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  FUNCTION [dbo].[fnFillZero]
	(
	@pNum int,
	@pDigit int
	)
RETURNS varchar(50)
AS
	BEGIN
		
	RETURN right(Replicate('0',@pDigit) + Convert(varchar, @pNum), @pDigit)
	END

GO
