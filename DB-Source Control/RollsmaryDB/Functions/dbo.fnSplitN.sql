SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE FUNCTION [dbo].[fnSplitN]
(
    --@sInputList varchar(8000),
	@sInputList nvarchar(4000),
    @sDelimiter varchar(8000) = ','
)
RETURNS @sList TABLE
(
    RowId int IDENTITY(1, 1),
    --item varchar(8000)
	item nvarchar(4000)
)
AS
BEGIN
    --DECLARE @sItem AS varchar(8000);
	DECLARE @sItem AS nvarchar(4000);
    WHILE CHARINDEX(@sDelimiter, @sInputList, 0) <> 0
    BEGIN
        SELECT @sItem = LTRIM(RTRIM(SUBSTRING(@sInputList, 1, (CHARINDEX(@sDelimiter, @sInputList, 0) - 1)))),
                @sInputList = LTRIM(RTRIM(SUBSTRING(@sInputList, (CHARINDEX(@sDelimiter, @sInputList, 0) + LEN(@sDelimiter)), LEN(@sInputList))));
        INSERT INTO @sList SELECT @sItem;
    END;
    INSERT INTO @sList SELECT @sInputList;
    RETURN;
END


GO
