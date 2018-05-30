SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[OP_GetValue_GetOperateTranStaff]

	/*  版面：營運管理Dtl->跟單員工
		備註: 
		Exec  [apiGet].[OP_GetValue_GetOperateTranStaff]  '<DataSet><Record   wKey="1000000124"/></DataSet>'
	*/

	@pXML XML,
	@pOperateLocationGrp BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    wKey		BIGINT
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO
	    @sKeyList
	SELECT
	    wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wKey BIGINT
	)

	SELECT 
	     m.wUserRID,m.wOperateLocationGrp
	FROM
	    eShiftUser m
	INNER JOIN @sKeyList t ON t.wKey = m.wUserRID
	WHERE m.wOperateLocationGrp = @pOperateLocationGrp OR ISNULL(@pOperateLocationGrp,0)=0
	GROUP BY m.wUserRID,m.wOperateLocationGrp

END




GO
