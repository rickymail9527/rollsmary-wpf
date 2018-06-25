SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[Op_GetValue_GetSMS]
/*
	版面:	SMS查詢(營運)
	Remark: 用於讀於RollsMary_Operate 的Table: mAgent, mUsr, @GetSMS function

	[apiGet].[Op_GetValue_GetSMS] '<DataSet><Record wKey="1000010016" wTableName="mAgent"/><Record wKey="1000010018" wTableName="mAgent"/><Record wKey="1000000253" wTableName="mUsr"/><Record wKey="1000000124" wTableName="mUsr"/></DataSet>'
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
		wValue1 NVARCHAR(100),
		wValue2 NVARCHAR(100)	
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
	--SELECT * FROM @sKeyList

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mAgent')>0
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


			INSERT INTO @sRtnList( wTableName, wKey, wValue,wValue1,wValue2 )
			SELECT 'mAgent',K.item ,ISNULL( A.wLineGrp,''), ISNULL(A.wViewGrp,''),ISNULL(A.wWrittenLang,'') FROM mAgent AS A 
				INNER JOIN  @sItemList  AS k  ON  K.item = A.wAgentCodeIn
				GROUP BY K.item,ISNULL( A.wLineGrp,''), ISNULL(A.wViewGrp,''),ISNULL(A.wWrittenLang,'');
		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mUsr')>0
		BEGIN		      
			INSERT INTO @sRtnList( wTableName, wKey, wValue)
			 SELECT 'mUsr',K.wKey ,ISNULL( A.wCName,'') FROM mUsr AS A 
					INNER JOIN  @sKeyList  AS k  ON  K.wKey = A.RowID										
				WHERE k.wTableName = 'mUsr'
				GROUP BY K.wKey,ISNULL( A.wCName,'') ;
		END 


	SELECT * FROM @sRtnList

END
GO
