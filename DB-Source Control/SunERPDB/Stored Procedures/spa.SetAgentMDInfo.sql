SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentMDInfo]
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
	RefRID,
	AgentCodeIn,
	Feature,
	Address,
	PostCode,
	AccountBook,
	AccountBookRemark,
	Character
	*/
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetAgentMDInfo
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,
		RefRID bigint,
		AgentCodeIn varchar(14),
		Feature nvarchar(100),
		Address nvarchar(200),
		PostCode varchar(30),
		AccountBook char(1),
		AccountBookRemark nvarchar(100),
		Character varchar(30),
		AgentExperience varchar(15),
		CName			nvarchar(50),
		EName			nvarchar(40),
		NickName		nvarchar(40),
		Sex			char(1),
		BirthDate		date,
		AgentType		varchar(15),
		AccountType	varchar(10),
		Nationality	varchar(3),
		IDType			varchar(50),
		IDNo			varchar(50),
		PassptExpiry	date,
		Lang1			varchar(50),
		Email			nvarchar(50),
		SMS_Remark		nvarchar(50),
		QQ				varchar(30),
		WeChat			nvarchar(30),
		Whatsapp		varchar(50),
		Line			varchar(50),
		ProvinceCode	varchar(14),
		CityCode		varchar(14),
		CountyCode		varchar(14),
		LoyaltyRating  varchar(14),
		FundSourceRemark nvarchar(4000)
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
			UPDATE #sDataSet_SetAgentMDInfo SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentMDInfo;
			SET @sRuningIndex = 1 ;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				IF(NOT EXISTS(SELECT
					1
				FROM
					#sDataSet_SetAgentMDInfo tmp
				INNER JOIN
					[dbo].[AgentMD] md
				ON 
					tmp.AgentCodeIn = md.AgentCodeIn
				INNER JOIN
					[dbo].[AgentMDInfo] mdInfo
				ON 
					md.RowID = mdInfo.RefRID
				WHERE
					RowNum = @sRuningIndex
				AND
					md.RecStatus = 'C'))
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT			
					UPDATE 
							tmp
					SET 
						RowID = @sRowID 
					FROM
						#sDataSet_SetAgentMDInfo tmp
					WHERE
						RowNum = @sRuningIndex
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END 
			-- MAIN Logic here, example here is inserting dataset to mCurrency
			INSERT INTO 
				[dbo].[AgentMDInfo](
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
					FundSourceRemark
			FROM
				#sDataSet_SetAgentMDInfo am
			WHERE
				NOT EXISTS
			(
				SELECT
					1
				FROM
					[dbo].[AgentMD] md WITH (HOLDLOCK)
				INNER JOIN
					[dbo].[AgentMDInfo] mdInfo WITH (HOLDLOCK)
				ON
					md.RowID = mdInfo.RefRID
				WHERE
					md.RecStatus = 'C'
				AND
					md.AgentCodeIn = am.AgentCodeIn
			)

			UPDATE 
				am
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID,
					RefRID = tmp.RefRID,
					AgentCodeIn = tmp.AgentCodeIn,
					Feature = tmp.Feature,
					Address = tmp.Address,
					PostCode = tmp.PostCode,
					AccountBook = tmp.AccountBook,
					AccountBookRemark = tmp.AccountBookRemark,
					Character = tmp.Character,
					AgentExperience = tmp.AgentExperience,
					CName = tmp.CName,
					EName = tmp.EName,
					NickName = tmp.NickName,
					Sex = tmp.Sex,
					BirthDate = tmp.BirthDate,
					AgentType = tmp.AgentType,
					AccountType = tmp.AccountType,
					Nationality = tmp.Nationality,
					IDType = tmp.IDType,
					IDNo = tmp.IDNo,
					PassptExpiry = tmp.PassptExpiry,
					Lang1 = tmp.Lang1,
					Email = tmp.Email,
					SMS_Remark = tmp.SMS_Remark,	
					QQ = tmp.QQ,
					WeChat = tmp.WeChat,	
					Whatsapp = tmp.Whatsapp,
					Line = tmp.Line,
					ProvinceCode = tmp.ProvinceCode,
					CityCode = tmp.CityCode,
					CountyCode = tmp.CountyCode,
					LoyaltyRating = tmp.LoyaltyRating,
					FundSourceRemark = tmp.FundSourceRemark
	        FROM
	            [dbo].[AgentMDInfo] am
	        INNER JOIN
	            #sDataSet_SetAgentMDInfo tmp ON am.RowID = tmp.RowID
			WHERE
				tmp.RowID = 0
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
			UPDATE 
				am
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID,
					RefRID = tmp.RefRID,
					AgentCodeIn = tmp.AgentCodeIn,
					Feature = tmp.Feature,
					Address = tmp.Address,
					PostCode = tmp.PostCode,
					AccountBook = tmp.AccountBook,
					AccountBookRemark = tmp.AccountBookRemark,
					Character = tmp.Character,
					AgentExperience = tmp.AgentExperience,
					CName = tmp.CName,
					EName = tmp.EName,
					NickName = tmp.NickName,
					Sex = tmp.Sex,
					BirthDate = tmp.BirthDate,
					AgentType = tmp.AgentType,
					AccountType = tmp.AccountType,
					Nationality = tmp.Nationality,
					IDType = tmp.IDType,
					IDNo = tmp.IDNo,
					PassptExpiry = tmp.PassptExpiry,
					Lang1 = tmp.Lang1,
					Email = tmp.Email,
					SMS_Remark = tmp.SMS_Remark,	
					QQ = tmp.QQ,
					WeChat = tmp.WeChat,	
					Whatsapp = tmp.Whatsapp,
					Line = tmp.Line,
					ProvinceCode = tmp.ProvinceCode,
					CityCode = tmp.CityCode,
					CountyCode = tmp.CountyCode,
					LoyaltyRating = tmp.LoyaltyRating,
					FundSourceRemark = tmp.FundSourceRemark
	        FROM
	            [dbo].[AgentMDInfo] am
	        INNER JOIN
	            #sDataSet_SetAgentMDInfo tmp ON am.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.eb.Service.cf*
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
	  	EXEC spa.writeErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetAgentMDInfo') IS NOT NULL 
		DROP TABLE #sDataSet_SetAgentMDInfo
END
GO
