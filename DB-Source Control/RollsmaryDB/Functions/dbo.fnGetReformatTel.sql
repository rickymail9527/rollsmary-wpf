SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Batch submitted through debugger: SQLQuery1.sql|7|0|C:\Users\lego.ACS\AppData\Local\Temp\~vs5087.sql
CREATE  FUNCTION [dbo].[fnGetReformatTel]
	(
	@pStr nvarchar(150)
	)
RETURNS nvarchar(150)
AS
	BEGIN
		Declare @sStrLen  nvarchar(150) 
		Declare @sNewStr nvarchar(150)
		Declare @sAcceptChar nvarchar(20)
		Declare @sPointer int
		set @sNewStr=''
		if len(@pStr)=0 
			return ''
		set @sStrLen=len(@pStr)		
		set @sPointer=1		
		set @sAcceptChar =N'+-1234567890,; '
sLoop:
		if charindex(substring(@pStr, @sPointer,1), @sAcceptChar )>0
		begin
			set @sNewStr=@sNewStr + substring(@pStr, @sPointer,1)
		end
		set @sPointer=@sPointer+1
		if @sPointer<=@sStrLen 
			goto sLoop

	RETURN @sNewStr
	END


GO
