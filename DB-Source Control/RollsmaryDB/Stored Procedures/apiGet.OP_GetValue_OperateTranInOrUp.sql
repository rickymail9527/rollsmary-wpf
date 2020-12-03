SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetValue_OperateTranInOrUp]
/*
	版面:	運營管理,運營管理Dtl
	Remark: 初始化數據及SaveData時用於讀於RollsMary_Operate 的Table: eIOUTran,eRollTranDtl,mCompany,compNoMain,mSysTable,eCompShift; @GetOperateTranDtl,@ActionOperate function
	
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
		wValueFirst  NVARCHAR(3000),
		wValueSecond NVARCHAR(100),
		wValueThird  NVARCHAR(100),
		wValueFourth NVARCHAR(100),
		wValueFifth NVARCHAR(100)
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

	 --eIOUTran
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'eIOUTran') > 0
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select wTranNo,wIOURefNo from arch.vwRollTranDtl WITH (nolock)
			UNION ALL
			Select wTranNo,wIOURefNo from dbo.eRollTranDtl WITH (nolock)
		)
		INSERT INTO @sRtnList(wTableName, wKey, wValueFirst, wValueSecond, wValueThird, wValueFourth, wValueFifth)
		SELECT DISTINCT 'eIOUTran' AS  wTableName, iou.RowId AS wKey, iou.RowId AS wValueFirst, iou.wRefNo AS wValueSecond, siou.wIOUType AS wValueThird, siou.RowID AS wValueFourth, siou.wRefNo AS wValueFifth
		FROM 
			eIOUTran iou
		LEFT JOIN eSpecialIOUTran siou ON iou.wSPIOURefNo = siou.wRefNo AND RIGHT(siou.wTranType, 1) = 'O'
		WHERE RIGHT(iou.wTranType, 1) = 'O' AND
		      IOU.wRefNo IN (SELECT DISTINCT wIOURefNo FROM cteAllRollTranDtl e WITH (nolock) INNER JOIN @sKeyList t ON t.wKey = e.wTranNo WHERE t.wTableName = 'eIOUTran')
	END

	--eRollTranDtl
    IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'eRollTranDtl') > 0
	BEGIN
		;With cteAllRollTranDtl AS
		(
			Select wTranNo,wIOURefNo,wSetType from arch.vwRollTranDtl WITH (nolock)
			UNION ALL
			Select wTranNo,wIOURefNo,wSetType from dbo.eRollTranDtl WITH (nolock)
		)
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
		SELECT TOP 1 t.wTableName AS  wTableName, iou.RowID AS wKey, iou.wSPIOURefNo AS wValueFirst, NULL AS wValueSecond, NULL AS wValueThird, NULL AS wValueFourth, NULL AS wValueFifth
		FROM cteAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN @sKeyList t ON t.wKey = rtd.wTranNo
		INNER JOIN eIOUTran iou WITH (NOLOCK) ON rtd.wIOURefNo = iou.wRefNo
		WHERE rtd.wSetType = 'KEY' AND 
		      RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != '' AND
			  t.wTableName = 'eRollTranDtl'
	END

	----mLookUp
	--IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookUp') > 0
	--BEGIN
	--    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
	--	SELECT DISTINCT t.wTableName AS wTableName, lu.RowID AS wKEY, lu.wType AS wValueFirst, lu.wCode AS wValueSecond, lu.wTitle AS wValueThird, lu.wActive AS wValueFourth, lu.wUserLineGrp AS wValueFifth
	--	FROM mLookUp lu 
	--	INNER JOIN @sKeyList t ON t.wKey = lu.wType
	--	WHERE t.wTableName = 'mLookUp' 
	--END

	--mCompany
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
		SELECT DISTINCT 'mCompany' AS wTableName, m.RowID AS wKEY, m.wCompNo AS wValueFirst, m.wHavePlaceStaff AS wValueSecond, NULL AS wValueThird, NULL AS wValueFourth, NULL AS wValueFifth
		FROM mCompany m 
	END

	--compNoMain
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'compNoMain') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
		SELECT 'compNoMain' AS wTableName, NULL AS wKEY, (dbo.fnGetMainCompNo(null, 'mac01')) AS wValueFirst, NULL AS wValueSecond, NULL AS wValueThird, NULL AS wValueFourth, NULL AS wValueFifth
	END

	--mSysTable
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mSysTable') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
		SELECT DISTINCT 'mSysTable' AS wTableName, m.wItemCode AS wKEY, m.wValue AS wValueFirst, NULL AS wValueSecond, NULL AS wValueThird, NULL AS wValueFourth, NULL AS wValueFifth
		FROM mSysTable m
		WHERE m.wItemCode = 'IS_OPERATE_CHECK_CREDIT' OR
		      m.wItemCode = 'AUTOGEN_YTRAN_REFNOLEN' --這個是為GetAutoGenRefNo用的
	END

	--eCompShift
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'eCompShift') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird,wValueFourth,wValueFifth)
		SELECT DISTINCT t.wTableName AS wTableName, c.wCompNo AS wKEY, c.wDate AS wValueFirst, c.wShift AS wValueSecond, NULL AS wValueThird, NULL AS wValueFourth, NULL AS wValueFifth
		FROM eCompShift c
		INNER JOIN @sKeyList t ON t.wKey = c.wCompNo
		WHERE t.wTableName = 'eCompShift' AND
		      c.wComplete = 0
	END

	--return
	SELECT *  FROM @sRtnList;
END
GO
