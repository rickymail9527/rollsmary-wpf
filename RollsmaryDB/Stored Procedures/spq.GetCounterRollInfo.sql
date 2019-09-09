SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCounterRollInfo]
(
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pDate				DATE,
	@pShift				VARCHAR(1),
	@pLineGrp			NVARCHAR(10),
	@pGroupByCardCode	AS varchar(1)			-- Whether group by card code (Y) or not (N)
)
AS
	Declare @sYearMth varchar(6)
	-------------------------------------------------------------------------------------------------
	Select @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
	-------------------------------------------------------------------------------------------------
	IF @pGroupByCardCode = N'Y' BEGIN	
		SELECT RowID, rCompNo, rCageCodeIn, rDate, rShift, rCounter, rAgentCodeIn, rAgentCode, rAgentCode_Display, rCName, rEName, rSumRollTot, 
				rLastRollTime, rLastRollAmt, rMthBal, rLineGrp, rCardCode,rSort1,rSort2,rSort3
		FROM vwCounterRollInfo
		WHERE rShift = @pShift AND rDate = @pDate AND rCageCodeIn =@pCageCodeIn AND
			((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth))) OR rLineGrp = @pLineGrp)
	
	END
	ELSE BEGIN
		SELECT MAX(RowID) AS RowID, rCompNo, rCageCodeIn, rDate, rShift, rCounter, rAgentCodeIn, rAgentCode, rAgentCode_Display, rCName, rEName, SUM(rSumRollTot) AS rSumRollTot, 
				MAX(rLastRollTime) AS rLastRollTime, SUM(rLastRollAmt) AS rLastRollAmt, SUM(rMthBal) AS rMthBal, rLineGrp, N'' AS rCardCode,rSort1,rSort2,rSort3
		FROM vwCounterRollInfo
		WHERE rShift = @pShift AND rDate = @pDate AND rCageCodeIn =@pCageCodeIn AND
			((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth))) OR rLineGrp = @pLineGrp)
		GROUP BY  rCompNo, rCageCodeIn, rDate, rShift, rCounter, rAgentCodeIn, rAgentCode, rAgentCode_Display, rCName, rEName, 
				--rSumRollTot, rLastRollAmt, rMthBal, rLastRollTime,
				 rLineGrp,rSort1,rSort2,rSort3
		ORDER BY rSort1,rSort2
		
	END



GO
