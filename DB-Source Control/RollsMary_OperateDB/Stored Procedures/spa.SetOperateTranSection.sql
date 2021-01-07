SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranSection](
/*
  版面: 營運記錄Dtl->修改佔成
*/
	@pCompNo  INT,
	@pOperateTranDtlRID BIGINT,--OperateTranDtl->RowID
	@pXMLOperateTranCompLst AS XML,--新佔成List
	@pCurrentSectionNo  INT,--當前局數，用于Check是否重複提交
	@pCurrentSectionRolling NUMERIC(18,4),--轉碼數(當前局)
	@pCurrentSectionWinLoss  NUMERIC(18,4),---上下數(當前局)
	@pCurrentSectionRemark NVARCHAR(1000), ---原備註
	@pNextCapitalTemp  NUMERIC(18,4), --要求加彩
	@pNextCapitalTempRemark NVARCHAR(100),  ---加彩備註
	@pNextOnTableCapitalAmt  NUMERIC(18,4),-- 出碼本金
	@pNextRemark NVARCHAR(1000), --新佔成備註
	@pIntroduceRemark NVARCHAR(1000), --來貨人備註
	@pGunterPassword VARCHAR(30),-- 槍手密碼，每局可改
	@pOpenAmountStr NVARCHAR(1000), --開工金額 R#31279 2017-05-08
	@pDefaultMainCompNo INT,
	@pSettleShift CHAR(1), --這個字段是臨時結算需要,从這個sp取得RollsMary->OP_GetValue_EOperateSettleProcess，可參考OperateDbInfo.cs->ActionOperate
	@pUpdBy BIGINT,	
	@pLastSectionNo INT OUTPUT,  --這個字段是返回給發SMS的時候用
	@pRefNo VARCHAR(20) OUTPUT, --為了同步數據到RollsMary 
	@pRtnCode INT OUTPUT,
	@pErrMessage  NVARCHAR(2000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount	INT = 0,
		@sDocHandleCompLst	INT,
		@sOperateTranRID	BIGINT,
		@sDbCurrentSecionNo	INT,
		@sDbStatusOperate	VARCHAR(5),--當前營運狀態    7:要求修改佔成,
		@sDbStatusPlace		VARCHAR(5),--當前場面狀態  1:未確認,2:已確認,3:不批準  
		@sNewSectionNo		INT,
		@sCurDateTime		DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
		@sXMLStr			NVARCHAR(MAX), --For Update Record
		@sNewSectionNoCompCapital    NUMERIC(18,4); --修改佔成之後重新算wCompCapital 

	SET @sBeginTranCount = @@trancount;
	SELECT @pRtnCode = 0 , @pErrMessage = '';

	EXEC sp_xml_preparedocument @sDocHandleCompLst OUTPUT, @pXMLOperateTranCompLst;

	--eOperateTranComp
	SELECT
	        *
	   INTO
	    	#sOperateTranComp
	    FROM OPENXML (@sDocHandleCompLst, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wOperateTranRID bigint,wOperateCompRID bigint,wRatio numeric(18, 4),wUpdBy bigint,
	                    wUpdDt datetime2(7),wCommRate numeric(18, 4),wFromApp bit,wAgentCodeInBid varchar(14),wLock char(1),
	                    wOperateTranDtlRID bigint,wSectionNo int
	    );

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		SELECT @sDbStatusOperate = wStatusOperate, @sDbStatusPlace = wStatusPlace, @sDbCurrentSecionNo =  wLastSectionNo
			FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;
        --
		IF @sDbStatusOperate NOT IN('2','5','7') --修改為修改佔成不用確認就可以填
		BEGIN
			SET @pRtnCode  = '201'
			SET @pErrMessage = N'營運狀態不是開場或加彩，不能保存';
			RAISERROR(@pErrMessage,16,1);
		END
		--IF @sDbStatusOperate <> 7 --7:要求修改佔成  ---12 :修改佔成後,需要確認
		--BEGIN
		--	SET @pRtnCode  = '201'
		--	SET @pErrMessage = N'營運狀態不是要求修改佔成，不能保存';
		--	RAISERROR(@pErrMessage,16,1);
		--END
		ELSE IF @sDbStatusPlace <> 2  --2:已確認
		BEGIN
			SET @pRtnCode = '202';
			SET @pErrMessage = N'場面狀態未確認，不能修改';
			RAISERROR(@pErrMessage, 16,1);
		END
		ELSE IF @sDbCurrentSecionNo <> @pCurrentSectionNo
		BEGIN
			SET @pRtnCode = '203';
			SET @pErrMessage = N'局數已經被更新，請檢查有沒重複提交，或有他人已經修改';
			RAISERROR(@pErrMessage, 16,1);

		END
	

		--局數加1
		SET @sNewSectionNo = @sDbCurrentSecionNo + 1 ;



			IF 0 = (SELECT COUNT(1) FROM #sOperateTranComp)
			BEGIN
				SET @pRtnCode = '202';
				SET @pErrMessage = N'沒有公司佔成記錄';
				RAISERROR(@pErrMessage,16,1);
			END

			SELECT @sOperateTranRID = wOperateTranRID FROM [dbo].[eOperateTranDtl]  WHERE RowID = @pOperateTranDtlRID;

			--更新eOperateTranDtlSection
			UPDATE [dbo].[eOperateTranDtlSection]
				SET wRolling = @pCurrentSectionRolling,
					wWinLoss = @pCurrentSectionWinLoss,	
					--wCapital = wCapital + ISNULL(@pCurrentSectionWinLoss,0), --2017-04-13 eOperateTranDtlSection表中的本金改为用来货人本金
				    wRemark = @pCurrentSectionRemark, --原備註
					wUpdBy = @pUpdBy,
					wUpdDt = @sCurDateTime
				 WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @pCurrentSectionNo;
			
		
		   --eOperateTranDtlCapital 上下數
		   DECLARE @sOperateTranDtlCapitalRowID BIGINT,
					@sStep int,
					@sLastStepCurCapital numeric(18,4);

		   SELECT @sOperateTranDtlCapitalRowID = otdc.RowID,@sStep = wStep
				FROM [dbo].[eOperateTranDtlCapital]  otdc
					INNER JOIN [dbo].[eOperateTranDtl] AS otd ON otdc.wOperateTranDtlRID = otd.RowID AND otdc.wSectionNo = otd.wLastSectionNo
				WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND otdc.wType = 'WINLOSS';

		   --有記錄則更新
		   IF ISNULL(@sOperateTranDtlCapitalRowID,0) = 0
		   BEGIN
			   SELECT @sXMLStr = (SELECT wOperateTranRID, dtl.RowID AS wOperateTranDtlRID,wSeqNo,@pCurrentSectionNo AS wSectionNo,
						wCompNo, @sCurDateTime AS wCurDateTime, 'WINLOSS' AS wType, @pCurrentSectionWinLoss AS wOpAmount,@pCurrentSectionRemark AS wRemark, @pUpdBy AS wUpdBy, @sCurDateTime AS wUpdDt
					FROM [dbo].[eOperateTranDtl] AS dtl 
					WHERE RowID = @pOperateTranDtlRID
				 FOR XML RAW('Record'),ROOT('DataSet'));

				 EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'I', @pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
				 IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
				 BEGIN
					 RAISERROR(@pErrMessage,16,1);
				 END
			 END
			 ELSE
			 BEGIN
				 --更新
				 --@sCurCapital
				 SELECT @sLastStepCurCapital = otdc.wCurCapital
				  FROM [dbo].[eOperateTranDtlCapital]  otdc
					INNER JOIN [dbo].[eOperateTranDtl] AS otd ON otdc.wOperateTranDtlRID = otd.RowID AND otdc.wSectionNo = otd.wLastSectionNo
				WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID  AND otdc.wStep = (@sStep - 1);
					
				 SELECT @sXMLStr = (SELECT otdc.RowID, otdc.wOperateTranRID, otdc.wOperateTranDtlRID,otdc.wSeqNo,
						otdc.wSectionNo,otdc.wStep,otdc.wCompNo,otdc.wCurDateTime,otdc.wIsFromRollex,otdc.wType,
						@pCurrentSectionWinLoss AS wOpAmount,(@sLastStepCurCapital + @pCurrentSectionWinLoss) wCurCapital,@pCurrentSectionRemark AS wRemark, @pUpdBy AS wUpdBy, @sCurDateTime AS wUpdDt
					FROM [dbo].[eOperateTranDtlCapital]  otdc
					INNER JOIN [dbo].[eOperateTranDtl] AS otd ON otdc.wOperateTranDtlRID = otd.RowID AND otdc.wSectionNo = otd.wLastSectionNo
					WHERE otdc.RowID = @sOperateTranDtlCapitalRowID
				 FOR XML RAW('Record'),ROOT('DataSet'));

				 EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'U', @pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
				 IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
				 BEGIN
					 RAISERROR(@pErrMessage,16,1);
				 END

			 END

			--更新當前局Rolling, WinLoss
			SELECT @sXMLStr = (SELECT RowID, wOperateTranRID, wSeqNo, wCompNo, wCageCodeIn, 
					wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
					wGameSite, wGameSiteTax, wAgentCodeIn, wIntroducer, wRollTranNo, 
					wMutiplyPercentage, wCommType, wCommRate, wTableName, wPlayType, 
					wRemark, wStatusPlace, wStatusOperate, wStatusSMS, wCapital, wCapitalTemp, 
					wCapitalTempSMS, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustAmount, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv, wAmount, wCapitalToCompFxRate, 
					wCapitalToCompFxRateDiv, wCustToCompFxRate, wCustToCompFxRateDiv, 
					@pCurrentSectionRolling AS wLastSectionRolling, --轉碼
					@pCurrentSectionWinLoss AS wLastSectionWinLoss, --上下數
					wSendAgentSMS, wOpenBalance, wStartBy, wEndBy, wUpdBy, wUpdDt, 
					wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, 
					wCapitalTempRemark, wMainDailySeqNo, wOnTableCapitalAmt, wCustBetRemark, wCapitalTempSMSStr, 
					wInDateTime, wOutDateTime, wAuthBy, wSettleCurrCode, wLastSectionNo 
					FROM [dbo].[eOperateTranDtl]
					WHERE RowID = @pOperateTranDtlRID
				FOR XML RAW('Record'),ROOT('DataSet'));

			--新增記錄到 eOperateTranSettleDtl， 以記錄當前的Rolling, WinLoss
			SELECT @sXMLStr = (SELECT 0 AS RowID,0 AS  wOperateTranSettleRID, otd.wOperateTranRID, wOperateTranDtlRID,@sCurDateTime AS wCurDateTime, 
					wSectionNo, wOperateCompRID, otd.wCommRate, wRatio, otd.wMutiplyPercentage, @pCurrentSectionRolling AS wRolling, @pCurrentSectionWinLoss AS wWinLoss, 
					wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr,0 AS wCapitalCommission,0 AS wCommissionHKD,
					0 AS wRealWinLossHKD, @pUpdBy AS wUpdBy, @sUpdDt AS wUpdDt, NULL AS wSettleDateTime, @pCurrentSectionRemark AS wRemark
					FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
						 [dbo].[eOperateTranDtl] AS otd  ON otc.wOperateTranDtlRID = otd.RowID AND otc.wSectionNo = otd.wLastSectionNo 
					WHERE  otc.wOperateTranDtlRID = @pOperateTranDtlRID AND otc.wSectionNo = @sDbCurrentSecionNo
				FOR XML RAW('Record'),ROOT('DataSet'));
			EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr, 'I', @pCompNo, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT
        
		
			--EXEC [spa].
			--要改為xml
			UPDATE  [dbo].[eOperateTranDtl] 
				SET wLastRolling = ISNULL(@pCurrentSectionRolling,0), wLastWinLoss =  ISNULL(@pCurrentSectionWinLoss,0)
				WHERE RowID = @pOperateTranDtlRID;

			--update eOperateTranDtlCapital和 eOperateTranSettleDtl中的wRemark
			UPDATE [dbo].[eOperateTranDtlCapital]
			SET  wRemark = @pCurrentSectionRemark --原備註
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @pCurrentSectionNo;

			UPDATE [dbo].[eOperateTranSettleDtl]
			SET  wRemark = @pCurrentSectionRemark --原備註
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @pCurrentSectionNo;


			--結算
			EXEC [spa].[eOperateTempSettleProcess] @pCompNo, @sOperateTranRID, @pUpdBy, @pDefaultMainCompNo,@sCurDateTime, @pSettleShift,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
			IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
			BEGIN
				RAISERROR(@pErrMessage,16,1);
			END

			--更新eOperateTranDtl  wRolling,  wWinLoss
			;WITH cteSettleDtl AS(
				SELECT wRolling,wWinLoss,wRowNum = ROW_NUMBER() OVER(PARTITION BY wSectionNo ORDER BY wSectionNo)  from [dbo].[eOperateTranSettleDtl] 
				WHERE wOperateTranDtlRID = @pOperateTranDtlRID
			),
			cteTotal AS(SELECT SUM(wRolling) wTotalRolling, SUM(wWinLoss) AS wTotalWinLoss 
				FROM cteSettleDtl WHERE wRowNum = 1)
			UPDATE otd
				SET wRolling = wTotalRolling, wWinLoss = wTotalWinLoss
				FROM [dbo].[eOperateTranDtl] AS otd CROSS JOIN
					cteTotal as total 
				WHERE otd.RowID = @pOperateTranDtlRID;
				
			PRINT('@pRtnCode');
			PRINT(@pRtnCode);


			--New 局佔成
			SELECT @sXMLStr = (
				SELECT RowID,@sOperateTranRID AS  wOperateTranRID, wOperateCompRID,wRatio,@pUpdBy AS wUpdBy,@sCurDateTime AS wUpdDt,
						wCommRate,wFromApp,wAgentCodeInBid,wLock,
						 @pOperateTranDtlRID AS wOperateTranDtlRID, @sNewSectionNo AS wSectionNo
					FROM #sOperateTranComp				
				FOR XML RAW('Record'),ROOT('DataSet'));

			PRINT(@sXMLStr)
			EXEC  [spa].[SetOperateTranComp] @sXMLStr,'I',@pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
			IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
			BEGIN
				RAISERROR(@pErrMessage,16,1);
			END
			----New 局eOperateTranSettleDtl
			--SELECT @sXMLStr = (SELECT 0 AS RowID, 0 AS wOperateTranSettleRID, wOperateTranRID, wOperateTranDtlRID, @sCurDateTime AS wCurDateTime, 
			--		@sNewSectionNo AS wSectionNo, wOperateCompRID, wCommRate, wRatio, (SELECT wMutiplyPercentage FROM eOperateTranDtl WHERE RowID = @pOperateTranDtlRID) AS wMutiplyPercentage, 0 AS wRolling, 0 AS wWinLoss, 
			--		(SELECT wCapital + ISNULL(@pNextCapitalTemp,0) FROM eOperateTranDtl WHERE RowID = @pOperateTranDtlRID) AS wCapital, ISNULL(@pNextCapitalTemp,0) AS wCapitalTemp, 0 AS wCapitalTempSMS, '' AS wCapitalTempSMSStr, 0 AS wCapitalCommission, 0 AS wCommissionHKD,
			--		0 AS wRealWinLossHKD, @pUpdBy AS wUpdBy, @sUpdDt AS wUpdDt, @sCurDateTime AS wSettleDateTime
			--		FROM #sOperateTranComp
			--	FOR XML RAW('Record'),ROOT('DataSet'));
			--EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr, 'I', @pCompNo, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT

			--更新局數(要改為xml)
			UPDATE  [dbo].[eOperateTranDtl] 
				SET wLastSectionNo = @sNewSectionNo,wLastSectionRolling = 0, wLastSectionWinLoss = 0, wStatusOperate = 2,
				-- 2017-4-12  續局不算上下數 營運記錄頁面顯示的是來貨人的
					--wCapital =  wCapital +  ISNULL(@pCurrentSectionWinLoss,0),  --#26336 營運本金修改(根據上下數)
					wGunterPassword = CASE WHEN ISNULL(@pGunterPassword,'') <>  '' THEN  @pGunterPassword ELSE wGunterPassword END,
					wIntroduceRemark = @pIntroduceRemark, --來貨人備註
					wRemark = ISNULL(@pNextRemark,'') --新佔成備註
				WHERE RowID = @pOperateTranDtlRID;

			SELECT @sNewSectionNoCompCapital = wCurCapital
			FROM [dbo].[eOperateTranDtlCapital]
			WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND wSectionNo = @sDbCurrentSecionNo --獲取上一局離場后的wCurCapital

			 --New局			
			-- [dbo].[eOperateTranDtlSection]
			INSERT INTO [dbo].[eOperateTranDtlSection]([wOperateTranRID],[wOperateTranDtlRID],[wSectionNo]
						,[wCurDateTime],[wCapital],[wRolling]
						,[wWinLoss],[wAmount],[wOpenBalance]
						,[wOnTableCapitalAmt],[wMutiplyPercentage],[wCapitalTempSMSStr]
						,wGunterPassword 
						,[wUpdBy],[wUpdDt],[wRemark],[wIntroduceRemark],[wOpenAmountStr],[wOrgCapital],[wCompCapital])
			 SELECT  otd.wOperateTranRID, @pOperateTranDtlRID, @sNewSectionNo,
					@sCurDateTime ,wCapital =  lastds.wCapital , 0, 
					0, lastds.wOrgCapital * wCapitalFxRate * wCustFxRate / wCapitalFxRateDiv / wCustFxRateDiv, lastds.wCapital AS wOpenBalance, --2017-07-20 wAmount默認值還需要根據wCustFxRate和wCustFxRateDiv
					@pNextOnTableCapitalAmt,otd.wMutiplyPercentage,otd.wCapitalTempSMSStr,
					@pGunterPassword,
					@pUpdBy,@sCurDateTime, otd.wRemark, otd.wIntroduceRemark, @pOpenAmountStr, --開工金額 R#31279 2017-05-08
					lastds.wOrgCapital,@sNewSectionNoCompCapital
				FROM [dbo].[eOperateTranDtl] otd 
					INNER JOIN 
						[dbo].[eOperateTranDtlSection] lastds ON otd.RowID = lastds.wOperateTranDtlRID  AND lastds.wSectionNo = @sDbCurrentSecionNo				
					WHERE otd.RowID = @pOperateTranDtlRID 
           

      	   --eOperateTranDtlCapital 新局
 		   SELECT @sXMLStr = (SELECT wOperateTranRID, dtl.RowID AS wOperateTranDtlRID,wSeqNo,@sNewSectionNo AS wSectionNo,
						wCompNo, @sCurDateTime AS wCurDateTime, 'OPEN' AS wType, 0 AS wOpAmount,wRemark, @pUpdBy AS wUpdBy,@sCurDateTime AS wUpdDt
					FROM [dbo].[eOperateTranDtl] AS dtl 
					WHERE RowID = @pOperateTranDtlRID
				 FOR XML RAW('Record'),ROOT('DataSet'));
           
		   	EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'I', @pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
			IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
			BEGIN
				RAISERROR(@pErrMessage,16,1);
			END
		
			--加彩（不用確認） 要改為xml
		   IF ISNULL(@pNextCapitalTemp,0)  <> 0
		   BEGIN
				UPDATE [dbo].[eOperateTranDtl] 
					SET  wCapital = wCapital + ISNULL(@pNextCapitalTemp,0),
						 wOrgCapital = wOrgCapital + ISNULL(@pNextCapitalTemp,0),
						 wAmount = (wOrgCapital + ISNULL(@pNextCapitalTemp,0)) * wCapitalFxRate * wCustFxRate / wCapitalFxRateDiv / wCustFxRateDiv, --R#35269 2017-07-20 如果有加彩的話需要順便修改eOperateTranDtl的wAmount
					    ----要求修改佔成的加彩需要顯示開場時的本金，即最原始本金,所以要减去最后一局的轉碼數wLastWinLoss
						wCapitalTempSMSStr = CASE WHEN wCapitalTempSMSStr LIKE '%+%' THEN wCapitalTempSMSStr ELSE CAST(dbo.FormatNumber((wCapital - wLastWinLoss)/10000.0,DEFAULT,0) AS VARCHAR(1000)) END + '+' + CAST(dbo.FormatNumber(@pNextCapitalTemp/10000,DEFAULT,0) AS  NVARCHAR(30)),
						----改成顯示最後一局的
						--wCapitalTempSMSStr = CAST(dbo.FormatNumber(wCapital/10000.0,DEFAULT,0) AS VARCHAR(1000)) + '+' + CAST(dbo.FormatNumber(@pNextCapitalTemp/10000,DEFAULT,0) AS  NVARCHAR(30)),
						wCapitalTempSMS = @pNextCapitalTemp,
						--wRemark = (CASE WHEN LEN(wRemark) > 0 THEN ISNULL(wRemark + CHAR(13), '') ELSE '' end) +  N'加彩' + CAST(dbo.FormatNumber(@pNextCapitalTemp/10000,2,2) as NVARCHAR(30)) + N'萬, ',  -- + @pNextCapitalTempRemark,枱面數備註不加到備註裡面 2017-03-09 --自動生成的系統備註已經去掉 2017-04-05
						wCapitalTempRemark = @pNextCapitalTempRemark,
						wTotCapitalTempSMS = wTotCapitalTempSMS + ISNULL(@pNextCapitalTemp,0)
					WHERE RowID = @pOperateTranDtlRID;

			   --[eOperateTranDtlSection]
				UPDATE otds
					SET --wRemark = otd.wRemark,
						wCapital = otds.wCapital + ISNULL(@pNextCapitalTemp,0),
						wCapitalTempSMSStr = otd.wCapitalTempSMSStr,
						wOrgCapital = otds.wOrgCapital + ISNULL(@pNextCapitalTemp,0),
						wCompCapital = otds.wCompCapital + ISNULL(@pNextCapitalTemp,0),
						 wAmount = (otds.wOrgCapital + ISNULL(@pNextCapitalTemp,0)) * otd.wCapitalFxRate * otd.wCustFxRate / otd.wCapitalFxRateDiv / otd.wCustFxRateDiv --R#35269 2017-07-20 如果有加彩的話需要順便修改eOperateTranDtl的wAmount
					FROM [dbo].[eOperateTranDtlSection] otds INNER JOIN
						[dbo].[eOperateTranDtl] otd ON otds.wOperateTranDtlRID  = otd.RowID 
						WHERE otds.wSectionNo = @sNewSectionNo AND otds.wOperateTranDtlRID = @pOperateTranDtlRID;


	           --eOperateTranDtlCapital 加彩
			   SELECT @sXMLStr = (SELECT wOperateTranRID, dtl.RowID AS wOperateTranDtlRID,wSeqNo,@sNewSectionNo AS wSectionNo,
						wCompNo, @sCurDateTime AS wCurDateTime, 'OPEN_ADDCAPITAL' AS wType, @pNextCapitalTemp AS wOpAmount,wRemark, @pUpdBy AS wUpdBy, @sCurDateTime AS wUpdDt
					FROM [dbo].[eOperateTranDtl] AS dtl 
					WHERE RowID = @pOperateTranDtlRID
				 FOR XML RAW('Record'),ROOT('DataSet'));

				EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'I', @pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;
				IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
				BEGIN
					RAISERROR(@pErrMessage,16,1);
				END

			END 

			
		--更新eOperateTran wRollingHKD,  wWinLossHKD
			;WITH cteOperateTranSeqNo
			AS (
				SELECT wOperateTranRID
					,wLastSeqNo = COUNT(wSeqNo)
				FROM eOperateTranDtl
				WHERE wStatusOperate <> '9'
					AND wOperateTranRID = @sOperateTranRID
				GROUP BY wOperateTranRID
				)
				,cteUpdateHeader
			AS (
				SELECT otd.wOperateTranRID,
					ls.wLastSeqNo,
					-- 最後一場的本金
					wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0))
				FROM eOperateTranDtl AS otd
				LEFT OUTER JOIN cteOperateTranSeqNo AS ls ON otd.wOperateTranRID = ls.wOperateTranRID
				WHERE otd.wOperateTranRID = @sOperateTranRID
					AND otd.wStatusOperate NOT IN ('9')
				GROUP BY otd.wOperateTranRID
					,ls.wLastSeqNo
				)
			UPDATE
				ot
			SET
				wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
				wRollingHKD = ISNULL(otd.wRollingHKD, 0),
				wWinLossHKD = ISNULL(otd.wWinLossHKD, 0)
			FROM
				eOperateTran ot
			LEFT JOIN
				cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
			WHERE
				ot.RowID = @sOperateTranRID	;

			IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
				COMMIT;
			END

			--發SMS的時候用
			SELECT @pLastSectionNo = wLastSectionNo
			FROM dbo.eOperateTranDtl
			WHERE RowID = @pOperateTranDtlRID
	
			SELECT @pRefNo = wRefNo
			FROM dbo.eOperateTran ot
			WHERE ot.RowID = @sOperateTranRID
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
			PRINT(@pRtnCode)
			PRINT(@pErrMessage)
	        IF ISNULL(@pRtnCode, 0) = 0 BEGIN
	        	SET @pRtnCode = 999;
	        END
	        SET @pErrMessage = CONCAT(@pErrMessage, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pDefaultMainCompNo, @pDefaultMainCompNo, @sProcedureName, @pErrMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandleCompLst;

	IF OBJECT_ID('tempdb..#sOperateTranComp') IS NOT NULL
		DROP TABLE #sOperateTranComp;

END


GO
