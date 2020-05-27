SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetSkipPitTranCheckInRequestAction]
    @pPitTranRID    BIGINT,
	@pCurrCode		VARCHAR(3),
	@pUpdBy			BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID CHAR(1) = 'Y',
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
    -------------------------------------------------------------------
	/*
	DECLARE @sResult TABLE (
		RollTranNo			VARCHAR(14),
		CageCodeIn			VARCHAR(14),
	)
	--*/
	-------------------------------------------------------------------
	SET @pErrCode = 0;
	SET @pErrMsg = N'';



	DECLARE
		@sThisTableName  VARCHAR(50)   = 'eRollTran',
		@sBeginTranCount INT           = 0,
		@sRecordCount    INT           = 0,
		@sRuningIndex    INT           = 1,
		@sRowID          BIGINT        = 0,
		@sRollTranNo     VARCHAR(14)   = '',
		@sRollTranRowID  BIGINT,
		@sCompNo         INT,
		@sUpdDT          DATETIME2(7)  = dbo.fnUTC8Now(),
		@sShift          CHAR(1),
		@sPeriodCodeIn   VARCHAR(14),
		@sSettleYearMth  VARCHAR(6),
		@sChipCode       VARCHAR(10) = '',
		@sCurrRate       NUMERIC(12, 6) = 1,
		@sAgentStaffName NVARCHAR(50) = '',
		@sPlayType		 VARCHAR(15) = '',
		@sOPRefNo		 VARCHAR(200) = '',
		@sGuid			 VARCHAR(30)


	CREATE TABLE #sPitTran
	(
		CompNo         INT,
		CageCodeIn     VARCHAR(14),
		AgentCodeIn    VARCHAR(14),
		PitDate        DATE,
		AgentStaffName NVARCHAR(50),
		CheckInDT      DATETIME2(7)
	);

	CREATE TABLE #sRowID (
		RowID		BIGINT
	)

	CREATE TABLE #sResult
	(
		RollTranNo VARCHAR(14),
		CageCodeIn VARCHAR(14),
	);

	INSERT INTO #sPitTran
	(
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		PitDate,
		AgentStaffName,
		CheckInDT
	)
	SELECT
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		PitDate,
		AgentStaffName,
		CheckInDT
	FROM dbo.PitTran
	WHERE
		@pPitTranRID = RowID
		AND RecStatus <> 'T';

	SELECT
		@sCompNo = CompNo
	FROM #sPitTran;

	SET @sBeginTranCount = @@trancount;
	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;


		IF EXISTS (
					  SELECT
						  RowID
					  FROM Rollsmary.dbo.eRollTran rt
					  INNER JOIN #sPitTran spt
						  ON spt.CompNo = rt.wCompNo
							AND spt.CageCodeIn = rt.wCageCodeIn
							AND spt.CageCodeIn = rt.wCageCodeIn
							AND spt.AgentCodeIn = rt.wAgentCodeIn
							AND spt.PitDate = rt.wDate
					  WHERE
						  rt.wCurrCode = @pCurrCode
						  AND rt.wStatus = 'O'
						  AND rt.wShowType = ''
				  )
		BEGIN
			SELECT
				@sRollTranNo = wTranNo,
				@sChipCode = rt.wChipCode,
				@sCurrRate = rt.wFxRate,
				@sAgentStaffName = rt.wAgentStaffName,
				@sOPRefNo = rt.wRefNoOperate,
				@sPlayType = rt.wPlayType
			FROM Rollsmary.dbo.eRollTran rt WITH (NOLOCK)
			INNER JOIN #sPitTran spt
				ON spt.CompNo = rt.wCompNo
				AND spt.CageCodeIn = rt.wCageCodeIn
				AND spt.AgentCodeIn = rt.wAgentCodeIn
				AND spt.PitDate = rt.wDate
			WHERE
				rt.wCurrCode = @pCurrCode
				AND rt.wStatus = 'O'
				AND rt.wShowType = '';
		END;
		ELSE
		BEGIN
			SELECT
				@sCurrRate = cp.wFxRate
			FROM Rollsmary.dbo.mCurrencyPeriod AS cp
			WHERE
				cp.wCurrCode = @pCurrCode
				AND cp.wToCurrCode = 'HKD';

			;WITH cteLocationGrp AS
			(
				SELECT
					wLocationGrp
				FROM Rollsmary.dbo.mCompany
				WHERE
					wCompNo = @sCompNo
			)
			SELECT
				TOP 1
				@sChipCode = wChipCode,
				@sPlayType = mrc.wPlayType
			FROM Rollsmary.dbo.mRollCombo mrc
			INNER JOIN cteLocationGrp clg
				ON clg.wLocationGrp = mrc.wLocationGrp
			WHERE
				mrc.wCurrCode = @pCurrCode
				AND mrc.wShowType = ''
				AND (
						mrc.wPlayType = ''
						OR mrc.wPlayType = 'LIVE'
					);

			SELECT
				TOP 1
				@sShift = wShift
			FROM Rollsmary.dbo.eCompShift
			INNER JOIN #sPitTran spt
				ON spt.CageCodeIn = spt.CageCodeIn
			WHERE
				wComplete = 0
			ORDER BY
				wDate ASC,
				wShift DESC;

			SELECT
				@sSettleYearMth = LEFT(CONVERT(VARCHAR, PitDate, 112), 6)
			FROM #sPitTran;

			SELECT
				TOP 1
				@sPeriodCodeIn = wPeriodCodeIn
			FROM Rollsmary.dbo.mSettlePeriod sp
			WHERE
				wYear + wMonth = @sSettleYearMth;

			EXEC Rollsmary.spa.GetRowID
				@sCompNo,
				@sThisTableName,
				@sRollTranRowID OUTPUT;

			SET @sGuid = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');

			INSERT INTO Rollsmary.dbo.eRollTran
			(
				RowID,
				wCompNo,
				wCageCodeIn,
				wTranNo,
				wDate,
				wShift,
				wInDateTime,
				wOutDateTime,
				wCounter,
				wRollCount,
				wChipCode,
				wAgentCodeIn,
				wCurrCode,
				wCardCode,
				wRolling,
				wRollingKey,
				wCustWinLoss,
				wStatus,
				wStatus_Place,
				wStatus_SMS,
				wPeriodCodeIn,
				wUpdBy,
				wUpdDt,
				wAgentStaffName,
				wSettleInstantTranNo,
				wIsOperateTran,
				wIsGrpFirst,
				wIsCageFirst,
				wFxRate,
				wIsPotentialAgent,
				wPotentialFollowUpBy,
				wPotentialFollowUpDt,
				wTableType,
				wRefNoOperate,
				wRefNoForeign,
				wRefNoBPlay,
				wShowType,
				wTelbSessionID,
				wCustType,
				wPlayType,
				wSettleCurrCode,
				wGuid
			)
			SELECT
				@sRollTranRowID,                                 -- RowID - bigint
				CompNo,                                          -- wCompNo - int
				CageCodeIn,                                      -- wCageCodeIn - varchar
				CAST(@sRollTranRowID AS VARCHAR(14)),		     -- wTranNo - varchar
				ISNULL(PitDate, DATEADD(HOUR, 8, GETUTCDATE())), -- wDate - date
				@sShift,                                         -- wShift - char
				CheckInDT,                                       -- wInDateTime - datetime2
				NULL,                                            -- wOutDateTime - datetime2
				'1',                                             -- wCounter - varchar
				'0',                                             -- wRollCount - varchar
				@sChipCode,                                      -- wChipCode - varchar
				AgentCodeIn,                                     -- wAgentCodeIn - varchar
				ISNULL(@pCurrCode, 'HKD'),                       -- wCurrCode - varchar
				N'',                                             -- wCardCode - nvarchar
				0,                                               -- wRolling - numeric
				0,                                               -- wRollingKey - numeric
				NULL,                                            -- wCustWinLoss - numeric
				'C',                                             -- wStatus - char
				NULL,                                            -- wStatus_Place - char
				NULL,                                            -- wStatus_SMS - char
				@sPeriodCodeIn,                                  -- wPeriodCodeIn - char
				@pUpdBy,                                         -- wUpdBy - bigint
				DATEADD(HOUR, 8, GETUTCDATE()),                  -- wUpdDt - datetime2
				AgentStaffName,                                  -- wAgentStaffName - nvarchar
				'',                                              -- wSettleInstantTranNo - varchar
				'',                                              -- wIsOperateTran - char
				'N',                                             -- wIsGrpFirst - char
				'N',                                             -- wIsCageFirst - char
				@sCurrRate,                                      -- wFxRate - numeric
				'',                                              -- wIsPotentialAgent - char
				0,                                               -- wPotentialFollowUpBy - bigint
				NULL,                                            -- wPotentialFollowUpDt - datetime2
				'',                                              -- wTableType - varchar
				'',                                              -- wRefNoOperate - varchar
				'',                                              -- wRefNoForeign - varchar
				'',                                              -- wRefNoBPlay - varchar
				'',                                              -- wShowType - varchar
				NULL,                                            -- wTelbSessionID - varchar
				'N',                                             -- wCustType - char
				@sPlayType,                                      -- wPlayType - varchar
				ISNULL(@pCurrCode, 'HKD'),
				@sGuid
			FROM #sPitTran;

			SET @sRollTranNo = CAST(@sRollTranRowID AS VARCHAR(14));
		END;

		UPDATE
			PitTran
		SET
			RecStatus = 'A',
			UpdDT = @sUpdDT,
			UpdBy = @pUpdBy,
			RollTranNo = @sRollTranNo,
			RollTranSection = 1,
			CurrCode = ISNULL(@pCurrCode, 'HKD'),
			ChipCode = @sChipCode,
			FxRate = @sCurrRate,
			PlayType = @sPlayType			
		WHERE
			RowID = @pPitTranRID;

		--OP : 33856 場面分客改為分Section 17/10/2019
		IF (SELECT COUNT(*) FROM Rollsmary.dbo.eRollTranDtlSection WHERE wTranNo = @sRollTranNo AND wSection = 1) = 0
		BEGIN
			DECLARE @sSectionXML XML = ''
			SELECT @sSectionXML = 
			(
				SELECT
					0 As RowID ,
					@sRollTranNo AS wTranNo ,
					CheckInDT AS wCurDateTime ,
					'' AS wGuid ,
					1 AS wSection
				FROM #sPitTran
				FOR XML RAW('Record'), ROOT('DataSet')
			);
		
			INSERT INTO #sRowID ( RowID )
			EXEC RollsMary.spa.SetRollTranDtlSection @pXML = @sSectionXML ,                 -- xml
													 @pActionType = 'I' ,            -- char(1)
													 @pMainCompNo = @pMainCompNo ,             -- int
													 @pNonceToken = '' ,            -- varchar(64)
													 @pErrCode = @pErrCode OUTPUT , -- int
													 @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END

		
		INSERT INTO #sResult
		(
			RollTranNo,
			CageCodeIn
		)
		SELECT
			@sRollTranNo,
			CageCodeIn
		FROM #sPitTran;
		--Return RollTranNo
		IF @pIsReturnRID = 'Y'
		BEGIN
			SELECT
				RollTranNo,
				CageCodeIn
			FROM #sResult;
		END;

		IF @sBeginTranCount = 0
		   AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;


	END TRY
	BEGIN CATCH
		DECLARE
			@sErrorNum          INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate             INT,
			@sProcedureName     VARCHAR(100),
			@sRtnCodeLog        INT,
			@sErrMessageLog     NVARCHAR(4000);

		SELECT
			@sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 70001;
		END;

		IF NULLIF(@pErrMsg, '') IS NULL
		BEGIN
			IF @sBeginTranCount = 0
				SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			ELSE
				SET @pErrMsg = @sCatchErrorMessage;
		END;

		IF @sBeginTranCount = 0
		   AND @xstate <> 0
		BEGIN
			ROLLBACK;
		END;

		EXEC spa.WriteErrorLog
			@pMainCompNo,
			@pMainCompNo,
			'DB',
			'ERROR',
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT;
	END CATCH;

	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL
		DROP TABLE #sPitTran;
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult;

	IF OBJECT_ID('tempdb..#sRowID') IS NOT NULL
		DROP TABLE #sRowID;
		
END

GO
