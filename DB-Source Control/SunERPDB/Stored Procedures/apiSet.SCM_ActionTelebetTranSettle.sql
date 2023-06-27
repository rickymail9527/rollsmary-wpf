SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetTranSettle]
/*
	版面: API
	2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
*/
(
	@pCompNo			INT,
	@pAdmissionID		BIGINT,
	@pYearMth			VARCHAR(6),
	@pRecType			VARCHAR(30),
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (
		SELECT COUNT(1) 
		FROM dbo.TelebetTranSettle tts
		WHERE tts.CompNo = @pCompNo
			AND tts.AdmissionID = @pAdmissionID
			AND	tts.YearMth = @pYearMth
	) > 0
	BEGIN
		RETURN;
	END 

	DECLARE @sBeginTranCount	INT = 0

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	----------------------------------------------------------------------------------------------------------------------
	BEGIN TRY
		DECLARE 
			@sCurrCode VARCHAR(3),
			@sAgentCodeIn VARCHAR(14),
			@sRatio INT,
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now()

		DECLARE @vCompNo int, @vCageCodeIn VARCHAR(14)
		DECLARE @vTotCnt INT = 0, @vCurCnt INT = 0
		DECLARE @vYearMth VARCHAR(6) 
		------------------------------------------------------------------------------------------------------------------
		SELECT 
			@sCurrCode = tt.CurrCode,
			@sAgentCodeIn = tt.AgentCodeIn,
			@sRatio = tt.Ratio
		FROM dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID

		------------------------------------------------------------------------------------------------------------------
		DECLARE 
			@vCommRate_C  NUMERIC(18, 4),
			@vCommRate_S  NUMERIC(18, 4),
			@vCommRate_I  NUMERIC(18, 4),
			@vCommRate_CI NUMERIC(18, 4),
			@vCommRate_MI NUMERIC(18, 4)

		DECLARE 
			@vRolling_C  NUMERIC(18, 4),
			@vRolling_S  NUMERIC(18, 4),
			@vRolling_I  NUMERIC(18, 4),
			@vRolling_CI NUMERIC(18, 4),
			@vRolling_MI NUMERIC(18, 4)

		DECLARE @sTempTable TABLE (
			RowNum BIGINT,
			CompNo INT,
			CageCodeIn VARCHAR(14),
			YearMth VARCHAR(6) ,
			Rolling_C NUMERIC(18, 4),
			Rolling_S NUMERIC(18, 4),
			Rolling_I NUMERIC(18, 4),
			Rolling_CI NUMERIC(18, 4),
			Rolling_MI NUMERIC(18, 4)
		)
				
		DECLARE @sRtnTable TABLE (
			CompNo INT ,
			CageCodeIn VARCHAR(14) ,
			YearMth VARCHAR(6) ,
			RollTypeCode VARCHAR(10) ,
			RollingAmt NUMERIC(18, 4) ,
			CommRate NUMERIC(18, 4) ,
			SettleCommission NUMERIC(18, 4)
		)

		INSERT INTO @sTempTable
		(
			RowNum,
			CompNo,
			CageCodeIn,
			YearMth,
			Rolling_C,
			Rolling_S,
			Rolling_I,
			Rolling_CI,
			Rolling_MI
		)
		SELECT 
			ROW_NUMBER() OVER (ORDER BY ttds.CompNo),
			ttds.CompNo,
			ttds.CageCodeIn,
			@pYearMth,
			SUM(ttds.RollingC),
			SUM(ttds.RollingS),
			SUM(ttds.RollingI),
			SUM(ttds.RollingCI),
			SUM(ttds.RollingMI)
		FROM dbo.TelebetTranDailySettlement ttds
		WHERE ttds.CompNo = @pCompNo
			AND ttds.AdmissionID = @pAdmissionID
			AND ttds.PitYear + ttds.PitMonth = @pYearMth
		GROUP BY ttds.CompNo,
			ttds.CageCodeIn

		SELECT @vTotCnt = COUNT(1) FROM @sTempTable

		WHILE (@vCurCnt < @vTotCnt)
		BEGIN
			SET @vCurCnt += 1

			SELECT 
				@vCompNo = CompNo,
				@vCageCodeIn = CageCodeIn,
				@vYearMth = YearMth,
				@vRolling_C = Rolling_C,
				@vRolling_S = Rolling_S,
				@vRolling_I = Rolling_I,
				@vRolling_CI = Rolling_CI,
				@vRolling_MI = Rolling_MI
			FROM @sTempTable
			WHERE RowNum = @vCurCnt

			;WITH cteMaxRatio AS (
				SELECT mbps.wCapitalType,
					MAX(mbps.wAgentRatio) AS wRatio
				FROM Rollsmary.dbo.mBPlaySet mbps
				WHERE mbps.wCompNo = @vCompNo
					AND mbps.wPlayType = 'TEL'
					AND mbps.wCurrCode = @sCurrCode
					AND mbps.wExpireDate IS NULL
					AND (
						(
							mbps.wAgentRatio > 50
							AND (
								@sRatio = 80
								OR @sRatio = 86
								OR @sRatio = 85
								OR @sRatio = 88
								)
							)
						OR (
							mbps.wAgentRatio = @sRatio
							AND @sRatio <= 50
							)
						)
					AND mbps.wYearMth = @vYearMth  --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
				GROUP BY mbps.wCompNo,
					mbps.wCapitalType
			)
			SELECT 
				@vCommRate_C = MIN(CASE WHEN (mbps.wCapitalType = 'C') THEN mbps.wCommRate / 100 ELSE 99999 END),
				@vCommRate_S = MIN(CASE WHEN (mbps.wCapitalType = 'S') THEN mbps.wCommRate / 100 ELSE 99999 END),
				@vCommRate_I = MIN(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 99999 END),
				@vCommRate_CI =MIN(CASE WHEN (mbps.wCapitalType = 'I') THEN mbps.wCommRate / 100 ELSE 99999 END),
				@vCommRate_MI =MIN(CASE WHEN (mbps.wCapitalType = 'M') THEN mbps.wCommRate / 100 ELSE 99999 END)
			FROM RollsMary.dbo.mBPlaySet mbps
			INNER JOIN cteMaxRatio cmr
				ON cmr.wCapitalType = mbps.wCapitalType
					AND cmr.wRatio = mbps.wAgentRatio
			WHERE mbps.wCompNo = @vCompNo
				AND mbps.wPlayType = 'TEL'
				AND mbps.wCurrCode = @sCurrCode
				AND mbps.wExpireDate IS NULL
				AND mbps.wYearMth = @vYearMth  --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾

			SET @vCommRate_C = IIF(@vCommRate_C IS NULL OR @vCommRate_C = 99999, 0, @vCommRate_C)
			SET @vCommRate_S  = IIF(@vCommRate_C IS NULL OR @vCommRate_S = 99999, 0, @vCommRate_S)
			SET @vCommRate_I  = IIF(@vCommRate_C IS NULL OR @vCommRate_I = 99999, 0, @vCommRate_I)
			SET @vCommRate_CI = IIF(@vCommRate_C IS NULL OR @vCommRate_CI = 99999, 0, @vCommRate_CI)
			SET @vCommRate_MI = IIF(@vCommRate_C IS NULL OR @vCommRate_MI = 99999, 0, @vCommRate_MI)

			INSERT INTO @sRtnTable
			(
				CompNo,
				CageCodeIn,
				YearMth,
				RollTypeCode,
				RollingAmt,
				CommRate,
				SettleCommission
			)
			VALUES
			(   @vCompNo,    -- CompNo - int
				@vCageCodeIn,   -- CageCodeIn - varchar(14)
				@vYearMth,   -- YearMth - varchar(6)
				'C',   -- RollTypeCode - varchar(10)
				@vRolling_C, -- RollingAmt - numeric(18, 4)
				@vCommRate_C, -- CommRate - numeric(18, 4)
				@vRolling_C * @vCommRate_C-- SettleCommission - numeric(18, 4)
				),
			(   @vCompNo,    -- CompNo - int
				@vCageCodeIn,   -- CageCodeIn - varchar(14)
				@vYearMth,   -- YearMth - varchar(6)
				'S',   -- RollTypeCode - varchar(10)
				@vRolling_S, -- RollingAmt - numeric(18, 4)
				@vCommRate_S, -- CommRate - numeric(18, 4)
				@vRolling_S * @vCommRate_S-- SettleCommission - numeric(18, 4)
				),
			(   @vCompNo,    -- CompNo - int
				@vCageCodeIn,   -- CageCodeIn - varchar(14)
				@vYearMth,   -- YearMth - varchar(6)
				'I',   -- RollTypeCode - varchar(10)
				@vRolling_I, -- RollingAmt - numeric(18, 4)
				@vCommRate_I, -- CommRate - numeric(18, 4)
				@vRolling_I * @vCommRate_I-- SettleCommission - numeric(18, 4)
				),
			(   @vCompNo,    -- CompNo - int
				@vCageCodeIn,   -- CageCodeIn - varchar(14)
				@vYearMth,   -- YearMth - varchar(6)
				'CI',   -- RollTypeCode - varchar(10)
				@vRolling_CI, -- RollingAmt - numeric(18, 4)
				@vCommRate_CI, -- CommRate - numeric(18, 4)
				@vRolling_CI * @vCommRate_CI-- SettleCommission - numeric(18, 4)
				),
			(   @vCompNo,    -- CompNo - int
				@vCageCodeIn,   -- CageCodeIn - varchar(14)
				@vYearMth,   -- YearMth - varchar(6)
				'MI',   -- RollTypeCode - varchar(10)
				@vRolling_MI, -- RollingAmt - numeric(18, 4)
				@vCommRate_MI, -- CommRate - numeric(18, 4)
				@vRolling_MI * @vCommRate_MI-- SettleCommission - numeric(18, 4)
				)
		END
		
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		IF (SELECT COUNT(1) FROM @sRtnTable srt) > 0
		BEGIN 
			-- Insert TelebetTranSettle Table
			INSERT INTO dbo.TelebetTranSettle
			(
				CompNo,
				CageCodeIn,
				AdmissionID,
				AgentCodeIn,
				YearMth,
				RecType,
				CrtTimestamp,
				SettleCurrCode,
				RollTypeCode,
				RollingAmt,
				CommRate,
				DrinkRate,
				SettleCommission,
				SettleDrink,
				SettleInstantTranNo
			)
			SELECT srt.CompNo,
				srt.CageCodeIn,
				@pAdmissionID,
				@sAgentCodeIn,
				srt.YearMth,
				@pRecType , --'MTHCOMM_CHECKOUT'
				@sUpdDt,
				@sCurrCode,
				srt.RollTypeCode,
				SUM(srt.RollingAmt),
				srt.CommRate,
				0,
				SUM(srt.SettleCommission),
				0,
				''
			FROM @sRtnTable srt
			GROUP BY srt.CompNo,
				srt.CageCodeIn,
				srt.YearMth,
				srt.RollTypeCode,
				srt.CommRate
		END 
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            COMMIT;
        END

	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	--*/
END






GO
