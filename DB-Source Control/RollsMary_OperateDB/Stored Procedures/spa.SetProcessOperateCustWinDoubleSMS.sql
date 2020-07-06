SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOperateCustWinDoubleSMS](
	/*
		版面: OP#38774,營運SMS - 客上2倍SMS報數

		DECLARE @sErrCode INT,
			    @sErrMsg NVARCHAR(200),
			    @sXML XML

		SET @sXML = '<DataSet>
					  <Record wTableName="mAgent" wKey="1000010209" wValueFirst="戶口姓名AA2" wValueSecond="(AA) 001組 2" wValueThird="001組 2" />
					  <Record wTableName="mAgent" wKey="1000010224" wValueFirst="戶口姓名AA4" wValueSecond="(AA) 001組 4" wValueThird="001組 4" />
					  <Record wTableName="mCurrencyPeriod" wKey="AUD" wValueFirst="5.297500" />
					  <Record wTableName="mCurrencyPeriod" wKey="CNY" wValueFirst="1.060445" />
					  <Record wTableName="mCurrencyPeriod" wKey="HKD" wValueFirst="1.000000" />
					  <Record wTableName="mCurrencyPeriod" wKey="JPY" wValueFirst="0.070000" />
					  <Record wTableName="mCurrencyPeriod" wKey="KRW" wValueFirst="0.007246" />
					  <Record wTableName="mCurrencyPeriod" wKey="MYR" wValueFirst="1.000000" />
					  <Record wTableName="mCurrencyPeriod" wKey="PHP" wValueFirst="0.151400" />
					  <Record wTableName="mCurrencyPeriod" wKey="SGD" wValueFirst="0.151860" />
					  <Record wTableName="mCurrencyPeriod" wKey="TWD" wValueFirst="0.240000" />
					  <Record wTableName="mCurrencyPeriod" wKey="USD" wValueFirst="7.800000" />
					  <Record wTableName="mCurrencyPeriod" wKey="VND" wValueFirst="0.000325" />
					  <Record wTableName="mSysTable" wKey="OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID" wValueFirst="=bw56E" />
					  <Record wTableName="mSysTable" wKey="SMS_SUNPEOPLE_OPSMAN_TOKEN" wValueFirst="007f6c988553e05a49e129099e969a90" />
					  <Record wTableName="mSysTable" wKey="SMS_SUNPEOPLE_OPSMAN_URL" wValueFirst="http://api.ops-man.com/api/rtm/message" />
					</DataSet>'

		EXEC [spa].[SetProcessOperateCustWinDoubleSMS] 'YTA100343', @sXML, @sErrCode OUTPUT, @sErrMsg OUTPUT

		--2020-07-03 修改OPSMAN SUNPEOPLE的Token到mSysTable,因為uat和Live不同
	*/
	@pRefNo			VARCHAR(20),
	@pXML		    XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle					INT,
			@sMainCompNo				INT = 99,
			@sNow						DATETIME2(7) = dbo.fnUTC8Now(),

			@sAPILogErrMsg				NVARCHAR(2000) ,
			@sAPILogRtnCode				INT ,
			@sURL						NVARCHAR(3000),
			@sToken						NVARCHAR(3000),
			@sGroupId					NVARCHAR(3000),
			@sNewLine					CHAR(2) = CHAR(13) + CHAR(10),
			@sAgentMessage				NVARCHAR(MAX) = '',
			@sContent					NVARCHAR(MAX) = '',
			@sPostData					NVARCHAR(MAX) = '',

			@sMinOrgCapitalHKD_10K		NUMERIC(18,0) = 0,
			@sMaxOrgCapitalHKD_10K		NUMERIC(18,0) = 0,
			@sRollingHKD_10K			NUMERIC(18,0) = 0,
			@sWinLossHKD_10K			NUMERIC(18,0) = 0,
			@sRealWinLossHKD_10K		NUMERIC(18,0) = 0,
			@sCustCName					NVARCHAR(50) = ''

	DECLARE @sRefNoList TABLE(
		wOperateTranRID BIGINT,
		wRefNo VARCHAR(20)
	)
	
	DECLARE @sAgentList TABLE(
		wAgentCodeIn VARCHAR(14),
		wAgentCName NVARCHAR(50),
		wAgentCode_Display NVARCHAR(30)
	)

	DECLARE @sCurrRate TABLE(
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6)
	)
		
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
		
	SELECT
		*
	INTO
		#sDataSet_SetProcessOperateCustWinDoubleSMS
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wTableName   VARCHAR(30),
	    wKey		 VARCHAR(50),
		wValueFirst  NVARCHAR(100),
		wValueSecond NVARCHAR(100),
		wValueThird  NVARCHAR(100)
	)

	BEGIN TRY
		IF ISNULL(@pRefNo,'') <> ''
		BEGIN 
			INSERT INTO @sAgentList
			(
			    wAgentCodeIn,
			    wAgentCName,
			    wAgentCode_Display
			)
			SELECT ds.wKey,
				   ds.wValueFirst,
				   ds.wValueSecond
			FROM #sDataSet_SetProcessOperateCustWinDoubleSMS ds
			WHERE ds.wTableName = 'mAgent'

			INSERT INTO @sCurrRate
			(
			    wCurrCode,
			    wFxRate
			)
			SELECT ds.wKey,
				   CONVERT(NUMERIC(12,6),ds.wValueFirst)
			FROM #sDataSet_SetProcessOperateCustWinDoubleSMS ds
			WHERE ds.wTableName = 'mCurrencyPeriod'

			SELECT @sURL = ds.wValueFirst
			FROM #sDataSet_SetProcessOperateCustWinDoubleSMS ds
			WHERE ds.wTableName = 'mSysTable' AND
				  ds.wKey = 'SMS_SUNPEOPLE_OPSMAN_URL'

			SELECT @sToken = ds.wValueFirst
			FROM #sDataSet_SetProcessOperateCustWinDoubleSMS ds
			WHERE ds.wTableName = 'mSysTable' AND
				  ds.wKey = 'SMS_SUNPEOPLE_OPSMAN_TOKEN'

			SELECT @sGroupId = ds.wValueFirst
			FROM #sDataSet_SetProcessOperateCustWinDoubleSMS ds
			WHERE ds.wTableName = 'mSysTable' AND
				  ds.wKey = 'OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID'

			IF EXISTS(SELECT 1 FROM dbo.eOperateTranTrip eott WHERE eott.wOperateRefNo = @pRefNo AND eott.wStatus = 'A')
			BEGIN
				;WITH cteTripGroupNo AS(
					SELECT eott.wTripGroupNo
					FROM dbo.eOperateTranTrip eott
					WHERE eott.wOperateRefNo = @pRefNo AND 
							eott.wStatus = 'A'
					GROUP BY eott.wTripGroupNo
				)
				INSERT INTO @sRefNoList
				(
					wOperateTranRID,
					wRefNo
				)
				SELECT eot.RowID, eot.wRefNo
				FROM dbo.eOperateTranTrip eott
				INNER JOIN cteTripGroupNo ctgn ON ctgn.wTripGroupNo = eott.wTripGroupNo
				INNER JOIN dbo.eOperateTran eot ON eot.wRefNo = eott.wOperateRefNo
				WHERE eott.wStatus = 'A'
				GROUP BY eot.RowID, eot.wRefNo
			END
			ELSE
			BEGIN
				INSERT INTO @sRefNoList
				(
					wOperateTranRID,
					wRefNo
				)
				SELECT eot.RowID,
						eot.wRefNo
				FROM dbo.eOperateTran eot
				WHERE eot.wRefNo = @pRefNo
			END

			SELECT @sCustCName = ISNULL(mc.wCustCName,eot.wCustCName)
			FROM dbo.eOperateTran eot
			INNER JOIN dbo.mCustomer mc ON mc.RowID = eot.wCustomerRID
			WHERE eot.wRefNo = @pRefNo

			--戶口信息、來貨人、成數
			;WITH cteOperateTranDtl AS(
				SELECT eotd.wAgentCodeIn,
					   al.wAgentCode_Display,
					   al.wAgentCName,
					   eotd.wIntroducer, 
					   ali.wAgentCode_Display AS wIntroducer_AgentCode_Display,
					   ali.wAgentCName AS wIntroducer_AgentCName,
					   MIN(eotd.wMutiplyPercentage) AS wMinMutiplyPercentage, 
					   MAX(eotd.wMutiplyPercentage) AS wMaxMutiplyPercentage, 
					   MIN(eotd.wCommRate) AS wMinCommRate,
					   MAX(eotd.wCommRate) AS wMaxCommRate
				FROM @sRefNoList srnl
				INNER JOIN dbo.eOperateTranDtl eotd ON eotd.wOperateTranRID = srnl.wOperateTranRID
				LEFT JOIN @sAgentList al ON al.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN @sAgentList ali ON ali.wAgentCodeIn = eotd.wIntroducer
				WHERE eotd.wStatusOperate = '10'
				GROUP BY eotd.wAgentCodeIn, al.wAgentCode_Display, al.wAgentCName, eotd.wIntroducer, ali.wAgentCode_Display, ali.wAgentCName
			),cteAgentMessage AS(
				SELECT ROW_NUMBER() OVER(ORDER BY cotd.wAgentCode_Display, cotd.wAgentCName, cotd.wIntroducer_AgentCode_Display, cotd.wIntroducer_AgentCName) AS wRowNum,
					   CONCAT(N'戶口：', cotd.wAgentCode_Display, ' ', cotd.wAgentCName, @sNewLine,
					          N'來貨戶口：', cotd.wIntroducer_AgentCode_Display, ' ', cotd.wIntroducer_AgentCName, @sNewLine,
							  N'成數：提交', IIF(cotd.wMinMutiplyPercentage = cotd.wMaxMutiplyPercentage,[dbo].[FormatNumber](cotd.wMinMutiplyPercentage,4,0),CONCAT([dbo].[FormatNumber](cotd.wMinMutiplyPercentage,4,0),'-',[dbo].[FormatNumber](cotd.wMaxMutiplyPercentage,4,0))), '%/', IIF(cotd.wMinCommRate = cotd.wMaxCommRate, [dbo].[FormatNumber](cotd.wMinCommRate,4,0), CONCAT([dbo].[FormatNumber](cotd.wMinCommRate,4,0),'-',[dbo].[FormatNumber](cotd.wMaxCommRate,4,0))), @sNewLine, @sNewLine
						      ) AS wAgentMessage
				FROM cteOperateTranDtl cotd
			)
			SELECT @sAgentMessage = CONCAT(@sAgentMessage,cam.wAgentMessage)
			FROM cteAgentMessage cam
			ORDER BY cam.wRowNum 

			--本金、轉碼數、上下數
			SELECT @sMinOrgCapitalHKD_10K = FLOOR(ISNULL(MIN(eotd.wOrgCapital * ISNULL(scr.wFxRate,0))/10000,0)), -- 最小本金(不需要乘拖數)
				   @sMaxOrgCapitalHKD_10K = FLOOR(ISNULL(MAX(eotd.wOrgCapital * ISNULL(scr.wFxRate,0))/10000,0)), -- 最大本金(不需要乘拖數)
				   @sRollingHKD_10K = FLOOR(ISNULL(SUM(eotd.wRolling * (eotd.wMutiplyPercentage/100) * ISNULL(scr.wFxRate,0))/10000,0)), --轉碼數(需要乘拖數)
				   @sWinLossHKD_10K = FLOOR(ISNULL(SUM(eotd.wWinLoss * (eotd.wMutiplyPercentage/100) * ISNULL(scr.wFxRate,0))/10000,0)) --上下數(需要乘拖數)	   
			FROM @sRefNoList srnl
			INNER JOIN dbo.eOperateTranDtl eotd ON eotd.wOperateTranRID = srnl.wOperateTranRID
			LEFT JOIN @sCurrRate scr ON scr.wCurrCode = eotd.wSettleCurrCode
			WHERE eotd.wStatusOperate = '10'

			--上下數 + 佣金 (eOperateTranSettle在計算的過程中已經有乘拖數了)
			SELECT @sRealWinLossHKD_10K = FLOOR(ISNULL(SUM(eots.wRealWinLossHKD * ISNULL(scr.wFxRate,0))/10000,0)) --eots.wCommissionHKD並不是HKD，而是結算貨幣的金額
			FROM @sRefNoList srnl
			INNER JOIN dbo.eOperateTranSettle eots ON eots.wOperateTranRID = srnl.wOperateTranRID
			LEFT JOIN @sCurrRate scr ON scr.wCurrCode = eots.wSettleCurrCode
			WHERE eots.wType = 'TEMP_CUST' --只有手動離場臨時結算的時候才會有

			--上下數 + 佣金 > 本金的2倍才發送
			IF @sRealWinLossHKD_10K > 0 AND @sMinOrgCapitalHKD_10K > 0 AND (@sRealWinLossHKD_10K > @sMinOrgCapitalHKD_10K * 2)
			BEGIN
				SET @sContent = CONCAT(N'[【客上2倍以上訊息】](css://text?sp_text_color=#DF0E0D&sp_text_style=bold)', @sNewLine, 
									   N'客人：',@sCustCName,@sNewLine,
									   @sAgentMessage, --戶口信息、來貨人、成數
									   N'本金：[',IIF(@sMinOrgCapitalHKD_10K = @sMaxOrgCapitalHKD_10K,[dbo].[FormatNumber](@sMinOrgCapitalHKD_10K,0,0),CONCAT([dbo].[FormatNumber](@sMinOrgCapitalHKD_10K,0,0),'-',[dbo].[FormatNumber](@sMaxOrgCapitalHKD_10K,0,0))),N'萬](css://text?sp_text_color=#000000&sp_text_style=bold)HKD',@sNewLine,
									   N'總轉碼數：[',[dbo].[FormatNumber](@sRollingHKD_10K,0,0),N'萬](css://text?sp_text_color=#000000&sp_text_style=bold)HKD',@sNewLine,
									   N'總上下數：[客上',[dbo].[FormatNumber](@sWinLossHKD_10K,0,0),N'萬](css://text?sp_text_color=#DF0E0D&sp_text_style=bold)HKD',@sNewLine,
									   N'總上下數(包含佣金)：[客上',[dbo].[FormatNumber](@sRealWinLossHKD_10K,0,0),N'萬](css://text?sp_text_color=#DF0E0D&sp_text_style=bold)HKD',@sNewLine,@sNewLine,
									   N'發送時間：',FORMAT(@sNow,'yyyy-MM-dd hh:mm'),@sNewLine
									   )

				--SET @sPostData = CONCAT(N'{"names":"",',@sNewLine,
				--						N'"token":"3c965f6dc63b54041a5b0ae10e193a87",',@sNewLine,
				--						N'"sender":null,',@sNewLine,
				--						N'"text":"',@sContent,'",',@sNewLine,
				--						N'"group_id":'
				--						);

				SET @sPostData = CONCAT('text=',@sContent,'&group_id=',@sGroupId,'&token=', @sToken)
			
				IF (ISNULL(@sURL,'') <> '' AND ISNULL(@sGroupId, '') <> '' AND ISNULL(@sToken, '') <> '')
				BEGIN                                           
					EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'OperateCustWinDoubleSMSToOpsMan', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
				END;
			END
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
	        
		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)
			
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		-- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessOperateCustWinDoubleSMS') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessOperateCustWinDoubleSMS

END


GO
