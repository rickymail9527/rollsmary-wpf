SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettleTranLstByAgentAndYearMth] (
	/*
		exec dbo.spqGetSettleTranLstByAgentAndYearMth '201504', '3000010218', 'N'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pIsTryRun VARCHAR(1)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF (@pIsTryRun = 'N')
	BEGIN
		SELECT est.RowID,
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wYearMth,
			est.wCompNo,
			est.wLocationGrp,
			mlu.wTitle AS wLocationCName
		FROM dbo.eSettleTran est
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
	END
	ELSE
	BEGIN
		SELECT est.RowID,
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wYearMth,
			est.wCompNo,
			est.wLocationGrp,
			mlu.wTitle AS wLocationCName
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
	END
END
GO
