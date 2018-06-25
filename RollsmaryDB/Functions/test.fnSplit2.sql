SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [test].[fnSplit2] (
	 @sInputList NVARCHAR(MAX),
	 @sDelimiter VARCHAR(8000) = ','
	)
RETURNS @sList TABLE (
	 RowId INT IDENTITY(1, 1),
	 item NVARCHAR(4000)
	)
AS
	BEGIN
		INSERT	INTO @sList
				( item )
		SELECT
			y.i.value('(./text())[1]', 'nvarchar(4000)')
		FROM
			(
			  SELECT
				x = CONVERT(XML, '<i>' + REPLACE(@sInputList, @sDelimiter, '</i><i>') + '</i>').query('.')
			) AS a
			CROSS APPLY x.nodes('i') AS y ( i );
		RETURN;
	END;


GO
