SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentWinLossByDays]
	
	@pAgentCodeIn VARCHAR(14),	-- 戶口 (必填)
    @pYearMth VARCHAR(6),	-- 顯示月份 (必填)
	@pCurrCode VARCHAR(3)
	
	/*
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentWinLossByDays] N'55000000010176', N'202305',N'HKD'
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentWinLossByDays] N'33000000010570', N'202305',N'HKD'
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentWinLossByDays] N'33000000010577', N'202305',N'HKD'
	*/
AS
BEGIN
	DECLARE
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn ,		
		@sYearMth VARCHAR(6) =  @pYearMth, 
		@sCurrCode VARCHAR(3) = @pCurrCode
	
	SET NOCOUNT ON;	
	------------------------------------------------------------------------
	;WITH ctePitTran AS (
			SELECT RowID, RollTranNo
			FROM SUNERP.dbo.PitTran 
			WHERE AgentCodeIn = @sAgentCodeIn 				
				AND CurrCode = @sCurrCode
		), ctePitTranRoll AS(
			SELECT PitDate,PitTranRID, CAST(WinLoss AS NUMERIC(22,0)) AS WinLoss
			FROM dbo.PitTranRoll
			WHERE RecStatus = 'A' AND
				  IsShiftSum = 'N'  AND
				CONCAT(PitYear, PitMonth) = @sYearMth
		), ctePitTranCust AS(
			SELECT PitTranRID, CustName
			FROM dbo.PitTranCust
			WHERE IsCust = 'Y'
		)/*, ctePitTranCapital AS (
			/*小費的部分需要讓客戶知道，小費已經包含在輸贏數裡面*/
			SELECT PitTranRID, 
				CAST(Amt AS NUMERIC(22, 0))AS Amt --小費
			FROM SUNERP.dbo.PitTranCapital
			WHERE LeaveAction = 'TIP' 		
		)*/

		SELECT cteptr.PitDate, 
				ctep.RollTranNo,		
				CAST(SUM(cteptr.WinLoss) AS NUMERIC(22,0)) AS WinLoss,
				-- SUM(ISNULL(ctrptca.Amt, 0)) AS Amt, --小費
				ctrptc.CustName
		FROM ctePitTran ctep
		INNER JOIN ctePitTranRoll cteptr ON cteptr.PitTranRID = ctep.RowID
		INNER JOIN ctePitTranCust ctrptc ON ctrptc.PitTranRID = cteptr.PitTranRID
		-- LEFT JOIN ctePitTranCapital ctrptca ON ctep.RowID = ctrptca.PitTranRID --小費 
		GROUP BY cteptr.PitDate, ctep.RollTranNo, ctrptc.CustName
		ORDER BY cteptr.PitDate DESC
	
	
	
	
	/*
		SELECT ptr.PitDate AS PitDate, 
		pt.RollTranNo AS RollTranNo, 		
		CAST(ptr.WinLoss AS NUMERIC(22,0)) AS WinLoss, 
		ptc.CustName AS CustName
			FROM dbo.PitTran pt
			INNER JOIN dbo.PitTranRoll ptr
			ON pt.RowID = ptr.PitTranRID
			INNER JOIN dbo.pittrancust ptc
			ON ptc.PitTranRID = ptr.PitTranRID
	WHERE pt.AgentCodeIn = @pAgentCodeIn AND
			pt.CurrCode = @pCurrCode AND			
			CONCAT(pt.PitYear, pt.PitMonth) = @pYearMth AND
			ptr.RecStatus = 'A' AND
			ptc.IsCust = 'Y'
	ORDER BY ptr.PitDate DESC
	*/
	
END

GO
