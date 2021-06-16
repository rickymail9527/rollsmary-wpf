SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_GetSMSOperateCustWinDouble](
	/*
		版面：OP#38774,營運SMS - 客上2倍SMS報數
		Remark: 初始化數據用於讀於RollsMary的Table: mAgent, mSysTable

		DECLARE @sXML XML

		DECLARE	@sKeyList TABLE(
			wTableName  VARCHAR(30),
			wKey		VARCHAR(50)
		)

		INSERT INTO @sKeyList
		(
		    wTableName,
		    wKey
		)
		VALUES
		('mAgent', '1000010209'),
		('mAgent', '1000010224'),
		('mCurrencyPeriod', ''),
		('mSysTable', 'SMS_SUNPEOPLE_OPSMAN_URL'),
		('mSysTable', 'OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID')

		SET @sXML = (
			SELECT skl.wTableName,
				   skl.wKey
			FROM @sKeyList skl
			FOR XML RAW ('Record'), ROOT ('DataSet')
		);	 

		EXEC [apiGet].[OP_GetValue_GetSMSOperateCustWinDouble] @sXML
	*/

	@pXML  XML
)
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
		FROM dbo.mAgent a
		INNER JOIN @sKeyList t ON t.wKey = a.wAgentCodeIn
		WHERE t.wTableName = 'mAgent'
	END

	--mCurrencyPeriod
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrencyPeriod') > 0
	BEGIN
		IF EXISTS(SELECT 1 FROM @sKeyList WHERE wTableName = 'mCurrencyPeriod' AND ISNULL(wKey,'') = '')
		BEGIN
			INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
			SELECT DISTINCT 'mCurrencyPeriod' AS  wTableName, c.wCurr AS wKey, c.wFxRate AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
			FROM dbo.fnGetCurrListByDate('', 'HKD', null) AS c
		END
		ELSE
		BEGIN
			INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
			SELECT DISTINCT t.wTableName AS  wTableName, c.wCurr AS wKey, c.wFxRate AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
			FROM dbo.fnGetCurrListByDate('', 'HKD', null) AS c
			INNER JOIN @sKeyList t ON t.wKey = c.wCurr
			WHERE t.wTableName = 'mCurrencyPeriod'
		END
	END

	--mSysTable
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mSysTable') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, s.wItemCode AS wKey, s.wValue AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM dbo.mSysTable s
		INNER JOIN @sKeyList t ON t.wKey = s.wItemCode
		WHERE t.wTableName = 'mSysTable'
	END


	--return
	SELECT *  FROM @sRtnList;
END



GO
