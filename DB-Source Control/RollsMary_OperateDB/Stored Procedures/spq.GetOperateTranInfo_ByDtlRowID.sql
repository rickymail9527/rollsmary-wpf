SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranInfo_ByDtlRowID](
/*
	版面：營運管理Dtl ->Save Face GetInfo
	EXEC [spq].[GetOperateTranInfo_ByDtlRowID] 10
*/
	@pOperateTranDtlRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT t.RowID AS wOperateTranRID,
		   t.wCageCodeIn,t.wCompNo, wCustomerRID, wCustCName, wRefNo, wFaceGroupGuid 
		FROM [dbo].[eOperateTran] AS t INNER JOIN
			  [dbo].[eOperateTranDtl] AS dtl ON t.RowID = dtl.wOperateTranRID
		WHERE dtl.RowID = @pOperateTranDtlRID;

END
GO
