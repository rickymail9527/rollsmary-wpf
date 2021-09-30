SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE  [spq].[OP_GetValue_GetRptFollower]
(
/*
	版面:	報表->轉碼系統->跟單人報表
	Remark: 用於獲取magent,mLookUp,mCompany 		@ExportExcelReport   function
	exec  [spq].[OP_GetValue_GetRptFollower] '<DataSet><Record wKey="AGENT" wTableName="mLookUp"/><Record wKey="1000010016" wTableName="mAgent"/></DataSet>'
*/
	@pXML XML
)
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

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mLookUp')>0
		BEGIN	
			INSERT INTO @sRtnList
			        ( wTableName, wKey, wValue )		
				SELECT 'mLookUp',A.wCode,A.wTitle FROM dbo.mLookUp AS A 
					INNER JOIN @sKeyList AS B ON a.wCode=b.wKey
				WHERE b.wTableName='mLookUp' AND A.wType = 'OPERATESITE'  AND A.wActive = 'Y'

		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mAgent')>0
		BEGIN	
			INSERT INTO @sRtnList
			        ( wTableName, wKey, wValue ,wValue1)		
				SELECT 'mAgent', A.wAgentCodeIn,A.wAgentCode_Display,a.wCName FROM dbo.mAgent AS A
					INNER JOIN @sKeyList AS B ON A.wAgentCodeIn=B.wKey 
				WHERE B.wTableName='mAgent';

		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName='mCompany')>0
		BEGIN	
			INSERT INTO @sRtnList
			        ( wTableName, wKey, wValue,wValue1,wValue2 )		
				SELECT 'mCompany',A.wCompNo,A.wCName,A.wLocation,a.wLocationGrp FROM dbo.mCompany AS A
					INNER JOIN @sKeyList AS B ON A.wCompNo=B.wKey 
				WHERE B.wTableName='mCompany';

		END 

	SELECT * FROM @sRtnList

END



GO
