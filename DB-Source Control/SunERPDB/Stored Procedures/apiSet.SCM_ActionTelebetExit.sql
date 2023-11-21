SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetExit]
/*
版面: API 離場  SP
2019-04-28 電投每日上落數PitTranRoll WinLoss改爲只算當日的(原本是算Total的), 從TelebetGameHist取當日的
2019-07-18 新SCM系統不会再發給SUNCITY了
2019-07-19 17:24 新SCM系統要用33的CompNo為default
2019-07-26 新SCM需要發給UE PEOPLE
2020-02-24 OP#29655,場面里電投客人如果有小費，在離檯備註要顯示小費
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
 EXEC [apiSet].[SCM_ActionTelebetExit] 10010013, 100, 3000, '123',34, 0, '', @vErrCode, @vErrMsg
 SELECT @vErrCode, @vErrMsg
 SELECT 1 FROM dbo.TelebetGameHistBal WHERE AdmissionID = 10010013 AND CustCurTableBal = 3000
 SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID WHERE tt.Ratio = 0 AND ttd.TelbTranVer = 1 AND ttd.AdmissionID = 10010013 AND ttd.ActionType = 'FUND_IN_REQUEST'
*/
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sBeginTranCount	INT = 0,
		@sPitDate			DATE = GETDATE(),
		@sPitYearMth		VARCHAR(6),
		@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
		@sRowID BIGINT = 0,
		@sSpParam NVARCHAR(300),
		@sUpdBy BIGINT = 1000000000,
		@sIsExtGrpAgent VARCHAR(1) = 'N',
		@sGameOpCustCnt INT,
		@sGameOpCustWinLossAmt NUMERIC(18, 4),
		@sGameOpAmt NUMERIC(18, 4)
	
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
		SET @pMainCompNo = 30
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

	SELECT @sGameOpCustCnt = COUNT(1) 
	FROM RollsMary.dbo.mCustomer mc
	WHERE mc.wAgentCodeIn = @sAgentCodeIn
		AND mc.RowID = @sCustomerRid
		AND mc.wGameOpUserId IS NOT NULL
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
			-- 如果存入成功,沒有放入公司抵押戶口,不能離場
			IF (
				SELECT COUNT(1)
				FROM dbo.TelebetTranDtl ttd
				LEFT JOIN dbo.TelebetTranDtlFundInRef ttdfir
					ON ttdfir.TelebetTranDtlRID = ttd.RowID
				WHERE ttd.TelbTranVer = 1
					AND ttd.ActionType = 'FUND_IN_REQUEST'
					AND ttd.SysStatus = 'C'
					AND ttdfir.RowID IS NULL
					AND ttd.AdmissionID = @pAdmissionID
			) > 0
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
			IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn AND mae.wIsExtGrp = 'Y') > 0
			BEGIN
				SET @sIsExtGrpAgent = 'Y'
			END

			-- Jay PRD: Change method to find pidtranrid
			/*
			DECLARE @vVerifyPitTranRID BIGINT
			SELECT TOP 1 @vVerifyPitTranRID = RowID FROM dbo.PitTran pt WHERE AdmissionID = @pAdmissionID AND pt.RecStatus = 'A'
			*/

            IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
			END;

			BEGIN --加入數據到 TelebetTran & TelebetTranDtl
				DECLARE 
					@vXMLSetTelebetTran NVARCHAR(MAX) = '',
					@vTelebetTranDtlRid BIGINT;

				--2019-07-19 17:24 新SCM系統要用33的CompNo為default
				--SET @vXMLSetTelebetTran = CONCAT(N'<DataSet>
				--	  <Record AdmissionID="', @pAdmissionID , '" ZoneCD="SOL11" RefRID="', @pRefRID ,'" />
				--	</DataSet>');

				SET @vXMLSetTelebetTran = CONCAT(N'<DataSet>
					  <Record AdmissionID="', @pAdmissionID , '" ZoneCD="SOL6" RefRID="', @pRefRID ,'" />
					</DataSet>');

				EXEC spa.SetProcessTelebetTran @pMainCompNo = @pMainCompNo,                     -- int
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

			--計算本次入場的 TelebetTranDailySnapshot & TelebetTranDailySettlement
			--EXEC [spa].[RecalTelebetTranDailySummaryForExit] @pAdmissionID;

			/*
			BEGIN --計算本次入場的 TelebetTranDailySnapshot & TelebetTranDailySettlement
				DECLARE @sSnapshot_cursor CURSOR
				
				SET @sSnapshot_cursor = CURSOR FAST_FORWARD FOR 
				SELECT sps.PitDate, sps.CompNo, sps.CageCodeIn
				FROM @sPitShift sps
				GROUP BY sps.PitDate, sps.CompNo, sps.CageCodeIn

				OPEN @sSnapshot_cursor
				FETCH NEXT FROM @sSnapshot_cursor INTO @sPitDate, @sCompNo, @sCageCodeIn

				WHILE @@FETCH_STATUS = 0
				BEGIN

					EXEC spa.RecalTelebetTranDailySettlement @sPitDate, @sCageCodeIn, @pAdmissionID, @sCompNo, @pTestMode, 'N', @pNonceToken, @pErrCode, @pErrMsg

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END

					EXEC spa.RecalTelebetTranDailySnapshot @sPitDate, @sCageCodeIn, @pAdmissionID, @sCompNo, @pTestMode, @pNonceToken, @pErrCode, @pErrMsg
					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END

					FETCH NEXT FROM @sSnapshot_cursor INTO @sPitDate, @sCompNo, @sCageCodeIn
				END
				
				CLOSE @sSnapshot_cursor 
				DEALLOCATE @sSnapshot_cursor

			END
			*/
			
			BEGIN --如果是V1 玩法, 需要Update custwinlosstran, TelebetCreditTran
				--R#55509,OP#23496,V1玩法的客人離場的時候需要Update了現時的場館記錄的狀態為離場，並修改離場備註,參考sp: [spa].[SetTelebetChangeZone]
				IF EXISTS(SELECT 1 FROM dbo.TelebetTranDtl tt WHERE tt.AdmissionID = @pAdmissionID AND tt.TelbTranVer = 1 AND tt.ActionType IN ('FUND_IN_REQUEST','TRANSFER_FUND_IN'))
				BEGIN
					DECLARE @sIsEnableSCMV3PitTran VARCHAR(1) = 'N', --SCMV3是否Call新的場面記錄PitTran
							@sIsEnableSCMV3CustWinLossTran VARCHAR(1) = 'Y', --SCMV3是否Call舊的場面記錄eCustWinLossTran
							@vIsExistLeaveRemark VARCHAR(1) = 'N',
							@vWinLoss NUMERIC(18,4) = 0,
							@vRolling NUMERIC(18,4) = 0,
							@vMaxSwitchZoneCount INT= 0

					DECLARE @sTelebetGameHistAmt TABLE(
						AdmissionID BIGINT,
						CapitalAmt NUMERIC(18,4) DEFAULT 0, 
						CapitalCAmt NUMERIC(18,4) DEFAULT 0,
						CapitalMAmt NUMERIC(18,4) DEFAULT 0, 
						CapitalWCAmt NUMERIC(18,4) DEFAULT 0,
						Tips NUMERIC(18,4) DEFAULT 0
					) 

					;WITH cteGameHistSum AS (
						SELECT
							tgh.AdmissionID,
							WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
							FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
							FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
							FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
							Tips = -1 * ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
						FROM dbo.TelebetGameHist tgh
						LEFT JOIN dbo.TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
						WHERE tgh.AdmissionID = @pAdmissionID AND 
							  tgh.RecStatus = 'A' AND
							  tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH', 'PT') 
						GROUP BY tgh.AdmissionID
					)
					INSERT INTO @sTelebetGameHistAmt
					(
					    AdmissionID,
					    CapitalAmt,
					    CapitalCAmt,
					    CapitalMAmt,
					    CapitalWCAmt,
						Tips
					)
					SELECT cghs.AdmissionID,
						   ISNULL(cghs.FundInCAmt, 0) + ISNULL(cghs.FundInMAmt, 0),
						   ISNULL(cghs.FundInCAmt, 0),
						   ISNULL(cghs.FundInMAmt, 0),
						   ISNULL(cghs.WinLossAmt, 0) - ISNULL(cghs.FundOutAmt, 0) - ISNULL(cghs.Tips,0), --其實電投是不會有MFO和TFO的
						   ISNULL(cghs.Tips,0)
					FROM cteGameHistSum cghs

					-------------------------------------------------------
					-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
					-------------------------------------------------------
					UPDATE
						stgha
					SET
						CapitalAmt = stgha.CapitalAmt + ISNULL(stgha.CapitalWCAmt, 0),
						CapitalCAmt = stgha.CapitalCAmt + (stgha.CapitalWCAmt - ROUND((stgha.CapitalMAmt / stgha.CapitalAmt) * stgha.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
						CapitalMAmt = stgha.CapitalMAmt + ROUND((stgha.CapitalMAmt / stgha.CapitalAmt) * stgha.CapitalWCAmt, 0),
						CapitalWCAmt = 0
					FROM @sTelebetGameHistAmt stgha
					WHERE stgha.CapitalWCAmt < 0;

					--獲取最大的SwitchZoneCount
					--因為每次轉場TelebetChangeZone都會記錄下，所以想拿最新一場的SwitchZoneCount，就直接用Count去計就可以了
					SELECT @vMaxSwitchZoneCount = COUNT(1)
					FROM dbo.TelebetChangeZone tcz
					WHERE tcz.AdmissionID = @pAdmissionID
					SELECT
						--2019-04-09 TelebetGameHist 轉碼數只計NNChipAmt 
					    @vRolling = ISNULL(SUM(-1 * tgh.NNChipAmt), 0)--,
						--@vWinLoss = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),0)
					FROM dbo.TelebetGameHist tgh
					WHERE tgh.AdmissionID = @pAdmissionID AND 
							tgh.SwitchZoneCount = @vMaxSwitchZoneCount AND
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('BH')  AND tgh.BetResult = 'L'


					SELECT @sIsEnableSCMV3CustWinLossTran = wValue  FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_CUSTWINLOSSTRAN';
					SELECT @sIsEnableSCMV3PitTran = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_PITTRAN';

					IF @sIsEnableSCMV3CustWinLossTran = 'Y'
					BEGIN
					
						-- 2019-04-28 電投每日上落數PitTranRoll WinLoss改爲只算當日的(原本是算Total的), 從TelebetGameHist取當日的
						--因爲PitTranRoll的@sPitDate會重新從PitTran取, 所以下面要再Copy一份
						SELECT	@vWinLoss = ISNULL(SUM(tgh.WinlossAmt),0)
						FROM dbo.TelebetGameHist tgh
						WHERE tgh.AdmissionID = @pAdmissionID AND 
								tgh.SwitchZoneCount = @vMaxSwitchZoneCount AND
								tgh.PitDate = @sPitDate AND 
								tgh.RecStatus = 'A' AND
								tgh.TranTypeCd IN ('BH') ;

						DECLARE @vCustWinlossTranXML NVARCHAR(MAX),
								@vCustWinlossRemarkXML  XML,
								@vCustWinlossLeaveRemark  NVARCHAR(MAX),
								@vCustWinlossTranRID BIGINT,
								@vLocation VARCHAR(50)

						SELECT @vCustWinlossTranRID = cwt.RowID, @vLocation = mc.wLocation
						FROM [RollsMary].[dbo].[eCustWinLossTran] cwt 
						INNER JOIN Rollsmary.dbo.eRollTran rt ON cwt.wRollTranNo = rt.wTranNo 
						INNER JOIN RollsMary.dbo.mCompany AS mc ON cwt.wCompNo = mc.wCompNo
						WHERE rt.wTelbSessionID = @pAdmissionID AND 
							  cwt.wStatus = 'O'

						IF ISNULL(@vCustWinlossTranRID,0) > 0
						BEGIN
							IF EXISTS(SELECT 1 
									  FROM RollsMary.dbo.eCustWinLossRemark cwr WITH(NOLOCK)
									  WHERE cwr.wCustWinLossTranRID = @vCustWinlossTranRID AND
											cwr.wRemarkType = 'LEAVE')
							BEGIN
								SET @vIsExistLeaveRemark = 'Y'
							END

							IF @vIsExistLeaveRemark <> 'Y'
							BEGIN
								--insert 離場備註
								SET @vCustWinlossRemarkXML = (
								SELECT ROW_NUMBER() OVER(ORDER BY td.wTempIndex) AS wSeqNo,* FROM (
								SELECT  RowID = 0, wCustWinLossTranRID = @vCustWinlossTranRID, wRemarkType = 'LEAVE', wAction = 'D', wAmt = stgha.CapitalCAmt / 10000.0, wAmtType = 'NIL', wTempIndex = 1, wUpdDt = @sUpdDt, wDate = @sPitDate, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' --C離場的時候變成NIL(空白) 
								FROM @sTelebetGameHistAmt stgha
								WHERE stgha.CapitalCAmt > 0   
								UNION ALL
								SELECT  RowID = 0, wCustWinLossTranRID = @vCustWinlossTranRID, wRemarkType = 'LEAVE', wAction = 'R', wAmt = stgha.CapitalMAmt / 10000.0, wAmtType = 'M', wTempIndex = 2, wUpdDt = @sUpdDt, wDate = @sPitDate, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
								FROM @sTelebetGameHistAmt stgha	
								WHERE stgha.CapitalMAmt > 0   
								UNION ALL
								SELECT  RowID = 0, wCustWinLossTranRID = @vCustWinlossTranRID, wRemarkType = 'LEAVE', wAction = 'D', wAmt = stgha.CapitalWCAmt / 10000.0, wAmtType = 'WC', wTempIndex = 3, wUpdDt = @sUpdDt, wDate = @sPitDate, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
								FROM @sTelebetGameHistAmt stgha	
								WHERE stgha.CapitalWCAmt > 0
								UNION ALL
								SELECT  RowID = 0, wCustWinLossTranRID = @vCustWinlossTranRID, wRemarkType = 'LEAVE', wAction = 'TIP', wAmt = stgha.Tips / 10000.0, wAmtType = 'NIL', wTempIndex = 4, wUpdDt = @sUpdDt, wDate = @sPitDate, wIsAddCapital = 'N', wInputType = 'SCM',RecordState = 'I' 
								FROM @sTelebetGameHistAmt stgha	
								WHERE stgha.Tips > 0 ) td FOR XML RAW ('Record'), ROOT ('DataSet'));

								EXEC [Rollsmary].[spa].[SetCustWinLossRemark] @pXML = @vCustWinlossRemarkXML, 
																@pMainCompNo = @pMainCompNo, 
																@pNonceToken = @pNonceToken, 
																@pErrCode = @pErrCode OUTPUT, -- int
																@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

								IF ISNULL(@pErrMsg,'') <> ''
								BEGIN
									RAISERROR(@pErrMsg, 11, 1);
								END

								SET @vCustWinlossLeaveRemark = STUFF((SELECT  '+' + CASE ISNULL(wAction,'') WHEN 'R' THEN N'贖'
																										WHEN 'D' THEN N'存'
																										WHEN 'T' THEN N'袋'
																										WHEN 'K' THEN N'取現'
																										WHEN 'TIP' THEN N'小費'
																										WHEN 'S' THEN N'轉' 
																										ELSE ISNULL(wAction,'') END +
																    CONVERT(NVARCHAR,CONVERT(FLOAT ,wAmt)) + 
																    CASE ISNULL(wAmtType,'') WHEN 'CMM' THEN N'公司MM' 
																							  WHEN 'OM' THEN N'舊M' 
																							  WHEN 'CA' THEN N'現' 
																							  WHEN 'CH' THEN N'泥' 
																							  WHEN 'WKC' THEN N'工作碼(卡C)'
																							  WHEN 'WKM' THEN N'工作碼(M)' 
																							  WHEN 'NIL' THEN N'(空白)' 
																							  ELSE ISNULL(wAmtType,'') END  
																	FROM [RollsMary].[dbo].[eCustWinLossRemark] 
																	WHERE wRemarkType = 'LEAVE' AND wCustWinLossTranRID = @vCustWinlossTranRID FOR XML PATH('')), 1, 1, '')
							END

							SET @vCustWinlossTranXML = (
									SELECT  cwt.RowID,cwt.wCompNo, cwt.wCageCodeIn, cwt.wRollTranNo, cwt.wDate, cwt.wCustName,
											cwt.wCapitalRemark, 
											wLeaveRemark = IIF(@vIsExistLeaveRemark = 'Y',cwt.wLeaveRemark,@vCustWinlossLeaveRemark),
											cwt.wCustRemark, cwt.wLikeRemark, cwt.wStartTime,wEndTime = @sUpdDt, wWinLoss = @vWinLoss, cwt.wTableCodeIn, cwt.wRealStartTime, wRealEndTime = @sUpdDt, 
											wStatus = 'C', cwt.wRemark, wUpdBy = @sUpdBy, wUpdDt = @sUpdDt, cwt.wCapitalAmt, cwt.wCustomerRid, 
											wRollingAmt = @vRolling, cwt.wBatchNo, cwt.wCurrCode, cwt.wFxRate, cwt.wOperateType, cwt.wPlayType, 
											cwt.wRouteUsrID,cwt.wRouteSessionID, cwt.wAgentType, cwt.wRelateCustWLTranRID, cwt.wIsShareGame, cwt.wIsGambleTableUp, 
											cwt.wGambleTableUpAmt, cwt.wPotentialSMS, cwt.wSeatType, cwt.wOccupiedTable, cwt.wGunterLogin, cwt.wGunterPassword, cwt.wSMSRemark, 
											cwt.wShowSMSRemark, cwt.wMDAgentType, cwt.wOpenSMSStatus, cwt.wGuid, cwt.wAgentCodeIn, cwt.wAgentStaffName, cwt.wAdmissionID
									FROM [RollsMary].[dbo].[eCustWinLossTran] cwt 
									WHERE   cwt.RowID = @vCustWinlossTranRID 
									FOR XML RAW ('Record'), ROOT ('DataSet')
								);

							EXEC RollsMary.spa.SetCustWinLossTran @pXML = @vCustWinlossTranXML,                 -- xml
																	@pActionType = 'U',            -- char(1)
																	@pMainCompNo = @pMainCompNo,             -- int
																	@pNonceToken = @pNonceToken,            -- varchar(64)
																	@pErrCode = @pErrCode OUTPUT, -- int
																	@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								RAISERROR(@pErrMsg, 11, 1);
							END
							
							--電投數據追蹤(開場/離場/加彩) SMS
							SET @sSpParam = '@pCustWinLossTranRID=''' + CONVERT(VARCHAR(20), @vCustWinlossTranRID) + ''''
								+ ', @pLocation=''' + @vLocation  + ''''
								+ ', @pIsAddCapital=''' + 'N'  + '''';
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
								'SCMV3_TELB_DATA_MONITORING_SMS',            -- wProcsType - varchar(50)
								'',            -- wSpName - varchar(50)
								@sSpParam,           -- wSpParam - nvarchar(max)
								'O',            -- wStatus - varchar(1)
								@sUpdDt, -- wCrtDt - datetime2(7)
								@sUpdBy,             -- wCrtBy - bigint
								@sUpdDt, -- wUpdDt - datetime2(7)
								@sUpdBy,             -- wUpdBy - bigint
								N'',           -- wResponse - nvarchar(max)
								5              -- wPriority - int
								)
						END
					END

					IF @sIsEnableSCMV3PitTran = 'Y'
					BEGIN
						DECLARE @vPitTranRID BIGINT,
								@vPitTranCapitalXML XML = N'<DataSet></DataSet>',
								@vPiCheckOutXML XML

						SELECT @vPitTranRID = pt.RowID
						FROM dbo.PitTran pt (NOLOCK)
						-- INNER JOIN Rollsmary.dbo.eRollTran rt (NOLOCK) ON pt.RollTranNo = rt.wTranNo 
						WHERE pt.AdmissionID = @pAdmissionID AND 
							  pt.RecStatus = 'A'

						SELECT @sPitDate = ps.PitDate --要用最新的日期
						FROM dbo.PitTran pt 
						INNER JOIN dbo.PitShift ps ON ps.CageCodeIn = pt.CageCodeIn AND ps.EndDT = dbo.fnShiftCurrEndDT()
						WHERE pt.RowID = @vPitTranRID
						AND pt.RecStatus <> 'D'

						-- 2019-04-28 電投每日上落數PitTranRoll WinLoss改爲只算當日的(原本是算Total的), 從TelebetGameHist取當日的
						--因爲PitTranRoll的@sPitDate會重新從PitTran取, 所以再Copy一份
						SELECT	@vWinLoss = ISNULL(SUM(tgh.WinlossAmt),0)
						FROM dbo.TelebetGameHist tgh
						WHERE tgh.AdmissionID = @pAdmissionID AND 
								tgh.SwitchZoneCount = @vMaxSwitchZoneCount AND
								tgh.PitDate = @sPitDate AND 
								tgh.RecStatus = 'A' AND
								tgh.TranTypeCd IN ('BH') ;

						
						IF @vPitTranRID > 0
						BEGIN
							IF NOT EXISTS(SELECT 1 FROM dbo.PitTranCapital ptc WHERE ptc.PitTranRID = @vPitTranRID AND ptc.RecType = 'LEAVE' AND ptc.RecStatus = 'A')
							BEGIN
								--insert 離場備註
								SET @vPitTranCapitalXML = (
									SELECT ROW_NUMBER() OVER(ORDER BY vspxc.TempIndex) AS SeqNo,* FROM (
										SELECT 0 AS RowID,
												@vPitTranRID AS PitTranRID,
												1 AS TempIndex,
												@sPitDate AS PitDate,
												'LEAVE' AS RecType,
												'D' AS LeaveAction,
												stgha.CapitalCAmt AS Amt,
												'NIL' AS AmtType, --C離場的時候變成NIL(空白) 
												'N' AS IsAddCapital,
												'A' AS RecStatus,
												'' AS UUID,
												@sUpdBy AS UpdBy,
												@sUpdDt  AS UpdDT,
												'' AS VoidUUID,
												0 AS VoidBy,
												NULL AS VoidDT,
												'I' AS RecordState
										FROM @sTelebetGameHistAmt stgha
										WHERE stgha.CapitalCAmt > 0   
										UNION ALL
										SELECT 0 AS RowID,
												@vPitTranRID AS PitTranRID,
												2 AS TempIndex,
												@sPitDate AS PitDate,
												'LEAVE' AS RecType,
												'R' AS LeaveAction,
												stgha.CapitalMAmt AS Amt,
												'M' AS AmtType,
												'N' AS IsAddCapital,
												'A' AS RecStatus,
												'' AS UUID,
												@sUpdBy AS UpdBy,
												@sUpdDt  AS UpdDT,
												'' AS VoidUUID,
												0 AS VoidBy,
												NULL AS VoidDT,
												'I' AS RecordState
										FROM @sTelebetGameHistAmt stgha
										WHERE stgha.CapitalMAmt > 0 
										UNION ALL
										SELECT 0 AS RowID,
												@vPitTranRID AS PitTranRID,
												3 AS TempIndex,
												@sPitDate AS PitDate,
												'LEAVE' AS RecType,
												'D' AS LeaveAction,
												stgha.CapitalWCAmt AS Amt,
												'WC' AS AmtType,
												'N' AS IsAddCapital,
												'A' AS RecStatus,
												'' AS UUID,
												@sUpdBy AS UpdBy,
												@sUpdDt  AS UpdDT,
												'' AS VoidUUID,
												0 AS VoidBy,
												NULL AS VoidDT,
												'I' AS RecordState
										FROM @sTelebetGameHistAmt stgha
										WHERE stgha.CapitalWCAmt > 0
										UNION ALL
										SELECT 0 AS RowID,
												@vPitTranRID AS PitTranRID,
												4 AS TempIndex,
												@sPitDate AS PitDate,
												'LEAVE' AS RecType,
												'TIP' AS LeaveAction,
												stgha.Tips AS Amt,
												'NIL' AS AmtType,
												'N' AS IsAddCapital,
												'A' AS RecStatus,
												'' AS UUID,
												@sUpdBy AS UpdBy,
												@sUpdDt  AS UpdDT,
												'' AS VoidUUID,
												0 AS VoidBy,
												NULL AS VoidDT,
												'I' AS RecordState
										FROM @sTelebetGameHistAmt stgha
										WHERE stgha.Tips > 0  
									) vspxc
									FOR XML RAW ('Record'), ROOT ('DataSet')
								);
							END

							--log住參數
							DECLARE @sPostData NVARCHAR(MAX) = N''

							SET @sPostData = N'pXMLCapital=' + CAST(@vPitTranCapitalXML AS NVARCHAR(MAX)) + N'&pPitTranRID=' + CAST(@vPitTranRID AS NVARCHAR(30)) + N'&pRolling=' + CAST(@vRolling AS NVARCHAR(30)) + N'&pWinLoss=' + CAST(@vWinLoss AS NVARCHAR(30))

							EXEC spa.WriteApiLog @pCompNo = @pMainCompNo,                       -- int
							                     @pApiName = 'SCM_ActionTelebetExit_Log',                     -- varchar(50)
							                     @pQueryStr = N'SetPitTranCapital_ByReferID',                   -- nvarchar(max)
							                     @pPostData = @sPostData,                   -- nvarchar(max)
							                     @pTranType = '',                    -- varchar(1)
							                     @pSrc = '',                         -- varchar(10)
							                     @pResponse = N'',                   -- nvarchar(max)
							                     @pFailCnt = 0,                      -- int
							                     @pReferRID = @vPitTranRID,                     -- bigint
							                     @pStatus = 'C',                      -- varchar(1)
							                     @pActionDt = @sUpdDt, -- datetime2(7)
							                     @pType = '',                        -- varchar(10)
							                     @pRtnCode = @pErrCode OUTPUT,       -- int
							                     @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
							
							
							--update 離場備註,轉碼數,輸贏數
							EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = @vPitTranCapitalXML,          -- xml
							                                     @pInputType = 'SCM',             -- varchar(10)
							                                     @pMacAddress = '',            -- varchar(100)
																 @pPitTranRID = @vPitTranRID,  -- 
							                                     @pRolling = @vRolling,             -- numeric(18, 4)
							                                     @pWinLoss = @vWinLoss,             -- numeric(18, 4)
																 @pRollPitDate = @sPitDate, -- 以防個客輸哂錢, PitTranRoll的PitDate沒時間問題，要單獨入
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
								SELECT @vPitTranRID AS PitTranRID,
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
						END
					END

					-- Update TelebetCreditTran, TelebetCreditBal
					DECLARE @sCustBalCnt INT, @sCustWinLossBal NUMERIC(18, 4),@sWinLossAmt NUMERIC(18, 4)
					DECLARE @sCurDateTime datetime2(7)
					SET @sCurDateTime = GETDATE();

					SELECT @sWinLossAmt = ISNULL(SUM(ttco.WinLoss), 0) 
					FROM dbo.TelebetTranCheckOut ttco
					WHERE ttco.AdmissionID = @pAdmissionID

					SELECT @sCustBalCnt = count(*), @sCustWinLossBal = SUM(tcb.Amount) 
					FROM dbo.TelebetCreditBal tcb
					WHERE tcb.CreditType = 'WIN_LOSS'
						AND tcb.CustomerRid = @sCustomerRid
						AND tcb.CurrCode = @sCurrCode
				
					EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT

					INSERT INTO dbo.TelebetCreditTran
					(
						RowID,
						CreditType,
						ActionType,
						CrtTimestamp,
						AgentCodeIn,
						CustomerRID,
						AdmissionID,
						CurrCode,
						Amount,
						AmountBal,
						CompanyCode,
						TranRID,
						Remark,
						UpdDT
					)
					VALUES
					(   @sRowID,             -- RowID - bigint
						'WIN_LOSS',            -- CreditType - varchar(20)
						'PLAY_EXIT',            -- ActionType - varchar(20)
						@sCurDateTime, -- CrtTimestamp - datetime2(7)
						@sAgentCodeIn,            -- AgentCodeIn - varchar(14)
						@sCustomerRid,             -- CustomerRID - bigint
						@pAdmissionID,             -- AdmissionID - bigint
						@sCurrCode,            -- CurrCode - varchar(3)
						@sWinLossAmt,          -- Amount - numeric(18, 4)
						isnull(@sCustWinLossBal, 0) + @sWinLossAmt,          -- AmountBal - numeric(18, 4)
						'',            -- CompanyCode - varchar(20)
						@sRowID,             -- TranRID - bigint
						N'',           -- Remark - nvarchar(300)
						@sCurDateTime  -- UpdDT - datetime2(7)
						)

					IF (@sCustBalCnt = 0)
					BEGIN
						INSERT INTO dbo.TelebetCreditBal
						(
							CreditType,
							AgentCodeIn,
							CustomerRID,
							CurrCode,
							Amount,
							UpdDT
						)
						VALUES
						(   'WIN_LOSS',           -- CreditType - varchar(20)
							@sAgentCodeIn,           -- AgentCodeIn - varchar(14)
							@sCustomerRid,            -- CustomerRID - bigint
							@sCurrCode,           -- CurrCode - varchar(3)
							@sWinLossAmt,         -- Amount - numeric(18, 4)
							@sCurDateTime -- UpdDT - datetime2(7)
							)
					END 
					ELSE IF (@sCustBalCnt = 1)
					BEGIN
						UPDATE tcb 
						SET tcb.Amount = tcb.Amount + @sWinLossAmt,
							tcb.UpdDT = @sCurDateTime
						FROM dbo.TelebetCreditBal tcb
						WHERE tcb.CreditType = 'WIN_LOSS'
							AND tcb.CustomerRID = @sCustomerRid
							AND tcb.CurrCode = @sCurrCode
					END

					IF (@sGameOpCustCnt = 1)
					BEGIN
						UPDATE tcb 
						SET @sGameOpCustWinLossAmt = tcb.Amount,
							tcb.Amount = 0,
							tcb.UpdDT = @sCurDateTime
						FROM dbo.TelebetCreditBal tcb
						WHERE tcb.CreditType = 'WIN_LOSS'
							AND tcb.CustomerRID = @sCustomerRid
							AND tcb.AgentCodeIn = @sAgentCodeIn
							AND tcb.CurrCode = @sCurrCode
							
						EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT
						INSERT INTO dbo.TelebetCreditTran
						(
							RowID,
							CreditType,
							ActionType,
							CrtTimestamp,
							AgentCodeIn,
							CustomerRID,
							AdmissionID,
							CurrCode,
							Amount,
							AmountBal,
							CompanyCode,
							TranRID,
							Remark,
							UpdDT
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
							'WIN_LOSS',            -- CreditType - varchar(20)
							'SETTLE',            -- ActionType - varchar(20)
							@sCurDateTime, -- CrtTimestamp - datetime2(7)
							@sAgentCodeIn,            -- AgentCodeIn - varchar(14)
							@sCustomerRid,             -- CustomerRID - bigint
							@pAdmissionID,             -- AdmissionID - bigint
							@sCurrCode,            -- CurrCode - varchar(3)
							ISNULL(@sGameOpCustWinLossAmt, 0) * - 1,          -- Amount - numeric(18, 4)
							0,          -- AmountBal - numeric(18, 4)
							'',            -- CompanyCode - varchar(20)
							@sRowID,             -- TranRID - bigint
							N'',           -- Remark - nvarchar(300)
							@sCurDateTime  -- UpdDT - datetime2(7)
							)

						-- Settle GAME_OPERATOR Balance (本金)
						UPDATE tcb 
						SET @sGameOpAmt = tcb.Amount,
							tcb.Amount = 0,
							tcb.UpdDT = @sCurDateTime
						FROM dbo.TelebetCreditBal tcb
						WHERE tcb.CreditType = 'GAME_OPERATOR'
							AND tcb.CustomerRID = @sCustomerRid
							AND tcb.AgentCodeIn = @sAgentCodeIn
							AND tcb.CurrCode = @sCurrCode
							
						EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT
						INSERT INTO dbo.TelebetCreditTran
						(
							RowID,
							CreditType,
							ActionType,
							CrtTimestamp,
							AgentCodeIn,
							CustomerRID,
							AdmissionID,
							CurrCode,
							Amount,
							AmountBal,
							CompanyCode,
							TranRID,
							Remark,
							UpdDT
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
							'GAME_OPERATOR',            -- CreditType - varchar(20)
							'SETTLE',            -- ActionType - varchar(20)
							@sCurDateTime, -- CrtTimestamp - datetime2(7)
							@sAgentCodeIn,            -- AgentCodeIn - varchar(14)
							@sCustomerRid,             -- CustomerRID - bigint
							@pAdmissionID,             -- AdmissionID - bigint
							@sCurrCode,            -- CurrCode - varchar(3)
							ISNULL(@sGameOpAmt, 0) * - 1,          -- Amount - numeric(18, 4)
							0,          -- AmountBal - numeric(18, 4)
							'',            -- CompanyCode - varchar(20)
							@sRowID,             -- TranRID - bigint
							N'',           -- Remark - nvarchar(300)
							@sCurDateTime  -- UpdDT - datetime2(7)
							)
					END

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
						'SCMV3_EASYBET_EXCHANGE',            -- wProcsType - varchar(50)
						'telb.SCMv3_ActionEasybetExchange',            -- wSpName - varchar(50)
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
			--/*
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
			--*/
			BEGIN --團M Checkout update 轉碼卡
				IF (@sIsExtGrpAgent = 'Y')
				BEGIN
					UPDATE ert
					SET ert.wWinLoss = ttco.WinLoss
					--SELECT * 
					FROM dbo.TelebetTranCheckOut ttco
					LEFT JOIN Rollsmary.dbo.eRollTran ert
						ON ttco.AdmissionID = ert.wTelbSessionID
							AND ttco.CompNo = ert.wCompNo
							AND ttco.CageCodeIn = ert.wCageCodeIn
					WHERE ttco.AdmissionID = @pAdmissionID
				END
			END

			BEGIN --TelebetTranSettle (BE)
				IF ((SELECT COUNT(1) FROM dbo.TelebetTran tt WHERE tt.TelbTranVer = 2 AND tt.AdmissionID = @pAdmissionID AND tt.Ratio > 0) > 0
				OR
					(SELECT COUNT(1) 
					 FROM dbo.TelebetTranDtl ttd INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID 
					 WHERE ttd.TelbTranVer = 1 
						AND ttd.AdmissionID = @pAdmissionID 
						AND ttd.ActionType = 'TRANSFER_FUND_IN'
						AND ttd.SysStatus = 'C'
						AND tt.Ratio > 0
					) > 0
					)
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
						EXEC [apiSet].[SCM_ActionTelebetTranSettle] @pCompNo = @sCompNo,                 -- int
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
			
			BEGIN --Backend SMS
				-- V1 A數 交易
				--R#55392，OP#19874 ExchangeData加上Queue處理發SMS 2019-01-24
				IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID WHERE tt.Ratio = 0 AND ttd.TelbTranVer = 1 AND ttd.AdmissionID = @pAdmissionID AND ttd.ActionType = 'FUND_IN_REQUEST') > 0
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
						'SCMV3_TELEBET_EXCHANGE',            -- wProcsType - varchar(50)
						'telb.SCMv3_ActionTelebetExchange',            -- wSpName - varchar(50)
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
					SET @sSpParam = '@pAdmissionID=''' + CONVERT(VARCHAR(20), @pAdmissionID) + '''';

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
						'SCMV3_TELB_EXIT_SMS',            -- wProcsType - varchar(50)
						'',            -- wSpName - varchar(50)
						@sSpParam,           -- wSpParam - nvarchar(max)
						'O',            -- wStatus - varchar(1)
						@sUpdDt, -- wCrtDt - datetime2(7)
						@sUpdBy,             -- wCrtBy - bigint
						@sUpdDt, -- wUpdDt - datetime2(7)
						@sUpdBy,             -- wUpdBy - bigint
						N'',           -- wResponse - nvarchar(max)
						5              -- wPriority - int
						)
				END

				--電投營運離場跟蹤SMS
				IF EXISTS(SELECT 1 FROM dbo.TelebetTranPlayTypeInfo WHERE AdmissionID = @pAdmissionID AND PlayType = 'OPERATE' AND ISNULL(RefNo,'') <> '')
				BEGIN
					EXEC apiSet.SCM_OpTeleBetMonitoringSMS @pActionType = 'PLAY_EXIT',       -- varchar(20)
														   @pAdmissionID = @pAdmissionID,       -- bigint
														   @pTableNo = @pTableNo,          -- varchar(20)
														   @pTelebetRequestRid = 0, -- bigint
														   @pSeatID = 0             -- int
				END

				-- V1 電投離場 SMS
				SELECT @sCompNo = CompNo, @vTelbTranVer = TelbTranVer FROM dbo.TelebetTran WHERE AdmissionID = @pAdmissionID;
				
				SELECT TOP 1 @sBPlayRefNo = ttpti.RefNo
				FROM dbo.TelebetTranPlayTypeInfo ttpti
				WHERE ttpti.AdmissionID = @pAdmissionID
					AND ttpti.PlayType = 'BPLAY'
				
				IF @vTelbTranVer = 1 BEGIN
					DECLARE @sXml XML;
					DECLARE @sJsonRequest NVARCHAR(4000);

					SET @sJsonRequest
						= CONCAT(N'{"pSMSType":"TELEBETEXIT","pAgentCodeIn":"', @sAgentCodeIn, '","pRowID":', @pAdmissionID, ',"pUUID":"","pRefNoBPlay":"', @sBPlayRefNo,'","pCageCName":null,"pCageEName":null,"pCompNo":', @sCompNo, ',"pCageCodeIn":"', @sCageCodeIn, '","pUpdBy":1000000000}');

					SET @sXml =
					(
						SELECT 0              AS RowID,
							   @sCompNo       AS CompNo,
							   'TELEBETEXIT'  AS SMSType,
							   @pAdmissionID  AS ReferRID,
							   ''             AS UUID,
							   @sJsonRequest  AS JsonRequest,
							   ''             AS JsonContent,
							   'O'            AS RecStatus,
							   dbo.fnUTC8Now() AS CrtDT,
							   1000000000     AS CrtBy,
							   dbo.fnUTC8Now() AS UpdDT,
							   1000000000     AS UpdBy,
							   ''             AS Response,
							   5              AS Priority,
							   dbo.fnUTC8Now() AS ActionDT
						FOR XML RAW('Record'), ROOT('DataSet')
					);

					EXEC spa.SetSMSQueProcs @pXML = @sXml,
											@pActionType = 'I',
											@pMainCompNo = 99,
											@pTestMode = 0,
											@pIsReturnRID = 'Y',
											@pNonceToken = '',
											@pErrCode = @pErrCode OUTPUT,
											@pErrMsg = @pErrMsg OUTPUT;

				END
			END

			--離場之後要update這個入場編號所有轉碼卡的離場時間
			-- Temp Use
			DECLARE @vTempCheckOutDT DATETIME2
			SELECT @vTempCheckOutDT = tt.CheckOutDT FROM dbo.TelebetTran tt (nolock) WHERE tt.AdmissionID = @pAdmissionID;

			UPDATE ert
			SET ert.wOutDateTime = @vTempCheckOutDT
			FROM RollsMary.dbo.eRollTran ert WITH (ROWLOCK)
			WHERE ert.wTelbSessionID = @pAdmissionID;

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;

			-- Jay PRD: Change method to find pidtranrid
			/*
			IF @vVerifyPitTranRID <> @vPitTranRID BEGIN
				DECLARE @vMailBody NVARCHAR(MAX) = '';
				SET @vMailBody = CONCAT('AdmissionID:', @pAdmissionID, ', @vVerifyPitTranRID: ', @vVerifyPitTranRID, ', @vPitTranRID: ', @vPitTranRID);
				EXEC msdb.dbo.sp_send_dbmail
				@recipients = 'jay@alliance.hk',
				@subject = 'Action_TelebetExit PitTranRID',
				@body = @vMailBody,
				@body_format = 'Text';
			END
			*/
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
END


GO
