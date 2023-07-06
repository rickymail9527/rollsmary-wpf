SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[MTB_ActionTelebetExit]
/*
版面: API 離場  SP
*/
	@pAdmissionID BIGINT,
	@pRefRID BIGINT,
	@pCustCurTableBal NUMERIC(18, 4),
	@pTableNo VARCHAR(20),
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
/*
-- Sample Call
 DECLARE @vErrCode		INT = 0, @vErrMsg		NVARCHAR(200)
 EXEC [apiSet].[MTB_ActionTelebetExit] 10010013, 100, 3000, '123',34, 0, '', @vErrCode, @vErrMsg
 SELECT @vErrCode, @vErrMsg
 SELECT 1 FROM dbo.TelebetGameHistBal WHERE AdmissionID = 10010013 AND CustCurTableBal = 3000
 SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID WHERE tt.Ratio = 0 AND ttd.TelbTranVer = 1 AND ttd.AdmissionID = 10010013 AND ttd.ActionType = 'FUND_IN_REQUEST'
*/
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE
		@sBeginTranCount	INT = 0,
		@sPitDate			DATE = GETDATE(),
		@sPitYearMth		VARCHAR(6),
		@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
		@sRowID BIGINT = 0,
		@sSpParam NVARCHAR(300),
		@sUpdBy BIGINT = 1000000000,
		--@sIsExtGrpAgent VARCHAR(1) = 'N',
		@sDefaultMTBCompNo  INT,
		@sDefaultMTBZoneCD  VARCHAR(10);
	
	DECLARE @sCustomerRid BIGINT 
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sCurrCode VARCHAR(3)
	
	DECLARE @sCompNo int, @sCageCodeIn VARCHAR(14), @vTelbTranVer INT

	DECLARE @sPitShift TABLE (
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE,
		PitYearMth VARCHAR(6)
	)
		
	IF (@pMainCompNo = 10)
	BEGIN
		SET @pMainCompNo = 33
	END

	--------------------------------------------------------------------------------------
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @sPitShift
	(
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYearMth
	)
	SELECT ps.CompNo,
		ps.CageCodeIn,
		ps.PitDate,
		ps.PitYear + ps.PitMonth
	FROM dbo.PitShift ps
	INNER JOIN dbo.TelebetCompSet tcs
		ON tcs.CompNo = ps.CompNo
			AND tcs.CageCodeIn = ps.CageCodeIn
	WHERE ps.EndDT = '2099-12-31 00:00:00.0000000'

	SELECT TOP 1
		@sCustomerRid = tt.CustomerRID,
		@sAgentCodeIn = tt.AgentCodeIn,
		@sCurrCode = tt.CurrCode
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID
	--------------------------------------------------------------------------------------
	BEGIN TRY
		
		-- 檢查進來的最終離枱數, 只否與game hist的數目致
		IF NOT EXISTS (SELECT 1 FROM dbo.TelebetGameHistBal WHERE AdmissionID = @pAdmissionID AND CustCurTableBal = @pCustCurTableBal) 
		BEGIN
			SET @pErrCode = 7009;
			SET @pErrMsg = 'ERR_TABLECHECKOUT_NOT_EQUAL'
			RETURN;
		END
		ELSE IF EXISTS(SELECT 1 FROM dbo.TelebetTranCheckOut tco WHERE tco.AdmissionID = @pAdmissionID) BEGIN
			SET @pErrCode = 0;
			SET @pErrMsg = 'ERR_TRANSACTION_DONE_ALREADY'
			RETURN;
		END
		ELSE BEGIN		
			-- 如果有任何動作未完成, 鎖住ACCOUNT, 不能離場
			IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.AdmissionID = @pAdmissionID AND ttd.SysStatus = 'O') > 0
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'ERR_PREVIOUS_ACTION_IS_NOT_COMPLETE'
				RETURN;
			END
			-- 如果狀態不等於已確認出碼, 鎖住ACCOUNT, 不能離場
			IF (SELECT ttd.SysStage FROM dbo.TelebetTran ttd WHERE ttd.AdmissionID = @pAdmissionID) <> '303'
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'ERR_PREVIOUS_ACTION_IS_NOT_COMPLETE'
				RETURN;
			END
			--如果轉碼比例有小於負數, 不能離場
			IF (
				SELECT COUNT(1)
				FROM dbo.TelebetTranDtl ttd
				WHERE ttd.AdmissionID = @pAdmissionID
					AND (
						ttd.AmountC < 0
						OR ttd.AmountS < 0
						OR ttd.AmountCI < 0
						OR ttd.AmountI < 0
						OR ttd.AmountMI < 0
						)
				) > 0
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'ERR_WRONG_ROLLRATIO'
				RETURN;
			END

			--如果轉碼比例不正確, 不能離場
			IF (
				SELECT COUNT(1)
				FROM dbo.TelebetTranDtl ttd
				WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
					AND ttd.SysStatus = 'C'
					AND ttd.AdmissionID = @pAdmissionID
					AND ttd.Amount <> (ttd.AmountC + ttd.AmountS + ttd.AmountI + ttd.AmountCI + ttd.AmountMI)
				) > 0
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'ERR_WRONG_ROLLRATIO'
				RETURN;
			END
			
			
			--計算本次入場的 TelebetTranDailySnapshot & TelebetTranDailySettlement
			EXEC [spa].[RecalTelebetTranDailySummaryForExit] @pAdmissionID;

			IF (
					SELECT ISNULL(SUM(ttds.Rolling),0)
					FROM dbo.TelebetTranDailySettlement ttds
					WHERE ttds.AdmissionID = @pAdmissionID
					) <> (
					SELECT ISNULL(SUM(tghb.RollingAmt),0)
					FROM dbo.TelebetGameHistBal tghb
					WHERE tghb.AdmissionID = @pAdmissionID
					)
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = 'ERR_ROLLING_NOT_MATCH'
				RETURN;
			END

			----
			--IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn AND mae.wIsExtGrp = 'Y') > 0
			--BEGIN
			--	SET @sIsExtGrpAgent = 'Y'
			--END

			SELECT @sDefaultMTBCompNo = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_COMP';
			SELECT @sDefaultMTBZoneCD = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_ZONECD';

            IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
			END;

			BEGIN --加入數據到 TelebetTran & TelebetTranDtl
				DECLARE 
					@vXMLSetTelebetTran NVARCHAR(MAX) = '',
					@vTelebetTranDtlRid BIGINT;
					
				SET @vXMLSetTelebetTran = CONCAT(N'<DataSet>
					  <Record AdmissionID="', @pAdmissionID , '" ZoneCD="', @sDefaultMTBZoneCD,'" RefRID="', @pRefRID ,'" />
					</DataSet>');

				EXEC spa.SetProcessTelebetTran @pMainCompNo = @sDefaultMTBCompNo,                     -- int
											   @pActionType = 'PLAY_EXIT',                      -- varchar(20)
											   @pXML = @vXMLSetTelebetTran,                     -- xml
											   @pUpdBy = @sUpdBy,                            -- bigint
											   @pTestMode = 0,                                  -- int
											   @pNonceToken = '',                               -- varchar(64)
											   @pErrCode = @pErrCode OUTPUT,                    -- int
											   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
											   @pTelebetTranDtlRid = @vTelebetTranDtlRid OUTPUT -- bigint

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END
			END

			BEGIN --計算並更新 TelebetTranCheckOut
				;WITH cteTelebetTranDtl AS (
					SELECT
						ttd.AdmissionID, ttd.CompNo, ttd.CageCodeIn,
						WithdrawalCapital = SUM(ttd.WithdrawalCapital),
						WithdrawalWin = SUM(ttd.WithdrawalWin)
					FROM
						dbo.TelebetTranDtl ttd
					WHERE
						ttd.AdmissionID = @pAdmissionID
					AND
						ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')
					AND
						ttd.SysStatus = 'C'
					GROUP BY
						ttd.AdmissionID, ttd.CompNo, ttd.CageCodeIn
				), cteGameHist AS (
					SELECT
						tgh.CompNo, tgh.CageCodeIn, tgh.AdmissionID,
						FundInAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI','TFI') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
						WinLoss  = SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END),
						Tips = -1 * SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END)
					FROM
						dbo.TelebetGameHist tgh
					WHERE
						tgh.AdmissionID = @pAdmissionID
					AND
						tgh.RecStatus = 'A'
					GROUP BY
						tgh.CompNo, tgh.CageCodeIn, tgh.AdmissionID
				)

				INSERT INTO dbo.TelebetTranCheckOut (
					CompNo,
					CageCodeIn,
					AdmissionID,
					FundInAmt,
					WinLoss,
					WithdrawalCapital,
					WithdrawalWin,
					Tips
				)
				SELECT
					CompNo = ISNULL(tgh.CompNo, ttd.CompNo), CageCodeIn = ISNULL(tgh.CageCodeIn, ttd.CageCodeIn), 
					AdmissionID = ISNULL(tgh.AdmissionID, ttd.AdmissionID),
					FundInAmt = ISNULL(tgh.FundInAmt, 0), WinLoss = ISNULL(tgh.WinLoss, 0), 
					WithdrawalCapital = ISNULL(ttd.WithdrawalCapital, 0), WithdrawalWin = ISNULL(ttd.WithdrawalWin, 0), 
					Tips = ISNULL(tgh.Tips,0)
				FROM
					cteGameHist tgh
				FULL JOIN
					cteTelebetTranDtl ttd ON tgh.AdmissionID = ttd.AdmissionID AND tgh.CageCodeIn = ttd.CageCodeIn AND tgh.CompNo = ttd.CompNo
			END
						
			/**/
			BEGIN --如果是V1 玩法, 需要Update custwinlosstran, TelebetCreditTran
				--R#55509,OP#23496,V1玩法的客人離場的時候需要Update了現時的場館記錄的狀態為離場，並修改離場備註,參考sp: [spa].[SetTelebetChangeZone]
				IF EXISTS(SELECT 1 FROM dbo.TelebetTranDtl tt WHERE tt.AdmissionID = @pAdmissionID AND tt.TelbTranVer = 1)
				BEGIN
					-- If have BPlay RefNo Update BPlay Rolling, WinLoss
					DECLARE @sBPlayRefNo VARCHAR(30),
						@sBPlayTranDtlRid BIGINT,
						@sTotTableCheckOutAmt NUMERIC(18,4),
						@sTotRollingAmt NUMERIC(18,4)

					SELECT TOP 1 @sBPlayRefNo = ttpti.RefNo
					FROM dbo.TelebetTranPlayTypeInfo ttpti
					WHERE ttpti.AdmissionID = @pAdmissionID
						AND ttpti.PlayType = 'BPLAY'

					IF (@sBPlayRefNo IS NOT NULL)
					BEGIN
						SELECT TOP 1 @sBPlayTranDtlRid = ebptd.RowID 
						FROM RollsMary.dbo.eBPlayTran ebpt
						INNER JOIN RollsMary.dbo.eBPlayTranDtl ebptd
							ON ebptd.wBPlayTranRID = ebpt.RowID
						WHERE ebpt.wRefNo = @sBPlayRefNo
						ORDER BY ebptd.wSeqNo DESC 

						SELECT @sTotTableCheckOutAmt = SUM(FundInAmt + WinLoss - WithdrawalCapital - WithdrawalWin - Tips)
						FROM dbo.TelebetTranCheckOut ttco
						WHERE ttco.AdmissionID = @pAdmissionID
						GROUP BY ttco.AdmissionID 

						SELECT @sTotRollingAmt = SUM(ttds.Rolling)
						FROM dbo.TelebetTranDailySettlement ttds
						WHERE ttds.AdmissionID = @pAdmissionID
						GROUP BY ttds.AdmissionID 

						UPDATE ebptd
						SET ebptd.wTableCheckOutAmt = @sTotTableCheckOutAmt,
							ebptd.wRolling = ISNULL(@sTotRollingAmt, 0)
						FROM RollsMary.dbo.eBPlayTranDtl ebptd
						WHERE RowID = @sBPlayTranDtlRid
					END
				END
			END
			/*
			BEGIN --V2 Backend exchange
				-- Set Queue process run telebet exchange
				IF ((SELECT COUNT(1) FROM dbo.TelebetTran tt WHERE tt.TelbTranVer = 2 AND tt.AdmissionID = @pAdmissionID) > 0
				OR
					(SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.TelbTranVer = 1 AND ttd.AdmissionID = @pAdmissionID AND ttd.ActionType = 'TRANSFER_FUND_IN' AND ttd.SysStatus = 'C') > 0
					)
				BEGIN
					SET @sSpParam = '@pMainCompNo=' + CONVERT(varchar(10),@pMainCompNo) + 
									', @pAdmissionID=' + CONVERT(VARCHAR(20), @pAdmissionID) +
									', @pRefRid=' + CONVERT(VARCHAR(20), @pRefRID) +
									', @pNonceToken=''' + @pNonceToken + '''' +
									', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
									', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

					EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT

					INSERT INTO RollsMary.dbo.eQueProcs
					(
						RowID,
						wCompNo,
						wProcsType,
						wSpName,
						wSpParam,
						wStatus,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy,
						wResponse,
						wPriority
					)
					VALUES
					(   @sRowID,             -- RowID - bigint
						@pMainCompNo,             -- wCompNo - int
						'MTB_EASYBET_EXCHANGE',            -- wProcsType - varchar(50)
						'telb.MTB_ActionEasybetExchange',            -- wSpName - varchar(50)
						@sSpParam,           -- wSpParam - nvarchar(max)
						'O',            -- wStatus - varchar(1)
						SYSDATETIME(), -- wCrtDt - datetime2(7)
						@sUpdBy,             -- wCrtBy - bigint
						SYSDATETIME(), -- wUpdDt - datetime2(7)
						@sUpdBy,             -- wUpdBy - bigint
						N'',           -- wResponse - nvarchar(max)
						5              -- wPriority - int
						)
				END
			END 
			*/
			/*
			BEGIN --轉碼交收
				
				DECLARE @merge_cursor CURSOR

				SET @merge_cursor = CURSOR FAST_FORWARD FOR 
				SELECT ttds.CompNo, ttds.PitDate
				FROM dbo.TelebetTranDailySettlement ttds
				INNER JOIN @sPitShift sps
					ON sps.CompNo = ttds.CompNo
						AND sps.CageCodeIn = ttds.CageCodeIn
						AND sps.PitDate = ttds.PitDate
				WHERE ttds.AdmissionID = @pAdmissionID
				GROUP BY ttds.CompNo, ttds.PitDate

				OPEN @merge_cursor
				FETCH NEXT FROM @merge_cursor INTO @sCompNo, @sPitDate

				WHILE @@FETCH_STATUS = 0
				BEGIN
					-- Rolling Exchange
					SET @sSpParam = '@pMainCompNo=' + CONVERT(varchar(10), @sCompNo) + 
									', @pAdmissionID=' + CONVERT(VARCHAR(20), @pAdmissionID) +
									', @pPitDate=''' + CONVERT(VARCHAR(20), @sPitDate) + '''' +
									', @pRtnTable=''N''' +
									', @pNonceToken=''' + @pNonceToken + '''' +
									', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
									', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

					EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT

					INSERT INTO RollsMary.dbo.eQueProcs
					(
						RowID,
						wCompNo,
						wProcsType,
						wSpName,
						wSpParam,
						wStatus,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy,
						wResponse,
						wPriority
					)
					VALUES
					(   @sRowID,             -- RowID - bigint
						@sCompNo,             -- wCompNo - int
						'SCMV3_ROLLING',            -- wProcsType - varchar(50)
						'telb.SCMv3_ActionSetTelebetRolling',            -- wSpName - varchar(50)
						@sSpParam,           -- wSpParam - nvarchar(max)
						'O',            -- wStatus - varchar(1)
						SYSDATETIME(), -- wCrtDt - datetime2(7)
						@sUpdBy,             -- wCrtBy - bigint
						SYSDATETIME(), -- wUpdDt - datetime2(7)
						@sUpdBy,             -- wUpdBy - bigint
						N'',           -- wResponse - nvarchar(max)
						5              -- wPriority - int
						)
				
					FETCH NEXT FROM @merge_cursor INTO @sCompNo, @sPitDate
				END
				
				CLOSE @merge_cursor 
				DEALLOCATE @merge_cursor
				
			END

			BEGIN --TelebetTranSettle (BE)
				IF (
					SELECT COUNT(1) 
					FROM dbo.TelebetTran tt 
					INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti
						ON ttpti.AdmissionID = tt.AdmissionID
					WHERE tt.AdmissionID = @pAdmissionID 
						AND tt.Ratio > 0
				) > 0
				BEGIN 
					DECLARE @sTelebetSettle_cursor CURSOR
				
					SET @sTelebetSettle_cursor = CURSOR FAST_FORWARD FOR 
					SELECT sps.PitDate, sps.CompNo, sps.PitYearMth
					FROM @sPitShift sps
					GROUP BY sps.PitDate, sps.CompNo, sps.PitYearMth

					OPEN @sTelebetSettle_cursor
					FETCH NEXT FROM @sTelebetSettle_cursor INTO @sPitDate, @sCompNo, @sPitYearMth

					WHILE @@FETCH_STATUS = 0
					BEGIN
						EXEC [apiSet].[MTB_ActionTelebetTranSettle] @pCompNo = @sCompNo,                 -- int
																	@pAdmissionID = @pAdmissionID,            -- bigint
																	@pYearMth = @sPitYearMth,               -- varchar(6)
																	@pRecType = 'MTHCOMM_CHECKOUT',               -- varchar(30)
																	@pErrCode = @pErrCode OUTPUT, -- int
																	@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
						FETCH NEXT FROM @sTelebetSettle_cursor INTO @sPitDate, @sCompNo, @sPitYearMth
					END
				
					CLOSE @sTelebetSettle_cursor 
					DEALLOCATE @sTelebetSettle_cursor
				END
			END 
			
			*/

			BEGIN --Backend SMS
				-- V1 A數 交易
				--R#55392，OP#19874 ExchangeData加上Queue處理發SMS 2019-01-24
				--IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID WHERE tt.Ratio = 0 AND ttd.TelbTranVer = 1 AND ttd.AdmissionID = @pAdmissionID) > 0
				BEGIN
					
					DECLARE @sMainCageCodeIn VARCHAR(14),
							 @sMainCounter VARCHAR(2) = 1;--- 原值取自 LoginInfo.wCounterMain ，而 LoginInfo.wCounterMain = "1";

					SELECT TOP 1 @sMainCageCodeIn = wCageCodeIn FROM RollsMary.dbo.mCage where wCompNo = @pMainCompNo and wStatus = 'A'

					SET @sSpParam = '@pMainCompNo=' + CONVERT(varchar(10),@pMainCompNo) + 
									', @pMainCageCodeIn=''' + CONVERT(varchar(14),@sMainCageCodeIn) + '''' + 
									', @pMainCounter=''' + CONVERT(varchar(2),ISNULL(@sMainCounter,'''')) + '''' + 
									', @pAdmissionID=' + CONVERT(VARCHAR(20), @pAdmissionID) +
									', @pUpdBy=' + CONVERT(VARCHAR(20), @sUpdBy) +
									', @pAuthBy =' + CONVERT(VARCHAR(20), @sUpdBy) +
									', @pTryRun=''' + CONVERT(VARCHAR(20), 'N')  + '''' +
									', @pRefRid=' + CONVERT(VARCHAR(20), ISNULL(@pRefRID,0)) +
									', @pNonceToken=''' + ISNULL(@pNonceToken,'') + '''' +
									', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
									', @pErrMsg=@pErrMsg OUTPUT'	+--@pErrMsg same with [spa].[ExecuteQueProcs]
									', @pUUID=@pRtnGuid OUTPUT'

					EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT

					INSERT INTO RollsMary.dbo.eQueProcs
					(
						RowID,
						wCompNo,
						wProcsType,
						wSpName,
						wSpParam,
						wStatus,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy,
						wResponse,
						wPriority
					)
					VALUES
					(   @sRowID,             -- RowID - bigint
						@pMainCompNo,             -- wCompNo - int
						'MTB_TELEBET_EXCHANGE',            -- wProcsType - varchar(50)
						'telb.MTB_ActionTelebetExchange',            -- wSpName - varchar(50)
						@sSpParam,           -- wSpParam - nvarchar(max)
						'O',            -- wStatus - varchar(1)
						SYSDATETIME(), -- wCrtDt - datetime2(7)
						@sUpdBy,             -- wCrtBy - bigint
						SYSDATETIME(), -- wUpdDt - datetime2(7)
						@sUpdBy,             -- wUpdBy - bigint
						N'',           -- wResponse - nvarchar(max)
						5              -- wPriority - int
						)

				END --End  R#55392，OP#19874
		   
				--R#52774,OP#23490,[API] V1 客人離場SMS"離場(電投戶口)", 用QUEUE 發
				IF EXISTS(SELECT 1 FROM dbo.TelebetTranDtl ttd WHERE ttd.TelbTranVer = 1 AND ttd.AdmissionID = @pAdmissionID)
				BEGIN
					--SET @sSpParam = '@pAdmissionID=''' + CONVERT(VARCHAR(20), @pAdmissionID) + '''';

					--EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT

					--INSERT INTO RollsMary.dbo.eQueProcs
					--(
					--	RowID,
					--	wCompNo,
					--	wProcsType,
					--	wSpName,
					--	wSpParam,
					--	wStatus,
					--	wCrtDt,
					--	wCrtBy,
					--	wUpdDt,
					--	wUpdBy,
					--	wResponse,
					--	wPriority
					--)
					--VALUES
					--(   @sRowID,             -- RowID - bigint
					--	@pMainCompNo,             -- wCompNo - int
					--	'SCMV3_TELB_EXIT_SMS',            -- wProcsType - varchar(50)
					--	'',            -- wSpName - varchar(50)
					--	@sSpParam,           -- wSpParam - nvarchar(max)
					--	'O',            -- wStatus - varchar(1)
					--	@sUpdDt, -- wCrtDt - datetime2(7)
					--	@sUpdBy,             -- wCrtBy - bigint
					--	@sUpdDt, -- wUpdDt - datetime2(7)
					--	@sUpdBy,             -- wUpdBy - bigint
					--	N'',           -- wResponse - nvarchar(max)
					--	5              -- wPriority - int
					--	)

					--SMS
					DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
						@sXML_SMSQue XML;

					--DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14), @sVarUpdBy VARCHAR(14) = CAST(@pUpdBy AS VARCHAR(14))

					--SELECT @sRowID = twt.RowID,
					--	@sAgentCodeIn = twt.AgentCodeIn,
					--	@sCompNo = twt.CompNo,
					--	@sCageCodeIn = twt.CageCodeIn
					--FROM dbo.TelebetWalletTran twt
					--	WHERE twt.UUID = @pUUID
					--		AND twt.SysStatus = 'O'

					SET @sJsonSMSQueRequest
						= N'{"pSMSType":"MTB_TELB_EXIT","pRowID":' + CAST(@pAdmissionID AS VARCHAR(20)) + N',"pCageCName":null,"pCageEName":null,"pCompNo":97,"pCageCodeIn":null,"pUpdBy":null}';
			
					SET @sXML_SMSQue =
					(
						SELECT --TOP 1
							0								AS RowID,
							97								AS CompNo,
							'MTB_TELB_EXIT'					AS SMSType,
							@pAdmissionID					AS ReferRID,
							''								AS UUID,
							@sJsonSMSQueRequest				AS JsonRequest,
							''								AS JsonContent,
							'O'								AS RecStatus,
							GETDATE()						AS CrtDT,
							0							AS CrtBy,
							GETDATE()						AS UpdDT,
							0							AS UpdBy,
							''								AS Response,
							5								AS Priority,
							GETDATE()						AS ActionDT
						FOR XML RAW('Record'), ROOT('DataSet')
					);
			
					--EXEC spa.SetSMSQueProcs
					--	@pXML = @sXML_SMSQue,
					--	@pActionType = 'I',
					--	@pMainCompNo = 97,
					--	@pTestMode = 0,
					--	@pIsReturnRID = 'N',
					--	@pNonceToken = '',
					--	@pErrCode = @pErrCode OUTPUT,
					--	@pErrMsg = @pErrMsg OUTPUT;
					--IF @pErrCode > 0
					--BEGIN
					--	RAISERROR(@pErrMsg, 16, 1);
					--END;
					--end sms
				END

				--電投營運離場跟蹤SMS
				--IF EXISTS(SELECT 1 FROM dbo.TelebetTranPlayTypeInfo WHERE AdmissionID = @pAdmissionID AND PlayType = 'OPERATE' AND ISNULL(RefNo,'') <> '')
				--BEGIN
				--	EXEC apiSet.SCM_OpTeleBetMonitoringSMS @pActionType = 'PLAY_EXIT',       -- varchar(20)
				--										   @pAdmissionID = @pAdmissionID,       -- bigint
				--										   @pTableNo = @pTableNo,          -- varchar(20)
				--										   @pTelebetRequestRid = 0, -- bigint
				--										   @pSeatID = 0             -- int
				--END

				-- V1 電投離場 SMS
				--SELECT @sCompNo = CompNo, @vTelbTranVer = TelbTranVer FROM dbo.TelebetTran WHERE AdmissionID = @pAdmissionID;
				
				--SELECT TOP 1 @sBPlayRefNo = ttpti.RefNo
				--FROM dbo.TelebetTranPlayTypeInfo ttpti
				--WHERE ttpti.AdmissionID = @pAdmissionID
				--	AND ttpti.PlayType = 'BPLAY'
				
				--IF @vTelbTranVer = 1 BEGIN
				--	DECLARE @sXml XML;
				--	DECLARE @sJsonRequest NVARCHAR(4000);

				--	SET @sJsonRequest
				--		= CONCAT(N'{"pSMSType":"TELEBETEXIT","pAgentCodeIn":"', @sAgentCodeIn, '","pRowID":', @pAdmissionID, ',"pUUID":"","pRefNoBPlay":"', @sBPlayRefNo,'","pCageCName":null,"pCageEName":null,"pCompNo":', @sCompNo, ',"pCageCodeIn":"', @sCageCodeIn, '","pUpdBy":1000000000}');

				--	SET @sXml =
				--	(
				--		SELECT 0              AS RowID,
				--			   @sCompNo       AS CompNo,
				--			   'TELEBETEXIT'  AS SMSType,
				--			   @pAdmissionID  AS ReferRID,
				--			   ''             AS UUID,
				--			   @sJsonRequest  AS JsonRequest,
				--			   ''             AS JsonContent,
				--			   'O'            AS RecStatus,
				--			   dbo.fnUTC8Now() AS CrtDT,
				--			   1000000000     AS CrtBy,
				--			   dbo.fnUTC8Now() AS UpdDT,
				--			   1000000000     AS UpdBy,
				--			   ''             AS Response,
				--			   5              AS Priority,
				--			   dbo.fnUTC8Now() AS ActionDT
				--		FOR XML RAW('Record'), ROOT('DataSet')
				--	);

				--	EXEC spa.SetSMSQueProcs @pXML = @sXml,
				--							@pActionType = 'I',
				--							@pMainCompNo = 99,
				--							@pTestMode = 0,
				--							@pIsReturnRID = 'Y',
				--							@pNonceToken = '',
				--							@pErrCode = @pErrCode OUTPUT,
				--							@pErrMsg = @pErrMsg OUTPUT;

				--END
			END

			--離場之後要update這個入場編號所有轉碼卡的離場時間
			-- Temp Use
			--DECLARE @vTempCheckOutDT DATETIME2
			--SELECT @vTempCheckOutDT = tt.CheckOutDT FROM dbo.TelebetTran tt (nolock) WHERE tt.AdmissionID = @pAdmissionID;

			--UPDATE ert
			--SET ert.wOutDateTime = @vTempCheckOutDT
			--FROM RollsMary.dbo.eRollTran ert WITH (ROWLOCK)
			--WHERE ert.wTelbSessionID = @pAdmissionID;

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;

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
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW; 
	END CATCH
	--*/
END













GO
