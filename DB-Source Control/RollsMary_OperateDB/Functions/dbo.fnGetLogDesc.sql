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

	--eOperateTranDtl
	IF(@pTableName = 'eOperateTranDtl') BEGIN
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusPlace','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusOperate','Y','Y')  --Converter 唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wStatusSMS','Y','Y')  --Converter  唯一
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wCapital','N','N')
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wRolling','N','N')
	INSERT INTO @sTableProperty VALUES('eOperateTranDtl','wWinLoss','N','N')
	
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
			IF(@sFieldName = 'wProvince') BEGIN
			    SELECT TOP 1 @sNewValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sNewVal ;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
				SELECT TOP 1 @sOrgValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sOrgVal;
				SET @sOrgValStr = ISNULL(@sOrgValStr,N'空白')
			 END
			 ELSE IF(@sFieldName IN ('wAmount','wWinLoss','wCapital')) BEGIN
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(8,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
				SET @sOrgValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(8,4),(CONVERT(decimal(18,4),@sOrgVal)/10000)));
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
		     IF(@sFieldName = 'wProvince' AND @sNewValStr IS NOT NULL) BEGIN
			    SELECT TOP 1 @sNewValStr = wTitle FROM mLookUp WHERE wType = 'PROVI' AND wActive = 'Y' AND wCode = @sNewValStr ;
				SET @sNewValStr = ISNULL(@sNewValStr,N'空白')
			 END
			 ELSE IF(@sFieldName IN ('wAmount','wWinLoss','wCapital')) BEGIN
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(8,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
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
			    SET @sNewValStr = CONVERT(NVARCHAR(MAX),CONVERT(DECIMAL(8,4),(CONVERT(decimal(18,4),@sNewVal)/10000)));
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
