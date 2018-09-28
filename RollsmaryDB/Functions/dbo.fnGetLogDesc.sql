SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetLogDesc]
(
    @pXmlNew	XML,
	@pXMLOrg	XML,
	@pNewIndex	INT,
	@pOrgIndex  INT,
	@pTableName  VARCHAR(100),
	@pActionType CHAR(1) -- I/U/D
)
RETURNS NVARCHAR(max)
AS
BEGIN

    DECLARE @sCount INT = 0,
	    @sLogDesc NVARCHAR(MAX) = '';
		
	--存表的屬性和是否為Converter
	DECLARE @sTableProperty TABLE(
	    tableName VARCHAR(100),
		propertyName VARCHAR(50),
		IsConverter  CHAR(1),
		IsConvUnique CHAR(1) DEFAULT('N') --Y / N，Y=唯一，ConverterName不用加前綴, N要加前綴
	);

	DECLARE @sFieldName VARCHAR(50),
	    @sNewVal  NVARCHAR(MAX),
		@sOrgVal  NVARCHAR(MAX),
		@sNewValStr NVARCHAR(MAX),
		@sOrgValStr NVARCHAR(MAX),
		@sIsConverter CHAR(1),
		@sIsConvUnique char(1);

	--mAgent
	IF(@pTableName = 'mAgent') BEGIN
	INSERT INTO @sTableProperty VALUES('mAgent','wCName','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wEName','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wNickName','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wSex','Y', 'Y') --Converter 唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wBirthDate','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wAddress','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTel','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTelSMS','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTelSMS_IOU','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTelSMS_Roll','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTelSMS_Exp','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTelSMS_OpIntroducer','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wIDType','Y', 'Y') --Converter 唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wIDNo','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wNationality','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wProvince','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wLang1','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wEmail','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wCompanyRemark','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wGroupRemark','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wIntroducerCodeIn','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wIntroducerCodeIn2','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wMemberCardNo','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wAuStore','Y','Y') --Converter 唯一 
	INSERT INTO @sTableProperty VALUES('mAgent','wAuIOU','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wAuRoom','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wAuTicket','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wAuExp','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wAuStoreBook','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wAuOther','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wAuOtherRemark','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wAccountType','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wCreateDate','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wTerminateDate','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wStatus','Y','N') --Converter
	INSERT INTO @sTableProperty VALUES('mAgent','wType','Y','N') --Converter
	INSERT INTO @sTableProperty VALUES('mAgent','wStoreLock','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wStoreNegative','Y','Y') --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgent','wShareJoinDate','N','N')
	INSERT INTO @sTableProperty VALUES('mAgent','wStoreNoInt','Y','Y') --Converter  唯一
	
	END

	--mAgentRemarkHis
	IF(@pTableName = 'mAgentRemarkHis') BEGIN
	INSERT INTO @sTableProperty VALUES('mAgentRemarkHis','wLocation','N','N')
	INSERT INTO @sTableProperty VALUES('mAgentRemarkHis','wImportance','Y', 'Y') --Converter 唯一
	INSERT INTO @sTableProperty VALUES('mAgentRemarkHis','wExpireDatetime','N','N')
	INSERT INTO @sTableProperty VALUES('mAgentRemarkHis','wRemark','N','N')
	
	END

	--mCustomer
	IF(@pTableName = 'mCustomer') BEGIN
	INSERT INTO @sTableProperty VALUES('mCustomer','wSex','Y', 'Y')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('mCustomer','wStatus','Y','N') --Converter
	INSERT INTO @sTableProperty VALUES('mCustomer','wIDType','Y','Y') --Converter 唯一
	INSERT INTO @sTableProperty VALUES('mCustomer','wType','Y','N')  --Converter
	INSERT INTO @sTableProperty VALUES('mCustomer','wIsTelbet','Y','N') --Converter
	END

	--eBFTran
	IF(@pTableName = 'eBFTran') BEGIN
	INSERT INTO @sTableProperty VALUES('eBFTran','wShift','Y','N')
	INSERT INTO @sTableProperty VALUES('eBFTran','wActionType','Y','N')
	INSERT INTO @sTableProperty VALUES('eBFTran','wItemGrp','Y','N')
	--INSERT INTO @sTableProperty VALUES('eBFTran','wStatus','Y')  --這個不明確,暫時不處理
	--INSERT INTO @sTableProperty VALUES('eBFTran','wExpGroup','Y') --這個不明確,暫時不處理
	END


	--eCapitalTran
	IF(@pTableName = 'eCapitalTran') BEGIN
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wRefNo','N','N')
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wChipCode','N','N')
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wDayIssueInterest','N','N')
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wRate','N','N')
	INSERT INTO @sTableProperty VALUES('eCapitalTran','wIsIncludeCredit','N','N')
	END

	--eChipTran
	IF(@pTableName = 'eChipTran') BEGIN
	INSERT INTO @sTableProperty VALUES('eChipTran','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('eChipTran','wChipCode','N','N')
	INSERT INTO @sTableProperty VALUES('eChipTran','wRefNo','N','N')
	INSERT INTO @sTableProperty VALUES('eChipTran','wNewRefNo','N','N')
	INSERT INTO @sTableProperty VALUES('eChipTran','wIOURefNos','N','N')
	INSERT INTO @sTableProperty VALUES('eChipTran','wStoreType','Y','Y') --Converter 唯一
	END

	--eExpTran
	IF(@pTableName = 'eExpTran') BEGIN
	--INSERT INTO @sTableProperty VALUES('eExpTran','wAmount','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wPrice)','N','N')
	--INSERT INTO @sTableProperty VALUES('eExpTran','wExpDesc','N','N')
	--INSERT INTO @sTableProperty VALUES('eExpTran','wRoomExpAmt','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wRoomNo','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wNight','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wUnit','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wVoucherNo','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('eExpTran','wCompNo','N','N')
	END

	--eIOUPenalty
	IF(@pTableName = 'eIOUPenalty') BEGIN
	INSERT INTO @sTableProperty VALUES('eIOUPenalty','wActionType','Y','N') --Converter 
	--INSERT INTO @sTableProperty VALUES('eIOUPenalty','wSettleType','Y') --這個不明確,暫時不處理
	END

	--eIOUTran
	IF(@pTableName = 'eIOUTran') BEGIN
	INSERT INTO @sTableProperty VALUES('eIOUTran','wRefNo','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wOrgDate','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wCurrCode','N','N') --貨幣需要顯示成中文嗎
	INSERT INTO @sTableProperty VALUES('eIOUTran','wAmount','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wCreditDay','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wPenaltyRate','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wTranType','Y','N') --Converter 
	INSERT INTO @sTableProperty VALUES('eIOUTran','wIOUType','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eIOUTran','wConditionType','Y','N')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('eIOUTran','wReturnType','Y','N')  --Converter 
	INSERT INTO @sTableProperty VALUES('eIOUTran','wAgentCodeInRoll','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wCashIOUContractNo','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wIOUContractNo','N','N')
	INSERT INTO @sTableProperty VALUES('eIOUTran','wRateType','Y','Y')

	END

	--eSpecialIOUTran
	IF(@pTableName = 'eSpecialIOUTran') BEGIN
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wRefNo','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wOrgDate','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wCurrCode','N','N') --貨幣需要顯示成中文嗎
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','Amount10k','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wCreditDay','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wPenaltyRate','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wRemark','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wTranType','Y','N')  --Converter 
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wIOUType','Y','Y')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wConditionType','Y','Y')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wReturnType','Y','N')  --Converter 
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wAgentCodeInRoll','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wCashIOUContractNo','N','N')
	INSERT INTO @sTableProperty VALUES('eSpecialIOUTran','wIOUContractNo','N','N')
	
	END

	--eOperateTranDtl
	IF(@pTableName = 'eOperateTranDtl') BEGIN
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusPlace','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusOperate','Y','Y')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusSMS','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wCapital','N','N')
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wRolling','N','N')
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wWinLoss','N','N')
	
	END

	--eForeignTranDtl
	IF(@pTableName = 'eForeignTranDtl') BEGIN
	INSERT INTO @sTableProperty VALUES('eForeignTranDtl','wStatusPlace','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eForeignTranDtl','wStatusSMS','Y','Y')   --Converter  唯一 
	INSERT INTO @sTableProperty VALUES('eForeignTranDtl','wCapital','N','N')
	INSERT INTO @sTableProperty VALUES('eForeignTranDtl','wRolling','N','N')
	INSERT INTO @sTableProperty VALUES('eForeignTranDtl','wWinLoss','N','N')
	
	END

	--mAgentExt
	IF(@pTableName = 'mAgentExt') BEGIN
	INSERT INTO @sTableProperty VALUES('mAgentExt','wOutsideCreditRemark','N','N')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('mAgentExt','wIntroducerCredit','N','N')   --Converter  唯一 
	INSERT INTO @sTableProperty VALUES('mAgentExt','wStopM','Y','Y')
	INSERT INTO @sTableProperty VALUES('mAgentExt','wStopSettleTran','Y','Y')
	INSERT INTO @sTableProperty VALUES('mAgentExt','wCreditBlackList','Y','Y')
	--INSERT INTO @sTableProperty VALUES('mAgentExt','wLastSettleDt','N','N')  --Converter  唯一
	--INSERT INTO @sTableProperty VALUES('mAgentExt','wLastOverdueSettleDt','N','N')   --Converter  唯一 
	--INSERT INTO @sTableProperty VALUES('mAgentExt','wExpCreditAmt','N','N')
	INSERT INTO @sTableProperty VALUES('mAgentExt','wStopExp','Y','Y')
	INSERT INTO @sTableProperty VALUES('mAgentExt','wExpAutoPay','Y','Y')
	INSERT INTO @sTableProperty VALUES('mAgentExt','wMarketLevelType','Y','Y')
	
	END

	IF @pXmlNew IS NULL
		RETURN '';


	DECLARE curNew CURSOR FOR
	SELECT propertyName,'' FROM @sTableProperty
	OPEN curNew
	FETCH NEXT FROM curNew INTO @sFieldName,@sNewVal
	WHILE @@FETCH_STATUS = 0
	BEGIN
		--print(@sFieldName)
	  SELECT @sNewVal =  @pXmlNew.value('(/*/*[sql:variable("@pNewIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)')
	 -- print(@sNewVal)
	   IF(@sFieldName <> 'RowID' AND @sFieldName <> 'SearchDisplayText' AND @sFieldName <> 'EntityKey' AND @sFieldName <> 'EntityState' AND @sFieldName IS NOT NULL) BEGIN
	      IF(@pActionType = 'U') BEGIN
		    -- SELECT @sFieldName = name, @sOrgVal = val FROM @sOldData WHERE name = @sFieldName
			 SET @sFieldName = @sFieldName;
			 SELECT @sOrgVal =  @pXMLOrg.value('(/*/*[sql:variable("@pOrgIndex")]/@*[local-name()=sql:variable("@sFieldName")])[1]' , 'nvarchar(max)');
			 IF(@sFieldName = 'wNationality') BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mCountry WHERE wCountryCode = @sNewVal;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				SELECT TOP 1 @sOrgValStr = wCName FROM mCountry WHERE wCountryCode = @sOrgVal;
				SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wProvince') BEGIN
				-- Old
			 --   SELECT TOP 1 @sNewValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sNewVal ;
				--SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				--SELECT TOP 1 @sOrgValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sOrgVal;
				--SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')

				-- New
				SELECT TOP 1 @sNewValStr = (mcd.wCName + mcd.wCSuffix) FROM dbo.mCountryDtl mcd WHERE mcd.wLevel = 1 AND mcd.wCountryDtlCode = @sNewVal ;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				SELECT TOP 1 @sNewValStr = (mcd.wCName + mcd.wCSuffix) FROM dbo.mCountryDtl mcd WHERE mcd.wLevel = 1 AND mcd.wCountryDtlCode = @sOrgVal ;
				SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')
			 END
			 --ELSE IF(@sFieldName = 'wStatus') BEGIN
			 --   SET @sNewValStr = CASE WHEN @sNewVal = 'A' THEN N'有效' ELSE N'中止' END;
				--SET @sOrgValStr = CASE WHEN @sOrgVal = 'A' THEN N'有效' ELSE N'中止' END;
			 --END
			 ELSE IF(@sFieldName = 'wLang1') BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgentLang WHERE wLangCode = @sNewVal;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				SELECT TOP 1 @sOrgValStr = wCName FROM mAgentLang WHERE wLangCode = @sOrgVal;
				SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wIntroducerCodeIn') BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sNewVal;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				SELECT TOP 1 @sOrgValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sOrgVal;
				SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wIntroducerCodeIn2') BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sNewVal;
				SET @sNewValStr = ISNULL(@sNewValStr, N'空白')
				SELECT TOP 1 @sOrgValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sOrgVal;
				SET @sOrgValStr = ISNULL(@sOrgValStr, N'空白')
			 END
			 ELSE IF(@sFieldName IN ('wAmount','wWinLoss','wCapital')) BEGIN
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(18,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
				SET @sOrgValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(18,4),(CONVERT(decimal(18,4),@sOrgVal)/10000)));
			 END
			 ELSE BEGIN
			    SET @sNewValStr = ISNULL(@sNewVal,N'空白')
				SET @sOrgValStr = ISNULL(@sOrgVal,N'空白');
				--PRINT(@sOrgValStr)
				--print(ISNULL(@sOrgVal,N'空白'))
			 END

			 IF(@sFieldName = 'wRefNo') BEGIN
			    SET @sLogDesc = @sLogDesc + N'單號碼'  +  ': ' + @sOrgVal + '   ';
				SET @sCount = @sCount + 1;
			 END

			 IF(@sNewValStr <> @sOrgValStr) BEGIN
			    IF(@sCount = 2) BEGIN
				    SET @sLogDesc = @sLogDesc + CHAR(13) + CHAR(10);
					SET @sCount = 0;
				END
				SELECT @sIsConverter = IsConverter, @sIsConvUnique = IsConvUnique 
					FROM @sTableProperty 
					WHERE tableName = @pTableName AND propertyName = @sFieldName;

				IF(@sIsConverter = 'Y') BEGIN
				   SET  @sLogDesc = CONCAT(@sLogDesc , '<_' , CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_'   END + 
									@sFieldName + '_ ' +  'Converter=' + '''StatusConverter''' + '>' +@sOrgValStr+ '</_' +
									CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END + 
									 @sFieldName + '_>' +' => ' +
				                    '<_' + CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END + 
									@sFieldName + '_ ' + 'Converter=' + '''_StatusConverter''' + '>' +@sNewValStr+ '</_' + 
									CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END +
								    @sFieldName + '_>' + '   ');                 
				   --SET  @sLogDesc = @sLogDesc + '<_' + @sFieldName + '_>'  +  ': '  +  '__CONV_' + @pTableName + '_' + @sFieldName + '_' + @sOrgValStr + '__'  +  ' => '  +  '__CONV_' + @pTableName + '_' + @sFieldName + '_' + @sNewValStr + '__'  +  ',';
				   SET @sCount = @sCount + 1;
				END
				ELSE IF(@sIsConverter = 'N') BEGIN
				   SET  @sLogDesc = @sLogDesc + '<_' + @sFieldName + '_>'  +  ': ' + @sOrgValStr + ' => ' + @sNewValStr + '   ';
                   SET @sCount = @sCount + 1;
				END
			 END
		  END
		  ELSE IF(@pActionType = 'I') BEGIN
		     SET @sNewValStr = @sNewVal;
		     IF(@sFieldName = 'wNationality' AND @sNewValStr IS NOT NULL) BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mCountry WHERE wCountryCode = @sNewValStr;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wProvince' AND @sNewValStr IS NOT NULL) BEGIN
				-- Old
			 --   SELECT TOP 1 @sNewValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sNewValStr ;
				--SET @sNewValStr = ISNULL(@sNewValStr,N'空白')

				-- New
				SELECT TOP 1 @sNewValStr = (mcd.wCName + mcd.wCSuffix) FROM dbo.mCountryDtl mcd WHERE mcd.wLevel = 1 AND mcd.wCountryDtlCode = @sNewValStr ;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END
			 --ELSE IF(@sFieldName = 'wStatus' AND @sNewValStr IS NOT NULL) BEGIN
			 --   SET @sNewValStr = CASE WHEN @sNewVal = 'A' THEN N'有效' ELSE N'中止' END;
			 --END
			 ELSE IF(@sFieldName = 'wLang1' AND @sNewValStr IS NOT NULL) BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgentLang WHERE wLangCode = @sNewValStr;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wIntroducerCodeIn' AND @sNewValStr IS NOT NULL) BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sNewValStr;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END
			 ELSE IF(@sFieldName = 'wIntroducerCodeIn2' AND @sNewValStr IS NOT NULL) BEGIN
			    SELECT TOP 1 @sNewValStr = wCName FROM mAgent WHERE wAgentCodeIn = @sNewValStr;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END 
			 ELSE IF(@sFieldName IN ('wAmount','wWinLoss','wCapital')) BEGIN
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(18,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
			 END
			 ELSE BEGIN
			    SET @sNewValStr = @sNewVal;
			 END 

			 IF(@sNewValStr <>'' AND @sNewValStr IS NOT NULL) BEGIN
			    IF(@sCount = 4) BEGIN
				   SET @sLogDesc = @sLogDesc + CHAR(13) + CHAR(10);
				   SET @sCount = 0;
				END
				--這裡缺少了一個判斷
				IF(@sFieldName IN('表中字段')) BEGIN
				   SET  @sLogDesc = @sLogDesc + '<_' + @sFieldName + '_>'  +  ': ' + @sNewValStr + '   ';
				   SET @sCount = @sCount + 1;
				END 
				SELECT @sIsConverter = IsConverter, @sIsConvUnique = IsConvUnique 
					FROM @sTableProperty 
					WHERE tableName = @pTableName AND propertyName = @sFieldName;

				IF(@sIsConverter = 'Y') BEGIN
				   SET  @sLogDesc = @sLogDesc + '<_' + CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END + 
									@sFieldName + '_ '+ 'Converter=' + '''StatusConverter''' + '>' +@sNewValStr+ '</_' + 
									CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END + 
									@sFieldName + '_>' + '   ';
				   --SET  @sLogDesc = @sLogDesc + '<_' + @sFieldName + '_>'  +  ': '  +  '__CONV_' + @pTableName + '_' + @sFieldName + '_' + @sNewValStr + '__'  +  ',';
				   SET @sCount = @sCount + 1;
				END
				ELSE IF(@sIsConverter = 'N') BEGIN
				   SET  @sLogDesc = @sLogDesc + '<_' + @sFieldName + '_>'  +  ': ' + @sNewValStr + '   ';
                   SET @sCount = @sCount + 1;
				END
			 END
		  END
		  ELSE IF(@pActionType = 'D') BEGIN
		     SET @sNewValStr = @sNewVal;
			 IF(@sFieldName IN ('wAmount','wWinLoss','wCapital')) BEGIN
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(18,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
			 END
			 ELSE BEGIN
			    SET @sNewValStr = @sNewVal;
			 END

			 IF(@sNewValStr <>'' AND @sNewValStr IS NOT NULL) BEGIN
			    IF(@sCount = 4) BEGIN
				   SET @sLogDesc = @sLogDesc + CHAR(13) + CHAR(10);
				   SET @sCount = 0;
				END
				SELECT @sIsConverter = IsConverter, @sIsConvUnique = IsConvUnique FROM @sTableProperty WHERE tableName = @pTableName AND propertyName = @sFieldName
				IF(@sIsConverter = 'Y') BEGIN
				   SET  @sLogDesc = @sLogDesc + '<_' + CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END + 
									@sFieldName + '_ '+ 'Converter=' + '''_StatusConverter''' + '>' +@sNewValStr+ '</_' + 
									CASE WHEN @sIsConvUnique = 'Y' THEN '' ELSE @pTableName + '_' END +
									@sFieldName + '_>' + '   ';
				   SET @sCount = @sCount + 1;
				END
				ELSE IF(@sIsConverter = 'N') BEGIN
				   SET  @sLogDesc = @sLogDesc  +  '<_' + @sFieldName + '_>'  +  ': ' + @sNewValStr + '   ';
                   SET @sCount = @sCount + 1;
				END
			 END
		  END
	   END
	   FETCH NEXT FROM curNew INTO @sFieldName,@sNewVal
	END
	CLOSE curNew
	DEALLOCATE curNew
	RETURN @sLogDesc;
END
GO
