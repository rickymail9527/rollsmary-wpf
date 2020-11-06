SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentMDOtherInfo] 
(
	@pRefRID bigint
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SELECT amo.RowID,RefRID,Category,Seq,StartDateTime,EndDateTime,OtherComp,AgentCode,OperateTopAmt,
			OperateAvgAmt, c.wCurrCode AS CurrCode,RollingMonthAmt,DetailRemark,DetailValue,CreditAmt,OutstandingAmt,
			CreditDay,amo.CreditDate, CreditItem,FollowBy, c.wCName AS CurrCName, u.wCName AS FollowByName,
			OtherCasino,CapitalAmt,amo.UpdBy,amo.UpdDt,amo.Remark, amo.GamblingType, u2.wCName AS UpdCName, u2.wNickName AS UpdNickName
		FROM AgentMDOtherInfo amo
		LEFT JOIN RollsMary.dbo.mCurrency c ON c.wCurrCode = amo.CurrCode
		LEFT JOIN RollsMary.dbo.mUsr u  ON u.RowID = amo.FollowBy
		LEFT JOIN RollsMary.dbo.mUsr u2 ON u2.RowID = amo.UpdBy
		WHERE amo.RefRID = @pRefRID

	
	

END
GO
