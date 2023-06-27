SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripCentre_ByRowID]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程 detail
	MARY/ SUNEPEOPLE share call



	Remarks: 
	********
	


	Example Execution:
	******************
	[spq].[GetTripCentre_ByRowID] 3

	*/
	@pRowID	BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE
	@sRowID BIGINT = @pRowID;

	


	/*
	DECLARE @sResult TABLE (
		RowID	BIGINT,
		RefNo	VARCHAR(30),
		RecTitle	NVARCHAR(100),
		IsDefaultTitle	CHAR(1),
		AgentCodeIn	VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentName	NVARCHAR(50),
		CustName	NVARCHAR(50),
		StartDate	DATE,
		EndDate		DATE,
		RecStatus	VARCHAR(20),
		CurrCode		VARCHAR(3),
		CurrCodeDisplay	NVARCHAR(20),
		MaxCapitalAmt	NUMERIC(18,4),
		TtlCapitalAmt	NUMERIC(18,4),
		RollingAmt		NUMERIC(18,4),
		RollingMultiple NUMERIC(12,6),
		WinLoss			NUMERIC(18,4),
		CommAmt			NUMERIC(18,4),
		BonusShareAmt	NUMERIC(18,4),
		BonusShareSettleAmt	NUMERIC(18,4),
		Remark		NVARCHAR(2000),
		UpdBy		BIGINT,
		UpdByCName	NVARCHAR(30),
		UpdDT	DATETIME2(7)
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	



	SELECT
	tc.RowID,
    tc.RefNo,
    tc.RecTitle,
    tc.IsDefaultTitle,
    tc.AgentCodeIn,
    ma.wAgentCode_Display AS AgentCodeDisplay,
	ma.wCName AS AgentName,
    tc.CustName,
    tc.StartDate,
    tc.EndDate,
    tc.RecStatus,
    tc.CurrCode,
    mc.wCName AS CurrCodeDisplay,
	tc.MaxCapitalAmt,
    tc.TtlCapitalAmt,
    tc.RollingAmt,
    tc.RollingMultiple,
    tc.WinLoss,
    tc.CommAmt,
    tc.BonusShareAmt,
    tc.BonusShareSettleAmt,
    tc.Remark,
    tc.UpdBy,
    mu.wCName AS UpdByCName,
    tc.UpdDT
	FROM dbo.TripCentre AS tc
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = tc.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCurrency AS mc
		ON mc.wCurrCode = tc.CurrCode
	INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = tc.UpdBy
	WHERE 
	tc.RowID = @sRowID

	
END
GO
