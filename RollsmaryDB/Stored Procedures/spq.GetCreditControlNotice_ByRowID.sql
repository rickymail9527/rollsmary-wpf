SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNotice_ByRowID]
(
	@pRowID			BIGINT


)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteAllCreditControlNotice AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wTitle, wTelNo, 
		wCreditAmt, wCreditDate, wIOUOutstanding, wIOUOutstandingExpire, wLastExpireDay, wPenalty, wResponse, wSolution, 
		wCenterRemark, wCEORemark, wUpdBy, wUpdDt, wLastReturnDate, wLastReturnAmt, wNotice 
		FROM dbo.eCreditControlNotice AS eccn WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wAgentCodeIn, wTitle, wTelNo, 
		wCreditAmt, wCreditDate, wIOUOutstanding, wIOUOutstandingExpire, wLastExpireDay, wPenalty, wResponse, wSolution, 
		wCenterRemark, wCEORemark, wUpdBy, wUpdDt, wLastReturnDate, wLastReturnAmt, wNotice 
		FROM arch.vwCreditControlNotice AS vccn WITH (nolock)
	)
	SELECT 
		
		cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		
	FROM 
		cteAllCreditControlNotice cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.RowID = @pRowID
	
    
END

GO
