SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAppointment]
(
	-- exec [spq].[GetCreditControlAppointment] '1000010180', '', 1, 20
	@pAgentCodeIn   AS varchar(14),
	@pSort AS VARCHAR(200),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn varchar(14) = @pAgentCodeIn,
	@sSort VARCHAR(200) = ISNULL(@pSort, 'DEFAULT'),
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	/*
		CREATE TABLE @resultTable (
			RowID bigint, 
			CompNo int,
			CageCodeIn varchar(14), 			
			AgentCodeIn varchar(14),
			AppointmentType VARCHAR(10),  -- 批額狀態
			AppointmentAmt NUMERIC(18, 4), -- 金額(萬)
			AppointmentContent NVARCHAR(2000), -- 約見內容
			AppointmentDate DATE, -- 日期
			RecordCount int
		)

	*/
	
	WITH cteCreditControlAppointment AS (
		SELECT 
			cce.RowID,
			cce.CompNo,
			cce.CageCodeIn,
			cce.AgentCodeIn,
			cce.ContentType AS AppointmentType,
			cce.Amount AS AppointmentAmt,
			cce.Content AS AppointmentContent,
			cce.InputDate AS AppointmentDate
		FROM dbo.CreditControlExt cce WITH (nolock)
		WHERE 
			(cce.AgentCodeIn = @sAgentCodeIn
			OR @sAgentCodeIn = '')
		AND
		cce.RecType = 'APPOINTMENT'
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlAppointment
	)
		
	SELECT 
           ccce.RowID ,
           ccce.CompNo ,
           ccce.CageCodeIn ,
           ccce.AgentCodeIn ,
           ccce.AppointmentType ,
           ccce.AppointmentAmt ,
           ccce.AppointmentContent ,
           ccce.AppointmentDate ,
           cnt.RecordCount
	FROM cteCreditControlAppointment ccce,tCount cnt
	ORDER BY AppointmentDate DESC, CompNo DESC 

	OFFSET (@sPageNum -1) *@sPageSize ROWS
		FETCH NEXT @sPageSize ROWS ONLY;
END 

GO
