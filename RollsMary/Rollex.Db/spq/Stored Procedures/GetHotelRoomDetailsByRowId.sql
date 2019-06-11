CREATE PROCEDURE [spq].[GetHotelRoomDetailsByRowId]
(
 @pRowId AS BIGINT
)
AS
BEGIN

 SET NOCOUNT ON

	SELECT TOP 1 convert(numeric(18,4),e.wPrice) as wPrice,e.wAmount,a.wAgentCode, a.wCName AS wAgentCName,e.wRoomNo,
			e.wVoucherNo, em4.wCName as wRoomTypeCName,e.wRoomBookDt,e.wRoomCheckInDt,e.wRoomDeptDt,e.wRemark,p.wCName AS wUpdCName,
			e.wExpCode,e.wPrtPage, e.wPrtRow
	FROM	dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
            dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
            dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN			
            dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wExpCode = e.wExpCode
	WHERE e.RowID = @pRowId
 END