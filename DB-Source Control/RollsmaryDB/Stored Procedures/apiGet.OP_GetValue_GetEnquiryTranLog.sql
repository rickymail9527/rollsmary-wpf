SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_GetEnquiryTranLog]
	/*
	版面:	查询,资料日志查询(運營)
	Remark: 初始化數據時用於讀於RollsMary_Operate 的Table: mAgent, mUsr, mTranLogTable, mCompany

	*/
	@pXML XML
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);
	 --wCompCName,wDataCName,wUpdCName,wAgentCode,wAgentCode_Display,wLineGrp,wAuthByCName
	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue1  NVARCHAR(100),
		wValue2  NVARCHAR(100)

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
	--mCompany
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue1)
			SELECT 
				k.wTableName,c.wCompNo, c.wCName
				FROM  [dbo].[mCompany] AS c INNER JOIN
					  @sKeyList AS k ON  c.wCompNo = CAST(k.wKey as int)
				WHERE k.wTableName = 'mCompany';
	END

	--mTranLogTable
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mTranLogTable') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue1)
			SELECT 
				k.wTableName,tt.wDataCode, tt.wCName
				FROM  [dbo].[mTranLogTable] AS tt INNER JOIN
					  @sKeyList AS k ON  tt.wDataCode = k.wKey
				WHERE k.wTableName = 'mTranLogTable';
	END

	--mAgent
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue1, wValue2)
			SELECT 
				k.wTableName,a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display
				FROM  [dbo].[mAgent] AS a INNER JOIN
					  @sKeyList AS k ON  a.wAgentCodeIn = k.wKey
				WHERE k.wTableName = 'mAgent';
	END


	--mUsr
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue1)
			SELECT 
				k.wTableName,p.RowID, p.wCName
				FROM  [dbo].[mUsr] AS p INNER JOIN
					  @sKeyList AS k ON  p.RowID = k.wKey
				WHERE k.wTableName = 'mUsr';
	END



	--return
	SELECT distinct *  FROM @sRtnList;
END
GO
