SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessProgramCentreSettle]
(
	@pMainCompNo			INT,
	@pProgramCentreRID		BIGINT,
	@pAgentCodeIn			varchar(14),
	@pUpdBy					BIGINT,
	@pAction				CHAR(1), --I = Insert settle, D = Delete settle
	@pErrCode				int OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS

--DECLARE 	@pMainCompNo			INT = 28,
--	@pProgramCentreRID		BIGINT = 90000000010000,
--	@pAgentCodeIn			varchar(14) = '1000010317',
--	@pUpdBy					BIGINT = 1000000124,
--	@pBatchGuid             varchar(30) = '',
--	@pErrCode				int,
--	@pErrMsg				NVARCHAR(200)

BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @sTotalRolling NUMERIC(18,4), @sRollingRate NUMERIC(12,6),
			@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'STC')
	DECLARE @sBeginTranCount	INT = 0

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM RollsMary.dbo.fnGetCurrList_All('', '', '', '')


	CREATE TABLE #tmpRolling(
		ProgramCentreRID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		LocationGrp VARCHAR(15),
		CurrCode VARCHAR(3),
		RollingAmt NUMERIC(18,4)
	)

	CREATE TABLE #tmpExp(
		CompNo INT,
		CurrCode VARCHAR(3),
		ExpAmt NUMERIC(18,4),
		ExpAmtHKD NUMERIC(18,4)
	)

	SELECT
	    RowID,
	    CrtTimestamp,
	    ProgramCentreRID,
	    RecStatus,
	    UUID,
	    CurrCode,
	    LocationGrp,
	    RollingAmt,
	    CommAmt,
	    CommAmtHKD,
	    RewardsAmt,
	    RewardsAmtHKD,
	    ExpFreeAmt,
	    ExpFreeAmtHKD,
	    ExpAmt,
	    ExpAmtHKD,
	    FxRate,
	    NetCommAmt,
	    NetCommAmtHKD,
	    NetRewardsAmt,
	    NetRewardsAmtHKD,
	    UpdBy,
	    UpdDT,
		ReferrerCommAmt,
		ReferrerCommAmtHKD,
		'I' AS RecordState
	INTO #tmpProgramCentreSettle
	FROM dbo.ProgramCentreSettle
	WHERE 1 <> 1

	SELECT
	    RowID,
	    CrtTimestamp,
	    ProgramCentreSettleRID,
	    ProgramDtlRID,
	    RecStatus,
	    UUID,
	    CurrCode,
		CompNo,
		CageCodeIn,
	    LocationGrp,
	    RollingAmt,
	    CommRate,
	    RewardsRate,
	    CommAmt,
	    CommAmtHKD,
	    RewardsAmt,
	    RewardsAmtHKD,
	    FxRate,
	    UpdBy,
	    UpdDT,
		ReferrerCommRate,
		ReferrerCommAmt,
		ReferrerCommAmtHKD,
		'I' AS RecordState
	INTO #tmpProgramCentreSettleDtl
	FROM dbo.ProgramCentreSettleDtl
	WHERE 1 <> 1

	DECLARE @sProgramCentreStatus CHAR(1)
	SELECT @sProgramCentreStatus = RecStatus FROM dbo.ProgramCentre AS pc WHERE pc.RowID = @pProgramCentreRID
	IF (@sProgramCentreStatus <> 'A' AND @pAction = 'I')
	BEGIN
		set @pErrCode = 1001
		set @pErrMsg = (N'狀態不能結算')
		RETURN
	END
	IF (@sProgramCentreStatus <> 'S' AND @pAction = 'D')
	BEGIN
		set @pErrCode = 1002
		set @pErrMsg = (N'狀態不能取消結算')
		RETURN
	END

	IF (SELECT COUNT(1) FROM dbo.ProgramCentre AS pc
		INNER JOIN dbo.ProgramCentreDtl AS pcd ON pcd.ProgramCentreRID = pc.RowID AND pcd.RecType = 'ROLLING'
		LEFT JOIN RollsMary.dbo.eRollTran AS ert ON ert.RowID = pcd.RefRID 
		WHERE pc.RowID = @pProgramCentreRID AND pc.AgentCodeIn = @pAgentCodeIn AND ert.wStatus <> 'C') > 0
	BEGIN
		set @pErrCode = 1003
		set @pErrMsg = (N'轉碼卡未離場')
		RETURN
	END
	
	IF @pAction = 'I' BEGIN
		INSERT INTO #tmpRolling
		(
			ProgramCentreRID,
		    CompNo,
			CageCodeIn,
		    LocationGrp,
		    CurrCode,
		    RollingAmt
		)
		SELECT @pProgramCentreRID, ert.wCompNo,MIN(ert.wCageCodeIn), ISNULL(mc.wLocationGrp,''), ISNULL(ert.wCurrCode,'HKD'), SUM(ISNULL(ertd.wRolling,0)) AS wRolling 
		FROM dbo.ProgramCentre AS pc
		INNER JOIN dbo.ProgramCentreDtl AS pcd ON pcd.ProgramCentreRID = pc.RowID AND pcd.RecType = 'ROLLING'
		LEFT JOIN RollsMary.dbo.eRollTran AS ert ON ert.RowID = pcd.RefRID
		LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ert.wTranNo = ertd.wTranNo
		LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo
		WHERE pc.RowID = @pProgramCentreRID AND pc.AgentCodeIn = @pAgentCodeIn
		GROUP BY ert.wCompNo,mc.wLocationGrp, ert.wCurrCode

		SELECT @sTotalRolling = SUM(tr.RollingAmt)
		FROM #tmpRolling AS tr

		DECLARE @sReferrerCommRate NUMERIC(12,6)
		SELECT @sReferrerCommRate = rcsd.CommRate FROM dbo.ProgramCentre AS pc
		INNER JOIN dbo.Referrer AS r ON r.RowID = pc.ReferrerRID
		LEFT JOIN dbo.ReferrerCommSetDtl AS rcsd ON pc.ProgramGroupRID = rcsd.ProgramGroupRID AND (IIF(DATEDIFF(DAY,r.StartDate,pc.StartDate) < 0, 0,DATEDIFF(DAY,r.StartDate,pc.StartDate)) >= rcsd.RangeStart) AND DATEDIFF(DAY,r.StartDate,pc.StartDate) < rcsd.RangeEnd
		WHERE pc.RowID = @pProgramCentreRID

		INSERT INTO #tmpProgramCentreSettleDtl 
		(
		    RowID, CrtTimestamp, ProgramCentreSettleRID, ProgramDtlRID, RecStatus, UUID, CurrCode, CompNo, CageCodeIn, LocationGrp, RollingAmt,
			CommRate, RewardsRate, CommAmt, CommAmtHKD, RewardsAmt, RewardsAmtHKD, FxRate, UpdBy, UpdDT, RecordState, ReferrerCommRate,ReferrerCommAmt,ReferrerCommAmtHKD
		)
		SELECT 0, @sNow, 0, pd.RowID, 'A',@sUUID, p.CurrCode,tr.CompNo, tr.CageCodeIn, tr.LocationGrp, SUM(tr.RollingAmt), 
			ISNULL(pcomm.CommRate,0), ISNULL(pcomm.RewardsRate,0), SUM(ISNULL(tr.RollingAmt,0) * ISNULL(pcomm.CommRate,0)/100 * ISNULL(cr.wFxRate,1)), SUM(ISNULL(tr.RollingAmt,0) * ISNULL(pcomm.CommRate,0)/100 * ISNULL(cr.wFxRate,1) * ISNULL(cr2.wFxRate,1)), 
			SUM(ISNULL(tr.RollingAmt,0) * ISNULL(pcomm.RewardsRate,0)/100 * ISNULL(cr.wFxRate,1)), SUM(ISNULL(tr.RollingAmt,0) * ISNULL(pcomm.RewardsRate,0)/100 * ISNULL(cr.wFxRate,1) * ISNULL(cr2.wFxRate,1)), ISNULL(cr2.wFxRate,1), @pUpdBy, @sNow, 'I'
			,ISNULL(@sReferrerCommRate,0), SUM(ISNULL(tr.RollingAmt,0) * ISNULL(@sReferrerCommRate,0)/100 * ISNULL(cr.wFxRate,1)), 
			SUM(ISNULL(tr.RollingAmt,0) * ISNULL(@sReferrerCommRate,0)/100 * ISNULL(cr.wFxRate,1)  * ISNULL(cr2.wFxRate,1))
		FROM dbo.ProgramCentre AS pc
		INNER JOIN #tmpRolling AS tr ON pc.RowID = tr.ProgramCentreRID
		INNER JOIN dbo.Program AS p ON pc.ProgramRID = p.RowID
		LEFT JOIN dbo.ProgramDtl AS pd ON pd.ProgramRID = p.RowID AND pd.RecStatus = 'A'
		INNER JOIN dbo.ProgramCompSet AS pcompset ON pcompset.ProgramDtlRID = pd.RowID AND tr.CompNo = pcompset.CompNo AND pcompset.CageCodeIn = tr.CageCodeIn
		LEFT JOIN dbo.ProgramCommSet AS pcomm ON pcompset.ProgramDtlRID = pcomm.ProgramDtlRID AND (@sTotalRolling / p.CapitalAmt) >= pcomm.RangeStart AND (@sTotalRolling / p.CapitalAmt) < IIF(pcomm.RangeEnd = 999, 999999999999999999,pcomm.RangeEnd)
		LEFT JOIN #tmpCurrRate AS cr ON cr.wCurrCode = tr.CurrCode AND p.CurrCode = cr.wToCurrCode 
		LEFT JOIN #tmpCurrRate AS cr2 ON cr2.wCurrCode = p.CurrCode AND 'HKD' = cr2.wToCurrCode 
		WHERE pc.RowID = @pProgramCentreRID
		GROUP BY pd.RowID,  p.CurrCode, tr.CompNo, tr.CageCodeIn, tr.LocationGrp, pcomm.CommRate, pcomm.RewardsRate, cr2.wFxRate

		INSERT INTO #tmpExp
		(
		    CurrCode,
		    ExpAmt,
		    ExpAmtHKD
		)
		SELECT p.CurrCode, pcd.Amount * cr.wFxRate, pcd.Amount * cr.wFxRate * cr2.wFxRate
		FROM dbo.ProgramCentre AS pc
		INNER JOIN dbo.Program AS p ON pc.ProgramRID = p.RowID
		INNER JOIN dbo.ProgramCentreDtl AS pcd ON pcd.ProgramCentreRID = pc.RowID AND pcd.RecType IN ('BOOKING','LIMO')
		LEFT JOIN #tmpCurrRate AS cr ON cr.wCurrCode = pcd.CurrCode AND p.CurrCode = cr.wToCurrCode 
		LEFT JOIN #tmpCurrRate AS cr2 ON cr2.wCurrCode = p.CurrCode AND 'HKD' = cr2.wToCurrCode 
		WHERE pc.RowID = @pProgramCentreRID

		DECLARE @sOrgExpAmt NUMERIC(18,4) = 0, 
				@sOrgExpAmtHKD NUMERIC(18,4) = 0, 
				@sOrgExpFreeAmt NUMERIC(18,4), 
				@sOrgRewardsAmt NUMERIC(18,4), 
				@sOrgExpCommAmt NUMERIC(18,4),
				@sTmpExpAmt NUMERIC(18,4), 
				@sTmpExpFreeAmt NUMERIC(18,4), 
				@sTmpRewardsAmt NUMERIC(18,4), 
				@sTmpExpCommAmt NUMERIC(18,4)

		SELECT @sOrgExpAmt = SUM(ISNULL(ExpAmt,0)),
			@sOrgExpAmtHKD = SUM(ISNULL(te.ExpAmtHKD,0))
		FROM #tmpExp AS te

		INSERT INTO #tmpProgramCentreSettle
		(
		    RowID, CrtTimestamp, ProgramCentreRID, RecStatus, UUID, CurrCode, LocationGrp, RollingAmt, 
			CommAmt, CommAmtHKD, RewardsAmt, RewardsAmtHKD, ExpFreeAmt, ExpFreeAmtHKD, ExpAmt, ExpAmtHKD,
		    FxRate, NetCommAmt, NetCommAmtHKD, NetRewardsAmt, NetRewardsAmtHKD,
		    UpdBy, UpdDT, ReferrerCommAmt, ReferrerCommAmtHKD, RecordState
		)
		SELECT 0, @sNow, @pProgramCentreRID, 'A', @sUUID, tpcsd.CurrCode,  'mac01'/*tpcsd.LocationGrp*/, SUM(RollingAmt), 
			SUM(tpcsd.CommAmt), SUM(tpcsd.CommAmtHKD), SUM(tpcsd.RewardsAmt), SUM(tpcsd.RewardsAmtHKD), 0, 0, ISNULL(@sOrgExpAmt,0), ISNULL(@sOrgExpAmtHKD,0),
			0, 0, 0, 0, 0, @pUpdBy, @sNow, SUM(tpcsd.ReferrerCommAmt), SUM(tpcsd.ReferrerCommAmtHKD), 'I'
		FROM #tmpProgramCentreSettleDtl AS tpcsd
		INNER JOIN dbo.ProgramDtl AS pd ON pd.RowID = tpcsd.ProgramDtlRID AND pd.RecStatus = 'A'
		INNER JOIN dbo.Program AS p ON p.RowID = pd.ProgramRID
		GROUP BY tpcsd.CurrCode--, tpcsd.LocationGrp

		;WITH cteProgramCentreSettle AS (
			SELECT TOP 1 CurrCode, LocationGrp FROM #tmpProgramCentreSettle AS tpcs 
			ORDER BY (CASE WHEN LocationGrp = 'mac01' THEN 1 ELSE 2 END)
		)
		UPDATE tpcs SET
			tpcs.ExpFreeAmt = pc.ExpFreeAmt,
			tpcs.ExpFreeAmtHKD = pc.ExpFreeAmt * cr2.wFxRate,
			tpcs.FxRate = cr2.wFxRate
		FROM cteProgramCentreSettle cpcs
		INNER JOIN #tmpProgramCentreSettle AS tpcs ON cpcs.CurrCode = tpcs.CurrCode AND cpcs.LocationGrp = tpcs.LocationGrp
		INNER JOIN dbo.ProgramCentre AS pc ON tpcs.ProgramCentreRID = pc.RowID
		LEFT JOIN #tmpCurrRate AS cr2 ON cr2.wCurrCode = pc.CurrCode AND 'HKD' = cr2.wToCurrCode

		UPDATE tpcs SET 
			tpcs.NetCommAmt = CommAmt - (CASE WHEN ExpAmt > (ExpFreeAmt + RewardsAmt) THEN ExpAmt - (ExpFreeAmt + RewardsAmt) ELSE 0 END),
			tpcs.NetCommAmtHKD = CommAmtHKD - (CASE WHEN ExpAmt > (ExpFreeAmt + RewardsAmt) THEN ExpAmtHKD - (ExpFreeAmtHKD + RewardsAmtHKD) ELSE 0 END),
			tpcs.NetRewardsAmt = RewardsAmt,
			tpcs.NetRewardsAmtHKD = RewardsAmtHKD
		FROM #tmpProgramCentreSettle tpcs
		
		SELECT @sOrgExpFreeAmt = SUM(tpcs.ExpFreeAmtHKD), @sOrgRewardsAmt = SUM(tpcs.RewardsAmt)
		FROM #tmpProgramCentreSettle AS tpcs

		SET @sOrgExpCommAmt = CASE WHEN (@sOrgExpAmt) - (@sOrgExpFreeAmt + @sOrgRewardsAmt) > 0 THEN (@sOrgExpAmt) - (@sOrgExpFreeAmt + @sOrgRewardsAmt) ELSE 0 END
		SET @sTmpExpAmt = @sOrgExpAmt
		SET @sTmpExpCommAmt = @sOrgExpCommAmt

		------------------------------------------------

	
	END

	--UPDATE #tmpProgramCentreSettle
	--SET 
	--ExpAmt = CASE WHEN (RewardsAmt + ExpFreeAmt) >= @sOrgExpAmt - @sTmpExpAmt THEN @sOrgExpAmt - @sTmpExpAmt ELSE (RewardsAmt + ExpFreeAmt) END
	--,@sOrgExpAmt = CASE WHEN  @sOrgExpAmt = @sTmpExpAmt THEN @sOrgExpAmt ELSE @sTmpExpAmt END 
	--,@sTmpExpAmt = CASE WHEN (RewardsAmt + ExpFreeAmt) >= @sTmpExpAmt THEN 0 ELSE @sTmpExpAmt - (RewardsAmt + ExpFreeAmt) END
	 
