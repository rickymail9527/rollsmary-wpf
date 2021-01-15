SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GeteSettleTranAdditionalFee]
(
/*
	/****** Sample  ******/
	EXEC [spq].[GeteSettleTranAdditionalFee] 0, '' ,'' ,'' ,0


*/

	@pRowID			BIGINT = 0,
	@pYearMth		VARCHAR(6) = '',
	@pCurrCode		VARCHAR(3) = '',
	@pAgentCodeIn	VARCHAR(14) = '',
	@pTop			BIGINT = 99999
)
AS
BEGIN
	SELECT TOP(@pTop) estaf.RowID,
           estaf.wYearMth,
           estaf.wAgentCodeIn,
		   ma.wAgentCode,
		   ma.wAgentCode_Old,
		   ma.wAgentCode_Display,
		   ma.wAgentCode_Src,
		   ma.wAgentType,
		   ma.wCName,
           estaf.wCurrCode,
           estaf.wAmount,
           estaf.wTotSetAmt,
           estaf.wUpdBy,
		   mu.wCName AS wUpdByCName,
           estaf.wUpdDt
	FROM RollsMary.dbo.eSettleTranAdditionalFee	estaf
	LEFT JOIN RollsMary.dbo.mAgent ma ON estaf.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = estaf.wUpdBy
	WHERE (estaf.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
		AND  (estaf.wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
		AND  (estaf.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
		AND  (estaf.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')


END
 
GO
