SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_XmlToJson]
(
	@pXmlData xml
)
RETURNS nvarchar(max)
AS
BEGIN
	DECLARE @tmp nvarchar(max);
	SELECT @tmp = STUFF
		(
			(SELECT theline FROM
					(SELECT ',' + ' {' + STUFF(
							(SELECT ',"' + COALESCE(b.c.value('local-name(.)', 'NVARCHAR(255)'),'') + '":' +
									(CASE WHEN b.c.value('count(*)','int')=0 
									THEN dbo.fn_JsonEscape(b.c.value('text()[1]','NVARCHAR(MAX)'))
										ELSE dbo.fn_XmlToJson(b.c.query('*')) 
									END)
								FROM x.a.nodes('*') b(c)
								FOR XML PATH(''),TYPE).value('(./text())[1]','NVARCHAR(MAX)')
							   ,1 ,1 ,'') + '}'
						FROM @pXmlData.nodes('/*') x(a)
					) JSON(theLine)
				FOR XML PATH(''),TYPE).value('.','NVARCHAR(MAX)')
		,1 ,1 ,'');

	RETURN @tmp;
END

GO
