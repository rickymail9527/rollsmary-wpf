SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOperateTableHisSMS](
	/*
		版面:	OP#19876-->OP#20377,營運 (OP#19876-->OP#20377, [OpsMAN] 營運管理層報數群訊息)
		Remark: 用於插入數據到eApiLog,然後發出SMS

		--2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改	
	*/
	@pXML		    XML,
	@pRefNo			VARCHAR(20),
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
		@sGroupId					NVARCHAR(3000),
		@sIsShift					VARCHAR(1) = 'N', -- 判斷是否是每更發的，Y/N
		@sTemplate_Org				NVARCHAR(MAX) = '',
		@sTemplate_New				NVARCHAR(MAX) = '',
		@sTemplateArticle_Org		NVARCHAR(MAX) = '',
		@sTemplateArticle_New		NVARCHAR(MAX) = '',
		@sContent					NVARCHAR(MAX) = '',
		@sNewLine					CHAR(2) = CHAR(13) + CHAR(10),
		@sIndent					CHAR(2) = CHAR(9),

		@sOperateTranRID			BIGINT,
		@sOperateTranDtlRID			BIGINT,
		@sCurrentSeqNo				INT,
		@sCurrentSectionNo			INT,
		@sLastUpdateRatioSeqNo		INT = 1,--最後一次修改佔成場次
		@sLastUpdateRatioSection	INT = 1,--最後一次修改佔成局數
		@sCompCapital				DECIMAL(18,4) = 0,
		@sLastAddCapitalRowID		BIGINT = -1, -- 表eOperateTranDtlCapital中最後一次加彩的RowID
		@sOnTableCapitalAmt			NUMERIC(18,4), --出碼本金
		@sCapital					NUMERIC(18,4), --本金，用於判斷需不需要顯示出碼本金
		@sCapitalCurrCode			VARCHAR(3),
		@sSettleCurrCode			VARCHAR(3),
		@sCapitalCurrCodeCName		NVARCHAR(20),
		@sSettleCurrCodeCName		NVARCHAR(20),
		@sSettleCurrCodeToHKDFxRate NUMERIC(18,4),
		@sCapitalSMS_HKDStr			VARCHAR(200),
		@sCapitalSMS_HKD_CompStr	VARCHAR(200), 
		@sCapitalFxRate				NUMERIC(18,4),--本金匯率
		@sCapitalToCompFxRate		NUMERIC(18,4),--公司匯率
		@sCommRate					NUMERIC(18,4),--佣金率
		@sMutiplyPercentage			NUMERIC(18,4),--總佔成
		@sStatusOperate				VARCHAR(5),--最後一場的營運單狀態

		@sExternalAgentCodeName		NVARCHAR(100), --外線戶口
		@sFollowStaff				NVARCHAR(100),
		@sGunterLogin				NVARCHAR(30), --路紙機
		@sRemark					NVARCHAR(1000),
		@sCustCName					NVARCHAR(50),
		@sCustNickName				NVARCHAR(40),
		@sAgentCName				NVARCHAR(30),
		@sAgentCode_Display			NVARCHAR(30),
		@sIntroAgentCName			NVARCHAR(30),
		@sIntroAgentCode_Display	NVARCHAR(30),
		@sGameSiteName				NVARCHAR(3000), --地點
		@sPlayTypeTitle				NVARCHAR(3000),
		@sCapitalSMSStr				VARCHAR(200), --本金
		@sRolling					NUMERIC(18,4) = 0, --轉碼數
		@sWinLoss					NUMERIC(18,4) = 0, --上下數
		@sTableName					NVARCHAR(100) = '', --枱號
		@sSeatID                    INT,                --座位
		@sTableLimit				NVARCHAR(100) = '', --枱紅
		@sTableAmt					NVARCHAR(100) = '', --枱面
		@sUpdDt						DATETIME2(7),
		@sSMSType				    VARCHAR(15), --OPEN(開場),OPENCONT(續場),ADDCAPITAL(加彩),CLOSE(離場),SETTLE_CU(結算)
		@sCommType					VARCHAR(5),
		@sComm						NUMERIC(18,4)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	SELECT
	    *
	INTO
	    #sDataSetOperateTableHisSMS
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14),wAgentCName NVARCHAR(30),wAgentCode_Display NVARCHAR(30),wIntroAgentCName NVARCHAR(30),
		wIntroAgentCode_Display NVARCHAR(30),wGameSite VARCHAR(30),wGameSiteName NVARCHAR(3000),
		wPlayType VARCHAR(10), wPlayTypeTitle NVARCHAR(3000), wCapitalCurrCodeCName NVARCHAR(20), wSettleCurrCodeCName NVARCHAR(20), 
		wSettleCurrCodeToHKDFxRate NUMERIC(18,4), wOperateTableHisSMSUrl NVARCHAR(3000), wOperateTableHisSMSGroupID NVARCHAR(3000),
		wIsShift VARCHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	DECLARE @pProcessXML XML
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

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

		/*
			--wStatusOperate 營運單的狀態有：
			1.設定中，2.要求開場， 3.要求修改， 4.要求取消 5.要求加彩 6.要求離場  7.要求修改佔成  8.已發離場信息  9.已取消  10.已離場 11.已結算
			--   在場: 3,4,5,6,7,8
			--   離場: 10,11,S1,S2
			wStatusPlace: 1.等待確認  2.確認  3.不確認

			 S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
			 S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
			 S3:最后一場,如果是已取消,則不需要發

			 上面的判斷在sp:spa.GenOperateTableHisSMS 已經判斷過了，這個sp只需要判斷要發的是哪一場，哪一局的就夠了
		*/

		--正常取eOperateTranDtlCapital到哪一局，就是發哪一局的記錄
		;WITH cteMaxStep AS(
			SELECT otdc.wOperateTranRID,MAX(otdc.wStep) AS wStep
			FROM dbo.eOperateTranDtlCapital otdc
			INNER JOIN dbo.eOperateTran ot ON ot.RowID = otdc.wOperateTranRID
			WHERE ot.wRefNo = @pRefNo
			GROUP BY otdc.wOperateTranRID
		)
		SELECT @sOperateTranDtlRID = otdc.wOperateTranDtlRID, @sCurrentSectionNo = otdc.wSectionNo
		FROM dbo.eOperateTranDtlCapital otdc
		INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wStep = otdc.wStep

		SELECT @sOperateTranRID = otd.wOperateTranRID, @sOperateTranDtlRID = otd.RowID, @sCurrentSeqNo = otd.wSeqNo, @sCurrentSectionNo = otd.wLastSectionNo, 
			@sExternalAgentCodeName = otd.wExternalAgentCodeName, @sFollowStaff = otd.wFollowStaff, @sGunterLogin = otd.wGunterLogin, @sRemark = otds.wRemark, 
			@sCustCName = ISNULL(c.wCustCName, ot.wCustCName), @sCustNickName = c.wNickName, @sRemark = otds.wRemark, @sTableName = otd.wTableName,@sSeatID = otd.wSeatID,
			@sStatusOperate = otd.wStatusOperate, @sOnTableCapitalAmt = otd.wOnTableCapitalAmt, @sCapital = otds.wCapital,
			@sCapitalCurrCode = otd.wCapitalCurrCode, @sSettleCurrCode = otd.wSettleCurrCode, @sCommRate = otd.wCommRate, @sMutiplyPercentage = otd.wMutiplyPercentage,
			@sCapitalFxRate = dbo.fnGetCapitalFxRate(@sOperateTranDtlRID),@sCapitalToCompFxRate = dbo.fnGetCapitalToCompFxRate(@sOperateTranDtlRID),
			@sCommType = otd.wCommType, @sComm = CONVERT(NUMERIC(18,4), ISNULL(lu.wTitle,0))
		FROM dbo.eOperateTranDtl otd
		INNER JOIN dbo.eOperateTran ot ON ot.RowID = otd.wOperateTranRID
		INNER JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = @sCurrentSectionNo
		LEFT JOIN [dbo].[mCustomer]  c ON ot.wCustomerRID = c.RowID
		LEFT JOIN dbo.mLookUp lu ON lu.wCode = otd.wCommType AND lu.wType = 'COMM'
		WHERE otd.RowID = @sOperateTranDtlRID


		;WITH cteOperateTranCompNew AS ( --最新一局的佔成公司和佔成
			SELECT otc.wOperateCompRID,otc.wRatio
			FROM dbo.eOperateTranComp otc
			WHERE otc.wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sCurrentSectionNo
		),cteOperateTranCompAllRatio AS( --最新一局佔成公司所有局的佔成
			SELECT otd.wSeqNo,otds.wSectionNo,otcn.wOperateCompRID,ISNULL(otco.wRatio,0) AS wRatio,ROW_NUMBER() OVER(PARTITION BY otcn.wOperateCompRID ORDER BY otd.wSeqNo,otds.wSectionNo) AS wIndex
			FROM dbo.eOperateTranDtlSection otds
			INNER JOIN dbo.eOperateTranDtl otd ON otd.RowID = otds.wOperateTranDtlRID
			INNER JOIN cteOperateTranCompNew otcn ON 1 = 1
			LEFT JOIN dbo.eOperateTranComp otco ON otco.wOperateTranDtlRID = otd.RowID AND otco.wSectionNo = otds.wSectionNo AND otco.wOperateCompRID = otcn.wOperateCompRID
			WHERE otds.wOperateTranRID = @sOperateTranRID AND (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) 
		),cteOperateTranCompChange AS( --最後一次修改佔成的索引
			SELECT otcar.wOperateCompRID,MAX(otcar.wIndex) + 1 AS wIndex
			FROM cteOperateTranCompAllRatio otcar
			LEFT JOIN cteOperateTranCompNew otcn ON otcn.wOperateCompRID = otcar.wOperateCompRID
			WHERE otcar.wRatio <> otcn.wRatio
			GROUP BY otcar.wOperateCompRID
		),cteLastUpdateRatio AS( --最後一次修改佔成的場次和局號
			SELECT otcn.wOperateCompRID,ISNULL(otcar.wSeqNo,1) AS wSeqNo,ISNULL(otcar.wSectionNo,1) AS wSectionNo
			FROM cteOperateTranCompNew otcn 
			LEFT JOIN cteOperateTranCompChange otcc ON otcc.wOperateCompRID = otcn.wOperateCompRID
			LEFT JOIN cteOperateTranCompAllRatio otcar ON otcar.wIndex = otcc.wIndex AND otcar.wOperateCompRID = otcc.wOperateCompRID
		)

		SELECT TOP 1 @sLastUpdateRatioSeqNo = lur.wSeqNo, @sLastUpdateRatioSection = lur.wSectionNo --最後一個公司有修改開始算就是所有公司佔成不變的開始
		FROM cteLastUpdateRatio lur
		ORDER BY lur.wSeqNo DESC,lur.wSectionNo DESC

		SELECT @sAgentCName = dsoths.wAgentCName, @sAgentCode_Display = dsoths.wAgentCode_Display, @sIntroAgentCName = dsoths.wIntroAgentCName,
			   @sIntroAgentCode_Display = dsoths.wIntroAgentCode_Display, @sGameSiteName = dsoths.wGameSiteName, @sPlayTypeTitle = dsoths.wPlayTypeTitle,
			   @sCapitalCurrCodeCName = dsoths.wCapitalCurrCodeCName, @sSettleCurrCodeCName = dsoths.wSettleCurrCodeCName, @sSettleCurrCodeToHKDFxRate = dsoths.wSettleCurrCodeToHKDFxRate,
			   @sURL = dsoths.wOperateTableHisSMSUrl, @sGroupId = dsoths.wOperateTableHisSMSGroupID, @sIsShift = ISNULL(dsoths.wIsShift,'N')
		FROM #sDataSetOperateTableHisSMS dsoths

		IF @sStatusOperate = '10'
		BEGIN
			SET @sSMSType = 'CLOSE' --已離場
		END
		ELSE IF @sStatusOperate = '11'
		BEGIN
			SET @sSMSType = 'SETTLE_CU' --結算
		END
		ELSE
		BEGIN 
			IF EXISTS (SELECT 1 		
				   FROM dbo.eOperateTranDtlCapital AS otdc 
				   WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
						 otdc.wSectionNo = @sCurrentSectionNo AND
						 otdc.wType = 'ADDCAPITAL')
			BEGIN
				SET @sSMSType = 'ADDCAPITAL' --加彩
			END
			ELSE
			BEGIN
				IF @sCurrentSeqNo > 1 AND @sCurrentSectionNo = 1 --離場之後的續場是續場，其他都是開場
				BEGIN
					SET @sSMSType = 'OPENCONT' --續場
				END
				ELSE
				BEGIN
					SET @sSMSType = 'OPEN' --開場
				END
			END
		END

		IF(@sIsShift = 'Y' AND @sSMSType IN ('CLOSE','SETTLE_CU'))--每更暫時只需要看未離場的
		BEGIN
			RETURN
		END

		IF EXISTS (SELECT 1 FROM dbo.eOperateTableHis oth WHERE oth.wOperateTranRID = @sOperateTranRID)
		BEGIN
			--case 1: 如果已離場，無報數，顯示 Mary枱號，枱紅空
			--case 2: 如果已離場，有報數，優先顯示 Mary 枱號，如果Mary枱號空，顯示報數枱號，  枱紅 顯示 報數枱紅
			--case 3: 如果未離場，有報數，顯示 報數枱號，報數枱紅
			--case 4: 如果未離場，無報數，顯示 Mary枱號，枱紅空

			SELECT TOP 1 @sTableName = IIF(@sSMSType IN ('CLOSE','SETTLE_CU') AND ISNULL(@sTableName,'') <> '',@sTableName,oth.wTableName), 
						 @sTableLimit = oth.wTableLimit, @sTableAmt = oth.wTableAmt, @sRolling = ISNULL(oth.wRolling,0), @sWinLoss = ISNULL(oth.wWinLoss,0), @sUpdDt = oth.wUpdDt
			FROM dbo.eOperateTableHis oth
			WHERE oth.wOperateTranRID = @sOperateTranRID
			ORDER BY wUpdDt DESC
		END

		SELECT @sCompCapital = otds.wCompCapital
		FROM dbo.eOperateTranDtlSection otds
		WHERE otds.wOperateTranDtlRID = @sOperateTranDtlRID AND otds.wSectionNo = @sCurrentSectionNo

		

		IF @sSMSType IN ('CLOSE','SETTLE_CU')
		BEGIN
			--2017-08-10 R#35690 SMS離場本金更改 為 加號後面只需要顯示最後一次加彩
			SELECT TOP 1 @sLastAddCapitalRowID = RowID
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
				  otdc.wSectionNo = @sCurrentSectionNo AND
				  otdc.wType = 'ADDCAPITAL'
			ORDER BY otdc.wStep DESC  

			SELECT @sCapitalSMSStr  = [dbo].[FormatNumber] (@sCompCapital/10000,4,0)

			IF @sLastAddCapitalRowID <> -1 
			BEGIN
				SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (((@sCompCapital - ISNULL(wOpAmount,0))/10000),4,0) 
				FROM dbo.eOperateTranDtlCapital AS otdc 
				WHERE otdc.RowID = @sLastAddCapitalRowID

				SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (otdc.wOpAmount/10000,4,0) 	
				FROM dbo.eOperateTranDtlCapital AS otdc 
				WHERE otdc.RowID = @sLastAddCapitalRowID
			END

			--股東的總轉碼數和總輸贏數要從最後一次修改佔成開始累計
			SELECT @sRolling = ISNULL(SUM(otds.wRolling),0), @sWinLoss = ISNULL(SUM(otds.wWinLoss),0) 
			FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
				 [dbo].[eOperateTranDtl]  AS otd  ON  otds.wOperateTranDtlRID = otd.RowID
			WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
				  (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
				  (otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection))

			--已經離場的枱面數等於最新一局的wCompCapital 最後一次修改佔成的之後所有的輸贏數，其實就是eOperateTranDtlCapital的最後一條記錄
			SELECT TOP 1  @sTableAmt = [dbo].[FormatNumber](otdc.wCurCapital/10000,4,0)
			FROM dbo.eOperateTranDtlCapital otdc
			WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wSectionNo = @sCurrentSectionNo
			ORDER BY otdc.wStep DESC

			--结算和離場都會有wUpdDt的
			SELECT @sUpdDt = otd.wUpdDt
			FROM dbo.eOperateTranDtl otd
			WHERE otd.RowID = @sOperateTranDtlRID

		END
		ELSE
		BEGIN
			SELECT @sCapitalSMSStr  = [dbo].[FormatNumber] (@sCompCapital/10000,4,0)

			SELECT @sCapitalSMSStr = [dbo].[FormatNumber] (((@sCompCapital - ISNULL(SUM(otdc.wOpAmount),0))/10000),4,0) 
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
				  otdc.wSectionNo = @sCurrentSectionNo AND
				  otdc.wType = 'ADDCAPITAL' 

			IF @sSMSType = 'ADDCAPITAL'
			BEGIN
				SELECT @sCapitalSMSStr += ' + ' +[dbo].[FormatNumber] (otdc.wOpAmount/10000,4,0) 	
				FROM dbo.eOperateTranDtlCapital AS otdc 
				WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
					  otdc.wSectionNo = @sCurrentSectionNo AND
					  otdc.wType = 'ADDCAPITAL' 
				ORDER BY otdc.wSectionNo,otdc.wStep;
			END

			--2018-08-02 OP#20933 OPSMAN ArticleV2 SMS 修改,續場的時候，如果沒填報數，需要用累計的轉碼數和上下數
			IF NOT EXISTS(SELECT 1 FROM dbo.eOperateTableHis oth WHERE oth.wOperateTranRID = @sOperateTranRID)
			BEGIN
				SELECT @sRolling = ISNULL(SUM(otds.wRolling),0), @sWinLoss = ISNULL(SUM(otds.wWinLoss),0) 
				FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
					 [dbo].[eOperateTranDtl]  AS otd  ON  otds.wOperateTranDtlRID = otd.RowID
				WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
					  (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
					  (otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection)) 
			END

			--2018-10-06 OP#22485,續場訊息新修改
			--（1）如果是界面操作續場的話，枱面數(wCompCapital)、上下數、轉碼數 用新的需求
			--（2）如果是定時發送，並且單的狀態是續場的話，需要判斷續場之後是否有填過報數， 如果有填過報數，用報數Logic，如果沒填過報數，用新的Logic
			IF @sSMSType IN ('OPENCONT','ADDCAPITAL')
			BEGIN
				DECLARE @sOpenContUpdDt DATETIME2(7)

				SELECT @sOpenContUpdDt = otdsh.wUpdDt
				FROM dbo.eOperateTranDtlStatusHis otdsh
				WHERE otdsh.wOperateTranRID = @sOperateTranRID AND
					  otdsh.wOperateTranDtlRID = @sOperateTranDtlRID AND
					  otdsh.wStatusPlace = '2' AND
					  otdsh.wStatusOperate = '2'

				--如果續場之後沒報數，用新的Logic, 有填報數的話，前面已經賦值了
				IF NOT EXISTS(SELECT 1 FROM dbo.eOperateTableHis WHERE wOperateTranRID = @sOperateTranRID AND wCurDateTime > @sOpenContUpdDt)
				BEGIN
					--續場沒報數枱面數要計算輸贏數
					SELECT TOP 1  @sTableAmt = [dbo].[FormatNumber](otdc.wCurCapital/10000,4,0)
					FROM dbo.eOperateTranDtlCapital otdc
					WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wSectionNo = @sCurrentSectionNo
					ORDER BY otdc.wStep DESC

					SELECT @sRolling = ISNULL(SUM(otds.wRolling),0), @sWinLoss = ISNULL(SUM(otds.wWinLoss),0) 
					FROM [dbo].[eOperateTranDtlSection] AS otds INNER JOIN
						 [dbo].[eOperateTranDtl]  AS otd  ON  otds.wOperateTranDtlRID = otd.RowID
					WHERE (otds.wOperateTranRID = @sOperateTranRID) AND 
						  (otd.wSeqNo < @sCurrentSeqNo OR (otd.wSeqNo = @sCurrentSeqNo AND otds.wSectionNo <= @sCurrentSectionNo)) AND 
						  (otd.wSeqNo > @sLastUpdateRatioSeqNo OR (otd.wSeqNo = @sLastUpdateRatioSeqNo AND otds.wSectionNo >= @sLastUpdateRatioSection)) 
				END
			END
		END

		SELECT @sCapitalSMS_HKDStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(@sCapitalSMSStr) * @sCapitalFxRate,0),4,0),
			   @sCapitalSMS_HKD_CompStr = [dbo].[FormatNumber] (ROUND(dbo.fnGetAmountFromString(@sCapitalSMSStr) * @sCapitalToCompFxRate,0),4,0)

		--如果本局沒加彩，並且沒離場的話， 即是 剛開場，需要找到最開始的本金來跟出碼本金判斷
		IF @sSMSType IN ('OPEN','OPENCONT')
		BEGIN
			SELECT @sCapital = otdc.wCurCapital
			FROM dbo.eOperateTranDtlCapital AS otdc 
			WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wSectionNo = @sCurrentSectionNo AND otdc.wType = 'OPEN'
		END

		----------------------------------------------------Begin 取出各公司佔成，參考sp:[spq].[GetSMSOperateShareTelLst]------------------------------------------------------------------
		DECLARE @cuCompRid BIGINT, @cuCompGrp VARCHAR(15), @cuCompKey NVARCHAR(30)
		DECLARE @cuCompName NVARCHAR(100)
		DECLARE @cuRatio NUMERIC(18,4)
		DECLARE @cuCompCommRate NUMERIC(18,4)
		DECLARE @sCompPortionStr NVARCHAR(300), @sPrevRatio NUMERIC(18,4), @sPrevCompCommRate NUMERIC(18,4), @sPrevCompRid BIGINT, @sPrevCompGrp VARCHAR(15)
		DECLARE @sCompCount INT, @sRecCount INT
		---------------------------------------------------------------------------------------------------------------------------------------------------------
		-- Create Company Rate Portion (include all company)
		SET @sCompCount = 0
		SET @sRecCount = 0
		DECLARE cuCompPortion CURSOR LOCAL STATIC READ_ONLY		
		FOR 
			--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
			SELECT tc.wOperateCompRID, c.wCName, wRatio, IIF(@sCommType = '7',@sComm/10,tc.wCommRate) FROM eOperateTranComp tc --2020-02-05 R#67922,OP#36187,營運代理佣金率及SMS修改,B數顯示代理佣金
				Inner Join mOperateComp c ON c.RowID = tc.wOperateCompRID
			WHERE tc.wOperateTranRID = @sOperateTranRID And (tc.wOperateTranDtlRID = @sOperateTranDtlRID or tc.wOperateTranDtlRID = -1) And (tc.wSectionNo = @sCurrentSectionNo) And c.wStatus='O'
			GROUP BY tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate
			UNION ALL SELECT 999999, '', 999999, 999999
			ORDER BY IIF(@sCommType = '7',@sComm/10,tc.wCommRate), wRatio, wCName
		OPEN cuCompPortion
		FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
		WHILE (@@FETCH_STATUS = 0)
		BEGIN			
			IF (@sRecCount = 0) BEGIN	-- Start Record
				SET @sCompPortionStr = @cuCompName
				SET @sPrevRatio = @cuRatio
				SET @sPrevCompCommRate = @cuCompCommRate
				SET @sCompCount =1;
			END
			ELSE BEGIN	-- Process
				IF (@sPrevRatio !=@cuRatio OR @sPrevCompCommRate != @cuCompCommRate) BEGIN
					SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(CONVERT(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE '/'+ CAST(CONVERT(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End)
																	WHEN @sCompCount = 1 THEN ' ' + CAST(CONVERT(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '' ELSE '/'+ CAST(CONVERT(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End) END) +
											(CASE WHEN @cuCompRid = 999999 THEN '' ELSE (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE  CHAR(13) + CHAR(10) END) + @cuCompName END) 				
					SET @sPrevRatio = @cuRatio;
					SET @sPrevCompCommRate = @cuCompCommRate;
					SET @sCompCount = 1;
				END
				ELSE BEGIN
					SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
					SET @sCompCount +=1;
				END
			END
			SET @sRecCount += 1;
			FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
		END
		CLOSE cuCompPortion
		DEALLOCATE cuCompPortion
		----------------------------------------------------End 取出各公司佔成，參考sp:[spq].[GetSMSOperateShareTelLst]------------------------------------------------------------------



		SET @sContent = CONCAT(N'地點：',@sGameSiteName, '\n', 
							   N'交易編號：',@pRefNo,'\n',
							   N'出碼戶：',IIF(ISNULL(@sExternalAgentCodeName,'') = '', CONCAT(@sAgentCode_Display,' ',@sAgentCName) ,@sExternalAgentCodeName),'\n',
							   N'來貨戶口：',CONCAT(@sIntroAgentCode_Display,' ',@sIntroAgentCName),'\n',
							   N'本金：',CONCAT(@sCapitalSMSStr,' ',@sCapitalCurrCodeCName,IIF(@sOnTableCapitalAmt <> @sCapital AND @sSMSType <> 'ADDCAPITAL',CONCAT(N'(出碼本金：',[dbo].[FormatNumber] (@sOnTableCapitalAmt/10000,4,0),N')'),''), --加彩是不需要顯示出碼本金的
										 IIF(@sCapitalCurrCode <> 'HKD',CONCAT('(',@sCapitalSMS_HKD_CompStr,' ',@sSettleCurrCodeCName,')'),'')),'\n',
							   N'匯率：',CONCAT('1',@sCapitalCurrCodeCName,'=',[dbo].[FormatNumber] (@sCapitalToCompFxRate,4,0),@sSettleCurrCodeCName,'(',@sSettleCurrCodeCName,N'匯率',[dbo].[FormatNumber] (@sSettleCurrCodeToHKDFxRate,4,0),')'),'\n',
							   N'成數：',CONCAT(N'提交',CAST(CONVERT(FLOAT, @sMutiplyPercentage) as varchar(10)),'%','/',CAST(CONVERT(FLOAT, @sCommRate) as varchar(10))),'\n',
							   N'佔成：',@sCompPortionStr,'\n',
							   N'類型：',@sPlayTypeTitle,'\n',
							   N'客人：',CONCAT(@sCustCName,IIF(ISNULL(@sCustNickName,'') = '','',CONCAT('(',@sCustNickName,')'))),'\n',
							   N'枱號：',@sTableName,'\n',
							   N'座位：',IIF(ISNULL(@sSeatID,0) = 0,'-',CAST(@sSeatID AS VARCHAR(10))),'\n',
							   N'枱紅：',@sTableLimit,'\n',
							   N'員工編號：',@sFollowStaff,'\n',
							   N'路紙機：',@sGunterLogin,'\n',
							   N'備註：',@sRemark,'\n',
							   N'枱面：',@sTableAmt,'\n',
							   N'上下數：',CONCAT(IIF(@sWinLoss > 0,N'客上 ',N'客下 '), [dbo].[FormatNumber] (ABS(@sWinLoss)/10000,4,0)),'\n',
							   N'轉碼：',[dbo].[FormatNumber] (@sRolling/10000,4,0),'\n',
							   IIF(@sSMSType = 'CLOSE',N'離場時間：',IIF(@sSMSType = 'SETTLE_CU',N'結算時間：',N'報數時間：')),FORMAT(@sUpdDt,'yyyy-MM-dd hh:mm')
							   )
	    
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<token>', '3c965f6dc63b54041a5b0ae10e193a87');
		SET @sTemplate_New = REPLACE(@sTemplate_New, '"<sender>"', 'null');
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<names>', '');	
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<group_id>', @sGroupId);	
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<title>', CONCAT(CASE WHEN @sIsShift = 'Y' THEN N'未離場'
																			WHEN @sSMSType = 'OPEN' THEN N'開場'
																			WHEN @sSMSType = 'OPENCONT' THEN N'續場'
																			WHEN @sSMSType = 'ADDCAPITAL' THEN N'#2F5900' --其實加彩暫時不會顯示到
																			WHEN @sSMSType = 'CLOSE' THEN N'離場' 
																			WHEN @sSMSType = 'SETTLE_CU' THEN N'已結算' ELSE N'' END,' - ', @pRefNo)); 
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_font_color>', CASE WHEN @sIsShift = 'Y' THEN N'#684204'
																				WHEN @sSMSType = 'OPEN' THEN N'#2F5900'
																				WHEN @sSMSType = 'OPENCONT' THEN N'#2F5900'
																				WHEN @sSMSType = 'ADDCAPITAL' THEN N'#2F5900'
																				WHEN @sSMSType = 'CLOSE' THEN N'#684204' 
																				WHEN @sSMSType = 'SETTLE_CU' THEN N'#FFFFFF' ELSE N'' END); 
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_bg_color>', CASE WHEN @sIsShift = 'Y' THEN N'#E0B36A'
																			  WHEN @sSMSType = 'OPEN' THEN N'#95C063'
																			  WHEN @sSMSType = 'OPENCONT' THEN N'#95C063'
																			  WHEN @sSMSType = 'ADDCAPITAL' THEN N'#95C063'
																			  WHEN @sSMSType = 'CLOSE' THEN N'#E0B36A' 
																			  WHEN @sSMSType = 'SETTLE_CU' THEN N'#838383' ELSE N'' END); 
		SET @sTemplate_New = REPLACE(@sTemplate_New, '<time>', CONVERT(VARCHAR(16), GETDATE(), 120));
		
		SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title>', CONCAT(N'上下數:',IIF(@sWinLoss > 0,N'客上 ',N'客下 '), [dbo].[FormatNumber] (ABS(@sWinLoss)/10000,4,0))); 
	    SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title_font_color>', '#3E3E3E');
		SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title_bg_color>', CASE WHEN @sIsShift <> 'Y' AND @sSMSType = 'OPEN' THEN N'#C8C8C8' 
																							WHEN @sWinLoss >= 0 THEN '#BAD6F7'
																							ELSE N'FEDCDB' END);
		SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<image_url>', '');	
		SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<preview>',@sContent);
		SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<body>',@sContent);

		SET @sTemplate_New = REPLACE(@sTemplate_New, '<articles>', @sTemplateArticle_New);	

		IF (ISNULL(@sGroupId, '') <> '')
        BEGIN                                           
            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'OperateTableHisSMSToOpsMan', @pQueryStr = @sURL, @pPostData = @sTemplate_New, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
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

	IF OBJECT_ID('tempdb..#sDataSetOperateTableHisSMS') IS NOT NULL
		DROP TABLE #sDataSetOperateTableHisSMS
END

GO
