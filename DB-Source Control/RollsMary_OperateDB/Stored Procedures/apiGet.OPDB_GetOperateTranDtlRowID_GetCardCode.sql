SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetOperateTranDtlRowID_GetCardCode]
/*
	版面: 轉碼->帳房轉碼 [spq].[GetCardCode]
*/
	@pRefNo AS VARCHAR(20) ,
	@pOperateTranDtlRowID AS BIGINT OUTPUT
AS
BEGIN
	SELECT @pOperateTranDtlRowID = otd.RowID
		FROM dbo.eOperateTran ot
		INNER JOIN dbo.eOperateTranDtl otd
			ON ot.RowID = otd.wOperateTranRID
				AND otd.wSeqNo = ot.wLastSeqNo
		WHERE wRefNo = @pRefNo
END

GO
