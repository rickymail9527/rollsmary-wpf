SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptRemittanceTran_Cage] (
	@pCageCodeIn					VARCHAR(14),
	@pFDate							DATE,
	@pTDate							DATE,
	@pInJson						NVARCHAR(max),
	@pOutJson						NVARCHAR(max) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 
		@sCageCodeIn					VARCHAR(14) = @pCageCodeIn,
		@sFDate							DATE = @pFDate,
		@sTDate							DATE = @pTDate

	CREATE TABLE #sGetRptRemittanceTran_Cage_Agent
	(
		AgentCodeIn VARCHAR(14),
		BatchUUID VARCHAR(30),
		RefundBatchUUID VARCHAR(30),
		ExchangeCageCodeIn VARCHAR(14)
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN

		INSERT INTO #sGetRptRemittanceTran_Cage_Agent
		(
		   AgentCodeIn,
           BatchUUID,
           RefundBatchUUID,
		   ExchangeCageCodeIn
         
		)
		SELECT 	   
			AgentCodeIn,
			BatchUUID,
			RefundBatchUUID,
			ExchangeCageCodeIn
        
		FROM OPENJSON (@pInJson) 
		WITH (
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
			BatchUUID VARCHAR(30) '$.BatchUUID',
			RefundBatchUUID VARCHAR(30) '$.RefundBatchUUID',
			ExchangeCageCodeIn VARCHAR(14) '$.ExchangeCageCodeIn'
		) 

	END

	CREATE TABLE #sGetRptRemittanceTran_Cage_Result
	(
		[RowID] BIGINT,
		[CompNo] INT,
		[CageCodeIn] VARCHAR(14),
		[BatchUUID] VARCHAR(30),
		[CrtTimestamp] DATETIME2(7),
		[UUID] VARCHAR(30),
		[UpdBy] BIGINT,
		[UpdDT] DATETIME2(7),
		[AuthBy] BIGINT,
		[RecStatus] VARCHAR(1),
		[RemittanceRecStatus] INT
	);

	IF (SELECT COUNT(1) FROM #sGetRptRemittanceTran_Cage_Agent) > 0
	BEGIN
		INSERT INTO #sGetRptRemittanceTran_Cage_Result
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    BatchUUID,
		    CrtTimestamp,
		    UUID,
		    UpdBy,
		    UpdDT,
		    AuthBy,
		    RecStatus,
		    RemittanceRecStatus
		)
		
		SELECT rt.RowID,
			rt.CompNo,
			rt.CageCodeIn,
			rt.BatchUUID,
			rt.CrtTimestamp,
			rt.UUID,
			rt.UpdBy,
			rt.UpdDT,
			rt.AuthBy,
			rt.RecStatus,
			rt.RemittanceRecStatus
		FROM dbo.RemittanceTranExchange rt
		INNER JOIN #sGetRptRemittanceTran_Cage_Agent ca
		ON rt.BatchUUID = ca.BatchUUID
		OR rt.BatchUUID = ca.RefundBatchUUID
		WHERE rt.CrtTimestamp BETWEEN @sFDate AND @sTDate
		AND (@sCageCodeIn = '' OR rt.CageCodeIn = @sCageCodeIn)
		AND (rt.RecStatus = 'C')
	END
	ELSE
	BEGIN
		INSERT INTO #sGetRptRemittanceTran_Cage_Result
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    BatchUUID,
		    CrtTimestamp,
		    UUID,
		    UpdBy,
		    UpdDT,
		    AuthBy,
		    RecStatus,
		    RemittanceRecStatus
		)
		SELECT rt.RowID,
			   rt.CompNo,
			   rt.CageCodeIn,
			   rt.BatchUUID,
			   rt.CrtTimestamp,
			   rt.UUID,
			   rt.UpdBy,
			   rt.UpdDT,
			   rt.AuthBy,
			   rt.RecStatus,
			   rt.RemittanceRecStatus
		FROM dbo.RemittanceTranExchange rt
		WHERE rt.CrtTimestamp BETWEEN @sFDate AND @sTDate
		AND (@sCageCodeIn = '' OR rt.CageCodeIn = @sCageCodeIn)
		AND (rt.RecStatus = 'C')
	END

	SELECT @pOutJson =( 
	SELECT * FROM #sGetRptRemittanceTran_Cage_Result
	FOR JSON AUTO)

	SELECT @pOutJson = ISNULL(@pOutJson,'')

	SELECT * FROM #sGetRptRemittanceTran_Cage_Result

	IF OBJECT_ID('tempdb..#sGetRptRemittanceTran_Cage_Result') IS NOT NULL
    DROP TABLE #sGetRptRemittanceTran_Cage_Result;
	IF OBJECT_ID('tempdb..#sGetRptRemittanceTran_Cage_Agent') IS NOT NULL
	DROP TABLE #sGetRptRemittanceTran_Cage_Agent

END






















GO
