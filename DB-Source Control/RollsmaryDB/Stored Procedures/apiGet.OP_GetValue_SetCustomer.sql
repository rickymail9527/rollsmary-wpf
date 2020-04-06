SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_SetCustomer]
	/*
		版面:	
		Remark: 

		exec [apiGet].[OP_GetValue_SetCustomer] N'<DataSet><Record wKey="1000010209" wTableName="mAgent"/>
			<Record wKey="1000049594" wTableName="mAgent"/>
			<Record wKey="3000010218" wTableName="mAgent"/>
			<Record wKey="1000000124" wTableName="mUsr"/>
			<Record wKey="1000000000" wTableName="mUsr"/>
			</DataSet>'
			
	*/

	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    wTableName  VARCHAR(30),
	    wKey		VARCHAR(50)
	)

	DECLARE @sRtnList TABLE (
	    wTableName   VARCHAR(30),
	    wKey		 VARCHAR(50),
		wValueFirst  NVARCHAR(100),
		wValueSecond NVARCHAR(100),
		wValueThird  NVARCHAR(100),
		wValueForth	NVARCHAR(100),
		wValueSix	 NVARCHAR(100),
		wValueSeven	NVARCHAR(100)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(wTableName,wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName VARCHAR(30),
		wKey  VARCHAR(50)
	)

	--mAgent
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueForth,wValueSix,wValueSeven)
		SELECT DISTINCT t.wTableName AS  wTableName, a.wAgentCodeIn AS wKey, a.wCName AS wValueFirst, a.wAgentCode_Display AS wValueSecond,a.wAgentCode AS wValueThird,a.wEName AS  wValueForth,a.wAgentCode_Old AS wValueSix,a.wAgentCode_Src AS wValueSeven
		FROM 
			mAgent a
		INNER JOIN @sKeyList t ON t.wKey = a.wAgentCodeIn
		WHERE t.wTableName = 'mAgent'
	END
    
    --mUsr
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, u.RowId AS wKey, u.wCName AS wValueFirst, u.wName AS wValueSecond,NULL AS wValueThird
		FROM 
			mUsr u
		INNER JOIN @sKeyList t ON t.wKey = u.RowId
		WHERE t.wTableName = 'mUsr'
	END
    


	--return
	SELECT *  FROM @sRtnList;
END



GO
