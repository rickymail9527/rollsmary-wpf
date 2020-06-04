SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOpTeleBetMonitoringSMS](
/*
	版面:  2018-09-07 OP#21797,營運電投轉枱追蹤訊息, 參考sp:[spa].[SetProcessOperateTableHisSMS]
	Remark:  用于eQueue Call,  用于生成SMS到eApiLog

	DECLARE @pXML XML,
		@pErrCode INT,
		@pErrMsg NVARCHAR(200);
	SET @pXML = CONVERT(XML,N'<DataSet><Record wGameSite="19" wAgentCodeIn="1000010226" wIntroducer="1000010233" wCapitalSMSStr="30 + 5" 
						wCapitalCurrCode="HKD" wOnTableCapitalAmt="100000.0000" wCapital="300000.0000" wSMSType="ADDCAPITAL" wCapitalSMS_HKD_CompStr="35" 
						wSettleCurrCode="HKD" wCapitalToCompFxRate="1.0000" wMutiplyPercentage="100.0000" wCommRate="2.2000" wCompPortionStr="5號 100%/24" 
						wWinLoss="0.0000" wRolling="0.0000" wOpRefNo="YTA101580" wOpStatus="OPEN" wTelbCustomerID="AA9999-0011" wTableName="2301" wSeatID="12"/></DataSet>')
	EXEC [spa].[SetProcessOpTeleBetMonitoringSMS] @pXML,@pErrCode OUTPUT,@pErrMsg OUTPUT
*/
	@pXML		    XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount			INT = 0,
	    @sRowID						BIGINT = 0,
	    @sDocHandle					INT,
		@sMainCompNo				INT = 99 ,
		@sURL						NVARCHAR(3000),
		@sGroupId					NVARCHAR(3000),
		@sPostData					NVARCHAR(MAX) = '',
		@sContent					NVARCHAR(MAX) = '',
		@sNewLine					CHAR(2) = CHAR(13) + CHAR(10),
		@sIndent					CHAR(2) = CHAR(9),

		@sSettleCurrCodeToHKDFxRate	NUMERIC(18,4)


	--SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	CREATE TABLE #sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS(
		wGameSite						VARCHAR(30),
		wExternalAgentCodeName			NVARCHAR(100),
		wAgentCodeIn					VARCHAR(14),
		wIntroducer						VARCHAR(14),
		wCapitalSMSStr					VARCHAR(200),
		wCapitalCurrCode				VARCHAR(3),
		wOnTableCapitalAmt				NUMERIC(18,4),
		wCapital						NUMERIC(18,4),
		wSMSType						VARCHAR(15),
		wCapitalSMS_HKD_CompStr			VARCHAR(200),
		wSettleCurrCode					VARCHAR(3),
		wCapitalToCompFxRate			NUMERIC(18,4),
		wMutiplyPercentage				NUMERIC(18,4),
		wCommRate						NUMERIC(18,4),
		wCompPortionStr					NVARCHAR(300),
		wWinLoss						NUMERIC(18,4),
		wRolling						NUMERIC(18,4),
		wOpRefNo						VARCHAR(20),
		wOpStatus						VARCHAR(15),
		wTelbCustomerID					VARCHAR(30),
		wTableName						NVARCHAR(50),
		wSeatID							INT
	)

	INSERT INTO #sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS (wGameSite, wExternalAgentCodeName, wAgentCodeIn, wIntroducer, wCapitalSMSStr, wCapitalCurrCode,
	                                                                  wOnTableCapitalAmt, wCapital, wSMSType, wCapitalSMS_HKD_CompStr, wSettleCurrCode,
	                                                                  wCapitalToCompFxRate, wMutiplyPercentage, wCommRate,
	                                                                  wCompPortionStr, wWinLoss, wRolling, wOpRefNo, wOpStatus, wTelbCustomerID, wTableName, wSeatID)
	SELECT wGameSite, wExternalAgentCodeName, wAgentCodeIn, wIntroducer, wCapitalSMSStr, wCapitalCurrCode,
	        wOnTableCapitalAmt, wCapital, wSMSType, wCapitalSMS_HKD_CompStr, wSettleCurrCode,
	        wCapitalToCompFxRate, wMutiplyPercentage, wCommRate,
	        wCompPortionStr, wWinLoss, wRolling, wOpRefNo, wOpStatus, wTelbCustomerID, wTableName, wSeatID
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wGameSite						VARCHAR(30),
		wExternalAgentCodeName			NVARCHAR(100),
		wAgentCodeIn					VARCHAR(14),
		wIntroducer						VARCHAR(14),
		wCapitalSMSStr					VARCHAR(200),
		wCapitalCurrCode				VARCHAR(3),
		wOnTableCapitalAmt				NUMERIC(18,4),
		wCapital						NUMERIC(18,4),
		wSMSType						VARCHAR(15),
		wCapitalSMS_HKD_CompStr			VARCHAR(200),
		wSettleCurrCode					VARCHAR(3),
		wCapitalToCompFxRate			NUMERIC(18,4),
		wMutiplyPercentage				NUMERIC(18,4),
		wCommRate						NUMERIC(18,4),
		wCompPortionStr					NVARCHAR(300),
		wWinLoss						NUMERIC(18,4),
		wRolling						NUMERIC(18,4),
		wOpRefNo						VARCHAR(20),
		wOpStatus						VARCHAR(15),
		wTelbCustomerID					VARCHAR(30),
		wTableName						NVARCHAR(50),
		wSeatID							INT
	);

	BEGIN TRY
		SELECT @sURL = mst.wValue
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'SMS_SUNPEOPLE_OPSMAN_URL'

		SELECT @sGroupId = mst.wValue
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'OP_TELEBET_MONITORING_SMS_GROUPID'

		SELECT @sSettleCurrCodeToHKDFxRate = c.wFxRate
		FROM #sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS ds
		LEFT JOIN dbo.fnGetCurrListByDate('','HKD',NULL) c ON c.wCurr = ds.wSettleCurrCode

		SELECT @sContent = CONCAT(CASE ds.wOpStatus WHEN 'OPEN' THEN N'[開場]'
													WHEN 'CLOSE' THEN N'[離場]' 
													WHEN 'TRANSTABLE' THEN N'[轉台]'
													WHEN 'ADDCAPITAL' THEN N'加彩'
													WHEN 'OPENCONT' THEN N'續場開場'
													WHEN 'CLOSECONT' THEN N'續場離場'
													ELSE '' END, @sNewLine, 
							   N'地點：',lu.wTitle, @sNewLine, 
							   N'交易編號：',ds.wOpRefNo,@sNewLine,
							   N'出碼戶：',IIF(ISNULL(ds.wExternalAgentCodeName,'') = '', CONCAT(ma.wAgentCode_Display,' ',ma.wCName) ,ds.wExternalAgentCodeName),@sNewLine,
							   N'來貨戶口：',CONCAT(mai.wAgentCode_Display,' ',mai.wCName),@sNewLine,
							   N'本金：',CONCAT(ds.wCapitalSMSStr,' ',mccap.wCName,IIF(ds.wOnTableCapitalAmt <> ds.wCapital AND ds.wSMSType <> 'ADDCAPITAL',CONCAT(N'(出碼本金：',[dbo].[FormatNumber] (ds.wOnTableCapitalAmt/10000,4,0),N')'),''), --加彩是不需要顯示出碼本金的
										 IIF(ds.wCapitalCurrCode <> 'HKD',CONCAT('(',ds.wCapitalSMS_HKD_CompStr,' ',mcsett.wCName,')'),'')),@sNewLine,
							   N'匯率：',CONCAT('1',mccap.wCName,'=',[dbo].[FormatNumber] (ds.wCapitalToCompFxRate,4,0),mcsett.wCName,'(',mcsett.wCName,N'匯率',[dbo].[FormatNumber] (@sSettleCurrCodeToHKDFxRate,4,0),')'),@sNewLine,
							   N'成數：',CONCAT(N'提交',CAST(CONVERT(FLOAT, ds.wMutiplyPercentage) as varchar(10)),'%','/',CAST(CONVERT(FLOAT, ds.wCommRate) as varchar(10))),@sNewLine,
							   N'佔成：',ds.wCompPortionStr,@sNewLine,
							   N'上下數：',IIF(ds.wSMSType IN ('CLOSE','SETTLE_CU'),CONCAT(IIF(ds.wWinLoss > 0,N'客上 ',N'客下 '), [dbo].[FormatNumber] (ABS(ds.wWinLoss)/10000,4,0)),''),@sNewLine,
							   N'轉碼數：',IIF(ds.wSMSType IN ('CLOSE','SETTLE_CU'),[dbo].[FormatNumber] (ds.wRolling/10000,4,0),''),@sNewLine,@sNewLine,
							   N'電投戶口：',ds.wTelbCustomerID, @sNewLine,
							   N'枱號：',ds.wTableName, @sNewLine,
							   N'座位：', IIF(ISNULL(ds.wSeatID,0) = 0,'-',CAST(ds.wSeatID AS VARCHAR(10)))
							   )
		FROM #sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS ds
		INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ds.wAgentCodeIn
		INNER JOIN dbo.mAgent mai WITH(NOLOCK) ON mai.wAgentCodeIn = ds.wIntroducer
		LEFT JOIN dbo.mLookUp lu WITH(NOLOCK) ON lu.wCode = ds.wGameSite AND lu.wType = 'OPERATESITE' AND lu.wActive = 'Y'
		LEFT JOIN dbo.mCurrency mccap WITH(NOLOCK) ON mccap.wCurrCode = ds.wCapitalCurrCode
		LEFT JOIN dbo.mCurrency mcsett WITH(NOLOCK) ON mcsett.wCurrCode = ds.wSettleCurrCode



		SET @sPostData = CONCAT('text=',@sContent,'&group_id=',@sGroupId,'&token=3c965f6dc63b54041a5b0ae10e193a87')
			
		IF (ISNULL(@sGroupId, '') <> '')
        BEGIN                                           
            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'OpTeleBetMonitoringSMSToOpsMan', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;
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
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessOpsTotalWinLossRollingByDateSMS;
END
GO
