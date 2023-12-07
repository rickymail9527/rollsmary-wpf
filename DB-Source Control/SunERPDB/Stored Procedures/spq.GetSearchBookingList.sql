SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSearchBookingList]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程 search  訂務記錄  POP UP

	Remarks: 
	********
	


	Example Execution:
	******************
	EXEC [spq].[GetSearchBookingList] @pJson = '{"startDate":"","endDate":"","refNo":"","bookingType":"HOTEL"}'
	
	*/
	@pJson			NVARCHAR(MAX)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	

	


	/*
	DECLARE @sResult TABLE (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		BookingTypeDisplay		NVARCHAR(50),
		BookingContent			NVARCHAR(4000),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		Amt						NUMERIC(18,4),
		RecordDT				DATETIME2(7),
		RecStatusDisplay		NVARCHAR(30)
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	CREATE TABLE #sResult (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		BookingTypeDisplay		NVARCHAR(50),
		BookingContent			NVARCHAR(4000),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		Amt						NUMERIC(18,4),
		RecordDT			DATETIME2(7),
		RecStatusDisplay		NVARCHAR(30)
	)
	
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
		RefTable,
		RefRID,
	    BookingTypeDisplay,
	    BookingContent,
	    PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    Amt,
	    RecordDT,
	    RecStatusDisplay
	)
	VALUES
	(   1,             -- RowID - bigint
	    'B340235034',            -- RefNo - varchar(30)
		'eBookingHotel',
		1 ,
	    N'酒店',           -- BookingTypeDisplay - nvarchar(50)
	    N'booking content ......',           -- BookingContent - nvarchar(4000)
	    N'公司送客',           -- PaymentMethodDisplay - nvarchar(50)
	    'N',            -- IsBonusShare - char(1)
	    N'HKD',           -- CurrCodeDisplay - nvarchar(20)
	    30,          -- Amt - numeric(18, 4)
	    SYSDATETIME(), -- RecordDT - datetime2(7)
	    N'處理中'            -- RecStatusDisplay - nvarchar(30)
	    )
	
	SELECT
	sr.RowID,
    sr.RefNo,
    sr.RefTable,
    sr.RefRID,
    sr.BookingTypeDisplay,
    sr.BookingContent,
    sr.PaymentMethodDisplay,
    sr.IsBonusShare,
    sr.CurrCodeDisplay,
    sr.Amt,
    sr.RecordDT,
    sr.RecStatusDisplay
	FROM #sResult AS sr
	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

END
GO
