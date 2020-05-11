SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[FormatNumber] (
	/*
		Select dbo.FormatNumber(2123230.054878, default, 0)
		Select dbo.FormatNumber(2123230.067878,  0, 0)
		Select dbo.FormatNumber(2123230.067878,  1, 1)
	*/
	-- Round to 5 dec places
    @pNumber decimal(38,4) = 0,
	@pDecPlaces int = 4,
	@pTruncate int =0
)   RETURNS varchar(256)
AS  
BEGIN 
	
	Declare @fmtxt varchar(100)
	Declare @sNumStr varchar(100), @sHeadStr varchar(100), @sDecmialStr varchar(100), @sDecmialLoc int
	Declare @sNum numeric(38,15)
	Set @sNumStr = convert(varchar(30), Round(@pNumber, @pDecPlaces, @pTruncate))
	Set @sDecmialLoc = CHARINDEX('.', @sNumStr)
	Set @sHeadStr = substring(@sNumStr, 1, @sDecmialLoc - 1)
	Set @sDecmialStr = replace(rtrim(replace(substring(@sNumStr, @sDecmialLoc + 1, 20),'0',' ')),' ','0')
	SET @fmtxt = isnull(replace(convert(varchar,convert(Money, @sHeadStr),1),'.00',''),'') + (CASE WHEN @sDecmialStr <> '' THEN '.' + @sDecmialStr ELSE '' END); 
	RETURN  @fmtxt
 
END



GO
