SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetRollingSettleTran]
(
/*
	版面: 
	exec [SUNERP].[spq].[GetTelebetRollingSettleTran] '','','',null,null,1,100
*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
    @pSysStatus		VARCHAR(1),
	@pBeginDt		DATETIME2,
	@pEndDt			DATETIME2,
	@pPageNum		INT = 1,
    @pPageSize		INT = 999 
)
AS
BEGIN
    SET NOCOUNT ON;

	--for dbml	
	/*
	DECLARE @sRtnTable AS TABLE(
		RowID BIGINT NOT NULL,
		PitDate DATE NOT NULL,
		PitYear VARCHAR(4) NOT NULL,
		PitMonth VARCHAR(2) NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode NVARCHAR(20),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		CurrCode VARCHAR(3) NOT NULL,
		RollingCommission NUMERIC(18,4) NOT NULL,
		UUID VARCHAR(30) NOT NULL,
		SysStatus VARCHAR(1) NOT NULL,
		UpdBy BIGINT NOT NULL,
		UpdByCName NVARCHAR(30),
		UpdDT DATETIME2(7) NOT NULL,
		RecordCount INT
	)
	SELECT * FROM @sRtnTable;
	RETURN;
	--*/
		
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pSysStatus = ISNULL(@pSysStatus,' ')	;
	SET @pCurrCode = ISNULL(@pCurrCode,' ')	;
	
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

	;WITH cteData AS (  
		SELECT trst.RowID,
			   trst.PitDate,
			   trst.PitYear,
			   trst.PitMonth,
			   trst.AgentCodeIn,
			   ma.wAgentCode AS AgentCode,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   trst.CurrCode,
			   trst.RollingCommission,
			   trst.UUID,
			   trst.SysStatus,
			   trst.UpdBy,
			   mu.wCName AS UpdByCName,
			   trst.UpdDT
		FROM dbo.TelebetRollingSettleTran trst
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = trst.AgentCodeIn
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = trst.UpdBy
		WHERE (@pAgentCodeIn = '' OR trst.AgentCodeIn = @pAgentCodeIn)
			AND (@pSysStatus = '' OR trst.SysStatus = @pSysStatus)
			AND (@pCurrCode = '' OR trst.CurrCode = @pCurrCode)
			AND (@pBeginDt IS NULL OR (trst.PitDate >= @pBeginDt))
			AND (@pEndDt IS NULL OR (trst.PitDate <= @pEndDt))                   

	),cteRecordCount AS (
		SELECT COUNT(0) AS RecordCount FROM cteData
	)
	SELECT twt.*, rd.RecordCount FROM cteData twt, cteRecordCount AS rd							           
        ORDER BY twt.UpdDT DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );

	
END;
GO
