SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOpsTotalWinLossRollingByDateSMS](
/*
	版面:  OP#20207 OPSMAN 營運總匯SMS 6/29
	Remark:  用于eQueue Call,  用于生成SMS到eApiLog

	DECLARE @pXML XML,@pFxRateXML XML,@pErrCode INT,@pErrMsg NVARCHAR(200);
     SET @pXML = CONVERT(XML,N'<DataSet><Record  wThisDayStartDateTime="2018-07-06 8:20" wThisDayEndDateTime="2018-08-29 8:20"
	       wThisMonthStartDateTime="2017-06-29 8:00" wThisMonthEndDateTime="2018-08-29 8:00" wType="ByDate"
		   wOpsManSMSUrl="http://api.ops-man.com/api/rtm/message" wOpsManSMSToken="007f6c988553e05a49e129099e969a90" wOpsManSMSGroupID="bw55B"
           /></DataSet>')
		   
	 SET @pFxRateXML = CONVERT(XML,N'<DataSet><Record  wPeriodCodeIn="23_201807_001" wYearMth="201807"
	       wCurrCode="CNY" wFxRate="12.77"
           /></DataSet>')
     EXEC [spa].[SetProcessOpsTotalWinLossRollingByDateSMS] @pXML,@pFxRateXML,@pErrCode OUTPUT,@pErrMsg OUTPUT

	 --2020-07-03 修改OPSMAN SUNPEOPLE的Token到mSysTable,因為uat和Live不同
*/
	@pXML		    XML,
	@pFxRateXML     XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount			INT = 0,
	    @sRuningIndex				INT = 1,
	    @sRowID						BIGINT = 0,
	    @sDocHandle					INT,
		@sMainCompNo				INT = 99 ,
		@sAPILogErrMsg				NVARCHAR(2000) ,
        @sAPILogRtnCode				INT ,
		@sURL						NVARCHAR(3000),
		@sToken						NVARCHAR(3000),
		@sGroupId					NVARCHAR(3000),
		@sTemplate_Org				NVARCHAR(MAX) = '',
		@sTemplate_New				NVARCHAR(MAX) = '',
		@sPostData					NVARCHAR(MAX) = '',
		@sContent					NVARCHAR(MAX) = '',
		@sNewLine					CHAR(2) = CHAR(13) + CHAR(10),
		@sIndent					CHAR(2) = CHAR(9),

		@sThisDayStartDateTime DATETIME2(7),
		@sThisDayEndDateTime DATETIME2(7),
		@sThisMonthStartDateTime DATETIME2(7), --這兩個要在Queue里面從RollsMary-> 取mSettlePeriod取
		@sThisMonthEndDateTime DATETIME2(7),
		@sType VARCHAR(10),  --ByDate / ByShift
		--This Day
		@sThisDayTotalRollingHKD_On NUMERIC(18,4), --未離場
		@sThisDayTotalWinLossHKD_On NUMERIC(18,4),
		@sThisDayTotalRollingHKD_Off NUMERIC(18,4), --離場
		@sThisDayTotalWinLossHKD_Off NUMERIC(18,4),
		@sThisDayTotalRollingHKD_Settle NUMERIC(18,4), --結算 
		@sThisDayTotalWinLossHKD_Settle NUMERIC(18,4),

		--This Month
		@sThisMonthTotalRollingHKD_On NUMERIC(18,4), --未離場
		@sThisMonthTotalWinLossHKD_On NUMERIC(18,4),
		@sThisMonthTotalRollingHKD_Off NUMERIC(18,4),  --離場
		@sThisMonthTotalWinLossHKD_Off NUMERIC(18,4),
		@sThisMonthTotalRollingHKD_Settle NUMERIC(18,4), --結算
		@sThisMonthTotalWinLossHKD_Settle NUMERIC(18,4);


	 -- This Day全日
	DECLARE @sThisDayOpsTotalWinLossRolling AS TABLE(
		wTotalRollingHKD_On NUMERIC(18,4), --未離場
		wTotalWinLossHKD_On NUMERIC(18,4),
		wTotalRollingHKD_Off NUMERIC(18,4), --離場
		wTotalWinLossHKD_Off NUMERIC(18,4),
		wTotalRollingHKD_Settle NUMERIC(18,4),--結算
		wTotalWinLossHKD_Settle NUMERIC(18,4)

	);

	-- This Month全月
	DECLARE @sThisMonthOpsTotalWinLossRolling AS TABLE(
		wTotalRollingHKD_On NUMERIC(18,4),  --未離場
		wTotalWinLossHKD_On NUMERIC(18,4),
		wTotalRollingHKD_Off NUMERIC(18,4),   --離場
		wTotalWinLossHKD_Off NUMERIC(18,4),
		wTotalRollingHKD_Settle NUMERIC(18,4), --結算
		wTotalWinLossHKD_Settle NUMERIC(18,4)
	);


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	/*(SELECT @sThisDayStartDateTime AS wThisDayStartDateTime,
							@sThisDayEndDateTime AS wThisDayEndDateTime,
							@sThisMonthStartDateTime AS wThisMonthStartDateTime,
							@sThisMonthEndDateTime AS wThisMonthEndDateTime,
							'ByDate' AS wType*/
	SELECT
	    *
	INTO
	    #sDataSetOpsDateParam
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wThisDayStartDateTime DATETIME2(7),
		wThisDayEndDateTime DATETIME2(7),
		wThisMonthStartDateTime DATETIME2(7),
		wThisMonthEndDateTime DATETIME2(7),
		wType VARCHAR(10), --ByDate / ByShift
		wOpsManSMSUrl NVARCHAR(3000),
		wOpsManSMSToken NVARCHAR(3000),
		wOpsManSMSGroupID NVARCHAR(3000)
	);



	SELECT TOP 1 @sThisDayStartDateTime = wThisDayStartDateTime, @sThisDayEndDateTime =  wThisDayEndDateTime,
				@sThisMonthStartDateTime = wThisMonthStartDateTime, @sThisMonthEndDateTime = wThisMonthEndDateTime,
				@sType = wType,
				@sURL = wOpsManSMSUrl,
				@sToken = wOpsManSMSToken,
				@sGroupId = wOpsManSMSGroupID
			FROM #sDataSetOpsDateParam;

	BEGIN TRY
	
		IF(@sType = 'ByDate')
		BEGIN
				/*2018-07-06 14:21
				1. By Date
					Trigger時間 : 每日 08:30

					營運每日總匯 截至2018-06-28 :
					全日總上下數(離場)：客下1234.00
					全日總上下數(未離場)：客下1234.00 <-- 修改, 要把結算的部份exclude
					全日總上下數(結算)：客下1234.00 <-- 新加的, 把結算的獨立出來顯示
					全日總轉碼(離場)：8000.00
					全日總轉碼(未離場)：8000.00 <-- 修改, 要把結算的部份exclude
					全日總轉碼(結算)：8000.00 <-- 新加的, 把結算的獨立出來顯示
					全日總轉碼(Total) : 24000.00 <-- 用離場 + 未離場 + 結算

					全月總上下數(離場)：客下1234.00
					全月總上下數(未離場)：客下1234.00
					全月總上下數(結算)：客下1234.00
					全月總轉碼(離場)：8000.00
					全月總轉碼(未離場)：8000.00 <-- 修改, 要把結算的部份exclude
					全月總轉碼(結算)：8000.00 <-- 新加的, 把結算的獨立出來顯示
					全月總轉碼(Total) : 24000.00 <-- 用離場 + 未離場 + 結算

					截數時間: 2018-06-28 08:00
				*/
				--全日
			INSERT INTO @sThisDayOpsTotalWinLossRolling 
				EXEC [spq].[GetOpsTotalWinLossRollingByDate] @pFxRateXML,@sThisDayStartDateTime, @sThisDayEndDateTime;

			--全月
			INSERT INTO @sThisMonthOpsTotalWinLossRolling
			   EXEC [spq].[GetOpsTotalWinLossRollingByDate] @pFxRateXML,@sThisMonthStartDateTime, @sThisMonthEndDateTime;

			---獲取全日的數據
			SELECT @sThisDayTotalRollingHKD_On = wTotalRollingHKD_On,
					@sThisDayTotalRollingHKD_Off = wTotalRollingHKD_Off,
					@sThisDayTotalWinLossHKD_On = wTotalWinLossHKD_On,
					@sThisDayTotalWinLossHKD_Off = wTotalWinLossHKD_Off,
					@sThisDayTotalRollingHKD_Settle = wTotalRollingHKD_Settle,
				    @sThisDayTotalWinLossHKD_Settle = wTotalWinLossHKD_Settle
				FROM @sThisDayOpsTotalWinLossRolling;
				
			--獲取全月的數據
			SELECT @sThisMonthTotalRollingHKD_On = wTotalRollingHKD_On,
			       @sThisMonthTotalRollingHKD_Off = wTotalRollingHKD_Off,
			       @sThisMonthTotalWinLossHKD_On = wTotalWinLossHKD_On,				  
				   @sThisMonthTotalWinLossHKD_Off = wTotalWinLossHKD_Off,
				   @sThisMonthTotalRollingHKD_Settle = wTotalRollingHKD_Settle,
				   @sThisMonthTotalWinLossHKD_Settle = wTotalWinLossHKD_Settle
			    FROM @sThisMonthOpsTotalWinLossRolling
					
			   --  N'上下數：',CONCAT(IIF(@sWinLoss > 0,N'客上 ',N'客下 '), [dbo].[FormatNumber] (ABS(@sWinLoss)/10000,4,0)),'\n',
			   --  N'轉碼：',[dbo].[FormatNumber] (@sRolling/10000,4,0),'\n',
			SET @sContent = CONCAT(N'營運每日總匯 截至',CONVERT(VARCHAR(10),@sThisDayEndDateTime,20), ' :',@sNewLine, 
						N'全日總上下數(離場)：',CONCAT(IIF(@sThisDayTotalWinLossHKD_Off > 0,N'客上 ',N'客下'), [dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_Off)/10000,4,0)),@sNewLine,
						N'全日總上下數(未離場)：',CONCAT(IIF(@sThisDayTotalWinLossHKD_On > 0,N'客上 ',N'客下 '), [dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_On)/10000,4,0)),@sNewLine,
						N'全日總上下數(結算)： ',CONCAT(IIF(@sThisDayTotalWinLossHKD_Settle > 0,N'客上 ',N'客下'),[dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_Settle)/10000,4,0)),@sNewLine,
						N'全日總轉碼(離場)：',[dbo].[FormatNumber] (@sThisDayTotalRollingHKD_Off/10000,4,0),@sNewLine,
						N'全日總轉碼(未離場)：',[dbo].[FormatNumber] (@sThisDayTotalRollingHKD_On/10000,4,0),@sNewLine,
						N'全日總轉碼(結算)：',[dbo].[FormatNumber](@sThisDayTotalRollingHKD_Settle/10000,4,0),@sNewLine,
						N'全日總轉碼(Total)：',[dbo].[FormatNumber] ((ISNULL(@sThisDayTotalRollingHKD_Off,0) + ISNULL(@sThisDayTotalRollingHKD_On,0) + ISNULL(@sThisDayTotalRollingHKD_Settle,0))/10000,4,0),@sNewLine,@sNewLine,
						--拼全月的字符串
					    N'全月總上下數(離場)：',CONCAT(IIF(@sThisMonthTotalWinLossHKD_Off > 0,N'客上 ',N'客下'),[dbo].[FormatNumber] (ABS(@sThisMonthTotalWinLossHKD_Off)/10000,4,0)),@sNewLine,
			            N'全月總上下數(未離場)：',CONCAT(IIF(@sThisMonthTotalWinLossHKD_On > 0,N'客上 ',N'客下'),[dbo].[FormatNumber] (ABS(@sThisMonthTotalWinLossHKD_On)/10000,4,0)),@sNewLine,
						N'全月總上下數(結算)：',CONCAT(IIF(@sThisMonthTotalWinLossHKD_Settle > 0,N'客上 ',N'客下'),[dbo].[FormatNumber](ABS(@sThisMonthTotalWinLossHKD_Settle)/10000,4,0)),@sNewLine,
					    N'全月總轉碼(離場)：',[dbo].[FormatNumber](@sThisMonthTotalRollingHKD_Off/10000,4,0),@sNewLine,
				        N'全月總轉碼(未離場)：',[dbo].[FormatNumber](@sThisDayTotalRollingHKD_On/10000,4,0),@sNewLine,
						N'全月總轉碼(結算)：',[dbo].[FormatNumber](@sThisMonthTotalRollingHKD_Settle/10000,4,0),@sNewLine,
						N'全月總轉碼(Total)：',[dbo].[FormatNumber]((ISNUll(@sThisMonthTotalRollingHKD_Off,0)+ISNULL(@sThisDayTotalRollingHKD_On,0) + ISNULL(@sThisMonthTotalRollingHKD_Settle,0))/10000,4,0),@sNewLine,@sNewLine,
						N'截數時間: ', CONVERT(VARCHAR(16),@sThisDayEndDateTime,20),@sNewLine
						
						);

				PRINT(@sContent)
						

		END
		ELSE IF (@sType = 'ByShift')
		BEGIN

			/*2018-07-06 14:22
			1. By 更(每8小時一更)

				營運每日總匯 截至2018-06-28 :
				本更總上下數(離場)：客下1234.00 <-- 字眼由全日改成本更
				本更總上下數(未離場)：客下1234.00 <-- 字眼由全日改成本更, 要把結算的部份exclude
				本更總上下數(結算)：客下1234.00 <-- 新加的, 把結算的獨立出來顯示
				本更總轉碼(離場)：8000.00 <-- 字眼由全日改成本更
				本更總轉碼(未離場)：8000.00 <-- 字眼由全日改成本更, 要把結算的部份exclude
				本更總轉碼(結算)：8000.00 <-- 新加的, 把結算的獨立出來顯示
				本更總轉碼(Total) : 24000.00 <-- 用離場 + 未離場 + 結算

				截數時間: 2018-06-28 xx:xx
			*/
			---全日的
			INSERT INTO @sThisDayOpsTotalWinLossRolling 
				EXEC [spq].[GetOpsTotalWinLossRollingByDate] @pFxRateXML,@sThisDayStartDateTime, @sThisDayEndDateTime;

			---獲取全日的數據
			SELECT @sThisDayTotalRollingHKD_On = wTotalRollingHKD_On,
			       @sThisDayTotalRollingHKD_Off = wTotalRollingHKD_Off,
				   @sThisDayTotalWinLossHKD_On = wTotalWinLossHKD_On,
				   @sThisDayTotalWinLossHKD_Off = wTotalWinLossHKD_Off,
				   @sThisDayTotalRollingHKD_Settle = wTotalRollingHKD_Settle,
				   @sThisDayTotalWinLossHKD_Settle = wTotalWinLossHKD_Settle
			    FROM @sThisDayOpsTotalWinLossRolling
			---拼全日的字符串
				SET @sContent = CONCAT(N'營運每日總匯 截至',CONVERT(VARCHAR(10),@sThisDayEndDateTime,20), ':',@sNewLine, 
						N'本更總上下數(離場)：',CONCAT(IIF(@sThisDayTotalWinLossHKD_Off > 0,N'客上 ',N'客下'), [dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_Off)/10000,4,0)),@sNewLine,
						N'本更總上下數(未離場)：',CONCAT(IIF(@sThisDayTotalWinLossHKD_On > 0,N'客上 ',N'客下'), [dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_On)/10000,4,0)),@sNewLine,
						N'本更總上下數(結算)：',CONCAT(IIF(@sThisDayTotalWinLossHKD_Settle > 0,N'客上 ',N'客下'),[dbo].[FormatNumber] (ABS(@sThisDayTotalWinLossHKD_Settle)/10000,4,0)),@sNewLine,
						N'本更總轉碼(離場)：',[dbo].[FormatNumber] (@sThisDayTotalRollingHKD_Off/10000,4,0),@sNewLine,
						N'本更總轉碼(未離場)：',[dbo].[FormatNumber] (@sThisDayTotalRollingHKD_On/10000,4,0),@sNewLine,
						N'本更總轉碼(結算)：',[dbo].[FormatNumber](@sThisDayTotalRollingHKD_Settle/10000,4,0),@sNewLine,
				    	N'本更總轉碼(Total)：',[dbo].[FormatNumber] ((ISNULL(@sThisDayTotalRollingHKD_Off,0) + ISNULL(@sThisDayTotalRollingHKD_On,0) + ISNULL(@sThisDayTotalRollingHKD_Settle,0))/10000,4,0),@sNewLine,@sNewLine,
						N'截數時間: ', CONVERT(VARCHAR(16),@sThisDayEndDateTime,20),@sNewLine
						);


				PRINT(@sContent)
		END	
		

		SET @sPostData = CONCAT('text=',@sContent,'&group_id=',@sGroupId,'&token=', @sToken)
			
		IF (ISNULL(@sGroupId, '') <> '')
        BEGIN                                           
            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'OpsTotalWinLossRollingToOpsMan', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
        END;
			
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
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSetOpsDateParam') IS NOT NULL
		DROP TABLE #sDataSetOpsDateParam;
	
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate;
END
GO
