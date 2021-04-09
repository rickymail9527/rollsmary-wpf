SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptProgramCentreSettle](
	@pRefNo VARCHAR(30) = '',
	@pFDate  DATETIME2(7),
	@pTDate  DATETIME2(7),
	@pSettleFDate  DATETIME2(7),
	@pSettleTDate  DATETIME2(7),
	@pAgentCodeIn		VARCHAR(14) = ''

)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	SET @pFDate = CONVERT(DATE, @pFDate);
	SET @pTDate = CONVERT(DATE, @pTDate);
	SET @pSettleFDate = CONVERT(DATE, @pSettleFDate);
	SET @pSettleTDate = CONVERT(DATE, @pSettleTDate);


	DECLARE
		@sRefNo VARCHAR(30) = ISNULL(@pRefNo, ''),
		@sAgentCodeIn VARCHAR(14) = ISNULL(@pAgentCodeIn,'')

	DECLARE @sReturn table(
		RowNum int,
		RefNo VARCHAR(30),
		StartDate DATE,
		SettleDate DATE,
		AgentCodeIn VARCHAR(14),
		AgentCode NVARCHAR(20),
		RollingAmt NUMERIC(18,4), 
		CommRate NUMERIC(12,6), 
		CommAmtHKD NUMERIC(18,4), 
		RewardsAmtHKD NUMERIC(18,4), 
		ExpAmtHKD NUMERIC(18,4), 
		ExpFreeAmtHKD NUMERIC(18,4), 
		NetRewardsAmtHKD NUMERIC(18,4),
		ReferrerCode NVARCHAR(20),
		ReferrerCommRate NUMERIC(12,6), 
		ReferrerCommAmtHKD NUMERIC(18,4)
	)

	-- For dbml
	--SELECT * FROM @sReturn
	--ORDER BY RefNo, AgentCode
	--RETURN;



	-----------------------------------------------
	
	INSERT INTO @sReturn (
		RowNum,
		RefNo,
		StartDate,
		SettleDate,
		AgentCodeIn,
		AgentCode,
		RollingAmt,
		CommRate,
		CommAmtHKD,
		RewardsAmtHKD,
		ExpAmtHKD,
		ExpFreeAmtHKD,
		NetRewardsAmtHKD,
		ReferrerCode,
		ReferrerCommRate,
		ReferrerCommAmtHKD
	)
	SELECT 
	    RowNum = ROW_NUMBER() OVER (ORDER BY sum1.RefNo, ma.wAgentCode),
		sum1.RefNo,
		sum1.StartDate, 
		sum1.SettleDate,
        sum1.AgentCodeIn,
		ma.wAgentCode, 
		sum1.RollingAmt,
        sum1.CommRate,
        sum1.CommAmtHKD,
		sum1.RewardsAmtHKD,
        sum1.ExpAmtHKD,
        sum1.ExpFreeAmtHKD,
        sum1.NetRewardsAmtHKD,
		0,
		0,
		0
	FROM (
		SELECT pc.RefNo, pc.StartDate,  SettleDate=CAST(pc.CrtTimestamp AS DATE), pc.AgentCodeIn, RollingAmt = SUM(pcs.RollingAmt), CommRate = MAX(pcsd.CommRate), CommAmtHKD = SUM(pcs.CommAmtHKD)
		, RewardsAmtHKD = SUM(pcs.RewardsAmtHKD), ExpAmtHKD = SUM(pcs.ExpAmtHKD), ExpFreeAmtHKD = SUM(pcs.ExpFreeAmtHKD), NetRewardsAmtHKD = SUM(pcs.NetRewardsAmtHKD)
		FROM dbo.ProgramCentreSettle pcs INNER JOIN dbo.ProgramCentreSettleDtl pcsd ON pcsd.ProgramCentreSettleRID = pcs.RowID
		INNER JOIN dbo.ProgramCentre pc ON pc.RowID = pcs.ProgramCentreRID WHERE pcs.RecStatus ='A'
		AND (@sRefNo = '' OR pc.RefNo = @sRefNo )
		AND (@sAgentCodeIn ='' OR pc.AgentCodeIn = @sAgentCodeIn)
		AND ( 
				( (@pFDate IS NULL OR @pFDate <= pc.StartDate) AND (@pTDate IS NULL OR @pTDate >= pc.StartDate) )
			OR 
				( (@pSettleFDate IS NULL OR @pSettleFDate <= CAST(pc.CrtTimestamp AS DATE)) AND (@pSettleTDate IS NULL OR @pSettleTDate >= CAST(pc.CrtTimestamp AS DATE) ) )
		)
		GROUP BY pc.RefNo, pc.StartDate, pc.AgentCodeIn, CAST(pc.CrtTimestamp AS DATE)
		) sum1
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = sum1.AgentCodeIn 
	ORDER BY sum1.RefNo, ma.wAgentCode


	SELECT * FROM @sReturn
	ORDER BY RefNo, AgentCode

END;
GO
