SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAppointmentAnalysisList]
(
	/*
		exec spq.GetCreditControlAppointmentAnalysisList '10000010000',1 ,20
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pPageNum			INT,
	@pPageSize			INT
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		YearMth VARCHAR(6),
		NotScheduled	INT,
		Suggest			INT,
		InProgress		INT,
		Reject			INT,
		Fail			INT,
		Success			INT

	);
	SELECT * FROM @sRtnLst
	*/

	DECLARE @sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	WITH rtn AS ( SELECT 
		wYear + wMonth AS YearMth,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'NONE' THEN 1 ELSE  0 END ) AS NotScheduled,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'SUGGEST' THEN 1 ELSE  0 END ) AS Suggest,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'INPROGRESS' THEN 1 ELSE  0 END ) AS InProgress,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'REJECT' THEN 1 ELSE  0 END ) AS Reject,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'FAIL' THEN 1 ELSE  0 END ) AS Fail,
		SUM(CASE WHEN ccc.AppointmentStatus = 	'SUCCESS' THEN 1 ELSE  0 END ) AS Success
	FROM 
		dbo.CreditControlContact ccc
	INNER JOIN 
		RollsMary.dbo.mSettlePeriod mc ON '10_' + CAST(YEAR(ccc.AppointmentDate) AS varchar(4)) + CAST(MONTH(ccc.AppointmentDate) AS VARCHAR(2)) +'_001'  = mc.wPeriodCodeIn

	WHERE 
		ccc.AgentCodeIn = @sAgentCodeIn
	GROUP BY wYear + wMonth
	), cteCnt AS 
	 ( SELECT   COUNT(*) AS RecordCount FROM  rtn
                     )

	SELECT 
		YearMth,
		NotScheduled,
		Suggest,
		InProgress,
		Reject,
		Fail,
		Success,
		cteCnt.RecordCount
	FROM 
		rtn, cteCnt
	ORDER BY YearMth
    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS

		FETCH NEXT @sPageSize ROWS ONLY;
END





GO
