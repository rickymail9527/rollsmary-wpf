SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetRptMDV4EAgentMDOtherInfo] 
(
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	
	DECLARE @pRefRID bigint

	SELECT TOP 1 @pRefRID = RowID FROM SUNERP.dbo.AgentMD eam WHERE eam.AgentCodeIn = @pAgentCodeIn AND eam.RecStatus = 'C'
	ORDER BY eam.CurDateTime DESC

	SELECT amo.RowID, amo.RefRID AS wRefRID, amo.Category AS wCategory, amo.Seq AS wSeq,amo.StartDateTime AS wStartDateTime, amo.EndDateTime AS wEndDateTime, amo.OtherComp AS wOtherComp, amo.AgentCode AS wAgentCode, amo.OperateTopAmt AS wOperateTopAmt,
	    amo.OperateAvgAmt AS wOperateAvgAmt, c.wCurrCode, amo.RollingMonthAmt AS wRollingMonthAmt, amo.DetailRemark AS wDetailRemark, amo.DetailValue AS wDetailValue, amo.CreditAmt AS wCreditAmt, amo.OutstandingAmt AS wOutstandingAmt,
	    amo.CreditDay AS wCreditDay, amo.CreditDate AS wCreditDate, amo.CreditItem AS wCreditItem, amo.FollowBy AS wFollowBy, c.wCName AS wCurrCName, u.wCName AS wFollowByName,
		amo.OtherCasino AS wOtherCasino, (CASE WHEN amo.OtherComp = 'OTHER' THEN OtherCasino ELSE mlu.wTitle END) as wOtherCompName, amo.CapitalAmt AS wCapitalAmt,amo.Remark AS wRemark,
		amo.GamblingType
	FROM SUNERP.dbo.AgentMDOtherInfo amo
	LEFT JOIN dbo.mCurrency c ON c.wCurrCode = amo.CurrCode
	LEFT JOIN dbo.mUsr u  ON u.RowID = amo.FollowBy
	LEFT JOIN dbo.mLookUp mlu ON mlu.wCode = amo.OtherComp AND mlu.wType = 'MDCOMP' AND mlu.wActive = 'Y'
	WHERE amo.RefRID = @pRefRID


	
	

END
GO
