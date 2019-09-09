SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_RptOperate]
	/*
	版面: R#60323,OP#30418 報表 --> 營運系統 -->營運報表 
	Remark: 初始化數據及SaveData時用於讀於RollsMary_Operate 的Table: mAgent, mUsrfunction
	*/

	@pXML  XML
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
		wValueThird  NVARCHAR(100)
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
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, a.wAgentCodeIn AS wKey, a.wCName AS wValueFirst, a.wAgentCode_Display AS wValueSecond,a.wAgentCode AS wValueThird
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
    
	--mLookUp 已經放到RollsMary_Operate裡面
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookUp') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
	    SELECT DISTINCT t.wTableName AS  wTableName, l.wCode AS wKey, l.wTitle AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
	    FROM 
	        mLookUp l INNER JOIN 
		    @sKeyList t ON t.wKey = l.wCode
	WHERE t.wTableName = 'mLookUp' AND
	      l.wType = 'OPERATESITE'
    END

	--return
	SELECT *  FROM @sRtnList;
END


GO
