SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlSummary]


/*
	Description:
	************
	This SP gets records from dbo.CreditControlAsset
	信貸V4 - 信貸老闆開會用版面 --> 信貸概況

	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetCreditControlSummary] '1000010180' 

	*/
	@pAgentCodeIn VARCHAR(14)
    
AS
BEGIN
    SET NOCOUNT ON;
	--/*
	DECLARE @sResult TABLE
	(
		AgentCodeIn								VARCHAR(14),
		ToTalCreditAmt							NUMERIC(22,4),		-- 總信貸額
		AmountHKD								NUMERIC(22,4),		-- 總借貸 	
		OverdueHKD								NUMERIC(22,4),		-- 總過期欠款 
		PenaltyHKD								NUMERIC(22,4),		-- 罰息 
		DayPassed								INT,				-- 最長天期
		DirectCreditAccAmountHKD				NUMERIC(22,4),		-- 總借貸 (直接授信) 	
		DirectCreditAccOverdueHKD				NUMERIC(22,4),		-- 總過期欠款 (直接授信) 	
		DirectCreditAccPenaltyHKD				NUMERIC(22,4),		-- 罰息 (直接授信) 	
		DirectCreditAccDayPassed				INT,				-- 最長天期(直接授信) 	
		IsMarkerPause							CHAR(1)	,			-- 停M
		CapitalAmt								NUMERIC(18,4),		-- 股本 
		MthInterestAmt							NUMERIC(18,4),		-- 月息 
		MasterCasinoCreditAmt					NUMERIC(18,4),		-- 娛樂埸額 
		CreditAmt								NUMERIC(18,4),		-- 信貸額 
		CreditCapitalAmt						NUMERIC(18,4)		-- U可簽額 			
	)
	--*/


	-- For Agent Grouping & Agent Scope
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL,
        wAgentLevel			INT
    )

	--DECLARE 
	--@pAgentCodeIn  VARCHAR(14) = '1000010180'
	DECLARE
	@sAgentCodeIn  VARCHAR(14) = @pAgentCodeIn

	INSERT INTO @sResult
	(
	    AgentCodeIn,
	    ToTalCreditAmt,
	    AmountHKD,
	    OverdueHKD,
	    PenaltyHKD,
	    DayPassed,
	    DirectCreditAccAmountHKD,
	    DirectCreditAccOverdueHKD,
	    DirectCreditAccPenaltyHKD,
	    DirectCreditAccDayPassed,
	    IsMarkerPause,
	    CapitalAmt,
	    MthInterestAmt,
	    MasterCasinoCreditAmt,
	    CreditAmt,
	    CreditCapitalAmt
	)
	VALUES
	(   @pAgentCodeIn,   -- AgentCodeIn - varchar(14)
	    40.2, -- ToTalCreditAmt - numeric(22, 4)
	    20, -- AmountHKD - numeric(22, 4)
	    30, -- OverdueHKD - numeric(22, 4)
	    40, -- PenaltyHKD - numeric(22, 4)
	    10,    -- DayPassed - int
	    100, -- DirectCreditAccAmountHKD - numeric(22, 4)
	    100, -- DirectCreditAccOverdueHKD - numeric(22, 4)
	    100, -- DirectCreditAccPenaltyHKD - numeric(22, 4)
	    0,    -- DirectCreditAccDayPassed - int
	    'Y',   -- IsMarkerPause - char(1)
	    10.2, -- CapitalAmt - numeric(18, 4)
	    0, -- MthInterestAmt - numeric(18, 4)
	    10, -- MasterCasinoCreditAmt - numeric(18, 4)
	    10, -- CreditAmt - numeric(18, 4)
	    10  -- CreditCapitalAmt - numeric(18, 4)
	    )
	
	SELECT * FROM @sResult

	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

END
GO
