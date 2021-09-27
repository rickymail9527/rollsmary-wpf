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
		SELECT amo.RowID,wRefRID,wCategory,wSeq,wStartDateTime,wEndDateTime,wOtherComp,wAgentCode,wOperateTopAmt,
			wOperateAvgAmt, c.wCurrCode,wRollingMonthAmt,wDetailRemark,wDetailValue,wCreditAmt,wOutstandingAmt,
			wCreditDay,amo.wCreditDate, wCreditItem,wFollowBy, c.wCName AS wCurrCName, u.wCName AS wFollowByName,
			wOtherCasino,wCapitalAmt,amo.wUpdBy,amo.wUpdDt,amo.wRemark, u2.wCName AS wUpdCName, u2.wNickName AS wUpdNickName
		FROM eAgentMDOtherInfo amo
		LEFT JOIN dbo.mCurrency c ON c.wCurrCode = amo.wCurrCode
		LEFT JOIN dbo.mUsr u  ON u.RowID = amo.wFollowBy
		LEFT JOIN dbo.mUsr u2 ON u2.RowID = amo.wUpdBy
		WHERE amo.wRefRID = @pRefRID

	
	

END
GO
