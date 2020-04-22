SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--REGION Data Manipulation
CREATE PROCEDURE [dbo].[spqPreferFormCUD]
    @pPreferHdr XML ,
    @pPreferDtl XML ,
--	@pVouImage varbinary(max),
    @pSessionInfo NVARCHAR(255) ,
    @pRtnCode INT OUTPUT ,
    @pErrMessage NVARCHAR(2000) OUTPUT
AS 

BEGIN
    SET NOCOUNT ON 
    SET XACT_ABORT ON  

--declare @vVou as xml
--set @vVou = '<DataSet><Record RowId="10" VouId="20"></Record><Record RowId="11" VoudId="20"></Record></DataSet>'
		
    BEGIN TRY
	   
	   Create Table #preferDetail
	   (
			 RowID			bigint,
             wReferRid		bigint,
			 wCode			varchar(15),
             wSeqNo			smallint,
             wSelected		varchar(1),
             wDesc			nvarchar(500),
             wUpdBy			bigint,
             wUpdDt			datetime,
             wRecordState	int
	   )
 
    --declare @vDocHandle int, @vDocHandle2 int
        DECLARE @vDocHandlePreferHdr INT ,
				@vDocHandlePreferDtl INT 

        DECLARE @vKey BIGINT ,
            @vCheck INT ,
            @vNow DATETIME = GETDATE()

        DECLARE @vAllowCreate INT ,
            @vAllowRead INT ,
            @vAllowUpdate INT ,
            @vAllowDelete INT ,
            @wRecordState INT
            
        DECLARE @vToken VARCHAR(50) ,
            @vServerId VARCHAR(50) ,
            @vSessionUserId INT ,
            @vSessionTime DATETIME ,
            @vSessionCulture VARCHAR(10)	

        --DECLARE @key INT ,
        --    @vCount INT ,
        --    @vVouItem VARCHAR(50)

        DECLARE @keyList TABLE ( wKeyCol BIGINT )

		
		DECLARE @RowID						BIGINT,
				@wType						VARCHAR(10),
				@wReferRid					BIGINT,
				@wRecordRid					VARCHAR(14),
				@wAgentCode					NVARCHAR(20),
				@wCName						NVARCHAR(30),
				@wNickName					NVARCHAR(40),
				@wHomeTown					NVARCHAR(30),
				@wAddress					NVARCHAR(200),
				@wTel						NVARCHAR(150),
				@wGuestFeature				NVARCHAR(150),
				@wContactPeriod1			NVARCHAR(30),
				@wContactPeriod2			NVARCHAR(30),
				@wContactPeriod3			NVARCHAR(30),
				@wContactPeriod4			NVARCHAR(30),
				@wAcctSmsOption				VARCHAR(1),
				@wAcctSmsOther				NVARCHAR(150),
				@wCompSmsOption				VARCHAR(1),
				@wCompSmsOther				NVARCHAR(150),
				@wContentSmsOption			VARCHAR(1),
				@wContentSmsOther			NVARCHAR(150),
				@wIssueSmsNoOption			VARCHAR(1),
				@wIssueSmsNoOther			NVARCHAR(150),
				@wVisitTotalTime			INT,
				@wVisitIntervalMth			INT,
				@wVisitIntervalTime			INT,
				@wPreferHotel				NVARCHAR(50),
				@wLivingDay					INT,
				@wReportType				VARCHAR(50),
				@wOtherVipAcctCode			NVARCHAR(20),
				@wOtherClubMarker			NUMERIC(18,6),
				@wGameOverseaMind			NVARCHAR(150),
				@wOperationMind				NVARCHAR(150),
				@wFamilyInfo				NVARCHAR(150),
				@wBusiness					NVARCHAR(150),
				@wBossRemark				NVARCHAR(150),
				@wGuestLivingHotel			NVARCHAR(150),
				@wGuestLivingNight			INT,
				@wGuestVisitTotalTime		INT, 
				@wGuestVisitIntervalMth 	INT, 
				@wGuestVisitIntervalTime	INT, 
				@wGuestVisitLivingDay		INT,
				@wGuestRemark				NVARCHAR(150),
				@wTop10PublicName			NVARCHAR(30),
				@wSunGrpPublicName			NVARCHAR(30),
				@wOtherPublicName			NVARCHAR(30),
				@wAccessory				    NVARCHAR(150),
				@wClothSize					NVARCHAR(150),
				@wClothBrand				NVARCHAR(150),
				@wPreferGift				NVARCHAR(150),
				@wSmoking					VARCHAR(1),
				@wCigaretteBrand			NVARCHAR(150),
				@wBeverage					NVARCHAR(150),
				@wCuisine					NVARCHAR(150),
				@wAllegryFood				NVARCHAR(150),
				@wWearGlasses				VARCHAR(1),
				@wMainHand					VARCHAR(1),
				@wSports					NVARCHAR(150),
				@wHobby						NVARCHAR(150),
				@wBdGift					NVARCHAR(150),
				@wPoint						NUMERIC(18,4),
				@wOtherGift					NVARCHAR(150),
				@wAttendCompEvent			NVARCHAR(150),
				@wAttendConcert				NVARCHAR(150),
				@wAttendOtherEvent			NVARCHAR(150),
				@wAdvice					NVARCHAR(150),
				@wPraise					NVARCHAR(150),
				@wLodge						NVARCHAR(150),
				@wComment					NVARCHAR(150),
				@wFollowUp					NVARCHAR(150),
				@wAdviceDt					DATETIME,
				@wPraiseDt					DATETIME,
				@wLodgeDt					DATETIME,
				@wCommentDt					DATETIME,
				@wFollowUpDt				DATETIME,
				@wMarketRemark				NVARCHAR(150),
				@wCageRemark				NVARCHAR(150),
				@wMemberRemark				NVARCHAR(150),
				@wServiceRemark				NVARCHAR(150),
				@wBusinessRemark			NVARCHAR(150),
				@wLimousineRemark			NVARCHAR(150),
				@wGuestActionRemark			NVARCHAR(150),
				@wGuestActionDt				DATETIME,
				@wBbaPotentialRemark		NVARCHAR(150),
				@wBbaPotentialDt			DATETIME,
				@wUpdBy						BIGINT ,
				@wUpdDt						DATETIME
     

        DECLARE @RowIdDtl		BIGINT ,
				@wReferRidDtl	BIGINT ,
				@wCode			VARCHAR(15) ,
				@wSeqNo			SMALLINT ,
				@wSelected		VARCHAR(1) ,
				@wDesc			NVARCHAR(500) ,
				@wUpdByDtl		BIGINT ,
				@wUpdDtDtl		DATETIME
 
        EXEC sp_xml_preparedocument @vDocHandlePreferHdr OUTPUT, @pPreferHdr
        EXEC sp_xml_preparedocument @vDocHandlePreferDtl OUTPUT, @pPreferDtl
 ------------------------------------------------------------------------------------------------------------------------------------------------------------------
		
        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
        FOR
	
		    SELECT  RowID ,
				    wReferRid,
                    wRecordRid,
					wAgentCode,
					wCName,
					wNickName,
					wHomeTown,
                    wAddress,
					wTel,
					wGuestFeature,
					wContactPeriod1,
					wContactPeriod2,
					wContactPeriod3,
					wContactPeriod4,
					wAcctSmsOption,
					wAcctSmsOther,
					wCompSmsOption,
					wCompSmsOther,
					wContentSmsOption,
					wContentSmsOther,
					wIssueSmsNoOption,
					wIssueSmsNoOther,
					wVisitTotalTime,
					wVisitIntervalMth,
					wVisitIntervalTime,
					wPreferHotel,
					wLivingDay,
					wReportType,
					wOtherVipAcctCode,
					wOtherClubMarker,
					wGameOverseaMind,
					wOperationMind,
					wFamilyInfo,
					wBusiness,
					wBossRemark,
					wGuestLivingHotel,
					wGuestLivingNight,
					wGuestVisitTotalTime, 
					wGuestVisitIntervalMth, 
					wGuestVisitIntervalTime, 
					wGuestVisitLivingDay,
					wGuestRemark,
					wTop10PublicName,
					wSunGrpPublicName,
					wOtherPublicName,
					wAccessory,
					wClothSize,
					wClothBrand,
					wPreferGift,
					wSmoking,
					wCigaretteBrand,
					wBeverage,
					wCuisine,
					wAllegryFood,
					wWearGlasses,
					wMainHand,
					wSports,
					wHobby,
					wBdGift,
					wPoint,
					wOtherGift,
					wAttendCompEvent,
					wAttendConcert,
					wAttendOtherEvent,
					wAdvice,
					wPraise,
					wLodge,
					wComment,
					wFollowUp,
					wAdviceDt,
					wPraiseDt,
					wLodgeDt,
					wCommentDt,
					wFollowUpDt,
					wMarketRemark,
					wCageRemark,
					wMemberRemark,
					wServiceRemark,
					wLimousineRemark,
					wGuestActionRemark,
					wGuestActionDt,
					wBbaPotentialRemark,
					wBbaPotentialDt,
					wBusinessRemark,
					wUpdBy,
                    wUpdDt,
                    wRecordState
             FROM   OPENXML (@vDocHandlePreferHdr, 'DataSet/Record', 1)
                WITH (
                RowID BIGINT '@RowID', wReferRid BIGINT '@wReferRid', wRecordRid VARCHAR(14) '@wRecordRid', 
				wAgentCode NVARCHAR(18) '@wAgentCode',wCName NVARCHAR(30) '@wCName',wNickName NVARCHAR(40) '@wNickName',
				wHomeTown NVARCHAR(30) '@wHomeTown',
				wAddress NVARCHAR(200) '@wAddress', wTel NVARCHAR(150) '@wTel',wGuestFeature NVARCHAR(200) '@wGuestFeature', 
				wContactPeriod1 NVARCHAR(30) '@wContactPeriod1', wContactPeriod2 NVARCHAR(30) '@wContactPeriod2', wContactPeriod3 NVARCHAR(30) '@wContactPeriod3',
				wContactPeriod4 NVARCHAR(30) '@wContactPeriod4',
				wAcctSmsOption VARCHAR(1) '@wAcctSmsOption',wAcctSmsOther NVARCHAR(150) '@wAcctSmsOther',
				wCompSmsOption VARCHAR(1) '@wCompSmsOption',wCompSmsOther NVARCHAR(150) '@wCompSmsOther',
				wContentSmsOption VARCHAR(1) '@wContentSmsOption',wContentSmsOther NVARCHAR(150) '@wContentSmsOther',
				wIssueSmsNoOption VARCHAR(1) '@wIssueSmsNoOption',wIssueSmsNoOther NVARCHAR(150) '@wIssueSmsNoOther',
				wVisitTotalTime INT '@wVisitTotalTime',wVisitIntervalMth INT '@wVisitIntervalMth', wVisitIntervalTime INT '@wVisitIntervalTime',
				wPreferHotel NVARCHAR(50) '@wPreferHotel', wLivingDay INT '@wLivingDay', wReportType NVARCHAR(50) '@wReportType',
				wOtherVipAcctCode NVARCHAR(20) '@wOtherVipAcctCode',wOtherClubMarker NUMERIC(18,6)'@wOtherClubMarker',
				wGameOverseaMind NVARCHAR(150) '@wGameOverseaMind',wOperationMind NVARCHAR(150) '@wOperationMind',
				wFamilyInfo NVARCHAR(150) '@wFamilyInfo',wBusiness NVARCHAR(150) '@wBusiness',
				wBossRemark NVARCHAR(150) '@wBossRemark',wGuestLivingHotel NVARCHAR(150) '@wGuestLivingHotel',wGuestLivingNight INT '@wGuestLivingNight',
				wGuestVisitTotalTime INT '@wGuestVisitTotalTime',wGuestVisitIntervalMth INT '@wGuestVisitIntervalMth',wGuestVisitIntervalTime INT '@wGuestVisitIntervalTime',
				wGuestVisitLivingDay INT '@wGuestVisitLivingDay',wGuestRemark NVARCHAR(150) '@wGuestRemark',
				wTop10PublicName NVARCHAR(30) '@wTop10PublicName',wSunGrpPublicName	NVARCHAR(30) '@wSunGrpPublicName',wOtherPublicName	NVARCHAR(30) '@wOtherPublicName',
				wAccessory	NVARCHAR(150) '@wAccessory',wClothSize	NVARCHAR(150) '@wClothSize',wClothBrand NVARCHAR(150) '@wClothBrand',
				wPreferGift NVARCHAR(150) '@wPreferGift',wSmoking	VARCHAR(1) '@wSmoking',wCigaretteBrand	NVARCHAR(150) '@wCigaretteBrand',
				wBeverage	NVARCHAR(150) '@wBeverage',wCuisine NVARCHAR(150) '@wCuisine',wAllegryFood NVARCHAR(150) '@wAllegryFood',
				wWearGlasses VARCHAR(1) '@wWearGlasses',wMainHand	VARCHAR(1) '@wMainHand',wSports NVARCHAR(150) '@wSports',
				wHobby	NVARCHAR(150) '@wHobby',wBdGift NVARCHAR(150) '@wBdGift',	wPoint	NUMERIC(18,4) '@wPoint',wOtherGift	NVARCHAR(150) '@wOtherGift',
				wAttendCompEvent NVARCHAR(150) '@wAttendCompEvent',wAttendConcert NVARCHAR(150) '@wAttendConcert',wAttendOtherEvent NVARCHAR(150) '@wAttendOtherEvent', 
				wAdvice NVARCHAR(150) '@wAdvice',wPraise NVARCHAR(150) '@wPraise',wLodge NVARCHAR(150) '@wLodge',wComment	NVARCHAR(150) '@wComment',wFollowUp	NVARCHAR(150) '@wFollowUp',
				wAdviceDt DATETIME '@wAdviceDt',wPraiseDt DATETIME '@wPraiseDt',wLodgeDt	DATETIME '@wLodgeDt',wCommentDt	DATETIME '@wCommentDt',wFollowUpDt DATETIME '@wFollowUpDt' ,
				wMarketRemark NVARCHAR(150) '@wMarketRemark',wCageRemark NVARCHAR(150) '@wCageRemark',wMemberRemark	NVARCHAR(150) '@wMemberRemark',
				wServiceRemark	NVARCHAR(150) '@wServiceRemark',wLimousineRemark NVARCHAR(150) '@wLimousineRemark',	wGuestActionRemark	NVARCHAR(150) '@wGuestActionRemark',
				wGuestActionDt	DATETIME '@wGuestActionDt',	wBbaPotentialRemark	NVARCHAR(150) '@wBbaPotentialRemark',wBbaPotentialDt DATETIME '@wBbaPotentialDt',
				wBusinessRemark	NVARCHAR(150) '@wBusinessRemark',
				wUpdBy BIGINT '@wUpdBy',wUpdDt DATETIME '@wUpdDt', wRecordState INT '@wRecordState'
                )
				
	SET @pRtnCode = 30
   
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
				     
	    --DECLARE @vLogInfo NVARCHAR(MAX)
	    SET @vAllowRead = 1;
        SET @vAllowCreate = 1;
        SET @vAllowDelete = 1;
        SET @vAllowUpdate = 1; 

       --BEGIN TRANSACTION
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------	

	-- process Prefer Form Header
		OPEN vRecCursor
        FETCH NEXT FROM vRecCursor 
		INTO @RowID, @wReferRid, @wRecordRid,@wAgentCode,@wCName,
             @wNickName,@wHomeTown,@wAddress,@wTel,@wGuestFeature,
			 @wContactPeriod1,@wContactPeriod2,@wContactPeriod3,@wContactPeriod4,
			 @wAcctSmsOption,@wAcctSmsOther,@wCompSmsOption,@wCompSmsOther,
			 @wContentSmsOption,@wContentSmsOther,@wIssueSmsNoOption,@wIssueSmsNoOther,
			 @wVisitTotalTime,@wVisitIntervalMth,@wVisitIntervalTime,
			 @wPreferHotel,@wLivingDay,@wReportType,@wOtherVipAcctCode,
			 @wOtherClubMarker,@wGameOverseaMind,@wOperationMind,@wFamilyInfo,
			 @wBusiness,
			 @wBossRemark,@wGuestLivingHotel,@wGuestLivingNight,@wGuestVisitTotalTime,@wGuestVisitIntervalMth,@wGuestVisitIntervalTime,
			 @wGuestVisitLivingDay,@wGuestRemark,@wTop10PublicName,@wSunGrpPublicName,@wOtherPublicName,
			 @wAccessory,@wClothSize,@wClothBrand,@wPreferGift,@wSmoking,@wCigaretteBrand,@wBeverage,@wCuisine,@wAllegryFood,
			 @wWearGlasses,@wMainHand,@wSports,@wHobby,@wBdGift,@wPoint,@wOtherGift,
			 @wAttendCompEvent,@wAttendConcert,@wAttendOtherEvent,
			 @wAdvice,@wPraise,@wLodge,@wComment,@wFollowUp,
			 @wAdviceDt,@wPraiseDt,@wLodgeDt,@wCommentDt,@wFollowUpDt,
			 @wMarketRemark,@wCageRemark,@wMemberRemark	,@wServiceRemark,@wLimousineRemark,@wGuestActionRemark,@wGuestActionDt,@wBbaPotentialRemark,@wBbaPotentialDt,
			 @wBusinessRemark,
			 @wUpdBy, @wUpdDt, @wRecordState
		WHILE @@fetch_status = 0 
        BEGIN
	    	
			
		-- UPDATE
			IF @wRecordState = 1 AND @vAllowUpdate = 1 
			BEGIN
								
					UPDATE  [dbo].[mPreferenceForm]
					SET     wNickName				= @wNickName,
							wHomeTown				= @wHomeTown,
							wAddress				= @wAddress,
							wTel					= @wTel,
							wGuestFeature			= @wGuestFeature,
							wContactPeriod1			= @wContactPeriod1,
							wContactPeriod2			= @wContactPeriod2,
							wContactPeriod3			= @wContactPeriod3,
							wContactPeriod4			= @wContactPeriod4,
							wAcctSmsOption			= @wAcctSmsOption,
							wAcctSmsOther			= @wAcctSmsOther,
							wCompSmsOption			= @wCompSmsOption,
							wCompSmsOther			= @wCompSmsOther,
							wContentSmsOption		= @wContentSmsOption,
							wContentSmsOther		= @wContentSmsOther,
							wIssueSmsNoOption		= @wIssueSmsNoOption,
							wIssueSmsNoOther		= @wIssueSmsNoOther,
							wVisitTotalTime			= @wVisitTotalTime,
							wVisitIntervalMth		= @wVisitIntervalMth,
							wVisitIntervalTime		= @wVisitIntervalTime,
							wPreferHotel			= @wPreferHotel,
							wLivingDay				= @wLivingDay,
							wReportType				= @wReportType,
							wOtherVipAcctCode		= @wOtherVipAcctCode,
							wOtherClubMarker		= @wOtherClubMarker,
							wGameOverseaMind		= @wGameOverseaMind,
							wOperationMind			= @wOperationMind,
							wFamilyInfo				= @wFamilyInfo,
							wBusiness				= @wBusiness,
							wBossRemark				= @wBossRemark,
					        wGuestLivingHotel		= @wGuestLivingHotel,
							wGuestLivingNight		= @wGuestLivingNight,
							wGuestVisitTotalTime    = @wGuestVisitTotalTime, 
							wGuestVisitIntervalMth  = @wGuestVisitIntervalMth, 
							wGuestVisitIntervalTime = @wGuestVisitIntervalTime, 
							wGuestVisitLivingDay	= @wGuestVisitLivingDay, 
							wGuestRemark			= @wGuestRemark,
							wTop10PublicName        = @wTop10PublicName,
							wSunGrpPublicName		= @wSunGrpPublicName,
							wOtherPublicName		= @wOtherPublicName,
							wAccessory				= @wAccessory,
							wClothSize				= @wClothSize,
							wClothBrand				= @wClothBrand,
							wPreferGift				= @wPreferGift,
							wSmoking				= @wSmoking,
							wCigaretteBrand			= @wCigaretteBrand,
							wBeverage				= @wBeverage,
							wCuisine				= @wCuisine,
							wAllegryFood			= @wAllegryFood,
							wWearGlasses			= @wWearGlasses,
							wMainHand				= @wMainHand,
							wSports					= @wSports,
							wHobby					= @wHobby,
							wBdGift					= @wBdGift,
							wPoint					= @wPoint,
							wOtherGift				= @wOtherGift,
					    	wAttendCompEvent	    = @wAttendCompEvent,
							wAttendConcert			= @wAttendConcert,
							wAttendOtherEvent		= @wAttendOtherEvent, 
							wAdvice					= @wAdvice,
							wPraise					= @wPraise,
							wLodge					= @wLodge,
							wComment				= @wComment,
							wFollowUp				= @wFollowUp,
							wAdviceDt				= @wAdviceDt,
							wPraiseDt				= @wPraiseDt,
							wLodgeDt				= @wLodgeDt,
							wCommentDt				= @wCommentDt,
							wFollowUpDt				= @wFollowUpDt,
							wMarketRemark			= @wMarketRemark,
							wCageRemark				= @wCageRemark,
							wMemberRemark			= @wMemberRemark,
							wServiceRemark			= @wServiceRemark,
							wLimousineRemark		= @wLimousineRemark,
							wGuestActionRemark		= @wGuestActionRemark,
							wGuestActionDt			= @wGuestActionDt,
							wBbaPotentialRemark		= @wBbaPotentialRemark,
							wBbaPotentialDt			= @wBbaPotentialDt,
							wBusinessRemark         = @wBusinessRemark,
							wUpdBy					= @wUpdBy ,
							wUpdDt					= @vNow
					WHERE   wReferRid = @wReferRid and RowID = @RowID
			END

			  FETCH NEXT FROM vRecCursor 
				INTO @RowID, @wReferRid, @wRecordRid,@wAgentCode,@wCName,
					 @wNickName,@wHomeTown,@wAddress,@wTel,@wGuestFeature,
					 @wContactPeriod1,@wContactPeriod2,@wContactPeriod3,@wContactPeriod4,
					 @wAcctSmsOption,@wAcctSmsOther,@wCompSmsOption,@wCompSmsOther,
					 @wContentSmsOption,@wContentSmsOther,@wIssueSmsNoOption,@wIssueSmsNoOther,
					 @wVisitTotalTime,@wVisitIntervalMth,@wVisitIntervalTime,
					 @wPreferHotel,@wLivingDay,@wReportType,@wOtherVipAcctCode,
					 @wOtherClubMarker,@wGameOverseaMind,@wOperationMind,@wFamilyInfo,
					 @wBusiness,
					 @wBossRemark,@wGuestLivingHotel,@wGuestLivingNight,@wGuestVisitTotalTime,@wGuestVisitIntervalMth,@wGuestVisitIntervalTime,
					 @wGuestVisitLivingDay,@wGuestRemark,@wTop10PublicName,@wSunGrpPublicName,@wOtherPublicName,
					 @wAccessory,@wClothSize,@wClothBrand,@wPreferGift,@wSmoking,@wCigaretteBrand,@wBeverage,@wCuisine,@wAllegryFood,
					 @wWearGlasses,@wMainHand,@wSports,@wHobby,@wBdGift,@wPoint,@wOtherGift,
					 @wAttendCompEvent,@wAttendConcert,@wAttendOtherEvent,
					 @wAdvice,@wPraise,@wLodge,@wComment,@wFollowUp,
					 @wAdviceDt,@wPraiseDt,@wLodgeDt,@wCommentDt,@wFollowUpDt,
					 @wMarketRemark,@wCageRemark,@wMemberRemark	,@wServiceRemark,@wLimousineRemark,@wGuestActionRemark,@wGuestActionDt,@wBbaPotentialRemark,@wBbaPotentialDt,
					 @wBusinessRemark,
					 @wUpdBy, @wUpdDt, @wRecordState
	 END
	 CLOSE vRecCursor
     DEALLOCATE vRecCursor			
		
       
