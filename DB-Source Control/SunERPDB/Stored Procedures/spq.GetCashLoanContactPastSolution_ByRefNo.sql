SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanContactPastSolution_ByRefNo]
/*
	Description:
	************
	This SP used to get the past solutions of CashLoanSolution 
	過往方案 SP

	拎當日之前的方案記錄

	Remarks: 
	********
	
	Example Execution:
	******************
		exec [spq].[GetCashLoanContactPastSolution_ByRefNo] 'A146156', 'N'
	*/
    @pRefNo VARCHAR(15),
	@pIsShowAll	  CHAR(1) = 'N'
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowNum				BIGINT,
		SolutionDate		DATE, -- 日期 SolutionExpDate
		Solution			NVARCHAR(1000), -- 方案內容
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- 方案回息金額
		OverdueAmt          NUMERIC(18, 4), -- 方案定立時總借貸
		RealRtnAmt			NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- 已回息金額
		StartDate			DATE,
		EndDate				DATE,
		Postpone			INT, -- 方案延期
		SolutionStatusTitle	NVARCHAR(20)
	)
	SELECT * FROM @sResult RETURN
	RETURN
	--*/


	DECLARE 
	@slatestSolutionRID BIGINT,
	@sRefNo  VARCHAR(15) = @pRefNo,
	@sIsShowAll		CHAR(1) = @pIsShowAll


	CREATE TABLE #sAllSolution (
		SolutionDate	DATE, -- 日期
		Solution		NVARCHAR(1000), -- 方案內容
		SolutionStatus	VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- 方案回息金額
		OverdueAmt          NUMERIC(18, 4), -- 方案定立時總借貸
		RealRtnAmt			NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- 已回息金額
		CrtTimestamp	DATETIME2(7),
		StartDate			DATE,
		EndDate				DATE,
		Postpone			INT,
		SolutionStatusTitle	NVARCHAR(20)
	)

	-- get latest ContactDate
	SELECT 
	@slatestSolutionRID = cls.RowID
	FROM dbo.CashLoanSolution cls
	INNER JOIN dbo.CashLoanContact clc
		ON clc.RefNo = cls.RefNo 
	WHERE
	cls.RefNo = @sRefNo
	AND 
	cls.RecStatus = 'A'
	AND 
	clc.RecStatus = 'A'


	INSERT INTO #sAllSolution
	(
		SolutionDate,
	    Solution,
		SolutionStatus,
		TargetRtnAmt, -- 方案回本金額
		TargetPenaltyRtnAmt, -- 方案回息金額
		OverdueAmt, -- 方案定立時總借貸
		RealRtnAmt, -- 已回本金額
		RealPenaltyRtnAmt, -- 已回息金額
		CrtTimestamp,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle	
	)
	SELECT
	cls.SolutionExpDate AS SolutionDate,
	cls.Solution,
	cls.SolutionStatus,
	cls.TargetRtnAmt, 
	cls.TargetPenaltyRtnAmt, 
	cls.OverdueAmt,
	cls.RealRtnAmt,
	cls.RealPenaltyRtnAmt, 
	cls.CrtTimestamp,
	cls.StartDate,
	cls.EndDate,
	cls.Postpone,
	lui.Title
	FROM dbo.CashLoanSolution cls
	INNER JOIN dbo.LookUpItem lui 
		ON cls.SolutionStatus = lui.RecCode
	WHERE 
		cls.RefNo = @sRefNo
		AND lui.RecType = 'CREDIT_SOLUTION_STATUS' AND lui.RecStatus = 'A'



	IF @sIsShowAll = 'Y'
	BEGIN

		;WITH cteAllSolution AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY CrtTimestamp ) AS RowNum,
                sas.SolutionDate,
                sas.Solution,
				sas.SolutionStatus,
				sas.TargetRtnAmt, -- 方案回本金額
				sas.TargetPenaltyRtnAmt, -- 方案回息金額
				sas.OverdueAmt,
				sas.RealRtnAmt, -- 已回本金額
				sas.RealPenaltyRtnAmt, -- 已回息金額
                sas.CrtTimestamp,
				sas.StartDate,
				sas.EndDate,
				sas.Postpone,
				sas.SolutionStatusTitle
				FROM #sAllSolution sas
		)
		
		SELECT
		RowNum,
		SolutionDate,
		Solution,
		SolutionStatus,
		TargetRtnAmt,
		TargetPenaltyRtnAmt, 
		OverdueAmt,
		RealRtnAmt, 
		RealPenaltyRtnAmt,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle
		FROM cteAllSolution cas
		ORDER BY cas.RowNum DESC

			
	END 
	ELSE 
	IF @sIsShowAll = 'N' BEGIN

		;WITH cteAllSolution AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY CrtTimestamp ) AS RowNum,
                sas.SolutionDate,
                sas.Solution,
				sas.SolutionStatus,
				sas.TargetRtnAmt, -- 方案回本金額
				sas.TargetPenaltyRtnAmt, -- 方案回息金額
				sas.OverdueAmt,
				sas.RealRtnAmt, -- 已回本金額
				sas.RealPenaltyRtnAmt, -- 已回息金額
                sas.CrtTimestamp,
				sas.StartDate,
				sas.EndDate,
				sas.Postpone,
				sas.SolutionStatusTitle
				FROM #sAllSolution sas
		)
		SELECT TOP 6
		RowNum,
		SolutionDate,
		Solution,
		SolutionStatus,
		TargetRtnAmt,
		TargetPenaltyRtnAmt, 
		OverdueAmt,
		RealRtnAmt, 
		RealPenaltyRtnAmt,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle
		FROM cteAllSolution cas
		ORDER BY cas.RowNum DESC

	END


	IF OBJECT_ID('tempdb..#sAllSolution') IS NOT NULL
		DROP TABLE #sAllSolution
	


END
GO
