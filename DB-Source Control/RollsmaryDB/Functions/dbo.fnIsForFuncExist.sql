SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnIsForFuncExist]
(
	@pSearchForFunc		varchar(200),
	@pDbForFunc			varchar(200)
)
RETURNS int
AS
BEGIN
	DECLARE @sRtn AS int = 0;
	DECLARE @sSearch AS TABLE
	(
		wForFunc varchar(10)
	);

	DECLARE @sDb AS TABLE
	(
		wForFunc varchar(10)
	);


	INSERT INTO @sSearch(wForFunc)
		SELECT item FROM [dbo].[fnSplit](@pSearchForFunc,',')

   INSERT INTO @sDb(wForFunc)
		SELECT item FROM [dbo].[fnSplit](@pDbForFunc,',')

	SELECT @sRtn = COUNT(*)
		FROM @sSearch AS s INNER JOIN
			@sDb As d ON s.wForFunc = d.wForFunc
		WHERE ISNULL(s.wForFunc, '') <> ''

	RETURN @sRtn;
END
GO
