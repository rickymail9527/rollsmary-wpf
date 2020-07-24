SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetValue_EOperateSettleProcess]
	/*
	版面:	營運管理Dtl->结算
	Remark: 结算, @OperateSettleSave function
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

	--mCompany
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, t.wKey AS wKey, dbo.fnGetMainCompNo(t.wKey, '') AS wValueFirst, dbo.fnGetMainCompNo(NULL, 'mac01') AS wValueSecond,NULL AS wValueThird
		FROM 
			@sKeyList t
		WHERE t.wTableName = 'mCompany'
	END

	--eCompShift
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'eCompShift') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS wTableName, c.wCompNo AS wKEY, c.wDate AS wValueFirst, c.wShift AS wValueSecond, NULL AS wValueThird
		FROM eCompShift c
		INNER JOIN @sKeyList t ON t.wKey = c.wCompNo
		WHERE t.wTableName = 'eCompShift' AND
		      c.wComplete = 0
	END

	--mSettlePeriod
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mSettlePeriod') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT 'mSettlePeriod' AS wTableName, NULL AS wKEY, isnull(sp.wPeriodCodeIn, '') AS wValueFirst, cs.wDate AS wValueSecond, cs.wShift AS wValueThird
		FROM mSettlePeriod sp
		INNER JOIN eCompShift cs ON cs.wCompNo = sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn
		WHERE cs.wCompno = dbo.fnGetMainCompNo(NULL, 'mac01') AND
		      cs.wComplete=0 AND 
			  cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
	END

	--return
	SELECT * FROM @sRtnList;

END

GO
