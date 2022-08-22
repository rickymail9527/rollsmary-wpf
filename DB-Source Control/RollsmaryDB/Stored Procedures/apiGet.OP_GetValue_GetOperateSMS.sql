SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[OP_GetValue_GetOperateSMS]
/*
	版面：營運每日訊息表
	用於讀於RollsMary_Operate 的Table: mAgent, mUsr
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
		wValue  NVARCHAR(100),
		wValueDis  NVARCHAR(100),
		wValueCode  NVARCHAR(100),
		wValueTel  NVARCHAR(100)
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


	--mUsr u ON u.RowID = eOperateTranSMS.wUpdBy
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,u.RowID, u.wCName
				FROM  [dbo].[mUsr] AS u INNER JOIN
					  @sKeyList AS k ON  u.RowID = k.wKey
				WHERE k.wTableName = 'mUsr'
				GROUP BY k.wTableName,u.RowID, u.wCName;
	END


	--mAgent ag ON ag.wAgentCodeIn = eOperateTranSMS.wAgentCodeIn
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
  			DECLARE @sItemList TABLE(
				item   NVARCHAR(100)
			);

			DECLARE @sKey NVARCHAR(100)

			DECLARE curSend CURSOR FOR 
			SELECT k.wKey FROM @sKeyList AS k WHERE k.wTableName = 'mAgent'
			OPEN curSend 
			FETCH NEXT FROM curSend INTO @sKey
			WHILE @@FETCH_STATUS = 0 BEGIN
				INSERT INTO @sItemList(item)
				SELECT item 
				FROM dbo.fnSplit(@sKey, ';') 
				WHERE ISNULL(item, '') <> ''

				FETCH NEXT FROM curSend INTO @sKey
			END 
				CLOSE curSend
				DEALLOCATE curSend
   
		INSERT INTO @sRtnList(wTableName, wKey, wValue, wValueDis, wValueCode, wValueTel)
			SELECT 
				 'mAgent', a.wAgentCodeIn, a.wCName, a.wAgentCode_Display, a.wAgentCode, a.wTelSMS
				FROM  [dbo].[mAgent] AS a INNER JOIN
					  @sItemList AS k ON  a.wAgentCodeIn = k.item				
				GROUP BY  a.wAgentCodeIn, a.wCName, a.wAgentCode_Display, a.wAgentCode, a.wTelSMS;
	END

	--return
	SELECT *  FROM @sRtnList;
END



GO
