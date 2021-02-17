SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnFormatAmtMinV4]
(
/*
	 OP#32175, OP#34846, OP#35026 格式金額爲K(1KK = 100萬,10KK = 1千萬, 100KK = 1億, 1kkk = 10億 )
	 Update: 2019-12-18_14:26:57

	 select  SUNERP.dbo.fnFormatAmtMinV4(100) --300
	 select  SUNERP.dbo.fnFormatAmtMinV4(900) --900
	 select  SUNERP.dbo.fnFormatAmtMinV4(1000) --1千
	 	 select  SUNERP.dbo.fnFormatAmtMinV4(1500) --1千500
	 select  SUNERP.dbo.fnFormatAmtMinV4(1000000) --1百萬
	 select  SUNERP.dbo.fnFormatAmtMinV4(10000000) --1千萬
	 	 select  SUNERP.dbo.fnFormatAmtMinV4(15000000) --1.5千萬
	 select  SUNERP.dbo.fnFormatAmtMinV4(100000000) --1億
	 select  SUNERP.dbo.fnFormatAmtMinV4(1000000000) --10億
	 select  SUNERP.dbo.fnFormatAmtMinV4(1500000000) --15億
	 select  SUNERP.dbo.fnFormatAmtMinV4(13300000) --1千萬3百萬
*/
	@pAmt NUMERIC(18,4)
)
RETURNS VARCHAR(20)
AS
BEGIN
	DECLARE @sFormat VARCHAR(20);

	DECLARE @sK DECIMAL(18,4) = 1000, --K = 1千  1K
			@sKK DECIMAL(18,4) = 1000000,--1000K = 1百萬  1KK
			@sKKK DECIMAL(18,4) = 1000000000; --1000百萬 = 10億  

    IF @pAmt >= @sKKK
	BEGIN
		SET @sFormat = FORMAT(CONVERT(int,@pAmt / @sKKK),'N0') + 'KKK' + IIF(@pAmt % @sKKK > 0,'+','');
	END
	ELSE IF @pAmt >= @sKK
	BEGIN
		SET @sFormat = FORMAT(CONVERT(int, @pAmt / @sKK),'N0') + 'KK' + IIF(@pAmt % @sKK > 0,'+','');
	END
	ELSE IF @pAmt >= @sK
	BEGIN
		SET @sFormat = FORMAT(CONVERT(int,@pAmt / @sK),'N0') + 'K'  + IIF(@pAmt % @sK > 0,'+','');
	END
	ELSE 
	BEGIN
		SET @sFormat = FORMAT(@pAmt,'N0') 
	END

	RETURN  @sFormat;
END

GO
