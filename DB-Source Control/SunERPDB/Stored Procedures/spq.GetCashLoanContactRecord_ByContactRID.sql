SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCashLoanContactRecord_ByContactRID]

	/*
		EXEC spq.GetCashLoanContactRecord_ByContactRID @pContactRID = 10000000010000
		
	*/
	@pContactRID	BIGINT
	
	
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sContactRID	BIGINT = @pContactRID
		
	/*
		CREATE TABLE #rtn(
			RowID bigint,
			ContactRID bigint,
			Extension varchar(20),
			ExtensionName varchar(20),
			Src	varchar(20),
			Dst	varchar(20),
			StartTime datetime2(7),
			Answer datetime2(7),
			EndTime datetime2(7), --聯絡日期TBC
			Duration int,
			Billsec int,
			Disposition nvarchar(50), --接聽狀態
			RecordFile varchar(1000), --錄音
			Direct varchar (20) 
			
		)
	*/
	
	
	SELECT 
	clcr.RowID,
	clcr.ContactRID,
	clcr.Extension,
	clcr.ExtensionName,
	clcr.Src,
	clcr.Dst,
	clcr.StartTime,
	clcr.Answer,
	clcr.EndTime,
	clcr.Duration,
	clcr.Billsec,
	clcr.Disposition,
	clcr.RecordFile,
	clcr.Direct
	FROM dbo.CashLoanContactRecord clcr
	WHERE clcr.ContactRID = @sContactRID
	AND clcr.RecStatus = 'A'
END
GO
