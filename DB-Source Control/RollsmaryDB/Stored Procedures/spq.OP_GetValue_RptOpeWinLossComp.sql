SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[OP_GetValue_RptOpeWinLossComp]
/*
	版面:	營運系統-->上/下數報表,營運系統-->股東上/下數報表 & 營運系統-->公司上/下數報表
	Remark: 用於讀於RollsMary_Operate 的Table: mLookUp,mAgent,mCustomer,mCurrency, @ExportPDFReport,@ExportExcelReport function
	exec [spq].[OP_GetValue_RptOpeWinLossComp] '<DataSet><Record wTableName="mLookUp" /><Record wTableName="mLookUp" wKey="10" /></DataSet>'

*/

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
		wValueSecond NVARCHAR(100)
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

	--mLookUp
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookUp') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond)
	    SELECT DISTINCT t.wTableName AS  wTableName, l.wCode AS wKey, l.wTitle AS wValueFirst, NULL AS wValueSecond
	    FROM 
	        mLookUp l INNER JOIN 
		    @sKeyList t ON t.wKey = l.wCode
	WHERE t.wTableName = 'mLookUp' AND
	      l.wType = 'OPERATESITE'
    END

	--mAgent
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond)
		SELECT DISTINCT t.wTableName AS  wTableName, a.wAgentCodeIn AS wKey, a.wCName AS wValueFirst, a.wAgentCode_Display AS wValueSecond					
		FROM 
			mAgent a
		INNER JOIN @sKeyList t ON t.wKey = a.wAgentCodeIn
		WHERE t.wTableName = 'mAgent'
	END

    --mCustomer  --20170526  Task #32100 營運客人可以都儲存到Rollsmary_operate db
	--IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCustomer') > 0
	--BEGIN
	--	INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond)
	--	SELECT DISTINCT t.wTableName AS  wTableName, c.RowID AS wKey, c.wCustCName AS wValueFirst, NULL AS wValueSecond
	--	FROM 
	--		mCustomer c
	--	INNER JOIN @sKeyList t ON t.wKey = c.RowID
	--	WHERE t.wTableName = 'mCustomer'
	--END

	--mCurrency
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond)
		SELECT DISTINCT t.wTableName AS  wTableName, c.wCurrCode AS wKey, c.wCName AS wValueFirst, NULL AS wValueSecond
		FROM 
			mCurrency c
		INNER JOIN @sKeyList t ON t.wKey = c.wCurrCode
		WHERE t.wTableName = 'mCurrency'
	END

	--return
	SELECT *  FROM @sRtnList;
END



GO
