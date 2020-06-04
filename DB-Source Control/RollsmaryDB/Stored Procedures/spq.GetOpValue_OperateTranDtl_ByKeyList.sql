SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpValue_OperateTranDtl_ByKeyList]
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

	--mCustomer
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCustomer') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.RowID AS wKey, c.wCustCName AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCustomer c
		INNER JOIN @sKeyList t ON t.wKey = c.RowID
		WHERE t.wTableName = 'mCustomer' AND c.wStatus = 'A'
	END

	--mLookUp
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

	--mCurrency
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.wCurrCode AS wKey, c.wCName AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCurrency c
		INNER JOIN @sKeyList t ON t.wKey = c.wCurrCode
		WHERE t.wTableName = 'mCurrency'
	END

	--mCompany
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.wCurrCode AS wKey, c.wHavePlaceStaff AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCompany c
		INNER JOIN @sKeyList t ON t.wKey = c.wCompNo
		WHERE t.wTableName = 'mCompany'AND c.wStatus = 'A' AND c.wHaveStaff = 1
	END
	--return
	SELECT *  FROM @sRtnList;
END





GO
