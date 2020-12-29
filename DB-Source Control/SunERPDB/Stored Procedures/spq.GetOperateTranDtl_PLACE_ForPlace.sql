SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetOperateTranDtl_PLACE_ForPlace]
/*
	版面:	營運確認
	Remark: 用於讀於RollsMary_Operate 的Table: mAgent, mUsr,mCompany @ function

	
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
	--SELECT * FROM @sKeyList
	--只需要mCompany的原因是Where 條件中只有mCompany，不影響Count
	--IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mAgent')>0
	--	BEGIN		      
	--		INSERT INTO @sRtnList( wTableName, wKey, wValue,wValue1)
	--			SELECT 'mAgent', A.wAgentCodeIn,ISNULL( A.wAgentCode,''),ISNULL( A.wAgentCode_Display,'')  FROM dbo.mAgent AS A 
	--				LEFT JOIN @sKeyList AS B ON A.wAgentCodeIN=B.wKey
	--				WHERE B.wTableName='mAgent'    
	--			GROUP BY   A.wAgentCodeIn,ISNULL( A.wAgentCode,''),ISNULL( A.wAgentCode_Display,'')         
	--	END 

	--IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mUsr')>0
	--	BEGIN		      
	--		INSERT INTO @sRtnList( wTableName, wKey, wValue)
	--		 SELECT 'mUsr',K.wKey ,ISNULL( A.wCName,'') FROM mUsr AS A 
	--			INNER JOIN  @sKeyList  AS k  ON  K.wKey = A.RowID										
	--			WHERE k.wTableName = 'mUsr'
	--		GROUP BY K.wKey,ISNULL( A.wCName,'') ;
	--	END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mCompany')>0
		BEGIN
			INSERT INTO @sRtnList( wTableName, wKey, wValue)
				SELECT 'mCompany',ISNULL(A.wCompNo,0),ISNULL( A.wHavePlaceStaff,0) FROM RollsMary.dbo.mCompany AS A 
					LEFT JOIN @sKeyList AS B ON A.wCompNo=B.wKey
					WHERE wTableName='mCompany' AND A.wStatus = 'A' AND A.wHaveStaff = 1 AND ISNULL(A.wHavePlaceStaff, 0) > 0
				GROUP BY ISNULL(A.wCompNo,0),ISNULL(A.wStatus,''),ISNULL( A.wHavePlaceStaff,0),ISNULL(A.wHaveStaff,0)      
		END      

	SELECT * FROM @sRtnList

END
GO
