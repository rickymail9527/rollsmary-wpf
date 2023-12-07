SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****52- mPreferenceForm ****/
	 CREATE PROCEDURE [spa].[SetPreferenceForm]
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
	        @sThisTableName			VARCHAR(50) = 'mPreferenceForm', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mPreferenceForm
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wType varchar(10),wReferRid bigint,wAgentCode nvarchar(18),wCName nvarchar(30),
	                    wNickName nvarchar(40),wHomeTown nvarchar(30),wAddress nvarchar(200),wTel nvarchar(150),wGuestFeature nvarchar(150),
	                    wContactPeriod1 nvarchar(30),wContactPeriod2 nvarchar(30),wContactPeriod3 nvarchar(30),wContactPeriod4 nvarchar(30),wAcctSmsOption varchar(1),
	                    wAcctSmsOther nvarchar(150),wCompSmsOption varchar(1),wCompSmsOther nvarchar(150),wContentSmsOption varchar(1),wContentSmsOther nvarchar(150),
	                    wIssueSmsNoOption varchar(1),wIssueSmsNoOther nvarchar(150),wVisitTotalTime int,wVisitIntervalMth int,wVisitIntervalTime int,
	                    wPreferHotel nvarchar(50),wLivingDay int,wReportType nvarchar(50),wBossRemark nvarchar(150),wGuestLivingHotel nvarchar(150),
	                    wGuestLivingNight int,wGuestVisitTotalTime int,wGuestVisitIntervalMth int,wGuestVisitIntervalTime int,wGuestVisitLivingDay int,
	                    wGuestRemark nvarchar(150),wTop10PublicName nvarchar(30),wSunGrpPublicName nvarchar(30),wOtherPublicName nvarchar(30),wOtherVipAcctCode nvarchar(20),
	                    wOtherClubMarker numeric(18, 6),wGameOverseaMind nvarchar(150),wOperationMind nvarchar(150),wFamilyInfo nvarchar(150),wBusiness nvarchar(150),
	                    wAccessory nvarchar(150),wClothSize nvarchar(150),wClothBrand nvarchar(150),wPreferGift nvarchar(150),wSmoking char(1),
	                    wCigaretteBrand nvarchar(150),wBeverage nvarchar(150),wCuisine nvarchar(150),wAllegryFood nvarchar(150),wWearGlasses char(1),
	                    wMainHand char(1),wSports nvarchar(150),wHobby nvarchar(150),wBdGift nvarchar(150),wPoint numeric(18, 4),
	                    wOtherGift nvarchar(150),wAdviceDt datetime2(7),wAdvice nvarchar(150),wPraiseDt datetime2(7),wPraise nvarchar(150),
	                    wLodgeDt datetime2(7),wLodge nvarchar(150),wCommentDt datetime2(7),wComment nvarchar(150),wFollowUpDt datetime2(7),
	                    wFollowUp nvarchar(150),wMarketRemark nvarchar(150),wCageRemark nvarchar(150),wMemberRemark nvarchar(150),wServiceRemark nvarchar(150),
	                    wGuestActionDt datetime2(7),wGuestActionRemark nvarchar(150),wBbaPotentialDt datetime2(7),wBbaPotentialRemark nvarchar(150),wLimousineRemark nvarchar(150),
	                    wAttendCompEvent nvarchar(150),wAttendConcert nvarchar(150),wAttendOtherEvent nvarchar(150),wUpdBy bigint,wUpdDt datetime2(7),
	                    wBusinessRemark nvarchar(150),wAuthIdentity varchar(10),wRecordRid varchar(50)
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
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mPreferenceForm
				INSERT INTO 
					[dbo].[mPreferenceForm](RowID,wType,wReferRid,wAgentCode,wCName,
	                    wNickName,wHomeTown,wAddress,wTel,wGuestFeature,
	                    wContactPeriod1,wContactPeriod2,wContactPeriod3,wContactPeriod4,wAcctSmsOption,
	                    wAcctSmsOther,wCompSmsOption,wCompSmsOther,wContentSmsOption,wContentSmsOther,
	                    wIssueSmsNoOption,wIssueSmsNoOther,wVisitTotalTime,wVisitIntervalMth,wVisitIntervalTime,
	                    wPreferHotel,wLivingDay,wReportType,wBossRemark,wGuestLivingHotel,
	                    wGuestLivingNight,wGuestVisitTotalTime,wGuestVisitIntervalMth,wGuestVisitIntervalTime,wGuestVisitLivingDay,
	                    wGuestRemark,wTop10PublicName,wSunGrpPublicName,wOtherPublicName,wOtherVipAcctCode,
	                    wOtherClubMarker,wGameOverseaMind,wOperationMind,wFamilyInfo,wBusiness,
	                    wAccessory,wClothSize,wClothBrand,wPreferGift,wSmoking,
	                    wCigaretteBrand,wBeverage,wCuisine,wAllegryFood,wWearGlasses,
	                    wMainHand,wSports,wHobby,wBdGift,wPoint,
	                    wOtherGift,wAdviceDt,wAdvice,wPraiseDt,wPraise,
	                    wLodgeDt,wLodge,wCommentDt,wComment,wFollowUpDt,
	                    wFollowUp,wMarketRemark,wCageRemark,wMemberRemark,wServiceRemark,
	                    wGuestActionDt,wGuestActionRemark,wBbaPotentialDt,wBbaPotentialRemark,wLimousineRemark,
	                    wAttendCompEvent,wAttendConcert,wAttendOtherEvent,wUpdBy,wUpdDt,
	                    wBusinessRemark,wAuthIdentity,wRecordRid)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mPreferenceForm','','N','N','N','') to get below string
					RowID,wType,wReferRid,wAgentCode,wCName,
	                    wNickName,wHomeTown,wAddress,wTel,wGuestFeature,
	                    wContactPeriod1,wContactPeriod2,wContactPeriod3,wContactPeriod4,wAcctSmsOption,
	                    wAcctSmsOther,wCompSmsOption,wCompSmsOther,wContentSmsOption,wContentSmsOther,
	                    wIssueSmsNoOption,wIssueSmsNoOther,wVisitTotalTime,wVisitIntervalMth,wVisitIntervalTime,
	                    wPreferHotel,wLivingDay,wReportType,wBossRemark,wGuestLivingHotel,
	                    wGuestLivingNight,wGuestVisitTotalTime,wGuestVisitIntervalMth,wGuestVisitIntervalTime,wGuestVisitLivingDay,
	                    wGuestRemark,wTop10PublicName,wSunGrpPublicName,wOtherPublicName,wOtherVipAcctCode,
	                    wOtherClubMarker,wGameOverseaMind,wOperationMind,wFamilyInfo,wBusiness,
	                    wAccessory,wClothSize,wClothBrand,wPreferGift,wSmoking,
	                    wCigaretteBrand,wBeverage,wCuisine,wAllegryFood,wWearGlasses,
	                    wMainHand,wSports,wHobby,wBdGift,wPoint,
	                    wOtherGift,wAdviceDt,wAdvice,wPraiseDt,wPraise,
	                    wLodgeDt,wLodge,wCommentDt,wComment,wFollowUpDt,
	                    wFollowUp,wMarketRemark,wCageRemark,wMemberRemark,wServiceRemark,
	                    wGuestActionDt,wGuestActionRemark,wBbaPotentialDt,wBbaPotentialRemark,wLimousineRemark,
	                    wAttendCompEvent,wAttendConcert,wAttendOtherEvent,wUpdBy,wUpdDt,
	                    wBusinessRemark,wAuthIdentity,wRecordRid
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mPreferenceForm','','N','N','Y','tmp') to get below string
	wType = tmp.wType,wReferRid = tmp.wReferRid,wAgentCode = tmp.wAgentCode,wCName = tmp.wCName,wNickName = tmp.wNickName,
	                    wHomeTown = tmp.wHomeTown,wAddress = tmp.wAddress,wTel = tmp.wTel,wGuestFeature = tmp.wGuestFeature,wContactPeriod1 = tmp.wContactPeriod1,
	                    wContactPeriod2 = tmp.wContactPeriod2,wContactPeriod3 = tmp.wContactPeriod3,wContactPeriod4 = tmp.wContactPeriod4,wAcctSmsOption = tmp.wAcctSmsOption,wAcctSmsOther = tmp.wAcctSmsOther,
	                    wCompSmsOption = tmp.wCompSmsOption,wCompSmsOther = tmp.wCompSmsOther,wContentSmsOption = tmp.wContentSmsOption,wContentSmsOther = tmp.wContentSmsOther,wIssueSmsNoOption = tmp.wIssueSmsNoOption,
	                    wIssueSmsNoOther = tmp.wIssueSmsNoOther,wVisitTotalTime = tmp.wVisitTotalTime,wVisitIntervalMth = tmp.wVisitIntervalMth,wVisitIntervalTime = tmp.wVisitIntervalTime,wPreferHotel = tmp.wPreferHotel,
	                    wLivingDay = tmp.wLivingDay,wReportType = tmp.wReportType,wBossRemark = tmp.wBossRemark,wGuestLivingHotel = tmp.wGuestLivingHotel,wGuestLivingNight = tmp.wGuestLivingNight,
	                    wGuestVisitTotalTime = tmp.wGuestVisitTotalTime,wGuestVisitIntervalMth = tmp.wGuestVisitIntervalMth,wGuestVisitIntervalTime = tmp.wGuestVisitIntervalTime,wGuestVisitLivingDay = tmp.wGuestVisitLivingDay,wGuestRemark = tmp.wGuestRemark,
	                    wTop10PublicName = tmp.wTop10PublicName,wSunGrpPublicName = tmp.wSunGrpPublicName,wOtherPublicName = tmp.wOtherPublicName,wOtherVipAcctCode = tmp.wOtherVipAcctCode,wOtherClubMarker = tmp.wOtherClubMarker,
	                    wGameOverseaMind = tmp.wGameOverseaMind,wOperationMind = tmp.wOperationMind,wFamilyInfo = tmp.wFamilyInfo,wBusiness = tmp.wBusiness,wAccessory = tmp.wAccessory,
	                    wClothSize = tmp.wClothSize,wClothBrand = tmp.wClothBrand,wPreferGift = tmp.wPreferGift,wSmoking = tmp.wSmoking,wCigaretteBrand = tmp.wCigaretteBrand,
	                    wBeverage = tmp.wBeverage,wCuisine = tmp.wCuisine,wAllegryFood = tmp.wAllegryFood,wWearGlasses = tmp.wWearGlasses,wMainHand = tmp.wMainHand,
	                    wSports = tmp.wSports,wHobby = tmp.wHobby,wBdGift = tmp.wBdGift,wPoint = tmp.wPoint,wOtherGift = tmp.wOtherGift,
	                    wAdviceDt = tmp.wAdviceDt,wAdvice = tmp.wAdvice,wPraiseDt = tmp.wPraiseDt,wPraise = tmp.wPraise,wLodgeDt = tmp.wLodgeDt,
	                    wLodge = tmp.wLodge,wCommentDt = tmp.wCommentDt,wComment = tmp.wComment,wFollowUpDt = tmp.wFollowUpDt,wFollowUp = tmp.wFollowUp,
	                    wMarketRemark = tmp.wMarketRemark,wCageRemark = tmp.wCageRemark,wMemberRemark = tmp.wMemberRemark,wServiceRemark = tmp.wServiceRemark,wGuestActionDt = tmp.wGuestActionDt,
	                    wGuestActionRemark = tmp.wGuestActionRemark,wBbaPotentialDt = tmp.wBbaPotentialDt,wBbaPotentialRemark = tmp.wBbaPotentialRemark,wLimousineRemark = tmp.wLimousineRemark,wAttendCompEvent = tmp.wAttendCompEvent,
	                    wAttendConcert = tmp.wAttendConcert,wAttendOtherEvent = tmp.wAttendOtherEvent,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wBusinessRemark = tmp.wBusinessRemark,
	                    wAuthIdentity = tmp.wAuthIdentity,wRecordRid = tmp.wRecordRid
	            FROM
	            	[dbo].[mPreferenceForm] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mPreferenceForm] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
