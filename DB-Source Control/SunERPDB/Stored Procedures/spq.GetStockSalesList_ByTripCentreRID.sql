SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetStockSalesList_ByTripCentreRID]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程  訂務記錄  LIST

	Remarks: 
	********
	


	Example Execution:
	******************
	EXEC [spq].[GetStockSalesList_ByTripCentreRID] 1 ,1 ,10
	
	*/
	@pTripCentreRID	BIGINT,
	@pPageNum		INT,
	@pPageSize		INT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE
	@sTripCentreRID BIGINT = @pTripCentreRID,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	


	/*
	DECLARE @sResult TABLE (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		ProductName				NVARCHAR(100),
		ProductType				NVARCHAR(100),
		DeptNameDisplay			NVARCHAR(50),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		SingleAmt				NUMERIC(18,4),
		Quantity				INT,
		Amt						NUMERIC(18,4),
		RecordDT				DATETIME2(7),
		RecStatusDisplay		NVARCHAR(30),
		RecordCount				INT
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	CREATE TABLE #sResult (
		RowID					BIGINT,
		RefNo					VARCHAR(30),
		RefTable				VARCHAR(50),
		RefRID					BIGINT,
		ProductName				NVARCHAR(100),
		ProductType				NVARCHAR(100),
		DeptNameDisplay			NVARCHAR(50),
		PaymentMethodDisplay	NVARCHAR(50),
		IsBonusShare			CHAR(1),
		CurrCodeDisplay			NVARCHAR(20),
		SingleAmt				NUMERIC(18,4),
		Quantity				INT,
		Amt						NUMERIC(18,4),
		RecordDT				DATETIME2(7),
		RecStatusDisplay		NVARCHAR(30)
	)
	
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
	    RefTable,
	    RefRID,
	    ProductName,
	    ProductType,
	    DeptNameDisplay,
		PaymentMethodDisplay,
	    IsBonusShare,
	    CurrCodeDisplay,
	    SingleAmt,
	    Quantity,
	    Amt,
	    RecordDT,
	    RecStatusDisplay
	)
	VALUES
	(   1,             -- RowID - bigint
	    'G42348541',            -- RefNo - varchar(30)
	    'eStockSales',            -- RefTable - varchar(50)
	    1,             -- RefRID - bigint
	    N'萬寶路(紅萬)',           -- ProductName - nvarchar(100)
	    N'香煙',           -- ProductType - nvarchar(100)
	    N'IT部',           -- DeptNameDisplay - nvarchar(50)
		N'BTM 訂單',   -- PaymentMethodDisplay
	    'Y',            -- IsBonusShare - char(1)
	    N'港幣',           -- CurrCodeDisplay - nvarchar(20)
	    13,          -- SingleAmt - numeric(18, 4)
	    1,             -- Quantity - int
	    13,          -- Amt - numeric(18, 4)
	    SYSDATETIME(), -- RecordDT - datetime2(7)
	    N'處理中'            -- RecStatusDisplay - nvarchar(30)
	    )
	
	SELECT
	sr.RowID,
    sr.RefNo,
    sr.RefTable,
    sr.RefRID,
    sr.ProductName,
    sr.ProductType,
    sr.DeptNameDisplay,
	sr.PaymentMethodDisplay,
    sr.IsBonusShare,
    sr.CurrCodeDisplay,
    sr.SingleAmt,
    sr.Quantity,
    sr.Amt,
    sr.RecordDT,
    sr.RecStatusDisplay,
	1 AS RecordCount
	FROM #sResult AS sr
	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

END
GO
