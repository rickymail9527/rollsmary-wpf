SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create FUNCTION [dbo].[fnIsForLocationExist]
(
	@pSearchForLocation		nvarchar(200),
	@pDbForLocation			nvarchar(200)
)
RETURNS int
AS
BEGIN
	DECLARE @sRtn AS int = 0;
	DECLARE @sSearch AS TABLE
	(
		wLocation varchar(30)
	);

	DECLARE @sDb AS TABLE
	(
		wLocation varchar(30)
	);


	INSERT INTO @sSearch(wLocation)
		SELECT item FROM [dbo].[fnSplit](@pSearchForLocation,',')

   INSERT INTO @sDb(wLocation)
		SELECT item FROM [dbo].[fnSplit](@pDbForLocation,',')

	SELECT @sRtn = COUNT(*)
		FROM @sSearch AS s INNER JOIN
			@sDb As d ON s.wLocation = d.wLocation
		WHERE ISNULL(s.wLocation, '') <> ''

	RETURN @sRtn;
END
GO