-------------------------------------------------------------------------------------------------------------------------------------------------
 --   declare @loopCount int;
	--set @loopCount = 40;
 --	---- process Voucher Detail (GlCoa amount)
 --       OPEN vRecCursorDtl
 --       FETCH NEXT FROM vRecCursorDtl INTO @RowIdDtl, @wReferRidDtl,  @wCode,
 --           @wSeqNo, @wSelected, @wDesc, @wUpdByDtl, @wUpdDtDtl,@wRecordState
 --       WHILE @@fetch_status = 0 
 --       BEGIN
             
 --       -- UPDATE
 --            IF @wRecordState = 1 AND @vAllowUpdate = 1 
 --            BEGIN
	--				    -- update Voucher Detail
 --                       UPDATE  [dbo].[mPreferenceFormDetail]
 --                       SET     wSelected = @wSelected ,
	--							wDesc = @wDesc,
	--						    wUpdBy = @wUpdByDtl ,
 --                               wUpdDt = @vNow                              
 --                       WHERE   RowID = @RowIdDtl and wReferRid = @wReferRidDtl
	--		   SET @pRtnCode = 41
 --             END

 --           FETCH NEXT FROM vRecCursorDtl INTO @RowIdDtl, @wReferRidDtl, 
	--										   @wCode, @wSeqNo, @wSelected, @wDesc, @wUpdByDtl, @wUpdDtDtl, @wRecordState

		 
	--	 --set @loopCount = @loopCount+1
	--	 --SET @pRtnCode = @loopCount
 --        END     


 --       CLOSE vRecCursorDtl
 --       DEALLOCATE vRecCursorDtl


     ----DECLARE vRecCursorDtl CURSOR LOCAL FAST_FORWARD
       -- FOR
			Insert into #preferDetail(RowID,wReferRid,wCode,wSeqNo,wSelected,wDesc,wUpdBy,wUpdDt,wRecordState) 
            SELECT  RowID ,
                    wReferRid ,
					wCode ,
                    wSeqNo ,
                    wSelected,
                    wDesc ,
                    wUpdBy ,
                    wUpdDt ,
                    wRecordState 
            FROM    OPENXML (@vDocHandlePreferDtl, 'DataSet/Record', 2) 
                WITH (
                RowID BIGINT '@RowID', wReferRid BIGINT '@wReferRid',  wCode VARCHAR(15) '@wCode', wSeqNo SMALLINT '@wSeqNo',
				wSelected VARCHAR(1) '@wSelected',wDesc NVARCHAR(500) '@wDesc', wUpdBy BIGINT '@wUpdBy', wUpdDt DATETIME '@wUpdDt',
                wRecordState INT '@wRecordState'
                ) 

	   
	    update dtl 
		   set 
		        dtl.wSelected = temp.wSelected,
				dtl.wDesc = temp.wDesc,
				dtl.wUpdBy = temp.wUpdBy,
				dtl.wUpdDt = temp.wUpdDt
		  from  
		        mPreferenceFormDetail dtl 
     inner join 
	            #preferDetail temp 
			 on 
			     dtl.RowID = temp.RowID and dtl.wReferRid = temp.wReferRid and temp.wRecordState = 1

  
