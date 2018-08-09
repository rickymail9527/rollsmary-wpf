SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnIsForFuncAllExist]
(
	@pSearchForFunc		varchar(200),
	@pDbForFunc			varchar(200)
)
RETURNS int
AS
BEGIN
	DECLARE @sRtn AS int = 0;
	DECLARE @sCut AS int = 0;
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

	SELECT @sCut = COUNT(*)
		FROM @sSearch
		WHERE ISNULL(wForFunc, '') <> ''

	SELECT @sRtn = COUNT(*)
		FROM @sSearch AS s INNER JOIN
			@sDb As d ON s.wForFunc = d.wForFunc
		WHERE ISNULL(s.wForFunc, '') <> ''
	--相減為0表示存在,不為0表示不存在
	RETURN @sCut-@sRtn;
END
GO
