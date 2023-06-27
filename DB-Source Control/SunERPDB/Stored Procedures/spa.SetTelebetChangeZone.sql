SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetChangeZone] (
/*
 版面: API SCMv3/changeZone

 2019-04-28 電投每日上落數PitTranRoll WinLoss改爲只算當日的(原本是算Total的), 從TelebetGameHist取當日的
 2019-07-18 新SCM系統不会再發給SUNCITY了
 2019-07-26 新SCM需要發給UE PEOPLE
 2019-07-29,轉場的入場/離場SMS 已經不需要發了
*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
) AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	RETURN;
	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'TelebetChangeZone' ,
        @sBeginTranCount	INT = 0 ,
        @sRecCount			INT = 0,
	    @sCurrIndex		INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@sUpdBy				BIGINT = 1000000000;

	DECLARE @TmpCardCodeLst TABLE(
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	)
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

	CREATE TABLE #sDataSet_SetelebetChangeZone (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT, CrtTimestamp DATETIME2(7), AdmissionID BIGINT, 
		FromZoneCD VARCHAR(10), ToZoneCD VARCHAR(10), TableCheckOutAmt NUMERIC(18, 4),
		-- SP Internal Use
		FromCompNo INT, FromCageCodeIn VARCHAR(14),
		ToCompNo INT, ToCageCodeIn VARCHAR(14),
		PitDate DATE,
		-- End SP Internal Use 
		RecordState			VARCHAR(1)
    );
    
	INSERT INTO #sDataSet_SetelebetChangeZone
	(
		RowID, CrtTimestamp, AdmissionID, FromZoneCD, ToZoneCD, TableCheckOutAmt, RecordState
	)
	 SELECT
		RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), FromZoneCD	 = T.tmp.value('@FromZoneCD', 'VARCHAR(10)'), ToZoneCD	 = T.tmp.value('@ToZoneCD', 'VARCHAR(10)'), TableCheckOutAmt	 = T.tmp.value('@TableCheckOutAmt', 'NUMERIC(18, 4)'), RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	
	--2019-01-19 10:59 改為From Update & To Update
	--Update FromZoneCD
	UPDATE 
		t
	SET
		t.FromCompNo = tcs_fr.CompNo,
		t.FromCageCodeIn = tcs_fr.CageCodeIn
	FROM
		#sDataSet_SetelebetChangeZone t
	INNER JOIN
		dbo.TelebetCompSet tcs_fr ON t.FromZoneCD = tcs_fr.ZoneCD;


	--Update ToZoneCD
	UPDATE 
		t
	SET
		t.ToCompNo = tcs_fr2.CompNo,
		t.ToCageCodeIn = tcs_fr2.CageCodeIn
	FROM
		#sDataSet_SetelebetChangeZone t
    INNER JOIN
		dbo.TelebetCompSet tcs_fr2 ON t.ToZoneCD = tcs_fr2.ZoneCD;


	UPDATE 
		t
	SET
		t.PitDate = ps.PitDate
	FROM
		#sDataSet_SetelebetChangeZone t
	INNER JOIN
		dbo.PitShift ps ON t.FromCageCodeIn = ps.CageCodeIn AND @sNow BETWEEN ps.StartDT AND ps.EndDT;

        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetChangeZone
						WHERE   RecordState = 'I' )
                BEGIN
					IF NOT EXISTS(SELECT 1
								  FROM #sDataSet_SetelebetChangeZone t
								  INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = t.AdmissionID
								  WHERE t.RecordState = 'I')
					BEGIN
						SET @pErrCode = 1001
						SET @pErrMsg = 'Error:AdmissionID Not Exit';
						RAISERROR (@pErrMsg, 16, 1);
					END

					IF EXISTS(SELECT 1 
							  FROM #sDataSet_SetelebetChangeZone t
							  LEFT JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = t.FromZoneCD
							  WHERE tcs.ZoneCD IS NULL AND
								    t.RecordState = 'I')
					BEGIN
						SET @pErrCode = 1002
						SET @pErrMsg = 'Error:Invalid FromZoneCD';
						RAISERROR (@pErrMsg, 16, 1);
					END

					IF EXISTS(SELECT 1 
							  FROM #sDataSet_SetelebetChangeZone t
							  LEFT JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = t.ToZoneCD
							  WHERE tcs.ZoneCD IS NULL AND
								    t.RecordState = 'I')
					BEGIN
						SET @pErrCode = 1003
						SET @pErrMsg = 'Error:Invalid ToZoneCD';
						RAISERROR (@pErrMsg, 16, 1);
					END

					IF EXISTS(SELECT 1 
							  FROM #sDataSet_SetelebetChangeZone t
							  WHERE t.FromZoneCD = t.ToZoneCD AND
							        t.RecordState = 'I')
					BEGIN
						SET @pErrCode = 1004
						SET @pErrMsg = 'Error:FromCD Is Same With ToZoneCD';
						RAISERROR (@pErrMsg, 16, 1);
					END
					
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetelebetChangeZone
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetelebetChangeZone

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetelebetChangeZone
									 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetelebetChangeZone
								SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

					/*
						TelebetChangeZone這個table是為了記錄每次轉場時的，前一場的數，譬如從 層麗2 轉場到 卡卡灣, 會insert一條記錄，
						因為TelebetGameHist的SwitchZoneCount是從0開始計的，所以第一次轉場，TelebetChangeZone的SwitchZoneCount是為0的
					*/
                    INSERT INTO 
						[dbo].[TelebetChangeZone] (RowID, CrtTimestamp, AdmissionID, FromZoneCD, ToZoneCD, TableCheckOutAmt, SwitchZoneCount)
					SELECT 
						RowID, CrtTimestamp, AdmissionID, FromZoneCD, ToZoneCD, TableCheckOutAmt,
						SwitchZoneCount = ISNULL((SELECT MAX(SwitchZoneCount) FROM [TelebetChangeZone] WHERE AdmissionID = t.AdmissionID), -1) + 1 --第一Insert是由0開始
					FROM 
						#sDataSet_SetelebetChangeZone t
					WHERE
						RecordState = 'I';

					-- 要加入相應的場面數
					-- Rollsmary
					WITH cteGameHistSum AS (
						SELECT
							tgh.AdmissionID, tgh.SwitchZoneCount,
							RollingAmt = SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END),
							BetAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.BetAmt ELSE 0 END),
							WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
							FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
							FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
							FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
							Tips = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('PT') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END)
						FROM
							dbo.TelebetGameHist tgh
						INNER JOIN
							#sDataSet_SetelebetChangeZone t ON tgh.AdmissionID = t.AdmissionID
						LEFT JOIN
							dbo.TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
						WHERE
							tgh.RecStatus = 'A'
						AND
							tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH', 'PT')
						GROUP BY
							tgh.AdmissionID, tgh.SwitchZoneCount
					)

					UPDATE
						tcz
					SET
						FundInCAmt = ISNULL(cteGH.FundInCAmt, 0),
						FundInMAmt = ISNULL(cteGH.FundInMAmt, 0),
						FundOutAmt = ISNULL(cteGH.FundOutAmt, 0),
						BetAmt = ISNULL(cteGH.BetAmt, 0),
						RollingAmt = ISNULL(cteGH.RollingAmt, 0),
						WinlossAmt = ISNULL(cteGH.WinLossAmt, 0),
						CapitalAmt = ISNULL(lastTcz.CapitalAmt, 0) + ISNULL(cteGH.FundInCAmt, 0) + ISNULL(cteGH.FundInMAmt, 0),
						CapitalCAmt = ISNULL(lastTcz.CapitalCAmt, 0) + ISNULL(cteGH.FundInCAmt, 0),
						CapitalMAmt = ISNULL(lastTcz.CapitalMAmt, 0) + ISNULL(cteGH.FundInMAmt, 0),
						CapitalWCAmt = ISNULL(lastTcz.CapitalWCAmt, 0) + ISNULL(cteGH.WinLossAmt, 0) - ISNULL(cteGH.FundOutAmt, 0) - ISNULL(cteGH.Tips, 0),
						Tips = ISNULL(cteGH.Tips, 0)
					FROM
						[dbo].[TelebetChangeZone] tcz
					INNER JOIN
						#sDataSet_SetelebetChangeZone t ON tcz.RowID = t.RowID
					LEFT JOIN
						[dbo].[TelebetChangeZone] lastTcz ON lastTcz.AdmissionID = tcz.AdmissionID AND lastTcz.SwitchZoneCount = (tcz.SwitchZoneCount - 1)
					LEFT JOIN
						cteGameHistSum cteGH ON tcz.AdmissionID = cteGH.AdmissionID AND tcz.SwitchZoneCount = cteGH.SwitchZoneCount
					-------------------------------------------------------
					-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
					-------------------------------------------------------
					UPDATE
						tcz
					SET
						CapitalAmt = tcz.CapitalAmt + ISNULL(CapitalWCAmt, 0),
						CapitalCAmt = tcz.CapitalCAmt + (tcz.CapitalWCAmt - ROUND((tcz.CapitalMAmt / tcz.CapitalAmt) * tcz.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
						CapitalMAmt = tcz.CapitalMAmt + ROUND((tcz.CapitalMAmt / tcz.CapitalAmt) * tcz.CapitalWCAmt, 0),
						CapitalWCAmt = 0
					FROM
						[dbo].[TelebetChangeZone] tcz
					INNER JOIN
						#sDataSet_SetelebetChangeZone t ON tcz.RowID = t.RowID
					WHERE
						tcz.CapitalWCAmt < 0;


                    --V1玩法的客人需要Update了現時的館入場記錄(eCustWinLossRemark加 wAction = 'S' 轉)，並新增一條新的入場記錄  OP#24352
                    IF EXISTS(SELECT 1 FROM dbo.TelebetTran tt INNER JOIN #sDataSet_SetelebetChangeZone t ON tt.AdmissionID = t.AdmissionID WHERE tt.TelbTranVer = 1 AND t.RecordState = 'I')
					BEGIN
						DECLARE @sIsEnableSCMV3PitTran VARCHAR(1) = 'N', --SCMV3是否Call新的場面記錄PitTran
								@sIsEnableSCMV3CustWinLossTran VARCHAR(1) = 'Y', --SCMV3是否Call舊的場面記錄eCustWinLossTran

								@sChangeZoneRowID BIGINT,
								@sAdmissionID BIGINT,
								@sTelbTranVer INT,
								@sAgentCodeIn VARCHAR(14),
								@sRatio NUMERIC(18,4),

								@sFromRollTranNo VARCHAR(14),
								@sFromCompNo INT,
								@sFromCageCodeIn VARCHAR(14),
								@sFromPitDate DATE,

								@sToRollTranNo VARCHAR(14),
								@sToRollTranRID BIGINT = 0,
								@sToRollTranDtlRID BIGINT = 0,
								@sToRollTranDtlRatioRID BIGINT = 0,
								@sToCompNo INT,
								@sToCageCodeIn VARCHAR(14),
								@sToZoneCd VARCHAR(10),
								@sToDate DATE,
								@sToShift CHAR(1),
								@sToYear VARCHAR(4),
								@sToMonth VARCHAR(2),
								@sToPeriodCodeIn VARCHAR(20),
								@sToChipCode VARCHAR(10),
								@sToFxRate NUMERIC(12,6),
								@sToCurrCode VARCHAR(3),
								@sToCardCode VARCHAR(10),

								@sCapitalAmt NUMERIC(18,4),
								@sCapitalCAmt NUMERIC(18,4),
								@sCapitalMAmt NUMERIC(18,4),
								@sCapitalWCAmt NUMERIC(18,4),
								@sTips NUMERIC(18,4),
								@sTableCheckOutAmt NUMERIC(18,4),
								@sRollingAmt NUMERIC(18,4),
								@sWinLossAmt NUMERIC(18,4) = 0,

								@sSMSXMLStr XML,
								@sRefNoBPlay VARCHAR(200)

						DECLARE @sDataSet_SetTelebetChangeZoneV1 TABLE(
							wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
							RowID BIGINT, 
							CrtTimestamp DATETIME2(7), 
							AdmissionID BIGINT, 
							FromZoneCD VARCHAR(10), 
							ToZoneCD VARCHAR(10), 
							TableCheckOutAmt NUMERIC(18, 4),
							FromCompNo INT, 
							FromCageCodeIn VARCHAR(14),
							ToCompNo INT, 
							ToCageCodeIn VARCHAR(14),
							PitDate DATE,
							RecordState	VARCHAR(1)
						)

						SELECT @sIsEnableSCMV3CustWinLossTran = wValue  FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_CUSTWINLOSSTRAN';
						SELECT @sIsEnableSCMV3PitTran = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_PITTRAN';

						INSERT INTO @sDataSet_SetTelebetChangeZoneV1
						(
						    RowID,
						    CrtTimestamp,
						    AdmissionID,
						    FromZoneCD,
						    ToZoneCD,
						    TableCheckOutAmt,
						    FromCompNo,
						    FromCageCodeIn,
						    ToCompNo,
						    ToCageCodeIn,
						    PitDate,
						    RecordState
						)
						SELECT t.RowID,
							   t.CrtTimestamp,
							   t.AdmissionID,
							   t.FromZoneCD,
							   t.ToZoneCD,
							   t.TableCheckOutAmt,
							   t.FromCompNo,
							   t.FromCageCodeIn,
							   t.ToCompNo,
							   t.ToCageCodeIn,
							   t.PitDate,
							   t.RecordState
						FROM dbo.TelebetTran tt 
						INNER JOIN #sDataSet_SetelebetChangeZone t ON tt.AdmissionID = t.AdmissionID 
						WHERE tt.TelbTranVer = 1 AND
							  t.RecordState = 'I'

						SET @sCurrIndex = 1

						SELECT @sRecCount = COUNT(1) FROM @sDataSet_SetTelebetChangeZoneV1

						WHILE @sCurrIndex <= @sRecCount
						BEGIN
							--因為暫時api只會轉一條記錄，所以sp就先當一條記錄處理先

							SELECT @sChangeZoneRowID = t.RowID, @sAdmissionID = t.AdmissionID, @sFromCompNo = t.FromCompNo,
								   @sFromCageCodeIn = t.FromCageCodeIn, @sFromPitDate = t.PitDate, @sToZoneCd = t.ToZoneCD, @sToCompNo = t.ToCompNo, 
								   @sToCageCodeIn = t.ToCageCodeIn, @sTelbTranVer = tt.TelbTranVer, @sToCurrCode = tt.CurrCode, @sAgentCodeIn = tt.AgentCodeIn,
								   @sRatio = tt.Ratio
							FROM @sDataSet_SetTelebetChangeZoneV1 t
							INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = t.AdmissionID
							WHERE t.wRowNum = @sCurrIndex

							SELECT @sFromRollTranNo = rt.wTranNo
							FROM RollsMary.dbo.eRollTran rt
							WHERE rt.wTelbSessionID = @sAdmissionID AND
								  rt.wCageCodeIn = @sFromCageCodeIn

							SELECT @sToRollTranNo = rt.wTranNo, @sToFxRate = rt.wFxRate
							FROM RollsMary.dbo.eRollTran rt
							WHERE rt.wTelbSessionID = @sAdmissionID AND
								  rt.wCageCodeIn = @sToCageCodeIn

							SELECT @sToChipCode = IIF(@sTelbTranVer = 1,TelebetChipCode,EasyBetChipCode)
							FROM dbo.TelebetCompSet
							WHERE ZoneCD = @sToZoneCd

							SELECT @sToDate = ecs.wDate, @sToShift = ecs.wShift
							FROM RollsMary.dbo.eCompShift ecs WITH(NOLOCK)
							WHERE ecs.wCompNo = @sToCompNo AND
									ecs.wCageCodeIn = @sToCageCodeIn AND
									ecs.wComplete = 0

							DELETE FROM @TmpCardCodeLst

							IF @sRatio = 0
							BEGIN
								INSERT INTO @TmpCardCodeLst
								(
									wCardCode,
									wIsNewCode
								)
								EXEC Rollsmary.spq.GetCardCode_EasyBet 
											@pCompNo = @sToCompNo, -- int
											@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
											@pType = '', -- varchar(10)
											@pRefNo = '', -- varchar(20)
											@pCount = 1
							END
							ELSE
							BEGIN
								INSERT INTO @TmpCardCodeLst
								(
									wCardCode,
									wIsNewCode
								)
								EXEC Rollsmary.spq.GetCardCode_EasyBet 
											@pCompNo = @sToCompNo, -- int
											@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
											@pType = 'BPLAY', -- varchar(10)
											@pRefNo = '', -- varchar(20)
											@pCount = 1
							END

							SELECT @sToCardCode = wCardCode
							FROM @TmpCardCodeLst

							DECLARE @sSwitchZoneCount INT  = 0;

							SELECT @sCapitalAmt = tcz.CapitalAmt, 
								   @sCapitalCAmt = tcz.CapitalCAmt,
								   @sCapitalMAmt = tcz.CapitalMAmt,
								   @sCapitalWCAmt = tcz.CapitalWCAmt,
								   @sTips = tcz.Tips,
								   @sTableCheckOutAmt = tcz.TableCheckOutAmt ,
								   @sRollingAmt = tcz.RollingAmt, 
								   @sSwitchZoneCount = tcz.SwitchZoneCount
								   --@sWinLossAmt = tcz.WinlossAmt
							FROM dbo.TelebetChangeZone tcz
							WHERE tcz.RowID = @sChangeZoneRowID

							--2019-04-28 電投每日上落數PitTranRoll WinLoss改爲只算當日的(原本是算Total的), 從TelebetGameHist取當日的
							--上面已經Check了是V1 電投才進入
							SELECT @sWinLossAmt = ISNULL(SUM(tgh.WinlossAmt),0)
							FROM SUNERP.dbo.TelebetGameHist tgh
							WHERE tgh.AdmissionID = @sAdmissionID AND 
									tgh.SwitchZoneCount = @sSwitchZoneCount  AND
									tgh.PitDate = @sFromPitDate AND 
									tgh.RecStatus = 'A' AND
									tgh.TranTypeCd IN ('BH') ;


							IF ISNULL(@sFromRollTranNo,'') <> ''
							BEGIN
								IF ISNULL(@sToRollTranNo,'') = '' --新增轉入Cage的轉碼卡
								BEGIN
									SELECT @sToYear = msp.wYear, @sToMonth = msp.wMonth, @sToPeriodCodeIn = msp.wPeriodCodeIn
									FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
									WHERE msp.wCompNo = @sToCompNo AND
											msp.wCageCodeIn = @sToCageCodeIn AND
											(@sToDate BETWEEN msp.wStartDate AND msp.wEndDate)

									SET @sToFxRate = ISNULL((SELECT TOP 1 wFxRate FROM RollsMary.dbo.fnGetCurrList(@sToCurrCode, 'HKD', @sToYear+@sToMonth, '', '')), 0)

									EXEC RollsMary.spa.GetRowID @pCompNo = @sToCompNo,                    -- int
													@pTableName = 'eRollTran',                -- varchar(50)
													@pReturnRID = @sToRollTranRID OUTPUT -- bigint

									EXEC RollsMary.spa.GetRowID @pCompNo = @sToCompNo,                    -- int
													@pTableName = 'eRollTranDtl',                -- varchar(50)
													@pReturnRID = @sToRollTranDtlRID OUTPUT -- bigint

									EXEC RollsMary.spa.GetRowID_Mut @pCompNo = @sToCompNo,                     -- int
														@pTableName = 'eRollTranDtlRatio',                 -- varchar(50)
														@pRecNum = 5,                     -- bigint
														@pReturnRID = @sToRollTranDtlRatioRID OUTPUT -- bigint

									SET @sToRollTranNo = CAST(@sToRollTranRID AS VARCHAR(14))

									SET @sToRollTranDtlRatioRID -= 4

									INSERT INTO RollsMary.dbo.eRollTran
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
										wIsSCGunner,
										wPointSettleType,
										wTableCheckOutAmt,
										wTips,
										wWinLoss,
										wGuid,
										wArchive,
										wIsSkipNation,
										wSettleCurrCode
									)
									SELECT
										@sToRollTranRID,
										@sToCompNo,
										@sToCageCodeIn,
										CAST(@sToRollTranRID AS VARCHAR(14)),
										@sToDate,
										@sToShift,
										@sNow,
										NULL,
										'1',
										'0',
										ISNULL(@sToChipCode,rt.wChipCode), --ChipCode從TelebetCompSet取
										rt.wAgentCodeIn,
										rt.wCurrCode,
										@sToCardCode,
										0.0000,
										0.0000,
										NULL,
										'C',
										'C',
										'C',
										@sToPeriodCodeIn,
										@sUpdBy,
										@sNow,
										rt.wAgentStaffName,
										NULL,
										'N',
										'N',
										'N',
										1.000000,
										'N',
										NULL,
										NULL,
										'',
										rt.wRefNoOperate, --原先每張營運單好像只可以綁定一張轉碼卡,現在綁定了多張，好像也沒有問題
										'',
										rt.wRefNoBPlay, --原先每張B數單好像只可以綁定一張轉碼卡,現在綁定了多張，好像也沒有問題
										rt.wShowType,
										@sAdmissionID,
										'N',
										'TEL',
										'Y',
										'',
										0.0000,
										0.0000,
										0.0000,
										'',
										'N',
										'N',
										rt.wCurrCode
									FROM RollsMary.dbo.eRollTran rt
									WHERE rt.wTranNo = @sFromRollTranNo

									INSERT INTO RollsMary.dbo.eRollTranDtl
									(
										RowID,
										wCompNo,
										wCageCodeIn,
										wTranNo,
										wSeqNo,
										wDate,
										wShift,
										wPeriodCodeIn,
										wRollDateTime,
										wCashType,
										wRolling,
										wDailyBal,
										wMthBal,
										wRemark,
										wSetType,
										wUpdBy,
										wUpdDt,
										wPrtPage,
										wPrtRow,
										wRollTranBal,
										wIOURefNo,
										wSettleInstantTranNo,
										wYear,
										wMonth,
										wAgentCodeIn,
										wCageDailyBal,
										wCageMthBal,
										wCurrCode,
										wFxRate,
										wIsMthInterestRoll,
										wIsLocalCapital,
										wAuthBy,
										wFxRateChip,
										wRollingHKD,
										wTelbSessionID,
										wRollSource,
										wGuid,
										wArchive,
										wSettleCurrCode,
										wSettleInstantRefNo
									)
									SELECT 
										@sToRollTranDtlRID,
										@sToCompNo,
										@sToCageCodeIn,
										CAST(@sToRollTranRID AS VARCHAR(14)),
										1,
										@sToDate,
										@sToShift,
										@sToPeriodCodeIn,
										@sNow,
										'N',
										0,
										0,
										0,
										N'E城出碼電投確認自動生成',
										'KEY',
										@sUpdBy,
										@sNow,
										0,
										0,
										0,
										'',
										'',
										@sToYear,
										@sToMonth,
										rt.wAgentCodeIn,
										0,
										0,
										rt.wCurrCode,
										@sToFxRate,
										'N',
										'N',
										NULL,
										1.000000,
										0,
										'',
										'',
										'',
										'N',
										rt.wCurrCode,
										''
									FROM RollsMary.dbo.eRollTran rt
									WHERE rt.wTranNo = @sFromRollTranNo

									INSERT INTO RollsMary.dbo.eRollTranDtlRatio
									(
										RowID,
										wReferRID,
										wRollTypeCode,
										wRollInput,
										wRollRatio,
										wRatio,
										wUpdBy,
										wUpdDt,
										wArchive
									)
									VALUES
									(   @sToRollTranDtlRatioRID,             -- RowID - bigint
										@sToRollTranDtlRID,             -- wReferRID - bigint
										'C',            -- wRollTypeCode - varchar(5)
										0,          -- wRollInput - numeric(18, 4)
										0,          -- wRollRatio - numeric(18, 4)
										0,          -- wRatio - numeric(18, 4)
										@sUpdBy,             -- wUpdBy - bigint
										@sNow, -- wUpdDt - datetime2(7)
										''             -- wArchive - varchar(1)
										),
									(   @sToRollTranDtlRatioRID + 1,             -- RowID - bigint
										@sToRollTranDtlRID,             -- wReferRID - bigint
										'CI',            -- wRollTypeCode - varchar(5)
										0,          -- wRollInput - numeric(18, 4)
										0,          -- wRollRatio - numeric(18, 4)
										0,          -- wRatio - numeric(18, 4)
										@sUpdBy,             -- wUpdBy - bigint
										@sNow, -- wUpdDt - datetime2(7)
										''             -- wArchive - varchar(1)
										),
									(   @sToRollTranDtlRatioRID + 2,             -- RowID - bigint
										@sToRollTranDtlRID,             -- wReferRID - bigint
										'I',            -- wRollTypeCode - varchar(5)
										0,          -- wRollInput - numeric(18, 4)
										0,          -- wRollRatio - numeric(18, 4)
										0,          -- wRatio - numeric(18, 4)
										@sUpdBy,             -- wUpdBy - bigint
										@sNow, -- wUpdDt - datetime2(7)
										''             -- wArchive - varchar(1)
										),
									(   @sToRollTranDtlRatioRID + 3,             -- RowID - bigint
										@sToRollTranDtlRID,             -- wReferRID - bigint
										'MI',            -- wRollTypeCode - varchar(5)
										0,          -- wRollInput - numeric(18, 4)
										0,          -- wRollRatio - numeric(18, 4)
										0,          -- wRatio - numeric(18, 4)
										@sUpdBy,             -- wUpdBy - bigint
										@sNow, -- wUpdDt - datetime2(7)
										''             -- wArchive - varchar(1)
										),
									(   @sToRollTranDtlRatioRID + 4,             -- RowID - bigint
										@sToRollTranDtlRID,             -- wReferRID - bigint
										'S',            -- wRollTypeCode - varchar(5)
										0,          -- wRollInput - numeric(18, 4)
										0,          -- wRollRatio - numeric(18, 4)
										0,          -- wRatio - numeric(18, 4)
										@sUpdBy,             -- wUpdBy - bigint
										@sNow, -- wUpdDt - datetime2(7)
										''             -- wArchive - varchar(1)
										)

									SELECT @sRefNoBPlay = ttpti.RefNo
									FROM dbo.TelebetTranPlayTypeInfo ttpti
									WHERE ttpti.AdmissionID = @sAdmissionID AND
											ttpti.PlayType = 'BPLAY' AND
											ISNULL(ttpti.RefNo,'') <> '' 
											 
									--新增轉碼卡的時候,如果有B數單，需要Insert到eRollTranDtlBPlay
									IF ISNULL(@sRefNoBPlay,'') <> ''
									BEGIN
										INSERT INTO Rollsmary.dbo.eRollTranDtlBPlay
										(
											wTranNo,
											wReferRID,
											wBPlayTranRefNo,
											wBPlayTranDtlRID,
											wUpdBy,
											wUpdDt,
											wArchive
										)
										SELECT @sToRollTranNo,
											   @sToRollTranDtlRID,
											   ebpt.wRefNo,
											   ebptd.RowID,
											   @sUpdBy,
											   @sNow,
											   'N'
										FROM Rollsmary.dbo.eBPlayTran ebpt
										INNER JOIN Rollsmary.dbo.eBPlayTranDtl ebptd ON ebptd.wBPlayTranRID = ebpt.RowID
										WHERE ebpt.wRefNo = @sRefNoBPlay
									END
								END

								IF @sIsEnableSCMV3CustWinLossTran = 'Y'
								BEGIN
									DECLARE @vFromCustWinlossTranRowID BIGINT,
											@vToCustWinLossTranRowID BIGINT,
											@vCustWinlossTranXML NVARCHAR(MAX),
											@vCustWinlossRemarkXML  XML,
											@vFromLeaveRemark NVARCHAR(MAX),
											@vToCapitalRemark NVARCHAR(MAX)

									DECLARE @vCustWinLossTranRtnTable TABLE (
									   RowID   BIGINT
									)

									SELECT @vFromCustWinlossTranRowID = cwt.RowID 
									FROM [RollsMary].[dbo].[eCustWinLossTran] cwt 
									WHERE cwt.wRollTranNo = @sFromRollTranNo AND 
										  cwt.wStatus = 'O'

									IF @vFromCustWinlossTranRowID > 0
									BEGIN
										IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.eCustWinLossRemark ecwlr WHERE ecwlr.wCustWinLossTranRID = @vFromCustWinlossTranRowID AND ecwlr.wRemarkType = 'LEAVE')
										BEGIN
											--insert 離場備註
											SET @vCustWinlossRemarkXML = (
											SELECT ROW_NUMBER() OVER(ORDER BY td.wTempIndex) AS wSeqNo,* FROM (
											SELECT  RowID = 0, wCustWinLossTranRID = @vFromCustWinlossTranRowID, wRemarkType = 'LEAVE', wAction = 'S', wAmt = @sCapitalCAmt / 10000.0, wAmtType = 'NIL', wTempIndex = 1, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' --C離場的時候變成NIL(空白) 
											WHERE @sCapitalCAmt > 0   
											UNION ALL
											SELECT  RowID = 0, wCustWinLossTranRID = @vFromCustWinlossTranRowID, wRemarkType = 'LEAVE', wAction = 'S', wAmt = @sCapitalMAmt / 10000.0, wAmtType = 'M', wTempIndex = 2, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
											WHERE @sCapitalMAmt > 0   
											UNION ALL
											SELECT  RowID = 0, wCustWinLossTranRID = @vFromCustWinlossTranRowID, wRemarkType = 'LEAVE', wAction = 'S', wAmt = @sCapitalWCAmt / 10000.0, wAmtType = 'WC', wTempIndex = 3, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
											WHERE @sCapitalWCAmt > 0
											UNION ALL
											SELECT  RowID = 0, wCustWinLossTranRID = @vFromCustWinlossTranRowID, wRemarkType = 'LEAVE', wAction = 'TIP', wAmt = @sTips / 10000.0, wAmtType = 'NIL', wTempIndex = 4, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
											WHERE @sTips > 0 ) td FOR XML RAW ('Record'), ROOT ('DataSet'));
										END
										ELSE
										BEGIN --正常不會進來這裡
											--update 離場備註為轉  wAction = 'S'
											SET @vCustWinlossRemarkXML = (
											SELECT RowID, wCustWinLossTranRID, wRemarkType, wAction = IIF(wAction<>'TIP','S','TIP'), wAmt, wAmtType, wSeqNo, wUpdDt = @sNow, wDate, wIsAddCapital, wInputType,RecordState = 'U'
											FROM [RollsMary].[dbo].[eCustWinLossRemark] 
											WHERE wRemarkType = 'LEAVE' AND wCustWinLossTranRID = @vFromCustWinlossTranRowID  FOR XML RAW ('Record'), ROOT ('DataSet'));	 
										END
										
										EXEC [spa].[SetCustWinLossRemark] @pXML = @vCustWinlossRemarkXML, 
										@pMainCompNo = @pMainCompNo, 
										@pNonceToken = @pNonceToken, 
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END

										SET @vFromLeaveRemark = STUFF((SELECT  '+' + IIF(wAction<>'TIP',N'轉',N'小費') + CONVERT(NVARCHAR,CONVERT(FLOAT ,wAmt)) 
																	   + CASE ISNULL(wAmtType,'') WHEN 'CMM' THEN N'公司MM' 
																								  WHEN 'OM' THEN N'舊M' 
																								  WHEN 'CA' THEN N'現' 
																								  WHEN 'CH' THEN N'泥' 
																								  WHEN 'WKC' THEN N'工作碼(卡C)'
																								  WHEN 'WKM' THEN N'工作碼(M)' 
																								  WHEN 'NIL' THEN N'(空白)' 
																								  ELSE ISNULL(wAmtType,'') END  
																		FROM [RollsMary].[dbo].[eCustWinLossRemark] 
																		WHERE wRemarkType = 'LEAVE' AND wCustWinLossTranRID = @vFromCustWinlossTranRowID FOR XML PATH('')), 1, 1, '')

										--update 舊記錄為離場狀態
										SET @vCustWinlossTranXML = (
											 SELECT  cwt.RowID,cwt.wCompNo, cwt.wCageCodeIn, cwt.wRollTranNo, cwt.wDate, cwt.wCustName,
													  cwt.wCapitalRemark, 
													  wLeaveRemark = @vFromLeaveRemark, 
													  cwt.wCustRemark, cwt.wLikeRemark, cwt.wStartTime, wEndTime = @sNow, @sWinLossAmt AS wWinLoss, cwt.wTableCodeIn, cwt.wRealStartTime, wRealEndTime = @sNow, 
													  wStatus = 'C', cwt.wRemark, wUpdBy = @sUpdBy, wUpdDt = @sNow, @sCapitalAmt AS wCapitalAmt, cwt.wCustomerRid, 
													  @sRollingAmt AS wRollingAmt, cwt.wBatchNo, cwt.wCurrCode, cwt.wFxRate, cwt.wOperateType, cwt.wPlayType, 
													  cwt.wRouteUsrID,cwt.wRouteSessionID, cwt.wAgentType, cwt.wRelateCustWLTranRID, cwt.wIsShareGame, cwt.wIsGambleTableUp, 
													  cwt.wGambleTableUpAmt, cwt.wPotentialSMS, cwt.wSeatType, cwt.wOccupiedTable, cwt.wGunterLogin, cwt.wGunterPassword, cwt.wSMSRemark, 
													  cwt.wShowSMSRemark, cwt.wMDAgentType, cwt.wOpenSMSStatus, cwt.wGuid, cwt.wAgentCodeIn, cwt.wAgentStaffName, cwt.wAdmissionID
											  FROM 
												  RollsMary.dbo.eCustWinLossTran cwt
											  WHERE
												  cwt.RowID = @vFromCustWinlossTranRowID 
												
											  FOR XML RAW ('Record'), ROOT ('DataSet')
										 );

										EXEC RollsMary.spa.SetCustWinLossTran @pXML = @vCustWinlossTranXML,                 -- xml
																			  @pActionType = 'U',            -- char(1)
																			  @pMainCompNo = @pMainCompNo,             -- int
																			  @pNonceToken = @pNonceToken,            -- varchar(64)
																			  @pErrCode = @pErrCode OUTPUT, -- int
																			  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)									  
										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END

										--新增一條新的入場記錄
										SET @vCustWinlossTranXML = (
											SELECT 
												RowID = 0, wCompNo = @sToCompNo, wCageCodeIn = @sToCageCodeIn,
												wRollTranNo = @sToRollTranNo, wDate = @sToDate, wCustName = cwt.wCustName,
												wCapitalRemark = N'',
												wLeaveRemark = '', wCustRemark = '', wLikeRemark = '', 
												wStartTime = @sNow, wEndTime = NULL, wWinLoss = 0,
												wTableCodeIn = '', wRealStartTime = @sNow, wRealEndTime = NULL,
												wStatus = 'O', wRemark = '', wUpdBy = @sUpdBy, wUpdDt = @sNow,
												wCapitalAmt = @sCapitalAmt, 
												wCustomerRid = cwt.wCustomerRid, wRollingAmt = 0,
												wBatchNo = '', wCurrCode = cwt.wCurrCode, 
												wFxRate = @sToFxRate, 
												wOperateType = '', wPlayType = cwt.wPlayType, wRouteUsrID = '', wRouteSessionID = '',
												wAgentType = '', wSeatID = 0, wRelateCustWLTranRID = 0, wIsShareGame = 'N',
												wIsGambleTableUp = 'N', wGambleTableUpAmt = 0, wPotentialSMS = '',
												wSeatType = '', wOccupiedTable = 'N', wGunterLogin = '', wGunterPassword = '',
												wSMSRemark = '', wShowSMSRemark = 'N', wAgentStaffName = '', wAgentNickName = '',
												wIpadWinLoss = 0, wIpadStatus = 'C', wIpadEndTime = @sNow, wIpadRemark = '',
												wIpadCapitalRemark = '', wIpadLeaveRemark = '', wMDAgentType = '', wOpenSMSStatus = 'N',
												wGuid = '', wAgentCodeIn = '',wAdmissionID = @sAdmissionID
											FROM
												RollsMary.dbo.eCustWinLossTran cwt
											WHERE
												cwt.RowID = @vFromCustWinlossTranRowID 
											FOR XML RAW ('Record'), ROOT ('DataSet')
										);

										INSERT INTO @vCustWinLossTranRtnTable(RowID)
										EXEC RollsMary.spa.SetCustWinLossTran @pXML = @vCustWinlossTranXML,                 -- xml
																			  @pActionType = 'I',            -- char(1)
																			  @pMainCompNo = @pMainCompNo,             -- int
																			  @pNonceToken = @pNonceToken,            -- varchar(64)
																			  @pErrCode = @pErrCode OUTPUT, -- int
																			  @pErrMsg = @pErrMsg OUTPUT,    -- nvarchar(200)
																			  @pReturnResultSet = 'Y'
										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END
					
										SELECT @vToCustWinLossTranRowID = RowID FROM @vCustWinLossTranRtnTable

										--insert 本金備註
										SET @vCustWinlossRemarkXML = (
										SELECT ROW_NUMBER() OVER(ORDER BY td.wTempIndex) AS wSeqNo,* FROM (
										SELECT  RowID = 0, wCustWinLossTranRID = @vToCustWinLossTranRowID, wRemarkType = 'CAPITAL', wAction = NULL, wAmt = @sCapitalCAmt / 10000.0, wAmtType = 'C', wTempIndex = 1, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'Y', wInputType = 'SCM',RecordState = 'I' 
										WHERE @sCapitalCAmt > 0   
										UNION ALL
										SELECT  RowID = 0, wCustWinLossTranRID = @vToCustWinLossTranRowID, wRemarkType = 'CAPITAL', wAction = NULL, wAmt = @sCapitalMAmt / 10000.0, wAmtType = 'M', wTempIndex = 2, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'Y', wInputType = 'SCM',RecordState = 'I' 
										WHERE @sCapitalMAmt > 0   
										UNION ALL
										SELECT  RowID = 0, wCustWinLossTranRID = @vToCustWinLossTranRowID, wRemarkType = 'CAPITAL', wAction = NULL, wAmt = @sCapitalWCAmt / 10000.0, wAmtType = 'WC', wTempIndex = 3, wUpdDt = @sNow, wDate = @sNow, wIsAddCapital = 'Y', wInputType = 'SCM',RecordState = 'I' 
										WHERE @sCapitalWCAmt > 0 ) td FOR XML RAW ('Record'), ROOT ('DataSet'));

										EXEC [spa].[SetCustWinLossRemark] @pXML = @vCustWinlossRemarkXML, 
										@pMainCompNo = @pMainCompNo, 
										@pNonceToken = @pNonceToken, 
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END

										SET @vToCapitalRemark = STUFF((SELECT  '+' + CONVERT(NVARCHAR,CONVERT(FLOAT ,wAmt)) 
																	   + CASE ISNULL(wAmtType,'') WHEN 'CMM' THEN N'公司MM' 
																								  WHEN 'OM' THEN N'舊M' 
																								  WHEN 'CA' THEN N'現' 
																								  WHEN 'CH' THEN N'泥' 
																								  WHEN 'WKC' THEN N'工作碼(卡C)'
																								  WHEN 'WKM' THEN N'工作碼(M)' 
																								  WHEN 'NIL' THEN N'(空白)' 
																								  ELSE ISNULL(wAmtType,'') END  
																		FROM [RollsMary].[dbo].[eCustWinLossRemark] 
																		WHERE wRemarkType = 'CAPITAL' AND wCustWinLossTranRID = @vToCustWinLossTranRowID FOR XML PATH('')), 1, 1, '')

										UPDATE RollsMary.dbo.eCustWinLossTran
										SET wCapitalRemark = @vToCapitalRemark
										WHERE RowID = @vToCustWinLossTranRowID

										-- check if a existing trip should extend to cover this custwinlosstran (Trip enddate + 24hrs)
										IF NOT EXISTS (SELECT 1
													FROM RollsMary.dbo.eTrip AS et
													WHERE et.wAgentCodeIn = @sAgentCodeIn AND
															(@sNow BETWEEN et.wStartDateTime AND et.wEndDateTime) AND
															et.wStatus <> 'T'
													)
										BEGIN
											DECLARE @sTripXML NVARCHAR(MAX),
													@pFlowGuid UNIQUEIDENTIFIER = NEWID();

											SET @sTripXML = (   SELECT TOP 1
																et.RowID,
																et.wAgentCodeIn,
																et.wTripTitle,
																et.wLocationGrp,
																et.wStartDateTime,
																DATEADD(HOUR, 24, et.wEndDateTime) AS wEndDateTime,
																et.wType,
																et.wTripType,
																et.wRemark,
																et.wStatus,
																et.wCreateDateTime,
																et.wCreateBy,
																@sUpdBy AS wUpdBy,
																@sNow AS wUpdDt,
																'U' AS RecordState
															FROM RollsMary.dbo.eTrip AS et
															WHERE et.wAgentCodeIn = @sAgentCodeIn AND
																	(@sNow BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime))
																	AND et.wStatus <> 'T'
															FOR XML RAW('Record'), ROOT('DataSet')
															);

											EXEC RollsMary.spa.SetTrip
												@pXML = @sTripXML,		   -- xml
												@pMainCompNo = @pMainCompNo,  -- int
												@pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
												@pTestMode = 0,			   -- int
												@pNonceToken = '',		   -- varchar(64)
												@pReturnResultSet = 'N',	   -- char(1)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

											IF @pErrCode > 0
											BEGIN
												RAISERROR(@pErrMsg, 16, 1);
											END
										END

										--2019-07-29,轉場的入場/離場SMS 已經不需要發了
										----R#55695, OP#23490, 轉場的入場/離場SMS 的 離場信息
										----寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
										--SET @sSMSXMLStr = (
										--		SELECT @vFromCustWinlossTranRowID AS RowID,
										--				'C' AS wStatus, --其實直接用RowID去找也可以，但是為了怕延遲和容易對數據，順便給出了
										--				'eCustWinLossTran' AS wTableName
										--	FOR XML RAW('Record'), ROOT('DataSet'));

										--EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELEBET_CHANGE_ZONE_SMS',             -- varchar(50)
										--								@pSpParamXML = @sSMSXMLStr,          -- xml
										--								@pErrCode = @pErrCode OUTPUT, -- int
										--								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

										--IF @pErrCode > 0 BEGIN
										--	RAISERROR (@pErrMsg, 16, 1);
										--END

										----R#55695, OP#23490, 轉場的入場/離場SMS 的 入場信息
										----寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
										--SET @sSMSXMLStr = (
										--		SELECT @vToCustWinLossTranRowID AS RowID,
										--				'O' AS wStatus, --其實直接用RowID去找也可以，但是為了怕延遲和容易對數據，順便給出了
										--				'eCustWinLossTran' AS wTableName
										--	FOR XML RAW('Record'), ROOT('DataSet'));

										--EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELEBET_CHANGE_ZONE_SMS',             -- varchar(50)
										--								@pSpParamXML = @sSMSXMLStr,          -- xml
										--								@pErrCode = @pErrCode OUTPUT, -- int
										--								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		

										--IF @pErrCode > 0 BEGIN
										--	RAISERROR (@pErrMsg, 16, 1);
										--END
									END
								END

								IF @sIsEnableSCMV3PitTran = 'Y'
								BEGIN
									DECLARE @vFromPitTranRowID BIGINT,
											@vToPitTranRowID BIGINT,
											@vPitTranCapitalXML XML = N'<DataSet></DataSet>',
											@vPiCheckOutXML XML,
											@vSetPitXML XML,
											@vSetPitXMLCust XML,
											@vSetPitXMLCapital XML,
											@vSetPitXMLCustomer XML,
											@vSetPitXMLPreference XML,
											@vSetPitXMLAgent XML,
											@sToPitDate DATE

									SELECT @vFromPitTranRowID = pt.RowID 
									FROM dbo.PitTran pt
									WHERE pt.RollTranNo = @sFromRollTranNo AND
										  pt.RecStatus = 'A'

									SELECT @sToPitDate = ps.PitDate
									FROM dbo.PitShift ps 
									WHERE ps.CageCodeIn = @sToCageCodeIn AND 
										  @sNow BETWEEN ps.StartDT AND ps.EndDT;

									IF(@vFromPitTranRowID > 0)
									BEGIN
										IF NOT EXISTS(SELECT 1 FROM dbo.PitTranCapital ptc WHERE ptc.PitTranRID = @vFromPitTranRowID AND ptc.RecType = 'LEAVE' AND ptc.RecStatus = 'A')
										BEGIN
											--insert 離場備註
											SET @vPitTranCapitalXML = (
												SELECT ROW_NUMBER() OVER(ORDER BY vspxc.TempIndex) AS SeqNo,* FROM (
													SELECT 0 AS RowID,
														   @vFromPitTranRowID AS PitTranRID,
														   1 AS TempIndex,
														   @sFromPitDate AS PitDate,
														   'LEAVE' AS RecType,
														   'S' AS LeaveAction,
														   @sCapitalCAmt AS Amt,
														   'NIL' AS AmtType,--C離場的時候變成NIL(空白)
														   'N' AS IsAddCapital,
														   'A' AS RecStatus,
														   '' AS UUID,
														   @sUpdBy AS UpdBy,
														   @sNow  AS UpdDT,
														   '' AS VoidUUID,
														   0 AS VoidBy,
														   NULL AS VoidDT,
														   'I' AS RecordState
													WHERE @sCapitalCAmt > 0   
													UNION ALL
													SELECT 0 AS RowID,
														   @vFromPitTranRowID AS PitTranRID,
														   2 AS TempIndex,
														   @sFromPitDate AS PitDate,
														   'LEAVE' AS RecType,
														   'S' AS LeaveAction,
														   @sCapitalMAmt AS Amt,
														   'M' AS AmtType,
														   'N' AS IsAddCapital,
														   'A' AS RecStatus,
														   '' AS UUID,
														   @sUpdBy AS UpdBy,
														   @sNow  AS UpdDT,
														   '' AS VoidUUID,
														   0 AS VoidBy,
														   NULL AS VoidDT,
														   'I' AS RecordState
													WHERE @sCapitalMAmt > 0 
													UNION ALL
													SELECT 0 AS RowID,
														   @vFromPitTranRowID AS PitTranRID,
														   3 AS TempIndex,
														   @sFromPitDate AS PitDate,
														   'LEAVE' AS RecType,
														   'S' AS LeaveAction,
														   @sCapitalWCAmt AS Amt,
														   'WC' AS AmtType,
														   'N' AS IsAddCapital,
														   'A' AS RecStatus,
														   '' AS UUID,
														   @sUpdBy AS UpdBy,
														   @sNow  AS UpdDT,
														   '' AS VoidUUID,
														   0 AS VoidBy,
														   NULL AS VoidDT,
														   'I' AS RecordState
													WHERE @sCapitalWCAmt > 0 
													UNION ALL
													SELECT 0 AS RowID,
														   @vFromPitTranRowID AS PitTranRID,
														   4 AS TempIndex,
														   @sFromPitDate AS PitDate,
														   'LEAVE' AS RecType,
														   'TIP' AS LeaveAction,
														   @sTips AS Amt,
														   'NIL' AS AmtType,
														   'N' AS IsAddCapital,
														   'A' AS RecStatus,
														   '' AS UUID,
														   @sUpdBy AS UpdBy,
														   @sNow  AS UpdDT,
														   '' AS VoidUUID,
														   0 AS VoidBy,
														   NULL AS VoidDT,
														   'I' AS RecordState
													WHERE @sTips > 0 
												) vspxc
												FOR XML RAW ('Record'), ROOT ('DataSet')
											);
										END
										ELSE
										BEGIN
											SET @vPitTranCapitalXML = (
												SELECT ptc.RowID,
													   ptc.SeqNo,
													   ptc.PitDate,
													   ptc.CrtTimestamp,
													   ptc.RecType,
													   IIF(ptc.LeaveAction<>'TIP','S','TIP') AS LeaveAction, 
													   ptc.Amt,
													   ptc.AmtType,
													   ptc.IsAddCapital,
													   ptc.RecStatus,
													   ptc.UUID,
													   @sUpdBy AS UpdBy,
													   @sNow AS UpdDT,
													   ptc.VoidUUID,
													   ptc.VoidBy,
													   ptc.VoidDT,
													   'U' AS RecordState
												FROM dbo.PitTranCapital ptc
												WHERE ptc.PitTranRID = @vFromPitTranRowID AND
													  ptc.RecType = 'LEAVE'
													  AND ptc.RecStatus ='A'
												FOR XML RAW('Record'), ROOT('DataSet'));
										END

										--update 離場備註,轉碼數,輸贏數
										EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = @vPitTranCapitalXML,          -- xml
																	 @pInputType = 'SCM',             -- varchar(10)
																	 @pMacAddress = '',            -- varchar(100)
																	 @pPitTranRID = @vFromPitTranRowID,  -- 
																	 @pRolling = @sRollingAmt,             -- numeric(18, 4)
																	 @pWinLoss = @sWinLossAmt,             -- numeric(18, 4)
																	 @pRollPitDate = @sFromPitDate, -- 以防個客輸哂錢, PitTranRoll的PitDate沒時間問題，要單獨入
																	 @pUpdBy = @sUpdBy,
																	 @pMainCompNo = @pMainCompNo,             -- int
																	 @pTestMode = 0,               -- int
																	 @pErrCode = @pErrCode OUTPUT, -- int
																	 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END
								
										--update 舊記錄為離場狀態
										SET @vPiCheckOutXML = (
											SELECT @vFromPitTranRowID AS PitTranRID,
												   'SCM' AS InputType,
												   '' AS MacAddress,
												   0 AS CapitalAmt, --這個在sp裡面會計算，可以不需要傳
												   0 AS LeaveAmt, --這個在sp裡面會計算，可以不需要傳
												   @sUpdBy AS UpdBy
										FOR XML RAW('Record'), ROOT('DataSet'));

										EXEC spa.SetPitCheckOut @pXML = @vPiCheckOutXML,                 -- xml
																@pMainCompNo = @pMainCompNo,             -- int
																@pTestMode = 0,               -- int
																@pErrCode = @pErrCode OUTPUT, -- int
																@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
								
										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END

										SET @vSetPitXML = (
											SELECT 0 AS RowID,  -- bigint
													@sToCompNo AS CompNo, -- int
													@sToCageCodeIn AS CageCodeIn, -- varchar
													@sToPitDate AS PitDate,
													@sNow AS CheckInDT,
													NULL AS CheckOutDT,
													pt.AgentCodeIn AS AgentCodeIn,
													'NONE' AS PitAuthType,
													pt.AgentType AS AgentType,
													pt.MDAgentType AS MDAgentType,
													@sToRollTranNo AS RollTranNo,
													pt.AgentStaffName AS AgentStaffName,
													pt.CurrCode AS CurrCode,
													@sToChipCode AS ChipCode,
													pt.PlayType AS PlayType,
													@sToFxRate AS FxRate,
													'' AS OperateType,
													'' AS RouteUsrID,
													'' AS Remark,
													'' AS SMSRemark,
													pt.AdmissionID,
													'' AS MacAddress,
													'A' AS RecStatus,
													'SCM' AS InputType,
													0 AS TableRID,-- wTableCodeIn, 
													'' AS SeatType,
													'N' AS OccupiedTable,
													0 AS SeatID,
													'N' AS IsTableUp,--wIsGambleTableUp
													0 AS TableUpAmt,--wGambleTableUpAmt
													0 AS FollowBy,--?  
													0 AS TableAmt,--@sTableCheckOutAmt AS TableAmt, 新增時暫時不需要入枱面數
													0 AS Rolling,--@sRollingAmt AS Rolling, 新增時暫時不需要入轉碼數
													0 AS WinLoss,--@sWinLossAmt AS WinLoss, 新增時暫時不需要入輸贏數
													@sUpdBy AS UpdBy,--PitTran 不需要操作人，操作人全部空白就可以了
													@sNow AS UpdDT
											FROM
												dbo.PitTran pt
											WHERE
												pt.RowID = @vFromPitTranRowID 
												AND pt.RecStatus <>'D'
											FOR XML RAW('Record'),
												ROOT('DataSet')
										);

										SET @vSetPitXMLCust = (
											SELECT 0 AS RowID,
												   0 AS PitTranRID,
												   ptc.CustType,
												   ptc.ReferRID,
												   ptc.CustName,
												   ptc.NickName,
												   ptc.CustRemark,
												   ptc.IsCust,
												   @sUpdBy AS UpdBy,
												   @sNow AS UpdDT,
												   'I' AS RecordState
											FROM dbo.PitTranCust ptc
											WHERE ptc.PitTranRID = @vFromPitTranRowID
											FOR XML RAW('Record'),
													ROOT('DataSet')
										);

										SET @vSetPitXMLCapital = (
											SELECT ROW_NUMBER() OVER(ORDER BY vspxc.TempIndex) AS SeqNo,* FROM (
												SELECT 0 AS RowID,
													   0 AS PitTranRID,
													   1 AS TempIndex,
													   @sToPitDate AS PitDate,
													   'CAPITAL' AS RecType,
													   '' AS LeaveAction,
													   @sCapitalCAmt AS Amt,
													   'C' AS AmtType,
													   'Y' AS IsAddCapital,
													   'A' AS RecStatus,
													   '' AS UUID,
													   @sUpdBy AS UpdBy,
													   @sNow  AS UpdDT,
													   '' AS VoidUUID,
													   0 AS VoidBy,
													   NULL AS VoidDT,
													   'I' AS RecordState
												WHERE @sCapitalCAmt > 0   
												UNION ALL
												SELECT 0 AS RowID,
													   0 AS PitTranRID,
													   2 AS TempIndex,
													   @sToPitDate AS PitDate,
													   'CAPITAL' AS RecType,
													   '' AS LeaveAction,
													   @sCapitalMAmt AS Amt,
													   'M' AS AmtType,
													   'Y' AS IsAddCapital,
													   'A' AS RecStatus,
													   '' AS UUID,
													   @sUpdBy AS UpdBy,
													   @sNow  AS UpdDT,
													   '' AS VoidUUID,
													   0 AS VoidBy,
													   NULL AS VoidDT,
													   'I' AS RecordState
												WHERE @sCapitalMAmt > 0 
												UNION ALL
												SELECT 0 AS RowID,
													   0 AS PitTranRID,
													   3 AS TempIndex,
													   @sToPitDate AS PitDate,
													   'CAPITAL' AS RecType,
													   '' AS LeaveAction,
													   @sCapitalWCAmt AS Amt,
													   'WC' AS AmtType,
													   'Y' AS IsAddCapital,
													   'A' AS RecStatus,
													   '' AS UUID,
													   @sUpdBy AS UpdBy,
													   @sNow  AS UpdDT,
													   '' AS VoidUUID,
													   0 AS VoidBy,
													   NULL AS VoidDT,
													   'I' AS RecordState
												WHERE @sCapitalWCAmt > 0 
											) vspxc
											FOR XML RAW ('Record'), ROOT ('DataSet')
										);

										--Customer不用Param in
										SELECT @vSetPitXMLCustomer = N'<DataSet></DataSet>';

										--客人喜好不用Param in
										SELECT @vSetPitXMLPreference = N'<DataSet></DataSet>';

										--Agent 不用Param In
										SELECT @vSetPitXMLAgent = N'<DataSet></DataSet>';

										--新增一條新的入場記錄
										--這裡用Insert會報:An INSERT EXEC statement cannot be nested.的Error,所以改為重新Get
										EXEC spa.SetPit @pXML = @vSetPitXML,                 -- xml
														@pXMLCust = @vSetPitXMLCust,             -- xml
														@pXMLCapital = @vSetPitXMLCapital,          -- xml
														@pXMLCustomer = @vSetPitXMLCustomer,         -- xml
														@pXMLPreference = @vSetPitXMLPreference,       -- xml
														@pXMLAgent = @vSetPitXMLAgent,            -- xml
														@pIsBlackList = 'N',
														@pAuthBy = 0,
														@pMainCompNo = @pMainCompNo,             -- int
														@pTestMode = 0,               -- int
														@pErrCode = @pErrCode OUTPUT, -- int
														@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

										IF @pErrCode > 0 BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END

										--2019-07-29,轉場的入場/離場SMS 已經不需要發了
										--SELECT @vToPitTranRowID = pt.RowID 
										--FROM dbo.PitTran pt
										--WHERE pt.RollTranNo = @sToRollTranNo AND
										--	  pt.RecStatus = 'A'
									
										----R#55695, OP#23490, 轉場的入場/離場SMS 的 離場信息
										----寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
										--SET @sSMSXMLStr = (
										--		SELECT @vFromPitTranRowID AS RowID,
										--				'C' AS wStatus, --其實直接用RowID去找也可以，但是為了怕延遲和容易對數據，順便給出了
										--				'PitTran' AS wTableName
										--	FOR XML RAW('Record'), ROOT('DataSet'));

										--EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELEBET_CHANGE_ZONE_SMS',             -- varchar(50)
										--								@pSpParamXML = @sSMSXMLStr,          -- xml
										--								@pErrCode = @pErrCode OUTPUT, -- int
										--								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		

										--IF @pErrCode > 0 BEGIN
										--	RAISERROR (@pErrMsg, 16, 1);
										--END

										----R#55695, OP#23490, 轉場的入場/離場SMS 的 入場信息
										----寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
										--SET @sSMSXMLStr = (
										--		SELECT @vToPitTranRowID AS RowID,
										--				'O' AS wStatus, --其實直接用RowID去找也可以，但是為了怕延遲和容易對數據，順便給出了
										--				'PitTran' AS wTableName
										--	FOR XML RAW('Record'), ROOT('DataSet'));

										--EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELEBET_CHANGE_ZONE_SMS',             -- varchar(50)
										--								@pSpParamXML = @sSMSXMLStr,          -- xml
										--								@pErrCode = @pErrCode OUTPUT, -- int
										--								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		

										--IF @pErrCode > 0 BEGIN
										--	RAISERROR (@pErrMsg, 16, 1);
										--END
									END
								END
							END
							ELSE
							BEGIN
								PRINT('RollTran Not Exist')
							END

							SET @sCurrIndex = @sCurrIndex + 1;
						END
					END
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetChangeZone
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						tcz_t 
					SET CrtTimestamp = tmp.CrtTimestamp, AdmissionID = tmp.AdmissionID, FromZoneCD = tmp.FromZoneCD, ToZoneCD = tmp.ToZoneCD, TableCheckOutAmt = tmp.TableCheckOutAmt 
					FROM 
						[dbo].[TelebetChangeZone] tcz_t 
					INNER JOIN 
						#sDataSet_SetelebetChangeZone tmp ON tcz_t.RowID = tmp.RowID					
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetelebetChangeZone
						WHERE RecordState = 'D' )
                BEGIN
					PRINT 'DELETE Prcs';
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					/* -- Optional, depends on have RecStatus or not
					UPDATE  tcz_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[TelebetChangeZone] tcz_t
                            INNER JOIN #sDataSet_SetelebetChangeZone tmp ON tcz_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
					*/
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetelebetChangeZone;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        IF OBJECT_ID('tempdb..#sDataSet_SetelebetChangeZone') IS NOT NULL
            DROP TABLE #sDataSet_SetelebetChangeZone;
    END;

GO
