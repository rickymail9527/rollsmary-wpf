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
	    wOperateAvgAmt, c.wCurrCode,wRollingYearAmt,wDetailRemark,wDetailValue,wCreditAmt,wOutstandingAmt,
	    wCreditDay,amo.wCreditDate, wCreditItem,wFollowBy, c.wCName AS wCurrCName, u.wCName AS wFollowByName,
		wOtherCasino
	FROM eAgentMDOtherInfo amo
	LEFT JOIN dbo.mCurrency c ON c.wCurrCode = amo.wCurrCode
	LEFT JOIN dbo.mUsr u  ON u.RowID = amo.wFollowBy
	WHERE amo.wRefRID = @pRefRID


	
	

END
GO
