SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoveTran_ByRowID]
		@pRowID	Bigint
AS
	SET NOCOUNT ON;
	SELECT 
			rt.RowID, 
			rt.wCompNo AS wCompNo,
			c.wCName AS wCompName,
			rt.wCurDateTime AS wCurDateTime,
			rt.wAgentCodeIn AS wAgentCodeIn,
			a.wAgentCode AS wAgentCode,
			a.wAgentCode_Display as wAgentCode_Display,
			rt.wCustomerRid AS wCustomerRid,
			mc.wCustCName AS wCustName, 
			rt.wType AS wType,
			rt.wAmount AS wAmount,
			rt.wStaffNo AS wStaffNo,
			rt.wVIPNo AS wVIPNo,
			rt.wRemark AS wRemark,
			rt.wStatus AS wStatus,
			rt.wCapital AS wCapital,
			rt.wStartDateTime AS wStartDateTime,
			rt.wEndDateTime AS wEndDateTime,
			rt.wWinLoss AS wWinLoss,
			rt.wIOUReturn AS wIOUReturn,
			rt.wCashChip AS wCashChip,
			rt.wCashOut AS wCashOut,
			rt.wCashChipOut AS wCashChipOut,
			rt.wUpdBy AS wUpdBy,
			rt.wUpdDt As wUpdDt,
			rt.wAuthBy AS wAuthBy,
			u.wCName AS wUpdByCName,
			a.wCLastName + a.wCFirstName AS wCName
	FROM 
		dbo.eRoveTran AS rt LEFT OUTER JOIN
		dbo.mAgentRove AS a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
        dbo.mCompany AS c ON rt.wCompNo = c.wCompNo LEFT OUTER JOIN
        dbo.mCustomer AS mc ON rt.wCustomerRid = mc.RowID  AND  mc.wStatus = 'A' LEFT OUTER JOIN
		dbo.mUsr AS u ON rt.wUpdBy = u.RowID
    
	WHERE rt.RowID = @pRowID;
GO
