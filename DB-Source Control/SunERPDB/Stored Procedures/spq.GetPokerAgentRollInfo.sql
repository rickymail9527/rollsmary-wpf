SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAgentRollInfo] (

	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pDate				DATETIME,
	@pShift				VARCHAR(1),
	@pLineGrp			NVARCHAR(10),
	@pCounterChipCode	VARCHAR(10)
	)
AS
BEGIN
	-------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6),
			@StartDate DATE,
			@EndDate DATE
			;

	SELECT @sYearMth = wYear + wMonth,@StartDate = wStartDate,@EndDate = wEndDate
	FROM RollsMary.dbo.mSettlePeriod
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
		AND @pDate BETWEEN wStartDate AND wEndDate

	
	BEGIN
		 ;WITH cteAllRollTran AS
		 (
		 SELECT RowID,PokerAgentRollRID, AgentCodeIn, CageCodeIn,CompNo, CurrCode, UpdDt, CageDate, CageShift,ChipAmt,RecType,RecStatus FROM dbo.PokerCentre WITH (NOLOCK)
	     WHERE RecType IN ('FUND_IN','FUND_OUT')
		 ), 
		 cteRollingBal AS (
		 SELECT 
		 ISNULL(SUM(IIF(a.CageDate = @pDate AND a.CageShift = @pShift, a.ChipAmt, 0) * IIF(a.RecType IN ( 'FUND_IN'), 1, -1)), 0) AS RollingShift, 
		 ISNULL(SUM(a.ChipAmt * IIF(a.RecType IN ( 'FUND_IN'), 1, -1)), 0) AS MthRollingTot,
		 a.PokerAgentRollRID,a.AgentCodeIn
		 FROM cteAllRollTran a
		 INNER JOIN RollsMary.dbo.mAgent  AS ma
	     ON ma.wAgentCodeIn = a.AgentCodeIn
		 WHERE
		 a.RecStatus = 'T'
				  AND a.CompNo = @pCompNo
				  AND
				  (
					  (
						  a.CageDate >= @StartDate
						  AND a.CageDate < @pDate
					  )
					  OR
					  (
						  a.CageDate = @pDate
						  AND a.CageShift <= @pShift
					  )
				  )
				--  AND
				--  (
				--	  ma.wLineGrp = @pLineGrp
				--	  OR ma.wViewGrp = @pLineGrp
				 -- )
		 GROUP BY 
		        a.CompNo,
				a.CageCodeIn,
				a.CageDate,
				a.CageShift,
				a.CurrCode,
				a.PokerAgentRollRID,
				a.AgentCodeIn
		 ),
		 cteRollCombo AS (
	SELECT 
		wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode
	  FROM RollsMary.dbo.mRollCombo
	  GROUP BY wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode
		 )

		 
		  SELECT RollDtl.RowID,
			RollDtl.CompNo,
			RollDtl.CageCodeIn,
			RollDtl.CageDate,
			RollDtl.CageShift,
			RollDtl.CurrCode,
			RollDtl.SumRollTot,
			RollDtl.LastRollTime,
			RollDtl.LastRollAmt,
			RollDtl.SumRollMth,
			ag.wAgentCodeIn AS rAgentCodeIn,
			ag.wAgentCode AS rAgentCode,
			ag.wAgentCode_Display AS rAgentCode_Display,
			ag.wCName AS CName,
			ag.wEName AS EName,
			ag.wSort1 AS Sort1,
			ag.wSort2 AS Sort2,
			ag.wSort3 AS Sort3,
			ag.wLineGrp AS rLineGrp
		FROM (
			SELECT MAX(a.RowID) AS RowID,
				a.AgentCodeIn,
				a.CompNo,
				a.CageCodeIn,
				a.CageDate,
				a.CageShift,
				a.CurrCode,
				MAX(cmb.RollingShift) AS SumRollTot,
				MAX(a.UpdDT) AS LastRollTime,
				(
					SELECT ChipAmt*IIF(RecType IN ( 'FUND_IN'), 1, -1) AS ChipAmt
					FROM dbo.PokerCentre pc
					WHERE (RowID = MAX(a.RowID))
			    ) AS LastRollAmt,
				MAX(cmb.MthRollingTot) AS SumRollMth
			FROM cteAllRollTran AS a
			LEFT JOIN dbo.PokerAgentRoll par ON a.PokerAgentRollRID = par.RowID
			INNER JOIN RollsMary.dbo.mCompany mcamp ON a.CompNo = mcamp.wCompNo
		    INNER JOIN cteRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = a.CurrCode 
			INNER JOIN cteRollingBal cmb ON a.PokerAgentRollRID = cmb.PokerAgentRollRID AND a.AgentCodeIn = cmb.AgentCodeIn
			WHERE a.CageDate = @pDate
				AND a.CageShift = @pShift
				AND a.CageCodeIn = @pCageCodeIn
				AND a.RecStatus = 'T'
				--AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')	
				
			GROUP BY 
			    a.CompNo,
				a.CageCodeIn,
				a.CageDate,
				a.CageShift,
				a.CurrCode,
				a.PokerAgentRollRID,
				a.AgentCodeIn
			) AS RollDtl
		INNER JOIN RollsMary.dbo.mAgent AS ag
			ON RollDtl.AgentCodeIn = ag.wAgentCodeIn
		WHERE (
				(
					@pLineGrp = ''
					AND ag.wAgentCodeIn NOT IN (
						SELECT rAgentCodeIn
						FROM RollsMary.dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth)
						)
					)
				OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
				)

	END


END
GO
