SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_eRollTranRecordInsertXML]
/*
	取得[spa].[eRollTranRecordInsertXML]裏面所有有可能的OperateTran相關RowID
*/
	@pRefNoOperate VARCHAR(400),
	@pTranNo varchar(14)
AS
BEGIN
	SET NOCOUNT ON

	SELECT otd.RowID, ot.wRefNo
	FROM eOperateTran ot
    INNER JOIN
        (SELECT DISTINCT item FROM dbo.fnSplit(@pRefNoOperate, ',')) AS refNo ON ot.wRefNo = refNo.item
    INNER JOIN
        eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
	WHERE
    	otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')
END
GO
