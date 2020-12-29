SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRemittanceTranExchange] (
	@pCageCodeIn VARCHAR(14),
	@pFmDT DATETIME2(7),
	@pToDT DATETIME2(7),
	@pRecStatus VARCHAR(1),
	@pRemittanceRecStatus INT,
	@pPageSize				INT = 20,
	@pPageNum				INT = 1,
	@pOutJson NVARCHAR(max) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
			@sRecStatus VARCHAR(1) = @pRecStatus,
			@sFmDT DATETIME2(7) = ISNULL(@pFmDT,'2000-01-01'),
			@sToDT DATETIME2(7) = ISNULL(@pToDT,'2099-01-01'),
			@sRemittanceRecStatus INT = ISNULL(@pRemittanceRecStatus,0)

	IF	@sFmDT = ''
	BEGIN
		SET @sFmDT ='2000-01-01'
	END

	IF	@sToDT = ''
	BEGIN
		SET @sToDT ='2099-01-01'
	END

	;WITH cteData AS(
		SELECT rt.RowID,
               rt.CompNo,
               rt.CageCodeIn,
               rt.BatchUUID,
               rt.CrtTimestamp,
               rt.UUID,
               rt.UpdBy,
               rt.UpdDT,
               rt.AuthBy,
               rt.ResponseStatus,
               rt.RecStatus,
               rt.RemittanceRecStatus,
			   rt.CancelRemark,
			   rt.ReservedBy
		FROM dbo.RemittanceTranExchange rt 
		WHERE rt.CageCodeIn = @sCageCodeIn
		AND (@sRemittanceRecStatus = 0 OR rt.RemittanceRecStatus = @sRemittanceRecStatus)
		AND (
		(rt.CrtTimestamp BETWEEN @sFmDT AND @sToDT AND (rt.RecStatus = @sRecStatus OR @sRecStatus = ''))
		OR @sRecStatus = 'A' AND rt.RecStatus IN ('A','R'))
	), cteCnt AS (
		SELECT COUNT(cd.RowID) AS RecordCount 
			FROM cteData AS cd
	)

	SELECT cd.*, RecordCount
		INTO #sGetRemittanceTranExchange_Result
		FROM cteData AS cd, cteCnt AS cc
		  ORDER BY cd.CrtTimestamp DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
		  OPTION (RECOMPILE);

	
	SELECT @pOutJson =( 
	SELECT * FROM #sGetRemittanceTranExchange_Result
	FOR JSON AUTO)

	SELECT @pOutJson = ISNULL(@pOutJson,'')

	SELECT * FROM #sGetRemittanceTranExchange_Result

	IF OBJECT_ID('tempdb..#sGetRemittanceTranExchange_Result') IS NOT NULL
    DROP TABLE #sGetRemittanceTranExchange_Result;

END




























GO
