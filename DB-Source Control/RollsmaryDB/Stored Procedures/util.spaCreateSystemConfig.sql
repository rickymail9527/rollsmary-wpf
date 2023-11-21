SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spaCreateSystemConfig] (
	/*
		exec [util].[spaCreateSystemConfig] 'GEN_CURR_LIST'
		exec [util].[spaCreateSystemConfig] 'CHECK_ROLLTRAN_FXRATE'
		exec [util].[spaCreateSystemConfig] 'GEN_COMP_ACC'
		exec [util].[spaCreateSystemConfig] 'GEN_SPECAPP_M_ACC'
		exec [util].[spaCreateSystemConfig] 'GEN_BPLAYSET'  --2020-04-20_14:30:40 OP#35022,OP#38309 GEN B數佣金設定 因現時加了wYearMth按每月設定 每月5號會Gen 下月的
	2020-04-29_14:45:08 OP#38309   月結自動複製B數佣金設定到下月 系統每月5號自動抄本月所有B數佣金setting新增到下月
	2020-07-20_16:57:02  Gen B數佣金設 去掉Check 下月的mSettlePeriod
	*/
	@pType VARCHAR(50) -- 'GEN_CURR_LIST'				-- 'GEN_SPECAPP_M_ACC'(要在Sp Daily Call 加上新增的類型(自動生成) OP#16359 [好e投] 設定好E投 [特批M戶口]  20180206) 
	)
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		DECLARE @sBeginTranCount INT = 0

		SET @sBeginTranCount = @@trancount;

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		DECLARE @sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0

		DECLARE @sYearMth VARCHAR(6)
		DECLARE @sPrevYearMth VARCHAR(6)
		DECLARE @sCurDate DATE,
				@sNow	DATETIME2(7) = dbo.fnUTC8Now();
		
		IF @pType = 'GEN_SPECAPP_M_ACC' OR @pType = 'GEN_COMP_ACC' BEGIN	-- 'GEN_SPECAPP_M_ACC'(要在Sp Daily Call 加上新增的類型(自動生成) OP#16359 [好e投] 設定好E投 [特批M戶口]  20180206) 
			CREATE TABLE #sDataSet (
					wRowNum BIGINT,
					RowID BIGINT,
					wType VARCHAR(30),
					wValue NVARCHAR(30),
					wYearMth VARCHAR(6),
					wUpdBy BIGINT,
					wRemark NVARCHAR(200)
			)
		END


		SET @sCurDate = GETDATE()


		IF (@pType = 'GEN_CURR_LIST')
		BEGIN
			DECLARE @sCurrCode VARCHAR(3)
			DECLARE @sToCurrCode VARCHAR(3)
			DECLARE @count INT
			DECLARE @rowId BIGINT
			DECLARE @CurrperiodCombo TABLE (
				wCurrCode VARCHAR(3),
				wToCurrCode VARCHAR(3)
				)
			DECLARE @YearMthMissingCombo TABLE (
				wCurrCode VARCHAR(3),
				wToCurrCode VARCHAR(3)
				)
			DECLARE @DateMissingCombo TABLE (
				wCurrCode VARCHAR(3),
				wToCurrCode VARCHAR(3)
				)

			INSERT INTO @CurrperiodCombo (
				wCurrCode,
				wToCurrCode
				)
			SELECT mcp.wCurrCode,
				mcp.wToCurrCode
			FROM dbo.mCurrencyPeriod mcp
			GROUP BY mcp.wCurrCode,
				mcp.wToCurrCode

			------------------------------------------------------------------------------------------	
			-- Check YearMth mCurrencyPeriod and auto gen 
			-- OP#40475
			SET @sYearMth = CONCAT(year(DATEADD(DAY, 1, @sCurDate)),RIGHT('00' + CONVERT(NVARCHAR(2), DATEPART(MONTH, DATEADD(DAY, 1, @sCurDate))), 2))
			--Select 
   -- 			@sYearMth = wYear + wMonth
			--From 
			--	mSettlePeriod 
			--Where 
			--	wCompNo= 10 And @sCurDate Between wStartDate And wEndDate

			;WITH cteCurrYearMthCombo
			AS (
				SELECT *
				FROM dbo.mCurrencyPeriod mcp
				WHERE mcp.wYearMth = @sYearMth
					AND wType = 'MONTH'
				),
			cteMissingCombo
			AS (
				SELECT ccc.wCurrCode,
					ccc.wToCurrCode
				FROM @CurrperiodCombo AS ccc
				LEFT JOIN cteCurrYearMthCombo AS ccymc
					ON ccc.wCurrCode = ccymc.wCurrCode
						AND ccc.wToCurrCode = ccymc.wToCurrCode
				WHERE ccymc.RowID IS NULL
				)
			INSERT INTO @YearMthMissingCombo (wCurrCode, wToCurrCode)
			SELECT wCurrCode, wToCurrCode
			FROM cteMissingCombo
			
			DECLARE @merge_cursor CURSOR

			SELECT @count = count(*) FROM @YearMthMissingCombo

			IF (@count > 0)
			BEGIN 
				SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT mc.wCurrCode, mc.wToCurrCode FROM @YearMthMissingCombo mc
				
				OPEN @merge_cursor
				
				FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
				
				WHILE @@FETCH_STATUS = 0
				BEGIN
				    EXEC spaGetRowID 10, 'mCurrencyPeriod', 1, @rowId OUTPUT
					
					INSERT INTO dbo.mCurrencyPeriod
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurrCode,
					    wPeriodCodeIn,
					    wFxRate,
					    wFxRateDivide,
					    wToCurrCode,
					    wYearMth,
					    wUpdBy,
					    wUpdDt,
						wDate,
						wType
					)
					SELECT TOP 1 @rowId,
					    wCompNo,
					    wCageCodeIn,
					    wCurrCode,
					    wPeriodCodeIn,
					    wFxRate,
					    wFxRateDivide,
					    wToCurrCode,
					    @sYearMth,
					    1000000000,
					    GETDATE(),
						null,
						'MONTH'
					FROM dbo.mCurrencyPeriod mcp
					WHERE mcp.wCurrCode = @sCurrCode AND mcp.wToCurrCode = @sToCurrCode AND mcp.wYearMth < @sYearMth AND wType = 'MONTH'
					ORDER BY mcp.wYearMth DESC

					FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
				END
				
				CLOSE @merge_cursor 
				DEALLOCATE @merge_cursor 
			END 
			------------------------------------------------------------------------------------------	
			-- Check Date mCurrencyPeriod and auto gen 
			;WITH cteCurrDateCombo
			AS (
				SELECT *
				FROM dbo.mCurrencyPeriod mcp
				WHERE mcp.wDate = @sCurDate
					AND wType = 'DATE'
				),
			cteMissingCombo
			AS (
				SELECT ccc.wCurrCode,
					ccc.wToCurrCode
				FROM @CurrperiodCombo AS ccc
				LEFT JOIN cteCurrDateCombo AS ccymc
					ON ccc.wCurrCode = ccymc.wCurrCode
						AND ccc.wToCurrCode = ccymc.wToCurrCode
				WHERE ccymc.RowID IS NULL
				)
			INSERT INTO @DateMissingCombo (wCurrCode, wToCurrCode)
			SELECT wCurrCode, wToCurrCode
			FROM cteMissingCombo
			
			SELECT @count = count(*) FROM @DateMissingCombo

			IF (@count > 0)
			BEGIN 
				SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT mc.wCurrCode, mc.wToCurrCode FROM @DateMissingCombo mc
				
				OPEN @merge_cursor
				
				FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
				
				WHILE @@FETCH_STATUS = 0
				BEGIN
				    EXEC spaGetRowID 10, 'mCurrencyPeriod', 1, @rowId OUTPUT
					
					INSERT INTO dbo.mCurrencyPeriod
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurrCode,
					    wPeriodCodeIn,
					    wFxRate,
					    wFxRateDivide,
					    wToCurrCode,
					    wYearMth,
					    wUpdBy,
					    wUpdDt,
						wDate,
						wType
					)
					SELECT TOP 1 @rowId,
					    wCompNo,
					    wCageCodeIn,
					    wCurrCode,
					    wPeriodCodeIn,
					    wFxRate,
					    wFxRateDivide,
					    wToCurrCode,
					    NULL,
					    1000000000,
					    GETDATE(),
						@sCurDate,
						'DATE'
					FROM dbo.mCurrencyPeriod mcp
					WHERE mcp.wCurrCode = @sCurrCode AND mcp.wToCurrCode = @sToCurrCode AND mcp.wDate < @sCurDate AND wType = 'DATE'
					ORDER BY mcp.wDate DESC

					FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
				END
				
				CLOSE @merge_cursor 
				DEALLOCATE @merge_cursor 
			END 
		END

		IF (@pType = 'CHECK_ROLLTRAN_FXRATE')
		BEGIN
			DECLARE @sRecCnt int

			Select 
    			@sYearMth = wYear + wMonth
			From 
				mSettlePeriod 
			Where 
				wCompNo= 10 And @sCurDate Between wStartDate And wEndDate
			
			SELECT @sRecCnt = COUNT(1)
			--,(ertd.wFxRate - mcp.wFxRate) AS wDiff,  ertd.wFxRate, mcp.wFxRate
			FROM dbo.eRollTran ert
			INNER JOIN dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			LEFT JOIN dbo.mCurrencyPeriod mcp
				ON ertd.wCurrCode = mcp.wCurrCode
					AND mcp.wToCurrCode = 'HKD'
					AND mcp.wType = 'MONTH'
					AND mcp.wYearMth = @sYearMth
			WHERE ertd.wYear + ertd.wMonth = @sYearMth
			AND ertd.wFxRate <> mcp.wFxRate

			IF (@sRecCnt > 0)
			BEGIN
				DECLARE @sRecipients VARCHAR(MAX) = ''
				DECLARE @sSubject NVARCHAR(100)
				DECLARE @sMessage NVARCHAR(MAX)
				BEGIN TRY
					SELECT @sRecipients = 'rollex.support@acsdev.net'
					IF @sRecipients != '' BEGIN
						Set @sSubject = N'轉碼滙率問題'
						Set @sMessage = N'有問題記錄數為: ' + CAST(@sRecCnt AS nvarchar(100))
				                
						EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
							@subject = @sSubject,
							@body = @sMessage,
							@body_format = 'TEXT';
					END
				END TRY
				BEGIN CATCH    
				END CATCH
			END
		END

		IF (@pType = 'GEN_COMP_ACC')
		BEGIN
			
			-- 'GEN_SPECAPP_M_ACC'(要在Sp Daily Call 加上新增的類型(自動生成) OP#16359 [好e投] 設定好E投 [特批M戶口]  20180206) 
			--CREATE TABLE #sDataSet (
			--	wRowNum BIGINT,
			--	RowID BIGINT,
			--	wType VARCHAR(30),
			--	wValue NVARCHAR(30),
			--	wYearMth VARCHAR(6),
			--	wUpdBy BIGINT,
			--	wRemark NVARCHAR(200)
			--)

			SELECT @sYearMth = wYear + wMonth
			FROM mSettlePeriod
			WHERE wCompNo = 10
				AND @sCurDate BETWEEN wStartDate AND wEndDate

			IF (SELECT COUNT(1) FROM dbo.mAgentCategory mac WHERE mac.wType = 'COMP_ACC' AND mac.wYearMth = @sYearMth) = 0
			BEGIN
				SELECT TOP 1 @sPrevYearMth = mac.wYearMth
				FROM dbo.mAgentCategory mac
				WHERE mac.wType = 'COMP_ACC'
					AND mac.wYearMth < @sYearMth
				ORDER BY mac.wYearMth DESC
				
				INSERT INTO #sDataSet
				        ( wRowNum ,
				          RowID ,
				          wType ,
				          wValue ,
				          wYearMth ,
				          wUpdBy ,
						  wRemark
				        )
				SELECT ROW_NUMBER() OVER ( ORDER BY RowID ),
					   mac.RowID ,
                       mac.wType ,
                       mac.wValue ,
                       @sYearMth ,
                       1000000000 ,
					   mac.wRemark
				FROM dbo.mAgentCategory mac
				WHERE mac.wYearMth = @sPrevYearMth
					AND mac.wType = 'COMP_ACC'

				-- Set RowID by Sequence
				UPDATE #sDataSet
				SET RowID = 0;

				SELECT @sRecCount = COUNT(*)
				FROM #sDataSet

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					EXEC spa.GetRowId 95, 'mAgentCategory', @sRowID OUTPUT

					UPDATE #sDataSet
					SET RowID = @sRowID
					WHERE wRowNum = @sRuningIndex

					SET @sRuningIndex = @sRuningIndex + 1;
				END

				INSERT INTO [dbo].[mAgentCategory] (
					[RowID],
					[wType],
					[wValue],
					[wYearMth],
					[wUpdBy],
					[wUpdDt],
					[wRemark]
					)
				SELECT [RowID],
					[wType],
					[wValue],
					[wYearMth],
					[wUpdBy],
					dbo.fnUTC8Now(),
					[wRemark]
				FROM #sDataSet

			END
			--
		END
        
	-- (要在Sp Daily Call 加上新增的類型(自動生成) OP#16359 [好e投] 設定好E投 [特批M戶口]  20180206) 
		IF (@pType = 'GEN_SPECAPP_M_ACC')
		BEGIN	
			SELECT @sYearMth = wYear + wMonth
			FROM mSettlePeriod
			WHERE wCompNo = 10
				AND @sCurDate BETWEEN wStartDate AND wEndDate

			IF (SELECT COUNT(1) FROM dbo.mAgentCategory mac WHERE mac.wType = 'SPECAPP_M_ACC' AND mac.wYearMth = @sYearMth) = 0
			BEGIN
				SELECT TOP 1 @sPrevYearMth = mac.wYearMth
				FROM dbo.mAgentCategory mac
				WHERE mac.wType = 'SPECAPP_M_ACC'
					AND mac.wYearMth < @sYearMth
				ORDER BY mac.wYearMth DESC
				
				INSERT INTO #sDataSet
				        ( wRowNum ,
				          RowID ,
				          wType ,
				          wValue ,
				          wYearMth ,
				          wUpdBy ,
						  wRemark
				        )
				SELECT ROW_NUMBER() OVER ( ORDER BY RowID ),
					   mac.RowID ,
                       mac.wType ,
                       mac.wValue ,
                       @sYearMth ,
                       1000000000 ,
					   mac.wRemark
				FROM dbo.mAgentCategory mac
				WHERE mac.wYearMth = @sPrevYearMth
					AND mac.wType = 'SPECAPP_M_ACC'

				-- Set RowID by Sequence
				UPDATE #sDataSet
				SET RowID = 0;

				SELECT @sRecCount = COUNT(*)
				FROM #sDataSet

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					EXEC spa.GetRowId 95, 'mAgentCategory', @sRowID OUTPUT

					UPDATE #sDataSet
					SET RowID = @sRowID
					WHERE wRowNum = @sRuningIndex

					SET @sRuningIndex = @sRuningIndex + 1;
				END

				INSERT INTO [dbo].[mAgentCategory] (
					[RowID],
					[wType],
					[wValue],
					[wYearMth],
					[wUpdBy],
					[wUpdDt],
					[wRemark]
					)
				SELECT [RowID],
					[wType],
					[wValue],
					[wYearMth],
					[wUpdBy],
					dbo.fnUTC8Now(),
					[wRemark]
				FROM #sDataSet

			END
			--
		END

		-- 'GEN_BPLAYSET'  --2020-04-20_14:30:40 GEN B數佣金設定 因現時加了wYearMth按每月設定
		--2020-04-29_14:45:08 OP#38309   月結自動複製B數佣金設定到下月 系統每月5號自動抄本月所有B數佣金setting新增到下月
		IF (@pType = 'GEN_BPLAYSET')
		BEGIN
			DECLARE @sNextYearMth VARCHAR(6);
			DECLARE @sPrevDate DATE

			SET @sPrevDate = DATEADD(DAY, -1, @sCurDate)

			SELECT @sYearMth = wYear + wMonth
				FROM dbo.mSettlePeriod
				WHERE wCompNo = 95
					AND @sPrevDate BETWEEN wStartDate AND wEndDate;

			--下一個月
			SELECT TOP 1 @sNextYearMth = FORMAT(DATEADD(MONTH, 1 , CAST(wYear + '-'+ wMonth + '-01' as DATE)),'yyyyMM')
				FROM dbo.mSettlePeriod
				WHERE wCompNo = 10
					AND @sPrevDate BETWEEN wStartDate AND wEndDate;

			IF DATEPART(DAY,@sPrevDate) >= 5   --每月5號生成， 如果5號沒有Gen到， 生成RUN時也會GEN
				AND (SELECT COUNT(1) FROM dbo.mBPlaySet bs WHERE bs.wYearMth = @sNextYearMth) = 0  
				--2020-07-20_16:57:02  Gen B數佣金設 去掉Check 下月的mSettlePeriod
				--AND EXISTS(SELECT * FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = 10 AND msp.wYear + msp.wMonth = @sNextYearMth) --Check下一個月mSettlePeriod 存在還Gen
			BEGIN
				CREATE TABLE #sBPlaySet(
					[RowID] [BIGINT] IDENTITY(1,1) NOT NULL,
					[wCompNo] [INT] NOT NULL,
					[wYearMth] [VARCHAR](6) NULL,
					[wCapitalType] [VARCHAR](15) NOT NULL,
					[wCustType] [CHAR](1) NOT NULL,
					[wAgentRatio] [NUMERIC](18, 4) NOT NULL,
					[wShareRatio] [NUMERIC](18, 4) NOT NULL,
					[wCommRate] [NUMERIC](18, 4) NOT NULL,
					[wEffectDate] [DATETIME2](7) NOT NULL,
					[wExpireDate] [DATETIME2](7) NULL,
					[wUpdBy] [BIGINT] NOT NULL,
					[wUpdDt] [DATETIME2](7) NOT NULL,
					[wForeignType] [CHAR](1) NULL,
					[wForeignCommRate] [NUMERIC](18, 4) NULL,
					[wPlayType] [VARCHAR](10) NULL,
					[wChipCode] [VARCHAR](10) NULL,
					[wCurrCode] [VARCHAR](3) NULL,
					[wConsumeRate] [NUMERIC](18, 4) NULL,
					[wIsDiffRate] [CHAR](1) NOT NULL
				);							
							
				INSERT INTO #sBPlaySet (wCompNo, wYearMth, wCapitalType, wCustType, wAgentRatio, wShareRatio, wCommRate, 
						wEffectDate, wExpireDate, wUpdBy, wUpdDt, wForeignType, wForeignCommRate, wPlayType, 
						wChipCode, wCurrCode, wConsumeRate, wIsDiffRate)
					SELECT bs.wCompNo, @sNextYearMth, bs.wCapitalType, bs.wCustType, bs.wAgentRatio, bs.wShareRatio, bs.wCommRate, 
							bs.wEffectDate, bs.wExpireDate, bs.wUpdBy, bs.wUpdDt, bs.wForeignType, bs.wForeignCommRate, bs.wPlayType, 
							bs.wChipCode, bs.wCurrCode, bs.wConsumeRate, bs.wIsDiffRate
						FROM dbo.mBPlaySet bs
						WHERE bs.wYearMth = @sYearMth AND (bs.wExpireDate IS NULL OR bs.wExpireDate > @sNow);--GEN未過期的
						
				INSERT INTO dbo.mBPlaySet(wCompNo, wYearMth, wCapitalType, wCustType, wAgentRatio, wShareRatio, wCommRate, 
							wEffectDate, wExpireDate, wUpdBy, wUpdDt, wForeignType, wForeignCommRate, 
							wPlayType, wChipCode, wCurrCode, wConsumeRate, wIsDiffRate)
					SELECT bs.wCompNo, bs.wYearMth, bs.wCapitalType, bs.wCustType, bs.wAgentRatio, bs.wShareRatio, bs.wCommRate, 
							bs.wEffectDate, bs.wExpireDate, bs.wUpdBy, @sNow, bs.wForeignType, bs.wForeignCommRate, 
							bs.wPlayType, bs.wChipCode, bs.wCurrCode, bs.wConsumeRate, bs.wIsDiffRate
						FROM #sBPlaySet bs;								

			END
			IF OBJECT_ID('tempdb..#sBPlaySet') IS NOT NULL
				DROP TABLE #sBPlaySet;

		END


		-- 'GEN_TELEBETCOMMSET'
		--2021-10-29 OP#45340 e城佣金設定
		IF (@pType = 'GEN_TELEBETCOMMSET')
		BEGIN
			  DECLARE @sTelebetNextYearMth VARCHAR(6);
			DECLARE @sTelebetPrevDate DATE
			SET @sTelebetPrevDate = DATEADD(DAY, -1, @sCurDate)


			SELECT @sYearMth = wYear + wMonth
				FROM dbo.mSettlePeriod
				WHERE wCompNo = 95
					AND @sTelebetPrevDate BETWEEN wStartDate AND wEndDate;

			
			--下一個月
			SELECT TOP 1 @sTelebetNextYearMth = FORMAT(DATEADD(MONTH, 1 , CAST(wYear + '-'+ wMonth + '-01' as DATE)),'yyyyMM')
				FROM dbo.mSettlePeriod
				WHERE wCompNo = 95
					AND @sTelebetPrevDate BETWEEN wStartDate AND wEndDate;

				
			IF DATEPART(DAY,@sTelebetPrevDate) >= DATEPART(DAY, DATEADD(DAY,-1,EOMONTH(@sCurDate)))   --每月最後2日生成， 如果最後2日沒有Gen到， 生成RUN時也會GEN
				AND (SELECT COUNT(1) FROM sunerp.dbo.TelebetCommSet tbs WHERE tbs.YearMth = @sTelebetNextYearMth) = 0  
			BEGIN
				CREATE TABLE #sTelebetCommSet(	 					
					[RowID] [bigint] IDENTITY(1,1) NOT NULL ,
					[CompNo] [int] NOT NULL,
					[YearMth] [varchar] (6) NOT NULL,
					[CapitalType] [varchar] (15) NOT NULL,
					[CurrCode] [varchar] (3)  NOT NULL,
					[AgentRatio] [numeric] (18, 4) NOT NULL,
					[ShareRatio] [numeric] (18, 4) NOT NULL,
					[CommRate] [numeric] (18, 4) NOT NULL,
					[ConsumeRate] [numeric] (18, 4) NOT NULL,
					[EffectDt] [datetime2] NOT NULL,
					[ExpireDt] [datetime2] NULL,
					[UpdBy] [bigint] NOT NULL,
					[UpdDt] [datetime2] NOT NULL
				);	
					   
				INSERT INTO #sTelebetCommSet
				(
				    CompNo,
				    YearMth,
				    CapitalType,
				    CurrCode,
				    AgentRatio,
				    ShareRatio,
				    CommRate,
				    ConsumeRate,
				    EffectDt,
				    ExpireDt,
				    UpdBy,
				    UpdDt
				)
					SELECT tbs.CompNo,
                           @sTelebetNextYearMth,
                           tbs.CapitalType,
                           tbs.CurrCode,
                           tbs.AgentRatio,
                           tbs.ShareRatio,
                           tbs.CommRate,
                           tbs.ConsumeRate,
                           tbs.EffectDt,
                           tbs.ExpireDt,
                           tbs.UpdBy,
                           tbs.UpdDt
						FROM SUNERP.dbo.TelebetCommSet tbs
						WHERE tbs.YearMth = @sYearMth AND (tbs.ExpireDt IS NULL OR tbs.ExpireDt > @sNow);--GEN未過期的
						
			
			INSERT INTO SUNERP.dbo.TelebetCommSet
			(
			    CompNo,
			    YearMth,
			    CapitalType,
			    CurrCode,
			    AgentRatio,
			    ShareRatio,
			    CommRate,
			    ConsumeRate,
			    EffectDt,
			    ExpireDt,
			    UpdBy,
			    UpdDt
			)			
			SELECT tbs.CompNo,
                   tbs.YearMth,
                   tbs.CapitalType,
                   tbs.CurrCode,
                   tbs.AgentRatio,
                   tbs.ShareRatio,
                   tbs.CommRate,
                   tbs.ConsumeRate,
                   tbs.EffectDt,
                   tbs.ExpireDt,
                   tbs.UpdBy,
                   @sNow
				FROM #sTelebetCommSet tbs;								

			END
			IF OBJECT_ID('tempdb..#sTelebetCommSet') IS NOT NULL
				DROP TABLE #sTelebetCommSet;

	    END


		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

		RETURN 0
	END TRY

	BEGIN CATCH
		IF @@trancount <> 0
			ROLLBACK TRAN

		SELECT ERROR_MESSAGE()

		RETURN - 1
	END CATCH
END



GO
