SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****78- mCustomer ****/
CREATE PROCEDURE [spa].[SetCustomer]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mCustomer', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,

		@dXmlRowId BIGINT,
		@dAgentLineGrp AS varchar(10),
		@dAgentCodeIn AS varchar(14);

	-- for telb Customer
	DECLARE @pIsSetCustomerID		varchar(1),
			@pIsSetPassword			varchar(1),
			@pAgentCodeIn			varchar(14),
			@pTelbCustomerID		varchar(25),
			@pWebPassword			varchar(64),
			@sAgentCode_Old			nvarchar(20),
			@sAgentCode				nvarchar(20),
			@sAgentCode_Src			nvarchar(20),
			@sTelbCustNextRowId		bigint,
			@sTelbCustomerID		varchar(25),
			@sTelbCustomerNumID		varchar(25),
			@sTelbShadowLoginID		VARCHAR(30),
			@sRandomCustLoginID		VARCHAR(25),
			@sTelebetUsedID			VARCHAR(1) = 'Y',
			@sAgentRowId			bigint,
			@sAgentXMLStr			nvarchar(max)

	DECLARE	@sUpLvlCustomerRid		bigint,
			@sUpLvlCustomerID		VARCHAR(25),
			@sUpLvlCustomerNumID    VARCHAR(25),
			@sUpLvlCurrCode			Varchar(3),
			@sUpLvlBPlayRatio		NUMERIC(12,6),
			@sUpLvlCreditType		VARCHAR(10),
			@sUpLvlNotifyAgent		VARCHAR(10)

	DECLARE @sGameOpUserIdPreFix	VARCHAR(10),
			@sGameOpUserId			VARCHAR(30)

	DECLARE @sTelbAcctVer			INT
	DECLARE @sPlatform			varchar(20)
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--select * from @sReturnRowID return;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML


	--  mCustomer
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetCustomer
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCustCName nvarchar(30),
	                wCustEName nvarchar(40),wNickName nvarchar(40),wFeatureRemark nvarchar(200),wLikeRemark nvarchar(200),wAddress nvarchar(200),
	                wOccupation nvarchar(50),wPost nvarchar(50),wSex char(1),wBirthDate date,wBirthNationality nvarchar(30),
	                wIDType varchar(10),wIDNationality nvarchar(30),wStatus char(1),wType varchar(10),wUpdBy bigint,
	                wUpdDt datetime2(7),wIDNo varchar(30), wEliteCodeIn varchar(14),wGroup varchar(10),wImportRid bigint,
	                wIsTelbet char(1),wTelbCustomerID varchar(30),wTelbPw varchar(64),wTelbSMS varchar(200),wTelbCreditType varchar(10),
	                wTelbCredit numeric(18, 4),wTelbExpireDate date,wTelbCurrCode varchar(3),wTelbWrittenLang varchar(10),
					wIsSetCustomerID varchar(1), wIsSetPassword varchar(1),wWebPassword varchar(64), wTelbCustomerNumID varchar(30), 
					wTelbShadowLoginID varchar(30), wTelbShadowLoginPw varchar(30), wTelbNotifyAgent varchar(10), wTelbBPlayRatio numeric(18, 4), wIsSysTelbPw char(1), 
					wGameOpUserId varchar(30),wRemark nvarchar(200), wIsTelbPremiumAcc CHAR(1), wUpLvlCustomerRid BIGINT, wTelbAcctVer INT, wPlatform varchar(20),
					wIsCertification char(1)
	)

	--  SetUsrSMSGroupSet
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		RowID,
        wSMSGrp,
        wAgentCodeIn,
        wCustomerRid,
        wOutputType,
        wStatus,
		wUpdBy = 1000000000,
		wUpdDt = dbo.fnUTC8Now(),
        RecordState
	INTO
		#sDataSet_SetUsrSMSGroupSet_Tmp
	FROM OPENXML (@sDocHandle, 'DataSet/DataSet/UsrSMSGroupSetRecord', 1)
	WITH (
		RowID BIGINT, wSMSGrp VARCHAR(50), wAgentCodeIn VARCHAR(14), wCustomerRid BIGINT, wOutputType VARCHAR(10), wStatus CHAR(1), wUpdBy BIGINT,wUpdDt DATETIME2(7), RecordState VARCHAR(1)
	)


	--  Set_SetUsrSMSTel
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		*
	INTO
		#sDataSet_SetUsrSMSTel_Tmp
	FROM OPENXML (@sDocHandle, 'DataSet/DataSet/UsrSMSTelRecord', 1)
	WITH (
		RowID BIGINT, wAgentCodeIn VARCHAR(14), wCustomerRid VARCHAR(14), wType VARCHAR(10), wUserLineGrp NVARCHAR(10), wDialCode VARCHAR(5), wTel VARCHAR(20), wSMSGrp VARCHAR(50), wCountryCode CHAR(3),wSunBinding char(1),wUpdBy BIGINT,wUpdDt DATETIME2(7),wStatus CHAR(1), RecordState VARCHAR(1)
	)

	IF EXISTS (SELECT 1 FROM #sDataSet_SetCustomer AS sdssc WHERE sdssc.wIsCertification = 'Y' AND (ISNULL(sdssc.wIDNo, '') = '' OR ISNULL(sdssc.wIDType, '') = ''))
	BEGIN
	    BEGIN 
			SET @pErrCode = 1
			SET @pErrMsg = N'如實名登記, 必須填入ID號碼, 證件類型'
			RAISERROR (@pErrMsg, 11, 1)
		END
	END
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer;
		SET @sRuningIndex = 1 ;
		WHILE @sRuningIndex <= @sRecCount BEGIN
			SELECT @pIsSetCustomerID = wIsSetCustomerID, 
					@pAgentCodeIn = wAgentCodeIn,
					@pTelbCustomerID = wTelbCustomerID,
					@pWebPassword = wWebPassword,
					@sUpLvlCustomerRid = wUpLvlCustomerRid,
					@sTelbAcctVer = wTelbAcctVer,
					@sPlatform = wPlatform
			FROM #sDataSet_SetCustomer WHERE wRowNum = @sRuningIndex;

			SELECT TOP 1 @sAgentCode_Old = wAgentCode_Old, @sAgentCode = wAgentCode, @sAgentCode_Src = wAgentCode_Src  FROM [dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn;
/*
			--op#45027 開戶/使用限制
			IF(@pIsSetCustomerID = 'Y')
			BEGIN
				CREATE TABLE #sAgentShareList (
					wAgentCodeIn VARCHAR(14)
				)

				INSERT INTO #sAgentShareList
				(
				    wAgentCodeIn
				)
				EXEC spq.GetAgentShareList @pShowDirectDownLine = 'Y', -- varchar(14)
				                           @pShowAllDownLine = 'Y'     -- varchar(14)

				IF(
					SELECT COUNT(1)
					FROM #sAgentShareList
					WHERE wAgentCodeIn = @pAgentCodeIn
				) = 0
				AND
				(
					SELECT COUNT(1) 
					FROM dbo.mAgent ma
					WHERE ma.wAgentCodeIn = @pAgentCodeIn
						AND ma.wShareGrp = 'JJE'
				) = 0
				BEGIN
					SET @pErrCode = 4011
					SET @pErrMsg = N'戶口身份限制'
					RAISERROR(@pErrMsg, 11, 1)
				END

				IF(
					SELECT COUNT(1) 
					FROM dbo.mAgent ma
					WHERE ma.wAgentCode = @sAgentCode
						AND ma.wStatus <> 'T'
						AND ma.wIDType IN ('ID', 'PERMIT', 'HKID', 'MOID','CNID')
				) > 0
				BEGIN
					SET @pErrCode = 4011
					SET @pErrMsg = N'戶口身份限制'
					RAISERROR(@pErrMsg, 11, 1)
				END

				IF(
					SELECT COUNT(1) 
					FROM dbo.mAgent ma
					INNER JOIN dbo.eUsrSMSTel eust
						ON eust.wAgentCodeIn = ma.wAgentCodeIn
					WHERE ma.wAgentCode = @sAgentCode
						AND ma.wStatus <> 'T'
						AND eust.wDialCode IN ('86')
				) > 0
				BEGIN
					SET @pErrCode = 4012
					SET @pErrMsg = N'戶口電話限制'
					RAISERROR(@pErrMsg, 11, 1)
				END

				IF(
					SELECT COUNT(1) 
					FROM #sDataSet_SetUsrSMSTel_Tmp sdssustt
					WHERE sdssustt.wDialCode IN ('86')
				) > 0
				BEGIN
					SET @pErrCode = 4012
					SET @pErrMsg = N'戶口電話限制'
					RAISERROR(@pErrMsg, 11, 1)
				END
			END
*/          
			--Update wTelbCustomerID(電投客戶);
			---- Create the variables for the random number generation for shadow id
			DECLARE @Random INT;
			DECLARE @Upper INT;
			DECLARE @Lower INT

			SET @Lower = 1000000 ---- The lowest random number
			SET @Upper = 9999999 ---- The highest random number
			SET @Random = ROUND(((@Upper - @Lower - 1) * RAND() + @Lower), 0)

			WHILE (
					SELECT COUNT(1)
					FROM dbo.mCustomer mc WITH (NOLOCK)
					WHERE mc.wStatus = 'A'
						AND mc.wIsTelbet = 'Y'
						AND mc.wTelbAcctVer = @sTelbAcctVer
						AND mc.wTelbShadowLoginID = 'S' + CAST(@Random AS VARCHAR(10)) + (CASE WHEN (@sPlatform = 'SCDN') THEN '-V' WHEN (@sPlatform = 'SCPP') THEN '-C' ELSE '' END)
					) > 0
			BEGIN
				SET @Random = ROUND(((@Upper - @Lower - 1) * RAND() + @Lower), 0)
			END
			SET @sTelbShadowLoginID = 'S' + CAST(@Random AS VARCHAR(10)) + (CASE WHEN (@sPlatform = 'SCDN') THEN '-V' WHEN (@sPlatform = 'SCPP') THEN '-C' ELSE '' END)

			UPDATE tmp
			SET tmp.wTelbShadowLoginID = @sTelbShadowLoginID
			FROM
				[dbo].[mCustomer] ct WITH (NOLOCK)
			INNER JOIN
				#sDataSet_SetCustomer tmp ON ct.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sRuningIndex 
				AND ISNULL(ct.wTelbShadowLoginID, '') = ''
				AND ct.wIsTelbet = 'Y'
				AND ct.wTelbAcctVer = @sTelbAcctVer

			IF @pIsSetCustomerID = 'Y' AND ISNULL(@pAgentCodeIn,'') <> '' AND ISNULL(@pTelbCustomerID,'') = ''
			BEGIN
				WHILE (@sTelebetUsedID = 'Y')
				BEGIN 
					SET @sRandomCustLoginID = RIGHT('000000' + Cast(CEILING(RAND()*999999) AS VARCHAR), 6)  

					IF (SELECT COUNT(1) 
						FROM dbo.mCustomer mc
						WHERE mc.wIsTelbet = 'Y'
							AND (mc.wTelbCustomerID = @sRandomCustLoginID OR mc.wTelbCustomerNumID = @sRandomCustLoginID )
						) = 0
					BEGIN
						SET @sTelebetUsedID = 'N'
						SET @sTelbCustomerID = @sRandomCustLoginID
						SET @sTelbCustomerNumID = @sRandomCustLoginID
					END
				END
                
				/*
				--EXEC dbo.spaGetCustomerLoginSeqNo @pAgentCodeIn, @sTelbCustNextRowId OUTPUT;
				EXEC spa.GetCustomerLoginSeqNo @pAgentCodeIn, @sUpLvlCustomerRid, @sTelbAcctVer, @sTelbCustNextRowId OUTPUT;
				IF (ISNULL(@sUpLvlCustomerRid, 0) = 0)
				BEGIN
					SET @sTelbCustomerID = (CASE WHEN ISNULL(@sAgentCode_Old,'') = '' THEN @sAgentCode ELSE @sAgentCode_Old END) + '-' + CASE WHEN (@sTelbCustNextRowId > 9999) THEN CAST(@sTelbCustNextRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sTelbCustNextRowId, 4) END + (CASE WHEN (@sPlatform = 'SCDN') THEN '-V' WHEN (@sPlatform = 'SCPP') THEN '-C' ELSE '' END);	
					SET @sTelbCustomerNumID = @sAgentCode_Src + CASE WHEN (@sTelbCustNextRowId > 9999) THEN CAST(@sTelbCustNextRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sTelbCustNextRowId, 4) END + (CASE WHEN (@sPlatform = 'SCDN') THEN 'V' WHEN (@sPlatform = 'SCPP') THEN 'C' ELSE '' END);
				END
				ELSE 
				BEGIN
					-- 2級會員
					SELECT TOP 1 @sUpLvlCustomerID = wTelbCustomerID, @sUpLvlCustomerNumID = wTelbCustomerNumID FROM [dbo].[mCustomer] WHERE RowID = @sUpLvlCustomerRid;

					SET @sTelbCustomerID = @sUpLvlCustomerID + '-' + CASE WHEN (@sTelbCustNextRowId > 999) THEN CAST(@sTelbCustNextRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sTelbCustNextRowId, 3) END + (CASE WHEN (@sPlatform = 'SCDN') THEN '-V' WHEN (@sPlatform = 'SCPP') THEN '-C' ELSE '' END);	
					SET @sTelbCustomerNumID = @sUpLvlCustomerNumID + CASE WHEN (@sTelbCustNextRowId > 999) THEN CAST(@sTelbCustNextRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sTelbCustNextRowId, 3) END + (CASE WHEN (@sPlatform = 'SCDN') THEN 'V' WHEN (@sPlatform = 'SCPP') THEN 'C' ELSE '' END);
				END	
					
				IF ((SELECT COUNT(1) FROM dbo.mTelebetComp mtc WHERE mtc.wAgentCodeIn = @pAgentCodeIn) = 1)
				BEGIN
					SELECT TOP 1 @sGameOpUserIdPreFix = wGameOpUserIdPreFix FROM dbo.mTelebetComp mtc WHERE mtc.wAgentCodeIn = @pAgentCodeIn
					SET @sGameOpUserId = @sGameOpUserIdPreFix + CASE WHEN (@sTelbCustNextRowId > 9999) THEN CAST(@sTelbCustNextRowId AS VARCHAR(10)) ELSE [dbo].[fnFillZero] (@sTelbCustNextRowId, 4) END + (CASE WHEN (@sPlatform = 'SCDN') THEN '-V' WHEN (@sPlatform = 'SCPP') THEN '-C' ELSE '' END);
				END 
                */	

				UPDATE #sDataSet_SetCustomer 
				SET wTelbCustomerID = @sTelbCustomerID, 
					wTelbCustomerNumID = @sTelbCustomerNumID, 
					wTelbShadowLoginID = @sTelbShadowLoginID,
					wGameOpUserId = @sGameOpUserId
				WHERE wRowNum = @sRuningIndex;

				--if @pActionType = 'I' AND ISNULL(@pWebPassword ,'') <> ''
				--BEGIN
				--	SELECT TOP 1  * 
				--		INTO  #sAgent
				--		FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
				--	UPDATE #sAgent SET wWebPassword = @pWebPassword;
				--	SELECT @sAgentXMLStr = (SELECT * 
				--		FROM #sAgent
				--		FOR XML RAW('Record'), ROOT('DataSet'));

				--	EXEC [spa].[SetAgent] @sAgentXMLStr,'U',@pMainCompNo,@pNonceToken,'N',@sAgentRowId OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

				--END
			END

			SET @sRuningIndex = @sRuningIndex + 1;
		END 

	    IF @pActionType = 'I' BEGIN
			-- Check AgentCodeIn and wCustCName

			IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer WHERE ISNULL(wAgentCodeIn,'') = '' OR ISNULL(wCustCName,'') = '') > 0 BEGIN
				SET @pErrCode = 10009001;
				RAISERROR ('Null Agent or Customer Name, Error in SetCusomter', 16, 1);
			END
			-- Check customer. if have customer return Row ID else Insert
			-- need to update Customer ID
			IF(SELECT COUNT(*) FROM mCustomer cust WITH (INDEX(PI_mCustomer03), NOLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				AND data.wIsTelbet <> 'Y'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )) > 0 
			BEGIN

				UPDATE data SET
					RowID = cust.RowID
				FROM mCustomer cust WITH (NOLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )

				UPDATE cust SET
					wIDNo = data.wIDNo
					,wUpdDt = dbo.fnUTC8Now()
				FROM mCustomer cust (ROWLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.RowID = data.RowID
				AND cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )
				AND ISNULL(cust.wIDNo,'') <> ISNULL(data.wIDNo,'')				

			END
			ELSE
			BEGIN
				IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer WHERE ISNULL(wIDNo,'') = '') > 0
				BEGIN
					-- Fill Back wIDNo
					IF (SELECT TOP 1 wGroup FROM #sDataSet_SetCustomer) = 'ROVE'
					BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer data 
						INNER JOIN mAgentRove rove
						ON data.wAgentCodeIn = rove.wAgentCodeIn) = 0 
						BEGIN
							SET @pErrCode = 10009002;
							RAISERROR ('Null Agent in Agent Rove, Error in SetCusomter', 16, 1);
						END
						--ELSE
						--BEGIN
						--	UPDATE data SET wIDNo = rove.wIDNo 
						--	FROM #sDataSet_SetCustomer data
						--	INNER JOIN mAgentRove rove
						--	ON data.wAgentCodeIn = rove.wAgentCodeIn
						--	AND data.wCustCName = rove.wCLastName + rove.wCFirstName
						--END
					END
					ELSE
					BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer data 
						INNER JOIN mAgent ag
						ON data.wAgentCodeIn = ag.wAgentCodeIn) = 0 
						BEGIN
							SET @pErrCode = 10009003;
							RAISERROR ('Null Agent in Agent , Error in SetCusomter', 16, 1);
						END
						--ELSE
						--BEGIN
						--	UPDATE data SET wIDNo = ag.wIDNo 
						--	FROM #sDataSet_SetCustomer data
						--	INNER JOIN mAgent ag
						--	ON data.wAgentCodeIn = ag.wAgentCodeIn
						--END
					END
				END

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCustomer SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetCustomer SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				-- MAIN Logic here, example here is inserting dataset to mCustomer
				INSERT INTO 
					[dbo].[mCustomer](RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCustCName,
						wCustEName,wNickName,wFeatureRemark,wLikeRemark,wAddress,
						wOccupation,wPost,wSex,wBirthDate,wBirthNationality,
						wIDType,wIDNationality,wStatus,wType,wUpdBy,
						wUpdDt,wIDNo, wEliteCodeIn,wGroup,wImportRid,
						wIsTelbet,wTelbCustomerID,wTelbPw,wTelbSMS,wTelbCreditType,
						wTelbCredit,wTelbExpireDate,wTelbCurrCode,wTelbWrittenLang,wCreateDateTime,
						wTelbCustomerNumID,wTelbShadowLoginID,wTelbShadowLoginPw, wTelbNotifyAgent, wTelbBPlayRatio, 
						wIsSysTelbPw, wGameOpUserId,wRemark, wIsTelbPremiumAcc, wUpLvlCustomerRid, wTelbAcctVer, wPlatform, wIsCertification)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCustomer','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCustCName,
						wCustEName,wNickName,wFeatureRemark,wLikeRemark,wAddress,
						wOccupation,wPost,wSex,wBirthDate,wBirthNationality,
						wIDType,wIDNationality,wStatus,wType,wUpdBy,
						dbo.fnUTC8Now() AS wUpdDt,wIDNo, wEliteCodeIn,wGroup,wImportRid,
						ISNULL(wIsTelbet,'N'),wTelbCustomerID,wTelbPw,wTelbSMS,wTelbCreditType,
						wTelbCredit,wTelbExpireDate,wTelbCurrCode,wTelbWrittenLang,dbo.fnUTC8Now() AS wCreateDateTime,
						wTelbCustomerNumID,wTelbShadowLoginID,wTelbShadowLoginPw, wTelbNotifyAgent, isnull(wTelbBPlayRatio, 0), 
						wIsSysTelbPw, wGameOpUserId,wRemark, ISNULL(wIsTelbPremiumAcc, 'N'), ISNULL(wUpLvlCustomerRid, 0), ISNULL(wTelbAcctVer, 0), ISNULL(wPlatform, ''), ISNULL(wIsCertification,'N')
				FROM
					#sDataSet_SetCustomer

				-- Update CustomerRid 
				UPDATE #sDataSet_SetUsrSMSTel_Tmp SET wCustomerRid = @sRowID
				UPDATE #sDataSet_SetUsrSMSGroupSet_Tmp SET wCustomerRid = @sRowID
			END				
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update

			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mCustomer','','N','N','Y','tmp') to get below string
	                wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wAgentCodeIn = tmp.wAgentCodeIn,wCustCName = tmp.wCustCName,wCustEName = tmp.wCustEName,
	                wNickName = tmp.wNickName,wFeatureRemark = tmp.wFeatureRemark,wLikeRemark = tmp.wLikeRemark,wAddress = tmp.wAddress,wOccupation = tmp.wOccupation,
	                wPost = tmp.wPost,wSex = tmp.wSex,wBirthDate = tmp.wBirthDate,wBirthNationality = tmp.wBirthNationality,wIDType = tmp.wIDType,
	                wIDNationality = tmp.wIDNationality,wStatus = tmp.wStatus,wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = dbo.fnUTC8Now(),
	                wIDNo = CASE WHEN ISNULL(tmp.wIDNo,'') = '' THEN ct.wIDNo ELSE tmp.wIDNo END,wEliteCodeIn = tmp.wEliteCodeIn,wGroup = tmp.wGroup,wImportRid = tmp.wImportRid,wIsTelbet = ISNULL(tmp.wIsTelbet,'N'),
				    wTelbCustomerID = tmp.wTelbCustomerID,wTelbPw = tmp.wTelbPw,wTelbSMS = tmp.wTelbSMS,wTelbCreditType = tmp.wTelbCreditType,wTelbCredit = tmp.wTelbCredit,
	                wTelbExpireDate = tmp.wTelbExpireDate,wTelbCurrCode = tmp.wTelbCurrCode,wTelbWrittenLang = tmp.wTelbWrittenLang,
					wTelbShadowLoginID = tmp.wTelbShadowLoginID, wTelbShadowLoginPw = tmp.wTelbShadowLoginPw,
					wTelbNotifyAgent = tmp.wTelbNotifyAgent, wTelbBPlayRatio = isnull(tmp.wTelbBPlayRatio, ct.wTelbBPlayRatio), wIsSysTelbPw = tmp.wIsSysTelbPw, wRemark = tmp.wRemark,
					wIsTelbPremiumAcc = ISNULL(tmp.wIsTelbPremiumAcc, ct.wIsTelbPremiumAcc), wUpLvlCustomerRid = ISNULL(tmp.wUpLvlCustomerRid, ct.wUpLvlCustomerRid), wTelbAcctVer = isnull(tmp.wTelbAcctVer, ct.wTelbAcctVer),
					wIsCertification = ISNULL(tmp.wIsCertification,ct.wIsCertification)
					--,wPlatform = ISNULL(tmp.wPlatform, ct.wPlatform)
	        FROM
	            [dbo].[mCustomer] ct (ROWLOCK)
	        INNER JOIN
	            #sDataSet_SetCustomer tmp ON ct.RowID = tmp.RowID

			-- OP#7126 Level 2 Telebet customer must follow level 1 setting

			SET @sUpLvlCustomerRid = 0 -- Reset Param

			SELECT TOP 1 @sUpLvlCustomerRid = mc.RowID,
				@sUpLvlCurrCode = mc.wTelbCurrCode,
				@sUpLvlBPlayRatio = mc.wTelbBPlayRatio,
				@sUpLvlCreditType = mc.wTelbCreditType,
				@sUpLvlNotifyAgent = mc.wTelbNotifyAgent
			FROM dbo.mCustomer mc
			INNER JOIN #sDataSet_SetCustomer sdssc
				ON sdssc.RowID = mc.RowID
			WHERE mc.wIsTelbet = 'Y'
				AND mc.wTelbAcctVer = @sTelbAcctVer
				AND mc.wIsTelbPremiumAcc = 'Y'

			IF (ISNULL(@sUpLvlCustomerRid, 0) <> 0)
			BEGIN
				UPDATE mc
				SET mc.wTelbCurrCode = @sUpLvlCurrCode,
					mc.wTelbBPlayRatio = @sUpLvlBPlayRatio,
					mc.wTelbCreditType = @sUpLvlCreditType,
					mc.wTelbNotifyAgent = @sUpLvlNotifyAgent
				FROM dbo.mCustomer mc
				WHERE mc.wUpLvlCustomerRid = @sUpLvlCustomerRid
			END

			 -- Update Rove Data
			 -- Off by Jacky Confirm by Luis 2018-03-20
			--SELECT 
			--	sdssc.RowID as wCustomerRid,
			--	ISNULL(sdssc.wCustCName, '') AS wCName,
			--	ISNULL(sdssc.wCustEName, '') AS wEName,
			--	ISNULL(sdssc.wSex, '') AS wGender,
			--	ISNULL(sdssc.wIDType, '') AS wIDType,
			--	(CASE WHEN sdssc.wIDType <> 'OTHER' THEN '' ELSE eri.wOtherIDType END) AS wOtherIDType,
			--	ISNULL(sdssc.wIDNo, '') AS wIDNo,
			--	ISNULL(sdssc.wIDNationality, '') AS wIDIssuePlace,
			--	ISNULL(sdssc.wIDNationality, '') AS wNationality,
			--	ISNULL(sdssc.wOccupation, '') AS wOccupation,
			--	sdssc.wBirthDate AS wBirthDate,
			--	ISNULL(sdssc.wBirthNationality, '') AS wBirthPlace,
			--	sdssc.wUpdDt,
			--	sdssc.wUpdBy 
			-- INTO #sRoveCust
			-- FROM #sDataSet_SetCustomer AS sdssc 
			-- INNER JOIN dbo.eRoveIdentity AS eri WITH (NOLOCK) ON sdssc.RowID = eri.wCustomerRid
			-- WHERE eri.wStatus = 'A'

			-- UPDATE eri
			-- SET
			--	eri.wCName = rc.wCName,
			--	eri.wEName = rc.wEName,
			--	eri.wGender = rc.wGender,
			--	eri.wIDType = rc.wIDType,
			--	eri.wOtherIDType = rc.wOtherIDType,
			--	eri.wIDNo = rc.wIDNo,
			--	eri.wIDIssuePlace = rc.wIDIssuePlace,
			--	eri.wNationality = rc.wNationality,
			--	eri.wOccupation = rc.wOccupation,
			--	eri.wBirthDate = rc.wBirthDate,
			--	eri.wBirthPlace = rc.wBirthPlace,
			--	eri.wUpdDt = rc.wUpdDt,
			--	eri.wUpdBy = rc.wUpdBy
			-- FROM #sRoveCust AS rc
			-- INNER JOIN dbo.eRoveIdentity AS eri ON rc.wCustomerRid = eri.wCustomerRid
			-- WHERE eri.wStatus = 'A'
			--	AND (eri.wCName <> rc.wCName OR eri.wEName <> rc.wEName OR eri.wGender <> rc.wGender OR eri.wIDType <> rc.wIDType OR eri.wOtherIDType <> rc.wOtherIDType 
			--			OR eri.wIDNo <> rc.wIDNo OR eri.wIDIssuePlace <> rc.wIDIssuePlace OR eri.wNationality <> rc.wNationality
			--			OR eri.wOccupation <> rc.wOccupation OR eri.wBirthDate <> rc.wBirthDate OR eri.wBirthPlace <> rc.wBirthPlace) ;	

	    END
		ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mCustomer] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetCustomer);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 10009004;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		--when isSyncFromQLine,@pNonceToken = 'QLine'	
		--QSyncUpdateMCustomer,QSyncInsertMCustomer
		--WebApi:Process_ApiCustomerFromQLine
		IF @pActionType IN('I','U','D') AND ISNULL(@pNonceToken,'') <> 'QLine' BEGIN
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer
			SET @sRuningIndex=1;
			DECLARE @vXML XML;
			DECLARE @dSyncUrl	AS nvarchar(3000);
			WHILE @sRuningIndex <= @sRecCount BEGIN
			    SET @dSyncUrl = NULL;
				SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSet_SetCustomer WHERE wRowNum=@sRuningIndex;
				SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
				IF ISNULL(@dAgentLineGrp, '') = '' 
				BEGIN
	        		SET @dAgentLineGrp = '';
				END
				--EXEC spa.SynRecToOthLineGrp
				----(
				--	@pCompMainNo	 = @pMainCompNo,
				--	@pTableName		 = 'mCustomer',
				--	@pRowId			 = @dXmlRowId,
				--	@pActionType	 = @pActionType, -- I/U/D
				--	@pAgentLineGrp	 = @dAgentLineGrp,
				--	@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
				--	@pIsPostNow		 = 0,
				--	@pErrCode		 = @pErrCode OUTPUT,
				--	@pErrMsg		 = @pErrMsg OUTPUT
				----)
				SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
                IF @dSyncUrl IS NOT NULL
				BEGIN
					SELECT @vXML=
						(SELECT @pMainCompNo		AS pCompMainNo,
								'mCustomer'		AS pTableName,
								@dXmlRowId		AS pRowId,
								@pActionType	AS pActionType,
								@dAgentLineGrp  AS pAgentLineGrp,
								'DEFAULT'		AS pSyncType,
								0				AS pIsPostNow
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END


		IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSTel_Tmp) > 0 
		BEGIN
			DECLARE @pUsrSMSTel XML = (SELECT * FROM #sDataSet_SetUsrSMSTel_Tmp FOR XML RAW('Record'), ROOT('DataSet') );

  			-- Update eUsrSMSTel             
			EXEC spa.SetUsrSMSTel @pUsrSMSTel,@pMainCompNo,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT,'N' 

		END      

		IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSGroupSet_Tmp) > 0 
		BEGIN
			DECLARE @pUsrSMSGroupSet XML = (SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp FOR XML RAW('Record'), ROOT('DataSet') );
			    
			-- Update eUsrSMSGroupSet             
			EXEC spa.SetUsrSMSGroupSet @pUsrSMSGroupSet,@pMainCompNo,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT,'N' 
		END   
		----------------------------------------------------------------------------------------------------------------------------
		-- Return RowID affected
		IF @pRtnTable = 'Y' BEGIN
			SELECT	@pRtnRowID = RowID
			FROM  #sDataSet_SetCustomer

			SELECT RowID = RowID FROM #sDataSet_SetCustomer
		END
		ELSE
		BEGIN
			SELECT @pRtnRowID = RowID FROM #sDataSet_SetCustomer
		END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle


	IF object_id('tempdb..#sDataSet_SetCustomer') IS NOT NULL
		DROP TABLE #sDataSet_SetCustomer
	IF object_id('tempdb..#sDataSet_SetUsrSMSTel_Tmp') IS NOT NULL
		DROP TABLE #sDataSet_SetUsrSMSTel_Tmp
	IF object_id('tempdb..#sDataSet_SetUsrSMSGroupSet_Tmp') IS NOT NULL
		DROP TABLE #sDataSet_SetUsrSMSGroupSet_Tmp
	IF object_id('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
	IF object_id('tempdb..#sRoveCust') IS NOT NULL
		DROP TABLE #sRoveCust
	IF object_id('tempdb..#sAgentShareList') IS NOT NULL
		DROP TABLE #sAgentShareList
		
	
END





GO
