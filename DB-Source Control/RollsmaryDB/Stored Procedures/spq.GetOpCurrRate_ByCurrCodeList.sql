SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetOpCurrRate_ByCurrCodeList]
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    wCurrCode VARCHAR(3)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO
	    @sKeyList
	SELECT
	    wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wKey VARCHAR(3)
	)

	SELECT 
	    DISTINCT k.wCurrCode, ISNULL([dbo].[fnGetCurrRate](ISNULL(k.wCurrCode, 'HKD'),'HKD',1),1) AS wFxRate
	FROM
	    @sKeyList k
END
GO
