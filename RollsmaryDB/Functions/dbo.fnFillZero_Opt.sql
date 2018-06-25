SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  FUNCTION [dbo].[fnFillZero_Opt]
	(
		/*
			Select dbo.fnFillZero_Opt(N'公司3', 10, 'Y')
			Select dbo.fnFillZero_Opt('134A8', 10, 'Y')
			Select dbo.fnFillZero_Opt('134A8', 10, 'N')
		*/
		@pStr nvarchar(30),
		@pDigit int,
		@pConvertNumOnly varchar(1)='Y'
	)
RETURNS nvarchar(50)
AS
BEGIN	
	Declare @pRtnVal nvarchar(30)
	IF @pStr = N'' BEGIN
		SET @pRtnVal = @pStr;
	END
	ELSE IF (Select PATINDEX('%[^0-9]%', @pStr)) <>0 BEGIN  
		--- not numeric string
		IF @pConvertNumOnly ='Y' BEGIN
			SET @pRtnVal = @pStr;
		END
		ELSE BEGIN
			SET @pRtnVal = right(Replicate('0',@pDigit) + Convert(nvarchar, @pStr), @pDigit)
		END
	END
	ELSE BEGIN
		--- numeric string
		SET @pRtnVal = right(Replicate('0',@pDigit) + Convert(nvarchar, Cast(@pStr as numeric(20))), @pDigit)
	END
	RETURN @pRtnVal
END


GO
