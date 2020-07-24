SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetValue_OperateCompDtl]
	/*
	版面:	營運公司管理,營運公司管理Dtl,營運公司管理Dtl->營運公司股東Dtl
	Remark: 初始化數據時用於讀於RollsMary_Operate 的Table: mAgent, mUsr, @GetOperateCompDtl function
	
	*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	/*
		left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
		Left Join mUsr p on p.RowId = oc.wUpdBy
	*/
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
	--mUsr
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,u.RowID, u.wCName
				FROM  [dbo].[mUsr] AS u INNER JOIN
					  @sKeyList AS k ON  u.RowID = k.wKey
				WHERE k.wTableName = 'mUsr';
	END

	--mAgent
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName, a.wAgentCodeIn, a.wAgentCode_Display 
				FROM  [dbo].[mAgent] AS a INNER JOIN
					  @sKeyList AS k ON  a.wAgentCodeIn = k.wKey
				WHERE k.wTableName = 'mAgent';

	END

	--return
	SELECT *  FROM @sRtnList;
END

GO
