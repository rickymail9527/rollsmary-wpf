SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanSolution_BySolutionRID]
/*
	Description:
	************
	現金借貸 ->
	聯絡紀錄 - 方案LIST POPUP/ 
	聯絡紀錄更新 - 方案管理

	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetCashLoanSolution_BySolutionRID] 10000000010000

	*/
    @pSolutionRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		RefNo				VARCHAR(15),
		CrtTimestamp		DATETIME2(7),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		OverdueAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020

		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT, -- added on 15/05/2020
		--
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdByCName			NVARCHAR(30),
		IsEditSolution		CHAR(1),
	    UpdDT				DATETIME2(7)
	)
	*/


	

	DECLARE 
	@sSolutionRID BIGINT = @pSolutionRID,
	@sIsEditSolution CHAR(1) = 'N';

	SELECT 
	@sIsEditSolution = st.ItemValue
	FROM dbo.SysTable st
	WHERE ItemCode = 'IS_EDIT_CREDIT_CONTROL_SOLUTION'

	SELECT 
	cls.RowID,
    cls.RefNo,
    cls.CrtTimestamp,
    cls.StartDate,
    cls.EndDate,
    cls.Solution,
    cls.Postpone,
    cls.SolutionExpDate,
    cls.SolutionStatus,
    cls.TargetRtnAmt,
    cls.TargetPenaltyRtnAmt,
    cls.OverdueAmt,
    cls.RealRtnAmt,
    cls.RealPenaltyRtnAmt,
	cls.ReturnType, -- added on 15/05/2020
	cls.TotalRtnAmt,  -- added on 15/05/2020
	cls.CurrPeriod, -- added on 15/05/2020
	cls.TotalPeriod, -- added on 15/05/2020
    cls.RecStatus,
    cls.UpdBy,
	ISNULL(mu.wCName, N'') AS UpdByCName,
	@sIsEditSolution AS IsEditSolution,
    cls.UpdDT 
	FROM dbo.CashLoanSolution cls
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON cls.UpdBy = mu.RowID
	WHERE 
		cls.RowID = @sSolutionRID

END
GO
