SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactRecord_ByContactRID]

	/*
		EXEC spq.GetCreditControlContactRecord_ByContactRID @pContactRID = 80000000010293
		
	*/
	@pContactRID	VARCHAR(50)
	
	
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
	
	
	SELECT cccr.RowID,
           cccr.ContactRID,
           cccr.Extension,
           cccr.ExtensionName,
           cccr.Src,
           cccr.Dst,
           cccr.StartTime,
           cccr.Answer,
           cccr.EndTime,
           cccr.Duration,
           cccr.Billsec,
           cccr.Disposition,
           cccr.RecordFile,
           cccr.Direct
	FROM dbo.CreditControlContactRecord cccr
	WHERE cccr.ContactRID = @sContactRID
	AND cccr.RecStatus = 'A'
END
GO
