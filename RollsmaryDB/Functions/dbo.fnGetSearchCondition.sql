SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetSearchCondition] (@pXML XML)
RETURNS @sSearchCondition TABLE (
    wFieldName VARCHAR(100),
    wType		VARCHAR(20),
    wCondition VARCHAR(20),
    wValue	NVARCHAR(500),
    wValue_TO	NVARCHAR(500)
)
AS
BEGIN
    INSERT INTO @sSearchCondition
    SELECT
	   doc.col.value('@wFieldName', 'varchar(100)') wFieldName,
	   doc.col.value('@wType', 'varchar(20)') wType,
	   doc.col.value('@wCondition', 'varchar(20)') wCondition,
	   doc.col.value('@wValue', 'nvarchar(500)') wValue,
	   doc.col.value('@wValue_TO', 'nvarchar(500)') wValue_TO
    FROM @pXML.nodes('/DataSet/Record')doc(col)
    WHERE doc.col.value('@wValue', 'nvarchar(500)') <> ''
		OR doc.col.value('@wValue_TO', 'nvarchar(500)') <> '';

    RETURN;
END;



GO
