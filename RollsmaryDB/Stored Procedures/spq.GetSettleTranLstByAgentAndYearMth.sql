SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranLstByAgentAndYearMth] (
	/*
		exec spq.GetSettleTranLstByAgentAndYearMth '201504', '3000010218', 'N'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pIsTryRun VARCHAR(1)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

	IF (@pIsTryRun = 'N')
	BEGIN
		WITH cteAllSettleTran AS (
			SELECT RowID,
			    wSettleTranNo,
			    wAgentCodeIn,
			    wYearMth,
			    wCompNo,
			    wCageCodeIn,
			    wLocationGrp,
			    wStatus
			FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT RowID,
			    wSettleTranNo,
			    wAgentCodeIn,
			    wYearMth,
			    wCompNo,
			    wCageCodeIn,
			    wLocationGrp,
			    wStatus 
			FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     )
		SELECT est.RowID,
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wYearMth,
			est.wCompNo,
			est.wCageCodeIn,
			est.wLocationGrp,
			mlu.wTitle AS wLocationCName
		FROM cteAllSettleTran est
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = est.wCageCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
	END
	ELSE
	BEGIN
		WITH cteAllSettleTran_TryRun AS (
		  SELECT
			 RowID, wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wLocationGrp, wStatus
		  FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT
			 RowID, wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wLocationGrp, wStatus
		  FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	     )
		SELECT est.RowID,
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wYearMth,
			est.wCompNo,
			est.wCageCodeIn,
			est.wLocationGrp,
			mlu.wTitle AS wLocationCName
		FROM cteAllSettleTran_TryRun est
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = est.wCageCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
	END
END
GO
