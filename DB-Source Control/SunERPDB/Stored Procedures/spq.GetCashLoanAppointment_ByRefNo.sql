SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAppointment_ByRefNo]
(
	-- exec [spq].[GetCashLoanAppointment_ByRefNo] 'A146156', 1, 20
	@pRefNo   AS VARCHAR(15),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sRefNo VARCHAR(14) = @pRefNo,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	/*
		CREATE TABLE @resultTable (
			RowID bigint, 
			AppointmentType VARCHAR(10),  -- 批額狀態
			AppointmentAmt NUMERIC(18, 4), -- 金額(萬)
			AppointmentContent NVARCHAR(2000), -- 約見內容
			AppointmentDate DATE, -- 日期
			RecordCount int
		)

	*/
	
	WITH cteCreditControlAppointment AS (
		SELECT 
			cle.RowID,
			cle.ContentType AS AppointmentType,
			cle.Amount AS AppointmentAmt,
			cle.ExtContent AS AppointmentContent,
			cle.InputDate AS AppointmentDate
		FROM dbo.CashLoanExt cle WITH (nolock)
		WHERE 
			(cle.RefNo = @sRefNo
			OR @sRefNo = '')
		AND
		cle.RecType = 'APPOINTMENT'
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlAppointment
	)
		
	SELECT 
           ccle.RowID,
           ccle.AppointmentType ,
           ccle.AppointmentAmt ,
           ccle.AppointmentContent ,
           ccle.AppointmentDate ,
           cnt.RecordCount
	FROM cteCreditControlAppointment ccle, tCount cnt
	ORDER BY ccle.AppointmentDate DESC

	OFFSET (@sPageNum -1) *@sPageSize ROWS
		FETCH NEXT @sPageSize ROWS ONLY;
END 

GO
