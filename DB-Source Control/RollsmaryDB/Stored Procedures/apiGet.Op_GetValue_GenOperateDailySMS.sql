SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[Op_GetValue_GenOperateDailySMS]
	/*
	版面:	營運每日訊息表
	Remark: 生成短信提示, @OnGenSMSData function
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
		wValue  NVARCHAR(3000),
		wValue1 NVARCHAR(100),
		wValueAgentCode NVARCHAR(100),	
		wValueSort1 NVARCHAR(100),	
		wValueSort2 NVARCHAR(100),	
		wValueSort3 NVARCHAR(100)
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

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mAgent') > 0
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
	      
			INSERT INTO @sRtnList( wTableName, wKey, wValue,wValue1,wValueAgentCode,wValueSort1,wValueSort2,wValueSort3 )
			 SELECT 'mAgent', A.wAgentCodeIn ,A.wCName,A.wAgentCodeIn,A.wAgentCode,A.wSort1,A.wSort2,A.wSort3
					 FROM mAgent AS A 
					INNER JOIN  @sItemList  AS k  ON  K.item = A.wAgentCodeIn						
				GROUP BY  A.wAgentCodeIn ,A.wCName,A.wAgentCodeIn,A.wAgentCode,A.wSort1,A.wSort2,A.wSort3
		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mUsr') > 0
		BEGIN		      
			INSERT INTO @sRtnList( wTableName, wKey, wValue)
			 SELECT 'mUsr',K.wKey ,ISNULL( A.wCName,'') FROM mUsr AS A 
					INNER JOIN  @sKeyList  AS k  ON  K.wKey = A.RowID						
				WHERE k.wTableName = 'mUsr'
				GROUP BY K.wKey ,ISNULL( A.wCName,'');
		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mCage') > 0
		BEGIN
			INSERT INTO @sRtnList( wTableName, wKey,wValue, wValue1)
				SELECT 'mCage',K.wKey ,A.wCompNo,ISNULL( A.wCageCodeIn,'') FROM mCage AS A 
					INNER JOIN  @sKeyList  AS k  ON   A.wCompNo	=dbo.fnGetMainCompNo(null,K.wKey) 					
					WHERE k.wTableName = 'mCage'
					GROUP BY K.wKey ,A.wCompNo,ISNULL( A.wCageCodeIn,'');

		END
		   
	INSERT INTO @sRtnList( wTableName, wKey, wValue)
		SELECT 'mSysTable', A.wItemCode ,ISNULL( A.wValue,'') FROM mSysTable AS A 					
		WHERE A.wItemCode IN ('COMPANY_GROUP','COMPANY_GROUP_ID')


	SELECT * FROM @sRtnList

END
GO
