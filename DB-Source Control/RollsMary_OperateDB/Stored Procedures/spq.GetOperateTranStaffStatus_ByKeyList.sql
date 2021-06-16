SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranStaffStatus_ByKeyList]
/*
	版面:跟單員工List->搜尋  
	Remark:  For RollsMary Join [apiGet].[OP_GetAllShiftUser]
	--在Client處理Group:  GROUP BY wDutyCompNo,wDate,wShift,wUserRID,wCName, wUsrId, wName, wStatus
	*/
	@pXML XML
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
	    wKey bigint
	)

	SELECT 
	    ots.RowID, ots.wFollowBy, ots.wStatus 
	FROM
	    [dbo].[eOperateTranStaff] ots
	INNER JOIN @sKeyList t on t.wKey = ots.wFollowBy
	WHERE  ots.wStatus = 'O';
END
GO
