SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 
CREATE PROCEDURE [dbo].[spqGetAgWLInfo]
(
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14) = null,
	@pFAgentCode	NVARCHAR(20),
	@pTAgentCode	NVARCHAR(20),
	@pFDate			DATETIME,
	@pTDate			DATETIME,
	@pLineGrp		NVARCHAR(10)
)
AS
BEGIN
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------
	
 	IF @pFAgentCode = ''
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
	
	SELECT RowID, rCompNo, rCompName, rCageName, rTableName, rDate, rCustName, rCapitalRemark, rLeaveRemark, rLikeRemark, rStartTime, ISNULL(rRealStartTime,rStartTime) AS rRealStartTime, 
                      ISNULL(rRealEndTime,rEndTime) AS rRealEndTime, rEndTime, rAgentCode, rAgentCodeIn, rName, (rWinLoss ) AS rWinLoss, rStatus, rRemark, rGamePlayed,CONVERT(NUMERIC(18,4),0) AS rAvgPlayed
	FROM vwCustWinLossTran  WHERE rCompNo=@pCompNo AND rAgentCode BETWEEN @pFAgentCode AND @pTAgentCode
	AND rStartTime BETWEEN @pFDate AND @pTDate AND ((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) OR rLineGrp = @pLineGrp) 
END





GO
