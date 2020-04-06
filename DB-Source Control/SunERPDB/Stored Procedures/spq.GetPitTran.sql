SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTran]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pAgentCodeIn	VARCHAR(14) = '',
	@pPitDate		DATE = NULL,
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sPitDate DATE = @pPitDate,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		CrtTimestamp		DATETIME2(7), 
		PitDate				DATE, 
		PitYear				VARCHAR(4), 
		PitMonth			VARCHAR(2), 
		CheckInDT			DATETIME2(7), 
		CheckOutDT			DATETIME2(7),  -- NULL
		AgentCodeIn			VARCHAR(14), 
		PitAuthType			VARCHAR(10), 
		AgentType			VARCHAR(15), 
		MDAgentType			VARCHAR(15), 
		RollTranNo			VARCHAR(14), 
		AgentStaffName		NVARCHAR(50), 
		CurrCode			VARCHAR(3), 
		ChipCode			VARCHAR(10), 
		PlayType			VARCHAR(10), 
		FxRate				NUMERIC(12,6), 
		OperateType			VARCHAR(5), 
		RouteUsrID			VARCHAR(50), 
		Remark				NVARCHAR(500), 
		SMSRemark			NVARCHAR(500), 
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordCount			INT
	)
	--*/

;WITH tResult AS (
	SELECT 
		pt.RowID,
        pt.CompNo,
        pt.CageCodeIn,
        pt.CrtTimestamp,
        pt.PitDate,
        pt.PitYear,
        pt.PitMonth,
        pt.CheckInDT,
        pt.CheckOutDT,
        pt.AgentCodeIn,
        pt.PitAuthType,
        pt.AgentType,
        pt.MDAgentType,
        pt.RollTranNo,
        pt.AgentStaffName,
        pt.CurrCode,
        pt.ChipCode,
        pt.PlayType,
        pt.FxRate,
        pt.OperateType,
        pt.RouteUsrID,
        pt.Remark,
        pt.SMSRemark,
        pt.RecStatus,
        pt.UpdBy,
        pt.UpdDT  
	FROM dbo.PitTran pt	
	WHERE 
		(@sCompNo = 0 OR pt.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pt.CageCodeIn = @sCageCodeIn)
		AND (pt.AgentCodeIn = @sAgentCodeIn)
		AND (@sPitDate IS NULL OR pt.PitDate = @sPitDate)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	
END


GO
