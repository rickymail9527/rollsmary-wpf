SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRtnListByCashLoanSolutionRID]
/*
	Description:
	************

	Remarks: 
	********
	現金借貸 -> 聯絡紀錄更新 -- 方案回數紀錄
	Example Execution:
	******************
	EXEC [spq].[GetRtnListByCashLoanSolutionRID] 10000000010000


	M - M還M
	C - 現碼還M
	R - 存M還M
	W - 贏錢還M
	S - 佣金回M
	T - 匯款還M

	*/
     @pSolutionRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
    /*
	DECLARE @sResult TABLE
	(
		RecDate					DATE,
		RefNo					VARCHAR(50),
		RtnAmt					NUMERIC(18, 4),
		RtnPenaltyAmt			NUMERIC(18, 4),
		ReturnType				NVARCHAR(10),
		CurrCode				VARCHAR(3)
	)
	*/
	--DECLARE 		
	--@pSolutionRID BIGINT = 95000000010005;

	DECLARE 		
		@sSolutionRID BIGINT = @pSolutionRID,
		@sToday			DATE = dbo.fnUTC8Now()


	CREATE TABLE #sMarkerReturnTypeOptLst (
		ReturnType	VARCHAR(10),
		Title		NVARCHAR(10)
	)
	
	
	INSERT INTO #sMarkerReturnTypeOptLst
	(
	    ReturnType,
	    Title
	)
	VALUES
	(   
		'M', -- ReturnType - varchar(10)
	    N'M還M' -- Title - nvarchar(10)
	),
	(   
		'C', -- ReturnType - varchar(10)
	    N'現碼還M' -- Title - nvarchar(10)
	),
	(   
		'R', -- ReturnType - varchar(10)
	    N'存M還M' -- Title - nvarchar(10)
	),
	(   
		'W', -- ReturnType - varchar(10)
	    N'贏錢還M' -- Title - nvarchar(10)
	),
	(   
		'S', -- ReturnType - varchar(10)
	    N'佣金回M' -- Title - nvarchar(10)
	),
	(   
		'T', -- ReturnType - varchar(10)
	    N'匯款還M' -- Title - nvarchar(10)
	)


	
	SELECT 
		eit.wDate AS RecDate,
		eit.wRefNo AS RefNo,
		eit.wAmount AS RtnAmt,
		eit.wPenaltyRtnAmount AS RtnPenaltyAmt,
		sm.Title AS ReturnType,
		eit.wCurrCode AS CurrCode
	FROM RollsMary.dbo.eIOUTran eit
	INNER JOIN dbo.CashLoanSolution cls
		ON cls.RefNo = eit.wRefNo 
	INNER JOIN #sMarkerReturnTypeOptLst sm
		ON sm.ReturnType = eit.wReturnType
	WHERE 
		cls.RowID = @sSolutionRID
		AND eit.wIOUType = 'CH'
		AND RIGHT(eit.wTranType, 1) = 'R'
		AND eit.wDate BETWEEN cls.StartDate AND cls.SolutionExpDate
	


	
	IF OBJECT_ID('tempdb..#sMarkerReturnTypeOptLst') IS NOT NULL
		DROP TABLE #sMarkerReturnTypeOptLst
END
GO
