SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelRoomDetailsByRowId]
(
 @pRowId AS BIGINT
)
AS
BEGIN

 SET NOCOUNT ON;

	WITH cteAllExpTran AS (
		  SELECT eet.wPrice, eet.wAmount, eet.wRoomNo, eet.wVoucherNo, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRemark, eet.wExpCode, 
		  eet.wPrtPage, eet.wPrtRow, eet.wUpdBy, eet.wAgentCodeIn, eet.wCompNo, eet.RowID FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.wPrice, vet.wAmount, vet.wRoomNo, vet.wVoucherNo, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRemark, vet.wExpCode, 
		  vet.wPrtPage, vet.wPrtRow, vet.wUpdBy, vet.wAgentCodeIn, vet.wCompNo, vet.RowID FROM arch.vwExpTran AS vet WITH (NOLOCK)
	)
	SELECT TOP 1 convert(numeric(18,4),e.wPrice) as wPrice,e.wAmount,a.wAgentCode, a.wCName AS wAgentCName,e.wRoomNo,
			e.wVoucherNo, em4.wCName as wRoomTypeCName,e.wRoomBookDt,e.wRoomCheckInDt,e.wRoomDeptDt,e.wRemark,p.wCName AS wUpdCName,
			e.wExpCode,e.wPrtPage, e.wPrtRow
	FROM	cteAllExpTran AS e LEFT OUTER JOIN
            dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
            dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN			
            dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wExpCode = e.wExpCode
	WHERE e.RowID = @pRowId
 END
GO
