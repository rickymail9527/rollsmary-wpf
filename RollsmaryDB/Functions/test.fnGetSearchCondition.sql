SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [test].[fnGetSearchCondition] (@pXML XML)
RETURNS @sSearchCondition TABLE (
    wFieldName VARCHAR(100),
    wType		VARCHAR(20),
    wCondition VARCHAR(20),
    wValue	NVARCHAR(100)
)
AS
BEGIN
    INSERT INTO @sSearchCondition
    SELECT
	   doc.col.value('@wFieldName', 'varchar(100)') wFieldName,
	   doc.col.value('@wType', 'varchar(20)') wType,
	   doc.col.value('@wCondition', 'varchar(20)') wCondition,
	   doc.col.value('@wValue', 'nvarchar(100)') wValue
    FROM @pXML.nodes('/DataSet/Record')doc(col);

    RETURN;
END;

GO
