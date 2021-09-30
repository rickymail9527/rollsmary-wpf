SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlSolution_BySolutionRID]
/*
	Description:
	************
	聯絡紀錄 - 方案LIST  -> 編輯方案 popup /
	聯絡紀錄更新 - 方案管理

	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetCreditControlSolution_BySolutionRID] 95000000010265

	*/
    @pSolutionRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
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
		-- OP# 38519  分期方案管理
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
	ccs.RowID,
    ccs.CompNo,
    ccs.CageCodeIn,
    ccs.CrtTimestamp,
    ccs.AgentCodeIn,
    ccs.StartDate,
    ccs.EndDate,
    ccs.Solution,
    ccs.Postpone,
    ccs.SolutionExpDate,
    ccs.SolutionStatus,
    ccs.TargetRtnAmt,
    ccs.TargetPenaltyRtnAmt,
    ccs.OverdueAmt,
    ccs.RealRtnAmt,
    ccs.RealPenaltyRtnAmt,
	ccs.ReturnType, -- added on 15/05/2020
	ccs.TotalRtnAmt,  -- added on 15/05/2020
	ccs.CurrPeriod, -- added on 15/05/2020
	ccs.TotalPeriod, -- added on 15/05/2020
    ccs.RecStatus,
    ccs.UpdBy,
	ISNULL(mu.wCName, N'') AS UpdByCName,
	@sIsEditSolution AS IsEditSolution,
    ccs.UpdDT 
	FROM dbo.CreditControlSolution ccs
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON ccs.UpdBy = mu.RowID
	WHERE 
		ccs.RowID = @sSolutionRID

END
GO
