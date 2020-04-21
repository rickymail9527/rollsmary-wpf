SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentCommDrinkByLocation] (
	/*
		exec dbo.spqGetAgentCommDrinkByLocation '1000010180', '201405', 'philippines'

		select distinct wLocation from mCompany
		where wStatus = 'A'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pLocation VARCHAR(50)
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT 
		ROW_NUMBER() OVER (
				ORDER BY eacdd.wCurr
				) AS RowID,
		eacdd.wCurr,
		eacdd.wFxRateCurrToLocal,
		eacdd.wFxRateDivideCurrToLocal,
		sum(eacdd.wDrinkShareOrg) AS wDrinkShareOrg,
		sum(eacdd.wDrinkShare) AS wDrinkShare,
		sum(eacdd.wDrinkNonShareOrg) AS wDrinkNonShareOrg,
		sum(eacdd.wDrinkNonShare) AS wDrinkNonShare,
		sum(eacdd.wCommOrg) AS wCommOrg,
		sum(eacdd.wComm) AS wComm
	FROM dbo.eAgentCommDrinkDtl eacdd
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = eacdd.wCompNo
	WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		AND eacdd.wYearMth = @pYearMth
		AND mc.wLocation = @pLocation
	GROUP BY eacdd.wCurr,
		eacdd.wFxRateCurrToLocal,
		eacdd.wFxRateDivideCurrToLocal
END TRY

BEGIN CATCH
	ROLLBACK;
		/* 
	SELECT
		ERROR_NUMBER() AS ErrorNumber,
		ERROR_SEVERITY() AS ErrorSeverity,
		ERROR_STATE() AS ErrorState,
		ERROR_PROCEDURE() AS ErrorProcedure,
		ERROR_LINE() AS ErrorLine,
		ERROR_MESSAGE() AS ErrorMessage
	--*/
END CATCH
GO
