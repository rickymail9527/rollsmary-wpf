SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetHotelRoomDetailsByRowId]
(
 @pRowId AS BIGINT
)
AS
BEGIN

 SET NOCOUNT ON

 SELECT TOP 1 et.wPrice, et.wAmount, et.wAgentCode, et.wAgentCName, et.wRoomNo,
   et.wVoucherNo, e.wCName AS wRoomTypeCName, et.wRoomBookDt, et.wRoomCheckInDt,  et.wRoomDeptDt,
   et.wRemark, wUpdCName, et.wExpCode, et.wPrtPage, et.wPrtRow
 FROM vwExpTran et
 LEFT JOIN mExpense e 
 ON et.wExpCode = e.wExpCode AND et.wCompNo = e.wCompNo
 WHERE et.RowID = @pRowId

END



GO
