SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetEAgentMDInfo]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eAgentMDInfo', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    --DECLARE @sReturnRowID TABLE (
	    --	RowID		BIGINT
	    --)

		--SELECT RowID from @sReturnRowID
		--RETURN 
		/*
		RowID,
		wRefRID,
		wAgentCodeIn,
		wFeature,
		wAddress,
		wPostCode,
		wAccountBook,
		wAccountBookRemark,
		wCharacter
		*/
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEAgentMDInfo
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
		    wRefRID bigint,
		    wAgentCodeIn varchar(14),
		    wFeature nvarchar(100),
		    wAddress nvarchar(200),
		    wPostCode varchar(30),
		    wAccountBook char(1),
		    wAccountBookRemark nvarchar(100),
		    wCharacter varchar(30),
			wAgentExperience varchar(15),
			wCName			nvarchar(50),
			wEName			nvarchar(40),
			wNickName		nvarchar(40),
			wSex			char(1),
			wBirthDate		date,
			wAgentType		varchar(15),
			wAccountType	varchar(10),
			wNationality	varchar(3),
			wIDType			varchar(50),
			wIDNo			varchar(50),
			wPassptExpiry	date,
			wLang1			varchar(50),
			wEmail			nvarchar(50),
			wSMS_Remark		nvarchar(50),
			wQQ				varchar(30),
			wWeChat			nvarchar(30),
			wWhatsapp		varchar(50),
			wLine			varchar(50),
			wProvinceCode	varchar(14),
			wCityCode		varchar(14),
			wCountyCode		varchar(14),
			wLoyaltyRating  varchar(14),
			wFundSourceRemark nvarchar(4000)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence   		        
				UPDATE #sDataSet_SetEAgentMDInfo SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetEAgentMDInfo;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					IF(NOT EXISTS(SELECT
						1
					FROM
						#sDataSet_SetEAgentMDInfo tmp
					INNER JOIN
						[dbo].[eAgentMD] md
					ON 
						tmp.wAgentCodeIn = md.wAgentCodeIn
					INNER JOIN
						[dbo].[eAgentMDInfo] mdInfo
					ON 
						md.RowID = mdInfo.wRefRID
					WHERE
						wRowNum = @sRuningIndex
					AND
						md.wStatus = 'C'))
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT			
						UPDATE 
							 tmp
						SET 
							RowID = @sRowID 
						FROM
							#sDataSet_SetEAgentMDInfo tmp
						WHERE
							wRowNum = @sRuningIndex
					END
					SET @sRuningIndex = @sRuningIndex + 1;
				END 
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[eAgentMDInfo](
						RowID,
						wRefRID,
						wAgentCodeIn,
						wFeature,
						wAddress,
						wPostCode,
						wAccountBook,
						wAccountBookRemark,
						wCharacter,
						wAgentExperience,
						wCName,
						wEName,
						wNickName,
						wSex,
						wBirthDate,
						wAgentType,
						wAccountType,
						wNationality,
						wIDType,
						wIDNo,
						wPassptExpiry,
						wLang1,
						wEmail,
						wSMS_Remark,	
						wQQ,
						wWeChat,	
						wWhatsapp,
						wLine,
						wProvinceCode,
						wCityCode,
						wCountyCode,
						wLoyaltyRating,
						wFundSourceRemark)
				SELECT
	            		RowID,
						wRefRID,
						wAgentCodeIn,
						wFeature,
						wAddress,
						wPostCode,
						wAccountBook,
						wAccountBookRemark,
						wCharacter,
						wAgentExperience,
						wCName,
						wEName,
						wNickName,
						wSex,
						wBirthDate,
						wAgentType,
						wAccountType,
						wNationality,
						wIDType,
						wIDNo,
						wPassptExpiry,
						wLang1,
						wEmail,
						wSMS_Remark,	
						wQQ,
						wWeChat,	
						wWhatsapp,
						wLine,
						wProvinceCode,
						wCityCode,
						wCountyCode,
						wLoyaltyRating,
						wFundSourceRemark
				FROM
					#sDataSet_SetEAgentMDInfo am
				WHERE
					NOT EXISTS
				(
					SELECT
						1
					FROM
						[dbo].[eAgentMD] md WITH (HOLDLOCK)
					INNER JOIN
						[dbo].[eAgentMDInfo] mdInfo WITH (HOLDLOCK)
					ON
						md.RowID = mdInfo.wRefRID
					WHERE
						md.wStatus = 'C'
					AND
						md.wAgentCodeIn = am.wAgentCodeIn
				)

				UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						RowID = tmp.RowID,
						wRefRID = tmp.wRefRID,
						wAgentCodeIn = tmp.wAgentCodeIn,
						wFeature = tmp.wFeature,
						wAddress = tmp.wAddress,
						wPostCode = tmp.wPostCode,
						wAccountBook = tmp.wAccountBook,
						wAccountBookRemark = tmp.wAccountBookRemark,
						wCharacter = tmp.wCharacter,
						wAgentExperience = tmp.wAgentExperience,
						wCName = tmp.wCName,
						wEName = tmp.wEName,
						wNickName = tmp.wNickName,
						wSex = tmp.wSex,
						wBirthDate = tmp.wBirthDate,
						wAgentType = tmp.wAgentType,
						wAccountType = tmp.wAccountType,
						wNationality = tmp.wNationality,
						wIDType = tmp.wIDType,
						wIDNo = tmp.wIDNo,
						wPassptExpiry = tmp.wPassptExpiry,
						wLang1 = tmp.wLang1,
						wEmail = tmp.wEmail,
						wSMS_Remark = tmp.wSMS_Remark,	
						wQQ = tmp.wQQ,
						wWeChat = tmp.wWeChat,	
						wWhatsapp = tmp.wWhatsapp,
						wLine = tmp.wLine,
						wProvinceCode = tmp.wProvinceCode,
						wCityCode = tmp.wCityCode,
						wCountyCode = tmp.wCountyCode,
						wLoyaltyRating = tmp.wLoyaltyRating,
						wFundSourceRemark = tmp.wFundSourceRemark
	            FROM
	            	[dbo].[eAgentMDInfo] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMDInfo tmp ON am.RowID = tmp.RowID
				WHERE
					tmp.RowID = 0
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						RowID = tmp.RowID,
						wRefRID = tmp.wRefRID,
						wAgentCodeIn = tmp.wAgentCodeIn,
						wFeature = tmp.wFeature,
						wAddress = tmp.wAddress,
						wPostCode = tmp.wPostCode,
						wAccountBook = tmp.wAccountBook,
						wAccountBookRemark = tmp.wAccountBookRemark,
						wCharacter = tmp.wCharacter,
						wAgentExperience = tmp.wAgentExperience,
						wCName = tmp.wCName,
						wEName = tmp.wEName,
						wNickName = tmp.wNickName,
						wSex = tmp.wSex,
						wBirthDate = tmp.wBirthDate,
						wAgentType = tmp.wAgentType,
						wAccountType = tmp.wAccountType,
						wNationality = tmp.wNationality,
						wIDType = tmp.wIDType,
						wIDNo = tmp.wIDNo,
						wPassptExpiry = tmp.wPassptExpiry,
						wLang1 = tmp.wLang1,
						wEmail = tmp.wEmail,
						wSMS_Remark = tmp.wSMS_Remark,	
						wQQ = tmp.wQQ,
						wWeChat = tmp.wWeChat,	
						wWhatsapp = tmp.wWhatsapp,
						wLine = tmp.wLine,
						wProvinceCode = tmp.wProvinceCode,
						wCityCode = tmp.wCityCode,
						wCountyCode = tmp.wCountyCode,
						wLoyaltyRating = tmp.wLoyaltyRating,
						wFundSourceRemark = tmp.wFundSourceRemark
	            FROM
	            	[dbo].[eAgentMDInfo] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMDInfo tmp ON am.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment
	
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
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetEAgentMDInfo') IS NOT NULL 
			DROP TABLE #sDataSet_SetEAgentMDInfo
	END
GO
