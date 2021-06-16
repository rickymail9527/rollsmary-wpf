
CREATE PROCEDURE [spq].[GetCreditControlAppointmentAnalysisList]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201506',''
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		wYearMth VARCHAR(6),
		wNone	INT,
		wSuggest INT,

	);
	SELECT * FROM @sRtnLst
	*/
	

	
	SELECT 
		wYear + wMonth AS wYearMth,
		SUM(CASE WHEN wAppointmentStatus = 	'NONE' THEN 1 ELSE  0 END ) AS wNone,
		SUM(CASE WHEN wAppointmentStatus = 	'SUGGEST' THEN 1 ELSE  0 END ) AS wSuggest,
		SUM(CASE WHEN wAppointmentStatus = 	'INPROGRESS' THEN 1 ELSE  0 END ) AS wInProgress,
		SUM(CASE WHEN wAppointmentStatus = 	'REJECT' THEN 1 ELSE  0 END ) AS wReject,
		SUM(CASE WHEN wAppointmentStatus = 	'FAIL' THEN 1 ELSE  0 END ) AS wFail,
		SUM(CASE WHEN wAppointmentStatus = 	'SUCCESS' THEN 1 ELSE  0 END ) AS wSuccess
	FROM 
		dbo.eCreditControlContact ec
	INNER JOIN 
		dbo.mSettlePeriod mc ON ec.wPeriodCodeIn  = mc.wPeriodCodeIn

	WHERE 
		wAgentCodeIn = @pAgentCodeIn
	GROUP BY wYear + wMonth
		
END