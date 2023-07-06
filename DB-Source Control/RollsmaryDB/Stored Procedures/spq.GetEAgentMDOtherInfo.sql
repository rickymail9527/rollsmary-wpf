SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetEAgentMDOtherInfo] 
(
	@pRefRID bigint
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SELECT amo.RowID, amo.RefRID AS wRefRID,amo.Category AS wCategory, amo.Seq AS wSeq,amo.StartDateTime AS wStartDateTime, amo.EndDateTime AS wEndDateTime, amo.OtherComp AS wOtherComp, amo.AgentCode AS wAgentCode, amo.OperateTopAmt AS wOperateTopAmt,
			amo.OperateAvgAmt AS wOperateAvgAmt, c.wCurrCode, amo.RollingMonthAmt AS wRollingMonthAmt, amo.DetailRemark AS wDetailRemark, amo.DetailValue AS wDetailValue, amo.CreditAmt AS wCreditAmt, amo.OutstandingAmt AS wOutstandingAmt,
			amo.CreditDay AS wCreditDay, amo.CreditDate AS wCreditDate, amo.CreditItem AS wCreditItem, amo.FollowBy AS wFollowBy, c.wCName AS wCurrCName, u.wCName AS wFollowByName,
			amo.OtherComp AS wOtherCasino, amo.CapitalAmt AS wCapitalAmt, amo.UpdBy AS wUpdBy, amo.UpdDt AS wUpdDt, amo.Remark AS wRemark, u2.wCName AS wUpdCName, u2.wNickName AS wUpdNickName
		FROM SUNERP.dbo.AgentMDOtherInfo amo
		LEFT JOIN dbo.mCurrency c ON c.wCurrCode = amo.CurrCode
		LEFT JOIN dbo.mUsr u  ON u.RowID = amo.FollowBy
		LEFT JOIN dbo.mUsr u2 ON u2.RowID = amo.UpdBy
		WHERE amo.RefRID = @pRefRID

	
	

END
GO
