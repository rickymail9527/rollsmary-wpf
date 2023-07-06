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
	        @sThisTableName			VARCHAR(50) = 'AgentMDInfo', -- For RowID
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
						[SUNERP].[dbo].[AgentMD] md
					ON 
						tmp.wAgentCodeIn = md.AgentCodeIn
					INNER JOIN
						[SUNERP].[dbo].[AgentMDInfo] mdInfo
					ON 
						md.RowID = mdInfo.RefRID
					WHERE
						wRowNum = @sRuningIndex
					AND
						md.RecStatus = 'C'))
					BEGIN
						EXEC SUNERP.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT			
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
					[SUNERP].[dbo].[AgentMDInfo](
						RowID,
						RefRID,
						AgentCodeIn,
						Feature,
						Address,
						PostCode,
						AccountBook,
						AccountBookRemark,
						Character,
						AgentExperience,
						CName,
						EName,
						NickName,
						Sex,
						BirthDate,
						AgentType,
						AccountType,
						Nationality,
						IDType,
						IDNo,
						PassptExpiry,
						Lang1,
						Email,
						SMS_Remark,	
						QQ,
						WeChat,	
						Whatsapp,
						Line,
						ProvinceCode,
						CityCode,
						CountyCode,
						LoyaltyRating,
						FundSourceRemark)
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
						[SUNERP].[dbo].[AgentMD] md WITH (HOLDLOCK)
					INNER JOIN
						[SUNERP].[dbo].[AgentMDInfo] mdInfo WITH (HOLDLOCK)
					ON
						md.RowID = mdInfo.RefRID
					WHERE
						md.RecStatus = 'C'
					AND
						md.AgentCodeIn = am.wAgentCodeIn
				)

				UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						RowID = tmp.RowID,
						RefRID = tmp.wRefRID,
						AgentCodeIn = tmp.wAgentCodeIn,
						Feature = tmp.wFeature,
						Address = tmp.wAddress,
						PostCode = tmp.wPostCode,
						AccountBook = tmp.wAccountBook,
						AccountBookRemark = tmp.wAccountBookRemark,
						Character = tmp.wCharacter,
						AgentExperience = tmp.wAgentExperience,
						CName = tmp.wCName,
						EName = tmp.wEName,
						NickName = tmp.wNickName,
						Sex = tmp.wSex,
						BirthDate = tmp.wBirthDate,
						AgentType = tmp.wAgentType,
						AccountType = tmp.wAccountType,
						Nationality = tmp.wNationality,
						IDType = tmp.wIDType,
						IDNo = tmp.wIDNo,
						PassptExpiry = tmp.wPassptExpiry,
						Lang1 = tmp.wLang1,
						Email = tmp.wEmail,
						SMS_Remark = tmp.wSMS_Remark,	
						QQ = tmp.wQQ,
						WeChat = tmp.wWeChat,	
						Whatsapp = tmp.wWhatsapp,
						Line = tmp.wLine,
						ProvinceCode = tmp.wProvinceCode,
						CityCode = tmp.wCityCode,
						CountyCode = tmp.wCountyCode,
						LoyaltyRating = tmp.wLoyaltyRating,
						FundSourceRemark = tmp.wFundSourceRemark
	            FROM
	            	[SUNERP].[dbo].[AgentMDInfo] am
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
						RefRID = tmp.wRefRID,
						AgentCodeIn = tmp.wAgentCodeIn,
						Feature = tmp.wFeature,
						Address = tmp.wAddress,
						PostCode = tmp.wPostCode,
						AccountBook = tmp.wAccountBook,
						AccountBookRemark = tmp.wAccountBookRemark,
						Character = tmp.wCharacter,
						AgentExperience = tmp.wAgentExperience,
						CName = tmp.wCName,
						EName = tmp.wEName,
						NickName = tmp.wNickName,
						Sex = tmp.wSex,
						BirthDate = tmp.wBirthDate,
						AgentType = tmp.wAgentType,
						AccountType = tmp.wAccountType,
						Nationality = tmp.wNationality,
						IDType = tmp.wIDType,
						IDNo = tmp.wIDNo,
						PassptExpiry = tmp.wPassptExpiry,
						Lang1 = tmp.wLang1,
						Email = tmp.wEmail,
						SMS_Remark = tmp.wSMS_Remark,	
						QQ = tmp.wQQ,
						WeChat = tmp.wWeChat,	
						Whatsapp = tmp.wWhatsapp,
						Line = tmp.wLine,
						ProvinceCode = tmp.wProvinceCode,
						CityCode = tmp.wCityCode,
						CountyCode = tmp.wCountyCode,
						LoyaltyRating = tmp.wLoyaltyRating,
						FundSourceRemark = tmp.wFundSourceRemark
	            FROM
	            	[SUNERP].[dbo].[AgentMDInfo] am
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
