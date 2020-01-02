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

	SELECT TOP 1 @pRefRID = RowID FROM dbo.eAgentMD eam WHERE eam.wAgentCodeIn = @pAgentCodeIn AND eam.wStatus = 'C'
	ORDER BY eam.wCurDateTime DESC

	SELECT amo.RowID,wRefRID,wCategory,wSeq,wStartDateTime,wEndDateTime,wOtherComp,wAgentCode,wOperateTopAmt,
	    wOperateAvgAmt, c.wCurrCode,wRollingMonthAmt,wDetailRemark,wDetailValue,wCreditAmt,wOutstandingAmt,
	    wCreditDay,amo.wCreditDate, wCreditItem,wFollowBy, c.wCName AS wCurrCName, u.wCName AS wFollowByName,
		wOtherCasino, (CASE WHEN amo.wOtherComp = 'OTHER' THEN wOtherCasino ELSE mlu.wTitle END) as wOtherCompName, amo.wCapitalAmt
	FROM eAgentMDOtherInfo amo
	LEFT JOIN dbo.mCurrency c ON c.wCurrCode = amo.wCurrCode
	LEFT JOIN dbo.mUsr u  ON u.RowID = amo.wFollowBy
	LEFT JOIN dbo.mLookUp mlu ON mlu.wCode = amo.wOtherComp AND mlu.wType = 'MDCOMP'
	WHERE amo.wRefRID = @pRefRID


	
	

END
GO
