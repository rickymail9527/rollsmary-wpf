SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GetSMSTemplateList]
(
	/*
		版面: Utility for Search SMS Template

		exec [util].[GetSMSTemplateList] 'SMS_CUSTWINLOSS', 'Y', 6, ''
		exec [util].[GetSMSTemplateList] 'SMS_CUSTWINLOSS_OPEN', 'N', 6, 'zh-TW'
		exec [util].[GetSMSTemplateList] 'SMS_IOU', 'N', 6, 'zh-TW'

		RecipientType : GLOBAL = 1, ROLLING_AGENT = 2, INTRODUCER = 3, SHARE = 4, MANAGEMENT = 5, AGENT = 6, CUSTOMER = 7, AGENT_XZ = 8
	*/		
	@pTemplateType VARCHAR(50),
	@pIsLikeSearch VARCHAR(1) ='N',		-- Y/N
	@pRecipientType INT = 0,			-- 0 for all
	@pLanguage VARCHAR(10) = 'zh-TW'	-- empty for all
)
AS

BEGIN
	PRINT 'EXEC [util].[GetSMSTemplateList] @pTemplateType, @pIsLikeSearch, @pRecipientType, @pLanguage'
	PRINT '@pRecipientType : GLOBAL = 1, ROLLING_AGENT = 2, INTRODUCER = 3, SHARE = 4, MANAGEMENT = 5, AGENT = 6, CUSTOMER = 7, AGENT_XZ = 8'
	PRINT '@pLanguage : zh-TW, zh-CN, en-US, jp-JP, ko-KO, th-TH' 
	SET NOCOUNT ON;	
	Create table #sTemplateTypeList
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wSMSLexL1RID BIGINT
		--UNIQUE Clustered (wTemplateType, wSMSLexL1RID)
    );
	Create table #sTemplateTypeValueList
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wSMSLexL1RID BIGINT,
		wSMSLexL2RID BIGINT,
		wSMSLexL3RID BIGINT,
		wTemplateType VARCHAR(50),
		wRecipientType INT,
		wLang VARCHAR(10),
		wTabKeySeq INT,
    	wTabKeyValue NVARCHAR(1000),
		wLevel INT,
		wCondtion VARCHAR(10),
		wTemplateName NVARCHAR(1000),
		wTemplateNameValue NVARCHAR(3000), 
		wIfCondition NVARCHAR(1000),
		wIfConditionValue NVARCHAR(1000),
		wHaveNextLevel VARCHAR(1)
    );
    Create table #sTemplateTempList
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wTemplateTypeValueListRID BIGINT
    );

	DECLARE @sLoopCount INT, @sLoopStart INT 
	DECLARE @sLoopDtlCount INT, @sLoopDtlStart INT 
	DECLARE @sSMSLexL1RID BIGINT, @sSMSLexL2RID BIGINT
	DECLARE @sTemplateType VARCHAR(50), @sTemplateValue NVARCHAR(4000), @sRecipientType INT, @sLang VARCHAR(10), @sTabKeyValue NVARCHAR(1000), @sTabKeySeq INT
	DECLARE @sTemplateName_LastLv NVARCHAR(1000), @sTemplateName NVARCHAR(1000), @sTemplateNameValue NVARCHAR(3000)
	DECLARE @sIfCondition NVARCHAR(1000), @sIfConditionValue NVARCHAR(1000), @sIfTrueTemplateValue NVARCHAR(1000), @sIfFalseTemplateValue NVARCHAR(1000), @sL2FunctionCall NVARCHAR(500)
	--------------------------------------------------------------
	INSERT INTO #sTemplateTypeList
	        ( wSMSLexL1RID )
	SELECT RowID
		FROM dbo.mSMSLexL1 
		WHERE ((@pIsLikeSearch ='N' AND wTemplateType =@pTemplateType) OR (@pIsLikeSearch ='Y' AND wTemplateType LIKE @pTemplateType + N'%'))
				AND (@pRecipientType = 0 OR (@pRecipientType !=0 AND wRecipientType =@pRecipientType))
				AND (@pLanguage ='' OR (@pLanguage !='' AND wLang =@pLanguage))
		GROUP BY RowID
		Order BY MAX(wTemplateType), MAX(wRecipientType), MAX(wLang)

	--------------------------------------------------------------		
	DECLARE @sTabStartLoc INT, @sTabEndLoc INT, @sTabKey NVARCHAR(100)
	DECLARE @sLoopStartLevel INT
	
	SET @sLoopStart = 1
	SELECT @sLoopCount = COUNT(*) FROM #sTemplateTypeList
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN				
		SELECT @sSMSLexL1RID = RowID, @sTemplateType = wTemplateType, @sRecipientType = wRecipientType, @sLang = wLang, @sTemplateValue = wTemplateValue
			FROM dbo.mSMSLexL1 WHERE RowID IN (SELECT wSMSLexL1RID FROM #sTemplateTypeList WHERE wRowId = @sLoopStart)
		PRINT '---------'
		PRINT @sTemplateType +' ('+ CAST(@sRecipientType AS VARCHAR(10)) +','+ @sLang +')'
		PRINT @sTemplateValue		
		---- Get Template Value
		SET @sLoopDtlStart = 0
		SET @sLoopDtlCount = 200
		WHILE @sLoopDtlStart <= @sLoopDtlCount
		BEGIN
			SET @sTabStartLoc = CHARINDEX('<', @sTemplateValue)
			SET @sTabEndLoc = CHARINDEX('>', @sTemplateValue)
			SET @sTabKey = SUBSTRING(@sTemplateValue, @sTabStartLoc, @sTabEndLoc - (@sTabStartLoc-1))			
--SELECT @sTemplateValue, @sTabKey, @sTabStartLoc, @sTabEndLoc
			SET @sTemplateValue = REPLACE(@sTemplateValue, @sTabKey, '')
			SET @sTemplateName = REPLACE(REPLACE(@sTabKey, N'<', ''), N'>', '')
			
			INSERT INTO #sTemplateTypeValueList
			        ( wSMSLexL1RID ,
					  wSMSLexL2RID ,
					  wSMSLexL3RID ,
			          wTemplateType ,
			          wRecipientType ,
			          wLang ,
					  wTabKeySeq,
			          wTabKeyValue ,
					  wLevel,
					  wCondtion,					  
					  wTemplateName,
					  wTemplateNameValue,
					  wIfCondition,
					  wIfConditionValue,
					  wHaveNextLevel
			        )
			VALUES  ( @sSMSLexL1RID , -- wSMSLexL1RID - bigint
					  NULL,
					  NULL,
			          @sTemplateType , -- wTemplateType - varchar(50)
			          @sRecipientType , -- wRecipientType - int
			          @sLang , -- wLang - varchar(10)
			          @sLoopDtlStart,
					  @sTemplateName , -- wTabKeyValue - varchar(50)					  
					  1,  -- wLevel - int
					  '-',
					  @sTemplateName,
					  '',
					  '',
					  '',
					  'Y'
			        )

			IF (CHARINDEX('<', @sTemplateValue)) = 0 BEGIN
				SET @sLoopDtlStart = @sLoopDtlCount + 1
			END
			ELSE BEGIN
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END
		END
		----
--SELECT * FROM #sTemplateTypeValueList WHERE wSMSLexL1RID=@sSMSLexL1RID
		SET @sLoopStart =  @sLoopStart + 1;
	END;
	
	--------------------------------------------------------------
	DECLARE @sLoopLevelStart INT, @sLoopLevelCount INT, @sTempListRID BIGINT, @sIsFirstTabKey VARCHAR(1)
	SET @sLoopLevelStart = 1
	SET @sLoopLevelCount = 15
	WHILE @sLoopLevelStart <= @sLoopLevelCount 
	BEGIN			
		-- Create Loop List
		TRUNCATE TABLE #sTemplateTempList
		INSERT INTO #sTemplateTempList
		        ( wTemplateTypeValueListRID )
		SELECT wRowId
			FROM #sTemplateTypeValueList 
			WHERE wLevel=@sLoopLevelStart AND wHaveNextLevel = 'Y'
			ORDER BY wRowId

		IF (SELECT COUNT(*) FROM #sTemplateTempList) = 0 BEGIN
			BREAK;
		END				

		-- Loop Level	
		SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM #sTemplateTempList
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN					
			SET	@sIfTrueTemplateValue ='';
			SET	@sIfFalseTemplateValue ='';
			SET @sL2FunctionCall ='';
			SELECT @sSMSLexL1RID = tv.wSMSLexL1RID, @sTemplateType = tv.wTemplateType, @sRecipientType = tv.wRecipientType, @sLang = tv.wLang, 
					@sTabKeyValue = tv.wTabKeyValue, @sTabKeySeq = tv.wTabKeySeq,
					@sSMSLexL2RID = s2.RowID, @sIfCondition = s2.wIfCondition, @sIfTrueTemplateValue = s2.wIfTrueTemplateValue, @sIfFalseTemplateValue = s2.wIfFalseTemplateValue,
					@sL2FunctionCall = s2.wL2FunctionCall, @sTemplateName_LastLv = tv.wTemplateName, 
					@sTempListRID = tl.wRowId
				FROM #sTemplateTempList tl 
					INNER JOIN #sTemplateTypeValueList tv ON tv.wRowId = tl.wTemplateTypeValueListRID
					INNER JOIN mSMSLexL2 s2 ON s2.wTemplateType=tv.wTemplateType AND s2.wRecipientType=tv.wRecipientType 
								AND s2.wLang=tv.wLang AND s2.wTemplateName=tv.wTemplateName
			WHERE tl.wRowId = @sLoopStart AND (s2.wIfCondition != '' OR s2.wL2FunctionCall !='')

			---- Create Record when wL2FunctionCall != ''
			IF (@sL2FunctionCall != '') BEGIN
				SET @sTemplateName = @sTemplateName_LastLv
				SET @sTemplateNameValue = @sL2FunctionCall

				INSERT INTO #sTemplateTypeValueList
							( wSMSLexL1RID ,
							  wSMSLexL2RID ,
							  wSMSLexL3RID ,
							  wTemplateType ,
							  wRecipientType ,
							  wLang ,
							  wTabKeySeq,
							  wTabKeyValue ,
							  wLevel,
							  wCondtion,					  
							  wTemplateName,
							  wTemplateNameValue,
							  wIfCondition,
							  wIfConditionValue,
							  wHaveNextLevel
							)
					VALUES  ( @sSMSLexL1RID , -- wSMSLexL1RID - bigint
							  @sSMSLexL2RID,
							  NULL,
							  @sTemplateType , -- wTemplateType - varchar(50)
							  @sRecipientType , -- wRecipientType - int
							  @sLang , -- wLang - varchar(10)
							  @sTabKeySeq ,
							  @sTabKeyValue + N'_'+ CONVERT(VARCHAR(10), @sTempListRID) , -- wTabKeyValue - varchar(50)
							  @sLoopLevelStart+1,  -- wLevel - int
							  '',
							  @sTemplateName,
							  @sTemplateNameValue,
							  '',
							  '',
							  'N'
							)
			END

			---- Loop Get Template Value (when true)
			SET @sIfConditionValue = @sIfTrueTemplateValue
			SET @sIsFirstTabKey = 'Y'
			IF ISNULL(@sIfTrueTemplateValue, '') != '' BEGIN
				SET @sLoopDtlStart = 0
				SET @sLoopDtlCount = 200
				WHILE @sLoopDtlStart <= @sLoopDtlCount
				BEGIN
							
					SET @sTabStartLoc = CHARINDEX('<', @sIfTrueTemplateValue)
					SET @sTabEndLoc = CHARINDEX('>', @sIfTrueTemplateValue)
					SET @sTabKey = SUBSTRING(@sIfTrueTemplateValue, @sTabStartLoc, @sTabEndLoc - (@sTabStartLoc-1))			
	--SELECT 'TRUE', @sIfTrueTemplateValue, @sTabKey, @sTabStartLoc, @sTabEndLoc
					SET @sIfTrueTemplateValue = REPLACE(@sIfTrueTemplateValue, @sTabKey, '')
					SET @sTemplateName = REPLACE(REPLACE(@sTabKey, N'<', ''), N'>', '')
					SET @sTemplateNameValue = ''
					IF (@sTemplateName = '') BEGIN
						SET @sTemplateName = @sIfTrueTemplateValue
						SET @sTemplateNameValue = @sIfTrueTemplateValue
					END				
			
					INSERT INTO #sTemplateTypeValueList
							( wSMSLexL1RID ,
							  wSMSLexL2RID ,
							  wSMSLexL3RID ,
							  wTemplateType ,
							  wRecipientType ,
							  wLang ,
							  wTabKeySeq,
							  wTabKeyValue ,
							  wLevel,
							  wCondtion,					  
							  wTemplateName,
							  wTemplateNameValue,
							  wIfCondition,
							  wIfConditionValue,
							  wHaveNextLevel
							)
					VALUES  ( @sSMSLexL1RID , -- wSMSLexL1RID - bigint
							  @sSMSLexL2RID,
							  NULL,
							  @sTemplateType , -- wTemplateType - varchar(50)
							  @sRecipientType , -- wRecipientType - int
							  @sLang , -- wLang - varchar(10)
							  @sTabKeySeq ,
							  @sTabKeyValue + N'_'+ dbo.fnFillZero(@sTempListRID,2) + N'TRUE#' + dbo.fnFillZero(@sLoopDtlStart,2) , -- wTabKeyValue - varchar(50)
							  @sLoopLevelStart+1,  -- wLevel - int
							  (CASE WHEN @sIsFirstTabKey='Y' THEN 'TRUE' ELSE '' END),
							  @sTemplateName,
							  @sTemplateNameValue,
							  (CASE WHEN @sIsFirstTabKey='Y' THEN @sIfCondition ELSE '' END),
							  (CASE WHEN @sIsFirstTabKey='Y' THEN @sIfConditionValue ELSE '' END),
							  'Y'
							)

					IF (CHARINDEX('<', @sIfTrueTemplateValue)) = 0 BEGIN
						SET @sLoopDtlStart = @sLoopDtlCount + 1
					END
					ELSE BEGIN
						SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
					END
					SET @sIsFirstTabKey = 'N'
				END
			END

			---- Loop Get Template Value (when false)
			SET @sIfConditionValue = @sIfFalseTemplateValue
			SET @sIsFirstTabKey = 'Y'	
			IF ISNULL(@sIfFalseTemplateValue, '') != '' BEGIN
				SET @sLoopDtlStart = 0
				SET @sLoopDtlCount = 200
				WHILE @sLoopDtlStart <= @sLoopDtlCount
				BEGIN									
					SET @sTabStartLoc = CHARINDEX('<', @sIfFalseTemplateValue)
					SET @sTabEndLoc = CHARINDEX('>', @sIfFalseTemplateValue)
					SET @sTabKey = SUBSTRING(@sIfFalseTemplateValue, @sTabStartLoc, @sTabEndLoc - (@sTabStartLoc-1))			
	--SELECT 'FALSE', @sIfFalseTemplateValue, @sTabKey, @sTabStartLoc, @sTabEndLoc
					SET @sIfFalseTemplateValue = REPLACE(@sIfFalseTemplateValue, @sTabKey, '')
					SET @sTemplateName = REPLACE(REPLACE(@sTabKey, N'<', ''), N'>', '')
					SET @sTemplateNameValue = ''
					IF (@sTemplateName = '') BEGIN
						SET @sTemplateName = @sIfFalseTemplateValue
						SET @sTemplateNameValue = @sIfFalseTemplateValue
					END

					INSERT INTO #sTemplateTypeValueList
							( wSMSLexL1RID ,
							  wSMSLexL2RID ,
							  wSMSLexL3RID ,
							  wTemplateType ,
							  wRecipientType ,
							  wLang ,
							  wTabKeySeq ,
							  wTabKeyValue ,
							  wLevel,
							  wCondtion,
							  wTemplateName,
							  wTemplateNameValue,
							  wIfCondition,
							  wIfConditionValue,
							  wHaveNextLevel
							)
					VALUES  ( @sSMSLexL1RID , -- wSMSLexL1RID - bigint
							  @sSMSLexL2RID,
							  NULL,
							  @sTemplateType , -- wTemplateType - varchar(50)
							  @sRecipientType , -- wRecipientType - int
							  @sLang , -- wLang - varchar(10)
							  @sTabKeySeq ,
							  @sTabKeyValue + N'_'+ dbo.fnFillZero(@sTempListRID,2) + N'FALSE#' + dbo.fnFillZero(@sLoopDtlStart,2) , -- wTabKeyValue - varchar(50)
							  @sLoopLevelStart+1,  -- wLevel - int
							  (CASE WHEN @sIsFirstTabKey='Y' THEN 'FALSE' ELSE '' END),
							  @sTemplateName,
							  @sTemplateNameValue,
							  (CASE WHEN @sIsFirstTabKey='Y' THEN @sIfCondition ELSE '' END),
							  (CASE WHEN @sIsFirstTabKey='Y' THEN @sIfConditionValue ELSE '' END),
							  'Y'
							)

					IF (CHARINDEX('<', @sIfFalseTemplateValue)) = 0 BEGIN
						SET @sLoopDtlStart = @sLoopDtlCount + 1
					END
					ELSE BEGIN
						SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
					END
					SET @sIsFirstTabKey = 'N'
				END
			END
			----
		
			SET @sLoopStart =  @sLoopStart + 1;
		END;	
		----
		
		SET @sLoopLevelStart =  @sLoopLevelStart + 1;
	END

	--------------------------------------------------------------
	UPDATE tv SET tv.wSMSLexL3RID = s3.RowID, tv.wTemplateNameValue = s3.wValue
		FROM #sTemplateTypeValueList tv
		INNER JOIN dbo.mSMSLexL3 s3 ON s3.wTemplateType=tv.wTemplateType AND s3.wLang=tv.wLang AND s3.wTemplateName=tv.wTemplateName
	UPDATE tv SET tv.wSMSLexL3RID = s3.RowID, tv.wTemplateNameValue = s3.wValue
		FROM #sTemplateTypeValueList tv
		INNER JOIN dbo.mSMSLexL3 s3 ON s3.wTemplateType=tv.wTemplateType AND s3.wLang=tv.wLang AND s3.wTemplateName=REPLACE(tv.wTemplateName, 'wtxt', 'txt')

	--------------------------------------------------------------
	--SELECT s1.*
	--	FROM dbo.mSMSLexL1 s1
	--	INNER JOIN #sTemplateTypeList t ON t.wSMSLexL1RID=s1.RowID
	-----------
	SELECT wSMSLexL1RID AS L1RID, wSMSLexL2RID AS L2RID, wSMSLexL3RID AS L3RID, wTabKeySeq AS wSeq, wTabKeyValue, wIfCondition, wCondtion, wLevel, --wRowId,
			SPACE((wLevel-1) * 10) + wTemplateName + (CASE WHEN wCondtion IN ('TRUE','FALSE') THEN N' (' + wCondtion + N')' ELSE '' END) AS wTemplateNameFlow,
			wTemplateNameValue, wIfConditionValue, wTemplateType, wRecipientType, wLang
		FROM #sTemplateTypeValueList 
		ORDER BY wRecipientType, wLang, wSMSLexL1RID, wTabKeySeq, wTabKeyValue, wRowId
	--------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sTemplateTypeList') IS NOT NULL
		DROP TABLE #sTemplateTypeList
	IF OBJECT_ID('tempdb..#sTemplateTypeValueList') IS NOT NULL
		DROP TABLE #sTemplateTypeValueList
	IF OBJECT_ID('tempdb..#sTemplateTempList') IS NOT NULL
		DROP TABLE #sTemplateTempList	

	RETURN

END

GO
