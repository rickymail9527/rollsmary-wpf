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

	SELECT TOP 1 @pRefRID = RowID FROM dbo.AgentMD eam WHERE eam.AgentCodeIn = @pAgentCodeIn AND eam.RecStatus = 'C'
	ORDER BY eam.CurDateTime DESC

	SELECT amo.RowID,RefRID,Category,Seq,StartDateTime,EndDateTime,OtherComp,AgentCode,OperateTopAmt,
	    OperateAvgAmt, c.wCurrCode,RollingMonthAmt,DetailRemark,DetailValue,CreditAmt,OutstandingAmt,
	    CreditDay,amo.CreditDate, amo.CreditItem AS wCreditItem,FollowBy, c.wCName AS CurrCName, u.wCName AS FollowByName,
		OtherCasino, (CASE WHEN amo.OtherComp = 'OTHER' THEN OtherCasino ELSE mlu.Title END) AS OtherCompName, amo.CapitalAmt,amo.Remark
	FROM dbo.AgentMDOtherInfo amo
	LEFT JOIN RollsMary.dbo.mCurrency c ON c.wCurrCode = amo.CurrCode
	LEFT JOIN RollsMary.dbo.mUsr u  ON u.RowID = amo.FollowBy
	LEFT JOIN dbo.LookUpItem mlu ON mlu.RecCode = amo.OtherComp AND mlu.RecType = 'MDCOMP'
	WHERE amo.RefRID = @pRefRID


	
	

END
GO
