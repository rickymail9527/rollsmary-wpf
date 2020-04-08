SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRptHotelRoomReserved]
(
	@pCompNo AS				INT,
    @pDate AS				DATETIME
)
AS
BEGIN

SELECT
	et.wAmount, a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName, et.wRoomNo,
    et.wVoucherNo, e.wCName AS wRoomTypeCName, et.wRoomBookDt, et.wRoomDeptDt,
    et.wRemark, a.wCName AS wUpdByCName
FROM
	eExpTran et
LEFT JOIN
	mExpense e ON e.wExpCode = et.wExpCode
LEFT JOIN
	mUsr u ON et.wUpdBy = u.RowID
LEFT JOIN
	mAgent a ON et.wAgentCodeIn = a.wAgentCodeIn
WHERE
	e.wType = 'EXPITEM'
AND
	et.wExpTypeCode = 'HOTEL'
AND
	@pDate BETWEEN et.wRoomCheckInDt AND et.wRoomDeptDt
AND
	et.wCompNo = @pCompNo
ORDER BY
	a.wAgentCode
 
END



GO