--	 UPDATE #tmpPen
--SET 
--wRtnAmt = CASE WHEN wAmount >= @sOrg - @sTmpPen THEN @sOrg - @sTmpPen ELSE wAmount END
--,@sOrg = CASE WHEN  @sOrg = @sTmpPen THEN @sOrg ELSE @sTmpPen END 
--,@sTmpPen = CASE WHEN wAmount >= @sTmpPen THEN 0 ELSE @sTmpPen - wAmount END

	--UPDATE #tmpProgramCentreSettle
	--SET 
	--ExpAmt = ExpAmt + (CASE WHEN (CommAmt) >= @sOrgExpCommAmt - @sTmpExpCommAmt THEN @sOrgExpCommAmt - @sTmpExpCommAmt ELSE (CommAmt) END)
	--,@sOrgExpCommAmt = CASE WHEN  @sOrgExpCommAmt = @sTmpExpCommAmt THEN @sOrgExpCommAmt ELSE @sTmpExpCommAmt END 
	--,@sTmpExpCommAmt = CASE WHEN (CommAmt) >= @sTmpExpCommAmt THEN 0 ELSE @sTmpExpCommAmt - (CommAmt) END

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		DECLARE @cuCurrCode VARCHAR(3), @cuLocationGrp VARCHAR(15), @sRowID BIGINT
		IF @pAction = 'I' BEGIN
			DECLARE cuProgramCentreSettle CURSOR FORWARD_ONLY
			FOR
			SELECT 
				tpcs.CurrCode--, tpcs.LocationGrp
			FROM #tmpProgramCentreSettle tpcs WHERE tpcs.RecordState = 'I'

			OPEN cuProgramCentreSettle

			FETCH NEXT
			FROM cuProgramCentreSettle
			INTO @cuCurrCode--, @cuLocationGrp

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				
				EXEC spa.GetRowID @pMainCompNo, 'ProgramCentreSettle', @sRowID OUTPUT;

			    UPDATE tpcs
			    SET RowID = @sRowID
				FROM #tmpProgramCentreSettle tpcs
			    WHERE /*tpcs.LocationGrp = @cuLocationGrp AND*/ tpcs.CurrCode = @cuCurrCode

				UPDATE tpcsd
				SET tpcsd.ProgramCentreSettleRID = @sRowID
				FROM #tmpProgramCentreSettleDtl tpcsd
				WHERE /*tpcsd.LocationGrp = @cuLocationGrp AND */tpcsd.CurrCode = @cuCurrCode

				FETCH next from cuProgramCentreSettle into @cuCurrCode--, @cuLocationGrp
			END

			CLOSE cuProgramCentreSettle

			DEALLOCATE cuProgramCentreSettle
		END

		INSERT INTO #tmpProgramCentreSettle
		(
		    RowID,
		    CrtTimestamp,
		    ProgramCentreRID,
		    RecStatus,
		    UUID,
		    CurrCode,
		    LocationGrp,
		    RollingAmt,
		    CommAmt,
		    CommAmtHKD,
		    RewardsAmt,
		    RewardsAmtHKD,
		    ExpFreeAmt,
		    ExpFreeAmtHKD,
		    ExpAmt,
		    ExpAmtHKD,
		    FxRate,
		    NetCommAmt,
		    NetCommAmtHKD,
		    NetRewardsAmt,
		    NetRewardsAmtHKD,
		    UpdBy,
		    UpdDT,
			ReferrerCommAmt,
			ReferrerCommAmtHKD,
			RecordState
		)
		SELECT RowID,
			CrtTimestamp,
			ProgramCentreRID,
			'T',
			UUID,
			CurrCode,
			LocationGrp,
			RollingAmt,
			CommAmt,
			CommAmtHKD,
			RewardsAmt,
			RewardsAmtHKD,
			ExpFreeAmt,
			ExpFreeAmtHKD,
			ExpAmt,
			ExpAmtHKD,
			FxRate,
			NetCommAmt,
			NetCommAmtHKD,
			NetRewardsAmt,
			NetRewardsAmtHKD,
			@pUpdBy,
			@sNow,
			pcs.ReferrerCommAmt,
			pcs.ReferrerCommAmtHKD,
			'U' AS RecordState
		FROM dbo.ProgramCentreSettle AS pcs 
		WHERE pcs.ProgramCentreRID = @pProgramCentreRID AND pcs.RecStatus = 'A'

		INSERT INTO #tmpProgramCentreSettleDtl
		(
		    RowID,
		    CrtTimestamp,
		    ProgramCentreSettleRID,
		    ProgramDtlRID,
		    RecStatus,
		    UUID,
		    CurrCode,
			CompNo,
			CageCodeIn,
		    LocationGrp,
		    RollingAmt,
		    CommRate,
		    RewardsRate,
		    CommAmt,
		    CommAmtHKD,
		    RewardsAmt,
		    RewardsAmtHKD,
		    FxRate,
		    UpdBy,
		    UpdDT,
			ReferrerCommRate,
			ReferrerCommAmt,
			ReferrerCommAmtHKD,
			RecordState
		)SELECT 
			pcsd.RowID,
			pcsd.CrtTimestamp,
			pcsd.ProgramCentreSettleRID,
			pcsd.ProgramDtlRID,
			'T',
			pcsd.UUID,
			pcsd.CurrCode,
			pcsd.CompNo,
			pcsd.CageCodeIn,
			pcsd.LocationGrp,
			pcsd.RollingAmt,
			pcsd.CommRate,
			pcsd.RewardsRate,
			pcsd.CommAmt,
			pcsd.CommAmtHKD,
			pcsd.RewardsAmt,
			pcsd.RewardsAmtHKD,
			pcsd.FxRate,
			@pUpdBy,
			@sNow,
			pcsd.ReferrerCommRate,
			pcsd.ReferrerCommAmt,
			pcsd.ReferrerCommAmtHKD,
			'U' AS RecordState
		FROM ProgramCentreSettleDtl pcsd
		INNER JOIN dbo.ProgramCentreSettle AS pcs ON pcsd.ProgramCentreSettleRID = pcs.RowID
		WHERE pcs.ProgramCentreRID = @pProgramCentreRID AND pcs.RecStatus = 'A' AND pcsd.RecStatus = 'A'

		DECLARE @sProgramCentreSettleJson NVARCHAR(max),
				@sProgramCentreSettleDtlJson NVARCHAR(max), 
				@sProgramCentreJson NVARCHAR(max),
				@sBaseJson NVARCHAR(max)

		SET @sBaseJson = (SELECT '0' AS TestMode, 
									'' AS NonceToken
								FOR JSON PATH)

		SET @sProgramCentreJson = (
			SELECT pc.RowID,
				CompNo,
				CageCodeIn,
				CrtTimestamp,
				AgentCodeIn,
				ProgramGroupRID,
				ProgramRID,
				RefNo,
				CustType,
				CustomerRID,
				CustName,
				NickName,
				IDType,
				IDNo,
				CustRemark,
				IIF(@pAction = 'D','A','S') AS RecStatus,
				CurrCode,
				CapitalAmt,
				StartDate,
				EndDate,
				ExpFreeAmt,
				Remark,
				@pUpdBy AS UpdBy,
				@sNow AS UpdDT,
				'S' AS ReferrerRecStatus,
				'U' AS RecordState
			FROM dbo.ProgramCentre AS pc WHERE pc.RowID = @pProgramCentreRID
			FOR JSON PATH
		)

		EXEC spa.SetProgramCentre @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                          @pJson = @sProgramCentreJson,                 -- nvarchar(max)
		                          @pMainCompNo = 0,             -- int
		                          @pIsReturnRID = 'N',           -- char(1)
		                          @pErrCode = @pErrCode OUTPUT, -- int
		                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN      
			RAISERROR (@pErrMsg, 16, 1);
		END

		--SELECT * FROM #tmpProgramCentreSettle
		--SELECT * FROM #tmpProgramCentreSettleDtl
		
		SET @sProgramCentreSettleJson = (
			SELECT RowID,
				CrtTimestamp,
				ProgramCentreRID,
				RecStatus,
				UUID,
				CurrCode,
				LocationGrp,
				RollingAmt,
				CommAmt,
				CommAmtHKD,
				RewardsAmt,
				RewardsAmtHKD,
				ExpFreeAmt,
				ExpFreeAmtHKD,
				ExpAmt,
				ExpAmtHKD,
				FxRate,
				NetCommAmt,
				NetCommAmtHKD,
				NetRewardsAmt,
				NetRewardsAmtHKD,
				UpdBy,
				UpdDT,
				ReferrerCommAmt,
				ReferrerCommAmtHKD,
				RecordState
			FROM #tmpProgramCentreSettle
			FOR JSON PATH
		)

		EXEC spa.SetProgramCentreSettle @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                                @pJson = @sProgramCentreSettleJson,                 -- nvarchar(max)
		                                @pMainCompNo = @pMainCompNo,             -- int
		                                @pReturnResultSet = 'N',       -- char(1)
		                                @pErrCode = @pErrCode OUTPUT, -- int
		                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN      
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sProgramCentreSettleDtlJson = (
			SELECT 
				RowID,
				CrtTimestamp,
				ProgramCentreSettleRID,
				ProgramDtlRID,
				RecStatus,
				UUID,
				CurrCode,
				CompNo,
				CageCodeIn,
				LocationGrp,
				RollingAmt,
				CommRate,
				RewardsRate,
				CommAmt,
				CommAmtHKD,
				RewardsAmt,
				RewardsAmtHKD,
				FxRate,
				UpdBy,
				UpdDT,
				ReferrerCommRate,
				ReferrerCommAmt,
				ReferrerCommAmtHKD,
				RecordState
			FROM #tmpProgramCentreSettleDtl
			FOR JSON PATH
		)

		EXEC spa.SetProgramCentreSettleDtl @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                                   @pJson = @sProgramCentreSettleDtlJson,                 -- nvarchar(max)
		                                   @pMainCompNo = @pMainCompNo,             -- int
		                                   @pReturnResultSet = 'N',       -- char(1)
		                                   @pErrCode = @pErrCode OUTPUT, -- int
		                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		--SELECT @sProgramCentreSettleJson,@sProgramCentreSettleDtlJson

		IF @pErrCode > 0 BEGIN      
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Set SMS Request
		BEGIN
			DECLARE @sSMSQueRequest NVARCHAR(4000),
					@sXML_SMSQue    XML = NULL;

			SET @sSMSQueRequest =
			(
				SELECT 'PROGRAM_CENTRE_SETTLEMENT' AS pSMSType,
					   pc.AgentCodeIn              AS pAgentCodeIn,
					   pc.RowID                    AS pRowID,
					   ''                          AS pUUID,
					   pc.CompNo                   AS pCompNo,
					   pc.CageCodeIn               AS pCageCodeIn
				FROM dbo.ProgramCentre AS pc WITH (NOLOCK)
				WHERE pc.RowID = @pProgramCentreRID
					  AND pc.RecStatus = 'S'
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			IF @sSMSQueRequest IS NOT NULL
			BEGIN
				SET @sXML_SMSQue =
				(
					SELECT --TOP 1
						0                           AS RowID,
						@pMainCompNo                AS CompNo,
						'PROGRAM_CENTRE_SETTLEMENT' AS SMSType,
						@pProgramCentreRID          AS ReferRID,
						''                          AS UUID,
						@sSMSQueRequest             AS JsonRequest,
						''                          AS JsonContent,
						'O'                         AS RecStatus,
						@sNow                       AS CrtDT,
						@pUpdBy						AS CrtBy,
						@sNow                       AS UpdDT,
						@pUpdBy						AS UpdBy,
						''                          AS Response,
						5                           AS Priority,
						@sNow                       AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);
				EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
											   @pActionType = 'I',
											   @pMainCompNo = @pMainCompNo,
											   @pTestMode = 0,
											   @pIsReturnRID = 'N',
											   @pNonceToken = '',
											   @pErrCode = @pErrCode OUTPUT,
											   @pErrMsg = @pErrMsg OUTPUT;
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END;
		END;
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			    COMMIT 
				--ROLLBACK               
		END

		SELECT RowID FROM #tmpProgramCentreSettle AS tpcs WHERE tpcs.RecordState = 'I'

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

	END CATCH

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL 
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#tmpRolling') IS NOT NULL 
		DROP TABLE #tmpRolling
	IF OBJECT_ID('tempdb..#tmpExp') IS NOT NULL 
		DROP TABLE #tmpExp
	IF OBJECT_ID('tempdb..#tmpProgramCentreSettle') IS NOT NULL 
		DROP TABLE #tmpProgramCentreSettle
	IF OBJECT_ID('tempdb..#tmpProgramCentreSettleDtl') IS NOT NULL 
		DROP TABLE #tmpProgramCentreSettleDtl


END
GO
