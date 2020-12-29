SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAppointment_ByRowID]
(
	--exec [spq].[GetCreditControlAppointment_ByRowID] '80000000010006'
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sRowID BIGINT = @pRowID;
	
	/*
		CREATE TABLE @resultTable (
			RowID				BIGINT,
			CompNo				INT, 
			CageCodeIn			VARCHAR(14), 
			CrtTimestamp		DATETIME2(7),
			AgentCodeIn			VARCHAR(14), 
			AppointmentDate		DATE,  -- 日期
			AppointmentContent	NVARCHAR(2000),  -- 約見內容
			AppointmentType		VARCHAR(10),  -- 批額狀態
			AppointmentAmt		NUMERIC(18, 4), -- 金額(萬)			
			RecType				VARCHAR(20),
			RecStatus			CHAR(1),
			UpdBy				BIGINT,
			UpdDT				DATETIME2(7)
			

		)

	*/

	SELECT 
		cce.RowID,
		cce.CompNo,
		cce.CageCodeIn,
		cce.CrtTimestamp,
		cce.AgentCodeIn,
		cce.InputDate AS AppointmentDate,
        cce.Content AS AppointmentContent,
		cce.ContentType AS AppointmentType,
		cce.Amount AS AppointmentAmt,
		cce.RecType,
		cce.RecStatus,
        cce.UpdBy,
        cce.UpdDT
	FROM dbo.CreditControlExt cce WITH (nolock)
	WHERE RowID = @sRowID

END 

GO