------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	

        COMMIT
    
    /* RESULT */
        SELECT  @RowID AS wPreferHdrId
    
        EXEC sp_xml_removedocument @vDocHandlePreferHdr
        EXEC sp_xml_removedocument @vDocHandlePreferDtl
    
	
        SET @pRtnCode = 50
        SET @pErrMessage = 'OK'		
    
        RETURN @pRtnCode
        
    END TRY
    BEGIN CATCH

        IF @@trancount <> 0 
            ROLLBACK TRAN
        DECLARE @vLogInfo NVARCHAR(MAX)
        SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
            + '<RowID:' + fns.ToString(@RowID) + '>' + '<wReferRid:'
            + fns.ToString(@wReferRid) + '>' + '<wUpdBy:'
            + fns.ToString(@wUpdBy) + '>' + '<wUpdDt:'
            + fns.ToString(@wUpdDt) + '>' 
 
        --SET @pRtnCode = -1
       -- EXEC spa.WriteErrorLog 'test.spqPreferFormCUDTest', @vLogInfo, @pRtnCode OUTPUT, @pErrMessage OUTPUT

        RETURN @pRtnCode

    END CATCH
--ENDREGION


	IF OBJECT_ID('tempdb..#preferDetail') IS NOT NULL
		DROP TABLE #preferDetail

END



GO
