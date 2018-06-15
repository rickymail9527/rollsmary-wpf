SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
/*
	版面:	營運公司保證金記錄,營運公司保證金記錄Dtl,營運公司管理,營運公司管理Dtl,營運管理Dtl->詳情(POPUPBYOPERATEITEM)
	Remark: 初始化數據, @GetOperateCompLst,@GetOperateCompCredit function
	*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    RowID		BIGINT
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO
	    @sKeyList
	SELECT
	    RowID
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    RowID bigint
	)

	SELECT 
	    m.RowID, m.wCName, m.wName 
	FROM
	    mUsr m
	INNER JOIN @sKeyList t on t.RowID = m.RowID
END



GO
