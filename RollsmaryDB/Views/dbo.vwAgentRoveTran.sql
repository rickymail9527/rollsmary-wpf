SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










/*WHERE a.RowID IN (SELECT MAX(RowID) FROM eAgentRoveTran)*/
CREATE VIEW [dbo].[vwAgentRoveTran]
AS

    SELECT	rt.RowID, 
			rt.wCompNo AS wCompNo,
			c.wCName + c.wEName AS wCompName,
			rt.wCurDateTime AS wCurDateTime,
			rt.wAgentCodeIn AS wAgentCodeIn,
			a.wAgentCode AS wAgentCode,
			a.wAgentCode_Display as wAgentCode_Display,
			rt.wSalesOfNNChips AS wSalesOfNNChips,
			rt.wFrontMoneyDeposit AS wFrontMoneyDeposit,
			rt.wRepayment AS wRepayment,
			rt.wOtherInflow AS wOtherInflow,
			rt.wOtherInflowDesc AS wOtherInflowDesc,
			rt.wSalesOfNNChips + rt.wFrontMoneyDeposit+rt.wRepayment + rt.wOtherInflow AS wTotalInflow,
			rt.wRedemptionOfNNChips AS wRedemptionOfNNChips,
			rt.wFrontMoneyWithdrawal AS wFrontMoneyWithdrawal,
			rt.wGrantingOfGamingCredit AS wGrantingOfGamingCredit,
			rt.wTableVerifiedWinnings AS wTableVerifiedWinnings,
			rt.wOtherOutflow AS wOtherOutflow,
			rt.wOtherOutflowDesc AS wOtherOutflowDesc,
			rt.wRedemptionOfNNChips + rt.wFrontMoneyWithdrawal + rt.wGrantingOfGamingCredit + rt.wTableVerifiedWinnings + rt.wOtherOutflow AS wTotalOutflow,
			rt.wRemark AS wRemark,
			rt.wVouNo AS wVouNo,
			rt.wPayeeOnCheque AS wPayeeOnCheque,
			rt.wStatus AS wStatus,
			rt.wUpdBy AS wUpdBy,
			rt.wUpdDt As wUpdDt,
			rt.wAuthBy AS wAuthBy,
			mc.wCustCName AS wCustName, 
			rt.wCustomerRid,
			u.wCName AS wUpdByCName,
			a.wCName AS wCName,
			a.wLineGrp			
	FROM    dbo.eAgentRoveTran AS rt LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
            dbo.mCompany AS c ON rt.wCompNo = c.wCompNo LEFT OUTER JOIN
            dbo.mCustomer AS mc ON rt.wCustomerRid = mc.RowID LEFT OUTER JOIN
			dbo.mUsr AS u ON rt.wUpdBy = u.RowID





GO
