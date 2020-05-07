SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentECustWinLossTranByCage]
(
    @pCageCodeIn varchar(14),
	@pAgentCodeIn varchar(14),
	@pDate datetime
)
AS
BEGIN
	SELECT isnull(mc.wCustCName,'') as wCustName,wCapitalRemark,wLeaveRemark,wCustRemark,wStartTime,wEndTime,c.wWinLoss,c.wStatus FROM eCustWinLossTran c
	LEFT OUTER JOIN eRollTran r ON
	c.wRollTranNo = r.wTranNo 
	LEFT OUTER JOIN mAgent m ON
	m.wAgentCodeIn = r.wAgentCodeIn
	LEFT JOIN 
	mCustomer mc on c.wCustomerRid=mc.RowID
	WHERE r.wCageCodeIn = @pCageCodeIn AND r.wAgentCodeIn = @pAgentCodeIn AND c.wDate = @pDate AND ISNULL(r.wShowType,'') in ('','BX','E')
END




GO
