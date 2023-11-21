SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GenTeleBetMonitoringSMS] (
	/*
		declare @sxml xml,
				@sErrCode	INT = 0,
				@sErrMsg	NVARCHAR(200)
		set @sxml = convert(xml,N'<DataSet><Record wGamingType="EASYBET" wConditionType="CAPTIMES" wConditionAmt="10" wSessionID="111111" wCustID="AA9999-0011" wStartDateTime="2018-07-20 03:24:00.000000" wCapitalAmt="1000000" wWinLossAmt="25000000" wFollowUserID="300197"/></DataSet>')
		exec [apiGet].[SCM_GenTeleBetMonitoringSMS] @sxml, @sErrCode OUTPUT, @sErrMsg OUTPUT
	*/
	@pXML			XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE  @sBeginTranCount		INT = 0,
			 @sDocHandle			INT,
			 @sRecCount				INT = 0,
	         @sRecIndex				INT = 1,

			 @sMainCompNo			INT = 99 ,
			 @sURL					NVARCHAR(3000),
			 @sGroupId				NVARCHAR(3000),
			 @sTemplate_Org			NVARCHAR(MAX) = '',
			 @sTemplate_New			NVARCHAR(MAX) = '',
			 @sTemplateArticle_Org	NVARCHAR(MAX) = '',
			 @sTemplateArticle_New	NVARCHAR(MAX) = '',
			 @sContent				NVARCHAR(MAX) = '',
			 @sNewLine				CHAR(2) = CHAR(13) + CHAR(10),
			 @sIndent				CHAR(2) = CHAR(9),


			 @sGamingType			VARCHAR(10), 
			 @sConditionType		VARCHAR(15),  --CAPTIMES(本金倍數)/WINCOUNT(客人連贏次數)/WINAMOUNT(客上金額)
			 @sConditionAmt			DECIMAL(18,4), 
			 @sSessionID			BIGINT,
			 @sCustID				VARCHAR(25), 
			 @sStartDateTime		DATETIME2(7), 
			 @sCapitalAmt			DECIMAL(18,4), 
			 @sWinLossAmt			DECIMAL(18,4), 
			 @sFollowUserID			NVARCHAR(30),
			 @sCurrCode				VARCHAR(3),
			 @sLineGrpCompCName		NVARCHAR(40),
			 @sAgentCodeIn			VARCHAR(14),
			 @sAgentCName			NVARCHAR(30),
			 @sAgentCode_Display	NVARCHAR(30),
			 @sRatio				NUMERIC(18,4) = 0,
			 @sCustCName			NVARCHAR(30),

			 @sPreviewContext		NVARCHAR(MAX) = ''

	--SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wStartDateTime), 
	    *
	INTO
	    #sDataSetTebeBet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wGamingType VARCHAR(10), wConditionType VARCHAR(15), wConditionAmt DECIMAL(18,4), wSessionID BIGINT, wCustID VARCHAR(25), wStartDateTime DATETIME2(7), 
		wCapitalAmt DECIMAL(18,4), wWinLossAmt DECIMAL(18,4), wFollowUserID NVARCHAR(30)
	)

	BEGIN TRY
		
		SET @sTemplate_Org = N'{"token":"<token>",<cr>';	
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"sender":"<sender>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"names":"<names>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"group_id": "<group_id>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title":"<title>",<cr>'); 
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title_font_color":"<title_font_color>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title_bg_color":"<title_bg_color>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"time":"<time>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"articles":[<articles>]}');

        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<cr>', @sNewLine);

		SET @sTemplateArticle_Org = N'{<cr>';
		SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"title":"<title>",<cr>');
        SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"title_font_color":"<title_font_color>",<cr>');	
        SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"title_bg_color":"<title_bg_color>",<cr>');
        SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"image_url":"<image_url>",<cr>');
        SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"preview":"<preview>",<cr>');
        SET @sTemplateArticle_Org = CONCAT(@sTemplateArticle_Org, '<tb>"body":"<body>"<cr>}');	

		SET @sTemplateArticle_Org = REPLACE(@sTemplateArticle_Org, '<tb>', @sIndent);
        SET @sTemplateArticle_Org = REPLACE(@sTemplateArticle_Org, '<cr>', @sNewLine);

		SET @sTemplate_New = @sTemplate_Org;
		SET @sTemplateArticle_New = @sTemplateArticle_Org;

		SELECT @sURL = wValue
		FROM dbo.mSysTable
		WHERE wItemCode = 'TELEBET_MONITORING_SMS_URL'

		SELECT @sGroupId = wValue
		FROM dbo.mSysTable
		WHERE wItemCode = 'TELEBET_MONITORING_SMS_GROUPID'

		SELECT @sRecCount = COUNT(1) FROM #sDataSetTebeBet

		WHILE @sRecIndex <= @sRecCount BEGIN

			SELECT @sGamingType = wGamingType, @sConditionType = wConditionType, @sConditionAmt = wConditionAmt, @sSessionID = wSessionID, @sCustID = wCustID, @sStartDateTime = wStartDateTime,
				   @sCapitalAmt = wCapitalAmt, @sWinLossAmt = wWinLossAmt, @sFollowUserID = wFollowUserID
			FROM #sDataSetTebeBet
			WHERE wRowNum = @sRecIndex

			IF @sGamingType = 'SCM'
			BEGIN
				SELECT @sLineGrpCompCName = mcl.wLineGrpCompCName
				FROM dbo.mCustomerTelebetLog mctl
				LEFT JOIN dbo.mCompanyLineGrp mcl ON mcl.wCompNo = mctl.wCompNo AND mcl.wCageCodeIn = mctl.wCageCodeIn AND mcl.wExpireYearMth = '' AND mcl.wLineGrp = ''
				WHERE wSessionID = @sSessionID AND mctl.wType = 'CUSTLOG'

				SELECT TOP 1 @sCurrCode = mctl.wCurrCode
				FROM dbo.mCustomerTelebetLog mctl
				WHERE wSessionID = @sSessionID AND mctl.wType IN ('BUYCHIP','BUYCHIPONCE') AND mctl.wCurrCode IS NOT NULL

				SELECT @sRatio = ebpta.wRatio 
				FROM dbo.eBPlayTran ebpt
				INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wAgentCodeIn = ebpt.wAgentCodeIn AND ebpta.wBPlayTranRID = ebpt.RowID
				WHERE ebpt.wTelebetSessionID = @sSessionID
			END
			ELSE IF @sGamingType = 'EASYBET'
			BEGIN
				SELECT @sLineGrpCompCName = mcl.wLineGrpCompCName, @sCurrCode = ett.wCurrCode, @sRatio = ett.wRatio
				FROM dbo.eTelebetTran ett
				LEFT JOIN dbo.mCompanyLineGrp mcl ON mcl.wCompNo = ett.wCompNo AND mcl.wCageCodeIn = ett.wCageCodeIn AND mcl.wExpireYearMth = '' AND mcl.wLineGrp = ''
				WHERE wSessionID = @sSessionID
			END

			SELECT @sAgentCodeIn = ma.wAgentCodeIn, @sAgentCName = ma.wCName, @sAgentCode_Display = ma.wAgentCode_Display, @sCustCName = mc.wCustCName
			FROM dbo.mCustomer mc
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mc.wAgentCodeIn
			WHERE wTelbCustomerID =  @sCustID

			SET @sContent = CONCAT(
								   N'在場：',@sLineGrpCompCName,'\n',
								   CONCAT('[',@sAgentCode_Display,'](rollsmary://',@sAgentCodeIn,')',@sAgentCName),'\n',
								   N'客人姓名：',@sCustCName,'\n',
								   N'登入名稱：',@sCustID,'\n',
								   N'開始時間：',CONVERT(VARCHAR(10), CONVERT(DATETIME, @sStartDateTime, 0), 101) + ' '+ CONVERT(VARCHAR(5),CONVERT(DATETIME, @sStartDateTime, 0), 108),'\n',
								   N'本金：',CONCAT([dbo].[FormatNumber] (@sCapitalAmt/10000,4,0),N' 萬 ',@sCurrCode),'\n',
								   N'佔成：',CONCAT(CAST(CONVERT(FLOAT, ISNULL(@sRatio,0)) as VARCHAR(10)),N'%'),'\n',
								   CONCAT(IIF(@sWinLossAmt > 0,N'客上：',N'客下：'), [dbo].[FormatNumber] (ABS(@sWinLossAmt)/10000,4,0), N' 萬 ', @sCurrCode, N' 點數'),'\n\n',
								   N'跟單員工：',@sFollowUserID
							       )

			SET @sTemplate_New = REPLACE(@sTemplate_New, '<token>', '4f022cc8c8b0cb221f4082b7cb2d750a');
			SET @sTemplate_New = REPLACE(@sTemplate_New, '"<sender>"', 'null');
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<names>', '');	
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<group_id>', @sGroupId);	
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<title>',CONCAT(N'[',CASE @sGamingType WHEN 'SCM' THEN N'電投'
																								 WHEN 'EASYBET' THEN N'好e投'
																								 ELSE N'' END, '][', 
																			   CASE @sConditionType WHEN 'CAPTIMES' THEN CONCAT(N'客人本金',[dbo].[FormatNumber] (@sConditionAmt,4,0),N'倍')
																									WHEN 'WINCOUNT' THEN CONCAT(N'客人連贏',[dbo].[FormatNumber] (@sConditionAmt,4,0),N'口')
																									WHEN 'WINAMOUNT' THEN CONCAT(N'客上',[dbo].[FormatNumber] (@sConditionAmt/10000,4,0),N'萬點數')
																								ELSE N'' END, ']')); 
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_font_color>', CASE WHEN @sConditionType IN ('CAPTIMES','WINCOUNT') THEN N'#5A5A59'
																					WHEN @sConditionType = 'WINAMOUNT' THEN N'#8B3A4A'
																					ELSE N'' END); 
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_bg_color>', CASE WHEN @sConditionType IN ('CAPTIMES','WINCOUNT') THEN N'#FDA172'
																				  WHEN @sConditionType = 'WINAMOUNT' THEN N'#D89191'
																				  ELSE N'' END); 
			SET @sTemplate_New = REPLACE(@sTemplate_New, '<time>', CONVERT(VARCHAR(16), GETDATE(), 120));
		
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title>', CONCAT(IIF(@sWinLossAmt > 0,N'客上：',N'客下：'), [dbo].[FormatNumber] (ABS(@sWinLossAmt)/10000,4,0), N' 萬 ', @sCurrCode, N' 點數')); 
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title_font_color>', '#5A5A59');
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title_bg_color>', IIF(@sWinLossAmt >= 0, '#F9E1E1','#DAEAD4'));
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<image_url>', '');	

			SET @sPreviewContext = REPLACE(@sContent,CONCAT('(rollsmary://',@sAgentCodeIn,')'),'')
			SET @sPreviewContext = REPLACE(@sPreviewContext,CONCAT('[',@sAgentCode_Display,']'), @sAgentCode_Display)
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<preview>',@sPreviewContext);
			SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<body>',@sContent);

			SET @sTemplate_New = REPLACE(@sTemplate_New, '<articles>', @sTemplateArticle_New);	

			IF (ISNULL(@sGroupId, '') <> '')
			BEGIN                                           
				EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'TeleBetMonitoringSMS', @pQueryStr = @sURL, @pPostData = @sTemplate_New, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;
			END;

			SET @sRecIndex = @sRecIndex + 1;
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

	IF OBJECT_ID('tempdb..#sDataSetTebeBet') IS NOT NULL
	DROP TABLE #sDataSetTebeBet
END
GO
