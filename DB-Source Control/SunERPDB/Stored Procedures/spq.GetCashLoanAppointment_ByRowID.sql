SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAppointment_ByRowID]
(
	--exec [spq].[GetCashLoanAppointment_ByRowID] '80000000010000'
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sRowID BIGINT = @pRowID;
	
	/*
		CREATE TABLE @resultTable (
			RowID				BIGINT,
			RefNo				VARCHAR(15), 
			CrtTimestamp		DATETIME2(7),
			AppointmentDate		DATE,  -- 日期
			AppointmentContent	NVARCHAR(2000),  -- 約見內容
			AppointmentType		VARCHAR(10),  -- 批額狀態
			AppointmentAmt		NUMERIC(18, 4), -- 金額(萬)			
			RecType				VARCHAR(20),
			RecStatus			CHAR(1),
			UpdBy				BIGINT,
			UpdDT				DATETIME2(7)	

		)
		SELECT * from @resultTable RETURN;
	*/

	SELECT 
		cle.RowID,
		cle.RefNo,
		cle.CrtTimestamp,
		cle.InputDate AS AppointmentDate,
        cle.ExtContent AS AppointmentContent,
		cle.ContentType AS AppointmentType,
		cle.Amount AS AppointmentAmt,
		cle.RecType,
		cle.RecStatus,
        cle.UpdBy,
        cle.UpdDT
	FROM dbo.CashLoanExt cle WITH (nolock)
	WHERE RowID = @sRowID

END 

GO
