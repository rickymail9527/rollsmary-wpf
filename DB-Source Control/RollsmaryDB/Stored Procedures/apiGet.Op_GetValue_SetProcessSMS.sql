SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[Op_GetValue_SetProcessSMS]
    /*
		版面：營運Menu模塊下所有有關發送SMS的，相關聯的sp是RollsMary_Opearte-->[spa].[SetProcessSMS]
	*/
	@pSmsXML XML,
	@pSmsTelDtlXML	XML,
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT,
			@sDocSmsHandle INT,
			@sDocSmsTelDtlHandle INT
			
    
	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue  NVARCHAR(3000),
		wValue1 VARCHAR(100),
		wValue2 VARCHAR(100)	
	);

	DECLARE  @dSmsTbl  AS TABLE(
		wRowNum INT ,
		RowID BIGINT,
		wCurDateTime DATETIME2(7),
		wSendGrp VARCHAR(1000),
		wMessage NVARCHAR(4000),
		wType VARCHAR(50),
		wStatus CHAR(1),
		wUpdBy BIGINT,
		wAgentLevel SMALLINT,
		wSendType VARCHAR(10)
	);

	DECLARE  @dSmsTelDtlTbl  AS TABLE(
		wRowNum	INT ,wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000)
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	EXEC sp_xml_preparedocument @sDocSmsHandle OUTPUT, @pSmsXML;
	EXEC sp_xml_preparedocument @sDocSmsTelDtlHandle OUTPUT, @pSmsTelDtlXML;
	
	INSERT INTO @sKeyList(wTableName, wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName NVARCHAR(30),
		wKey	NVARCHAR(100)
	);

	INSERT INTO @dSmsTbl(wRowNum, RowID, wCurDateTime, wSendGrp, wMessage, wType, wStatus, wUpdBy, wAgentLevel, wSendType)
		(SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime), RowID, wCurDateTime, wSendGrp, wMessage, wType, wStatus, wUpdBy, wAgentLevel, wSendType
			FROM OPENXML (@sDocSmsHandle, 'DataSet/Record', 1)
			WITH (RowID bigint, wCurDateTime datetime2(7), wSendGrp varchar(1000), wMessage nvarchar(4000), wType varchar(50), wStatus char(1), wUpdBy bigint, wAgentLevel smallint, wSendType VARCHAR(10)));

	INSERT INTO @dSmsTelDtlTbl(wRowNum, wLang, wTelNo, wAgentCodeIn)
		(SELECT ROW_NUMBER() OVER(ORDER BY wLang), wLang, wTelNo, wAgentCodeIn
			FROM OPENXML (@sDocSmsTelDtlHandle, 'DataSet/Record', 1)
			WITH (wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000))
		);

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName = 'mComRID')>0
		BEGIN		      
			INSERT INTO @sRtnList( wTableName, wKey, wValue1 )
			SELECT  k.wTableName, k.wKey,wRoomId
					FROM dbo.mCompany  AS c INNER JOIN
						 @sKeyList  AS k  ON  c.wCompNo = k.wKey
					WHERE k.wTableName = 'mComRID';

		END 

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName = 'mComLG')>0
	BEGIN	
		 WITH  tCompResult AS(
			SELECT ISNULL(c.wLocationGrp, '') AS wLocationGrp,dbo.fnGetMainCompNo(NULL, ISNULL(c.wLocationGrp, '')) AS wDefaultMainCompNo, c.wCompNo 
			FROM [dbo].[mCompany] AS c INNER JOIN
				@sKeyList AS t ON c.wCompNo = t.wKey
			WHERE t.wTableName='mComLG'   
			)
		INSERT INTO @sRtnList ( wTableName, wKey,wValue,wValue1,wValue2 )
			SELECT 'mComLG', r.wCompNo, r.wLocationGrp,  r.wDefaultMainCompNo,
				(SELECT TOP 1 wDate FROM [dbo].[eCompShift] WHERE wComplete = 0 AND wCompNo = r.wDefaultMainCompNo) AS CompShiftDate
			FROM tCompResult AS r;

	END

	IF (SELECT COUNT(1) FROM @sKeyList WHERE wTableName = 'mComSSC')>0
	BEGIN  

		INSERT INTO @sRtnList
					( wTableName, wKey, wValue )
		SELECT B.wTableName, B.wKey, ISNULL(wSmsStaffCage, '')
				FROM dbo.mCompany AS A 
				INNER JOIN @sKeyList AS B ON A.wCompNo=B.wKey
			WHERE B.wTableName='mComSSC';
		
			
	END

	INSERT INTO @sRtnList
				( wTableName, wKey, wValue )
	SELECT 'mSysTable', T.wItemCode, ISNULL(T.wValue, '')
			FROM dbo.mSysTable AS T
		WHERE T.wItemCode IN ('USE_SUNCITY_SMS_API','SMS_PROVIDER','COMPANY_GROUP_ID','SHARE_CHANGE_MANAGE_SMS') OR
		      (T.wItemCode IN ('OVERSEA_STAFF_SMS','OVERSEA_MANAGE_TOURSMS','FOREIGN_MANAGE_MARKER_SMS','MARKETING_STAFF_SMS')  AND wType IN ('SYS', 'SYS_SMS','COMP_CTRL'))
		ORDER BY T.RowID


	--mAgent, mCountry, AgentCodeIn_UOStatus, SendType_UOStatus
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mMuti') > 0
	BEGIN
		DECLARE @sdAgentCodeIn VARCHAR(14),
		        @cRecipient VARCHAR(1000),
				@sRecTelCount INT = 0,
				@sRuningTelIndex INT = 1,
				@sRecCount INT = 0,
				@sRuningIndex INT = 1,
				@sSMSDtlTel VARCHAR(500),
				@sSMSDtlLang VARCHAR(5),
				@sdTel VARCHAR(500),
				@sMessage NVARCHAR(4000),
				@sRowID BIGINT,
				@sUpdBy	BIGINT,
				@sStatus VARCHAR(2),
				@sType VARCHAR(50),
				@sSendType VARCHAR(10),
				@sSendGrp VARCHAR(1000),
				@cRowId INT,
				@sAgentLevel SMALLINT,
				@cSMSDtlItem VARCHAR(8000)

		SELECT @sRecCount = COUNT(1) FROM @dSmsTbl;
		WHILE @sRuningIndex <= @sRecCount BEGIN

			SELECT @sMessage = wMessage, @sUpdBy = wUpdBy,  @sStatus = wStatus, @sType = wType, @sSendType = wSendType, @sSendGrp = wSendGrp, @sAgentLevel = wAgentLevel
			FROM @dSmsTbl WHERE wRowNum = @sRuningIndex;

			-- Add Update User
			IF CHARINDEX('<wUpdByCName>', @sMessage) > 0 
			BEGIN
				SELECT TOP 1 @sMessage = REPLACE(@sMessage, '<wUpdByCName>', wUsrId + ' ' + wCName) FROM dbo.mUsr WHERE RowID = @sUpdBy;
				INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
								SELECT 'mUsr', @sUpdBy, @sMessage, NULL, NULL
			END

			IF @sStatus = 'Q' OR @sStatus = 'R'
			BEGIN
				DECLARE curSend CURSOR FOR 
					SELECT item, RowId FROM dbo.fnSplit(@sSendGrp, ';') WHERE ISNULL(item, '') <> '' ORDER BY RowId
					OPEN curSend 
					FETCH NEXT FROM curSend INTO @cRecipient, @cRowId
					WHILE @@FETCH_STATUS = 0 BEGIN
				    
						SELECT @sdAgentCodeIn = NULL
						SELECT @sRowID = NULL

						SELECT TOP 1 @sRowID = a.RowID ,@sdAgentCodeIn = a.wAgentCodeIn
						FROM [dbo].[mAgent] AS a WHERE a.wAgentCodeIn = @cRecipient;

						INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
						SELECT 
							'mAgent', a.wAgentCodeIn, a.RowID, a.wSmsSingleRoom, a.wWrittenLang
							FROM  [dbo].[mAgent] AS a
							WHERE a.wAgentCodeIn = @cRecipient;

						IF @sRowID IS NULL BEGIN
						   SET @sdTel = ISNULL(@cRecipient, '');
						END
					
						IF @sType LIKE 'SMS_OPERATE_%'
						BEGIN
							--Tel
							IF ISNULL(@sdTel,'') = ''
							BEGIN
								SELECT  @sdTel = '+'+ eus.wDialCode +'-'+ eus.wTel 
									FROM dbo.eUsrSMSTel eus INNER JOIN 
										dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType 
									WHERE wAgentCodeIn = @sdAgentCodeIn AND wSMSType = @sType AND eus.wStatus <> 'T';

								INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
								SELECT 'eUsrSMSTel', @sdAgentCodeIn, @sdTel, NULL, NULL
							END
						END
						ELSE
						BEGIN
							IF ((SELECT COUNT(*) FROM @dSmsTelDtlTbl WHERE  ISNULL(wAgentCodeIn,'') = '' OR wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient) > 0 ) BEGIN 
								SELECT @sRecTelCount = COUNT(1), @sRuningTelIndex = 1 FROM @dSmsTelDtlTbl WHERE ISNULL(wAgentCodeIn,'') = '' OR  wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient;
								WHILE @sRuningTelIndex <= @sRecTelCount BEGIN
									SELECT @sSMSDtlLang = a.wLang, @sSMSDtlTel = a.wTelNo FROM 
											(SELECT ROW_NUMBER() OVER(ORDER BY wLang) AS wRowNum, wLang, wTelNo FROM @dSmsTelDtlTbl WHERE  ISNULL(wAgentCodeIn,'') = '' OR  wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient) AS a 
											WHERE a.wRowNum = @sRuningTelIndex;

									--獲取返回mCountry
									INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
									SELECT 
										'mCountry', @sdAgentCodeIn, c.wDialCode, NULL, NULL
										FROM  [dbo].[mCountry] AS c
										WHERE (@sSMSDtlTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%' OR
											  @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%')

									;WITH c AS (
										SELECT REPLACE(@sSMSDtlTel, '+'+ CAST(wDialCode AS varchar(20)), '+'+ CAST(wDialCode AS varchar(20)) + '-') AS tel, CAST(wDialCode AS varchar(20)) AS dialcode
											,ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum
										FROM dbo.mCountry WHERE @sSMSDtlTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%'
										UNION ALL
										SELECT REPLACE(c.tel, '+'+ y.dialcode, '+'+ y.dialcode + '-') AS tel , c.dialcode, y.wRowNum 
										FROM (SELECT CAST(wDialCode AS varchar(20)) AS dialcode, ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum  
												FROM dbo.mCountry WHERE @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%') AS y 
												INNER JOIN c ON y.wRowNum = c.wRowNum -1
										)

										SELECT @sSMSDtlTel = REPLACE(REPLACE(tel, '--', '-'), ' ', '') FROM c WHERE LEN(tel) = (SELECT MAX(LEN(tel)) FROM c) GROUP BY tel;
										DECLARE cuTelDtl CURSOR FOR 
										SELECT item FROM dbo.fnSplit(@sSMSDtlTel, ',') WHERE ISNULL(item, '') <> ''
										OPEN cuTelDtl 
										FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
										WHILE @@FETCH_STATUS = 0 BEGIN
											SET @sSMSDtlTel = @cSMSDtlItem;

											DECLARE @sUsrSMS_UOStatus varchar(1) = 'A'
											DECLARE @sUsrAPP_UOStatus varchar(1) = 'A'
											DECLARE @sIntAPP_SCStatus varchar(1) = 'A'
											IF ISNULL(@sAgentLevel, 0) <> 99 or @sSendType = 'CUST' BEGIN
												--- @sUsrSMS_UOStatus='Y' - Send SMS
												SELECT 
													@sUsrSMS_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'A' END)
												FROM 
													dbo.eUsrSMSGroupSet euss INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
												WHERE 
													mus.wType = 'AGENT'
													AND euss.wAgentCodeIn = @sdAgentCodeIn
													AND euss.wOutputType = 'SMS_UO'
													AND mus.wSMSType = @sType
												GROUP BY euss.wStatus

												--- @sUsrAPP_UOStatus='Y' - Send UO APP
												SELECT 
													@sUsrAPP_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'A' END)
												FROM 
													dbo.eUsrSMSGroupSet euss INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
												WHERE 
													mus.wType = 'AGENT'
													AND euss.wAgentCodeIn = @sdAgentCodeIn
													AND euss.wOutputType = 'APP_UO'
													AND mus.wSMSType = @sType
												GROUP BY euss.wStatus

												--wValue暫時用來區分類型
												INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
												SELECT 'AgentCodeIn_UOStatus', @sdAgentCodeIn , @sUsrSMS_UOStatus, @sUsrAPP_UOStatus, NULL


											END
											ELSE
											BEGIN
												SET @sUsrSMS_UOStatus = 'A'
												SET @sUsrAPP_UOStatus = 'A'
												SET @sIntAPP_SCStatus = 'A'

												SELECT	
													@sUsrSMS_UOStatus = euss.wStatus
												FROM 
													dbo.eUsrSMSGroupSet euss 
												INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
												INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
												WHERE 
													mus.wType = @sSendType
													AND euss.wOutputType = 'SMS_UO'
													AND mus.wSMSType = @sType
													--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
													AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
													AND eus.wStatus <> 'T'
												GROUP BY euss.wStatus

												--- @sIntAPP_SCStatus='Y' - Send UO APP
												SELECT 
													@sUsrAPP_UOStatus = euss.wStatus
												FROM 
													dbo.eUsrSMSGroupSet euss 
												INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
												INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
												WHERE 
													mus.wType = @sSendType
													AND euss.wOutputType = 'APP_UO'
													AND mus.wSMSType = @sType
													--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
													AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
													AND eus.wStatus <> 'T'
												GROUP BY euss.wStatus
											
												SELECT 
													@sIntAPP_SCStatus = euss.wStatus
												FROM 
													dbo.eUsrSMSGroupSet euss 
												INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
												INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
												WHERE 
													mus.wType = @sSendType
													AND euss.wOutputType = 'APP_SC'
													AND mus.wSMSType = @sType
													--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
													AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
													AND eus.wStatus <> 'T'
												GROUP BY euss.wStatus

												--wValue暫時用來區分類型
												INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue1, wValue2)
												SELECT 'SendType_UOStatus', @cSMSDtlItem , @sUsrSMS_UOStatus, @sUsrAPP_UOStatus, @sIntAPP_SCStatus
											END

											FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
										END
										CLOSE cuTelDtl
										DEALLOCATE cuTelDtl

									SET @sRuningTelIndex = @sRuningTelIndex + 1;
								END
							END
						END
						FETCH NEXT FROM curSend INTO @cRecipient, @cRowId
					END
					CLOSE curSend
					DEALLOCATE curSend

				SET @sRuningIndex = @sRuningIndex + 1;
			END
	     END
	END

	SELECT DISTINCT * FROM @sRtnList

END


GO
