SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[OP_GetValue_GetOperateGameSiteLst]
/*
	版面:	營運管理Dtl
	Remark:	用於初始化數據時查找mCompany	 @OP_GetOperateGameSiteLst function

*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue  NVARCHAR(100)
	
	);


	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(wTableName, wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName NVARCHAR(30),
		wKey	NVARCHAR(100)
	);

	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 'mCompany',a.wCompNo,a.wHavePlaceStaff
				 FROM mCompany AS a 
				INNER JOIN @sKeyList AS b ON a.wCompNo=b.wKey 
				WHERE wTableName='mCompany' AND a.wStatus = 'A'
				GROUP BY a.wCompNo,a.wHavePlaceStaff
	END



	SELECT *  FROM @sRtnList;
END




GO
