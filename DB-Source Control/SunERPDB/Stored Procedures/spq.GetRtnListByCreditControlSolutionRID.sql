SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRtnListByCreditControlSolutionRID]
/*
	Description:
	************

	Remarks: 
	********
	信貸聯絡紀錄更新  -- 方案回數紀錄
	Example Execution:
	******************
	EXEC [spq].[GetRtnListByCreditControlSolutionRID] 95000000010256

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
		ReturnType				NVARCHAR(10)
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
		'C', -- ReturnType - varchar(10)
	    N'現碼還M' -- Title - nvarchar(10)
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

	;WITH cteIOUTran AS (
		SELECT 
			eit.RowID,
			eit.wRefNo,
			eit.wAmount AS Amt,
			eit.wPenaltyRtnAmount AS PenaltyRtnAmount,
			sm.Title,
			eit.wDate,
			eit.wCurrCode
		FROM dbo.CreditControlSolutionRefIOU ccsri
		INNER JOIN RollsMary.dbo.eIOUTran eit
			ON ccsri.IOURefNo = eit.wRefNo
		INNER JOIN dbo.CreditControlSolution ccs
			ON ccs.RowID = ccsri.SolutionRID
		INNER JOIN #sMarkerReturnTypeOptLst sm
			ON sm.ReturnType = eit.wReturnType
		WHERE 
			ccsri.SolutionRID = @sSolutionRID
			AND eit.wIOUType <> 'CH'
			AND RIGHT(eit.wTranType, 1) = 'R'	
			AND eit.wReturnType IN ('C', 'W', 'S', 'T')
			AND eit.wDate BETWEEN ccs.StartDate AND ccs.SolutionExpDate
	),
	cteSpecialIOUTran AS (
		SELECT 
			esit.RowID,
			esit.wRefNo ,
			esit.wAmount AS Amt,
			esit.wPenaltyRtnAmount AS PenaltyRtnAmount,
			sm.Title,
			esit.wDate,
			esit.wCurrCode
		FROM dbo.CreditControlSolutionRefIOU ccsri
		INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
			ON ccsri.IOURefNo = esit.wRefNo
		INNER JOIN dbo.CreditControlSolution ccs
			ON ccs.RowID = ccsri.SolutionRID			
		INNER JOIN #sMarkerReturnTypeOptLst sm
			ON sm.ReturnType = esit.wReturnType
		WHERE 
			ccsri.SolutionRID = @sSolutionRID
			AND esit.wIOUType <> 'CH'
			AND RIGHT(esit.wTranType, 1) = 'R'	
			AND esit.wReturnType IN ('C', 'W', 'S', 'T')
			AND esit.wDate BETWEEN ccs.StartDate AND ccs.SolutionExpDate
	)	
	SELECT 
		cit.wDate AS RecDate,
		cit.wRefNo AS RefNo,
		cit.Amt AS RtnAmt,
		cit.PenaltyRtnAmount AS RtnPenaltyAmt,
		cit.Title AS ReturnType,
		wCurrCode AS CurrCode
	FROM cteIOUTran cit
	UNION ALL
	SELECT 
		csi.wDate AS RecDate,
		csi.wRefNo AS RefNo,
		csi.Amt AS RtnAmt,
		csi.PenaltyRtnAmount AS RtnPenaltyAmt,
		csi.Title AS ReturnType,
		wCurrCode AS CurrCode
	FROM cteSpecialIOUTran csi

	
	IF OBJECT_ID('tempdb..#sMarkerReturnTypeOptLst') IS NOT NULL
		DROP TABLE #sMarkerReturnTypeOptLst
END
GO
