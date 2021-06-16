CREATE PROCEDURE [util].[spzCreateCompany]
(		
	/*	
		10	星際		Star World
		15	蘭桂坊		LKF
		16	MGM			MGM
		17	星際3f		Star 3/F
		18	永利3		Wynn 3
		19	MGM33		MGM33
		20	星際 (營運)	Star(S)
		21	銀河		Galaxy
		22	永利鉅星	WynnStar
		23	四季		FourSeason
		24	銀河2	Galaxy2
		25	凱旋門21f	L'Arc 21F
		26	凱旋門1f	L'Arc 1F
		27  新濠天地30	COD30
		28	金沙城		Sands Cotai
		29	銀河3		Galaxy3
		40	新葡京		NL
		50	威尼斯人	Ven
		60	永利1		Wynn 1
		61	永利		Wynn 
		62	撲克王		Poker King
		70	永利2		Wynn 2
		80	金沙		Sands
		85	新濠鋒		Altira
		86	MGM2		MGM2
		90	皇冠		CROWN
		95	中央賬房	Centre
		--------
		* 38-39(1間), 41-49(9間), 51-59(9間)
		30	卡卡灣
		33	晨麗1
		34	晨麗2
		36	COD1
		37  COD2
		38  晨麗撲克王
		31	澳洲墨爾本
		32	澳洲墨爾本HKD
		35	韓國華克
		--------
	*/
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	/*	
	--- Create 晨麗2
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		declare @sInfoXML as nvarchar(max);
		Set @sInfoXML = (Select 
							----- IOU Prefix 
								'C' as wIOUPrefix_mSeqNo 
							----- mCompany Setting
								,N'晨麗2' as wCName_mCompany 
								,N'Solaire2' as wEName_mCompany
								,N'晨麗2' as wShortName_mCompany
								,212 as wSortSeq_mCompany
								,null as wRollingSeq_mCompany
								,'PHP' as wCurrCode_mCompany
								,N'philippines' as wLocation_mCompany
								,'B' as wLocationCode_mCompany
								,'philip01' as wLocationGrp_mCompany
								,'China Standard Time' as wTimeZoneID_mCompany
								,'' as wSMSStaff_mCompany
								,'' as wSMSStaffCage_mCompany
								,null as wRoomId_mCompany 
								,'' as wTel_mCompany
								,null as wEmail_mCompany
								,'PHP,HKD,CNY' as wCurrCodeAvailable_mCompany
								,null as wEmailMemberDept_mCompany
							----- mLookup.wType = 'country'
								,N'菲律賓' as wCountryTitle_mLookup
							----- LineGrp Setting
								,N'晨麗2太陽城' as wLineGrpCompCName_mCompanyLineGrp
								,N'Solaire2 Suncity' as wLineGrpCompEName_mCompanyLineGrp
								--,'Y' as wHaveCounter_mCompanyLineGrp
								,null as wSettleSetCopyToRefCompNo_mCompanyLineGrp								
							----- 過數卡
								,N'晨2' as wStoreCardCode_mAgent
								,N'馬尼拉晨麗電投過數咭' as wStoreCardCName_mAgent
							----- PlaceShift Setting
								,'2015/04/23' as wStartDate_ePlaceShift
							----- SettleItemSet Setting
								,'LIVE|TEL' as wPlayType_eSettleItemSet				--- 'NULL|LIVE|TEL'
								,'N' as wIsCreateTypeI_eSettleItemSet
							----- OtherLineGrp Setting
								
						 FOR XML RAW)
		-----------------------------------
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000)

		EXEC	@return_value = [util].[spzCreateCompany]
				@pSourceCompNo = 30,
				@pCreateCompNo = 34,
				@pSourceLineGrp = N'',
				@pCreateLineGrp = N'',
				@pEffectYearMth = N'201504',
				@pInfoXML = @sInfoXML,
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value
		GO

	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--- Create 銀河3
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		declare @sInfoXML as nvarchar(max);
		Set @sInfoXML = (Select 
							----- IOU Prefix 
								'AA' as wIOUPrefix_mSeqNo 
							----- mCompany Setting
								,N'銀河3' as wCName_mCompany 
								,N'Galaxy3' as wEName_mCompany
								,N'銀3' as wShortName_mCompany
								,95 as wSortSeq_mCompany
								,207 as wRollingSeq_mCompany
								,'HKD' as wCurrCode_mCompany
								,N'macau' as wLocation_mCompany
								,'' as wLocationCode_mCompany
								,'mac01' as wLocationGrp_mCompany
								,'China Standard Time' as wTimeZoneID_mCompany
								,'' as wSMSStaff_mCompany
								,'' as wSMSStaffCage_mCompany
								,55 as wRoomId_mCompany 
								,'' as wTel_mCompany
								,null as wEmail_mCompany
								,'HKD,CNY' as wCurrCodeAvailable_mCompany
								,null as wEmailMemberDept_mCompany
							----- mLookup.wType = 'country'
								,N'澳門' as wCountryTitle_mLookup
							----- LineGrp Setting
								,N'銀河3太陽城' as wLineGrpCompCName_mCompanyLineGrp
								,N'Galaxy3 Suncity' as wLineGrpCompEName_mCompanyLineGrp
								,24 as wSettleSetCopyToRefCompNo_mCompanyLineGrp
							----- 過數卡
								,N'銀3' as wStoreCardCode_mAgent
								,N'銀3過數咭' as wStoreCardCName_mAgent
							----- PlaceShift Setting
								,'2015/05/26' as wStartDate_ePlaceShift
							----- SettleItemSet Setting
								,'NULL' as wPlayType_eSettleItemSet
								,'Y' as wIsCreateTypeI_eSettleItemSet
						 FOR XML RAW)
		-----------------------------------
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000)

		EXEC	@return_value = [util].[spzCreateCompany]
				@pSourceCompNo = 24,
				@pCreateCompNo = 29,
				@pSourceLineGrp = N'',
				@pCreateLineGrp = N'',
				@pEffectYearMth = N'201505',
				@pInfoXML = @sInfoXML,
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value
		GO
	
	*/		
	@pSourceCompNo int,
	@pCreateCompNo int,
	@pSourceLineGrp nvarchar(10),
	@pCreateLineGrp nvarchar(10),
	@pEffectYearMth varchar(6),
	@pInfoXML xml,
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON 
	------------------------------------------------	
	---- skip trigger Log
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	
	------------------------------------------------	
	Create table #sSettleItemSet_PlayTypeList (
		wPlayType varchar(30)
	);

	------------------------------------------------
	DECLARE @error int, @message nvarchar(4000), @xstate int;
	Declare @sExpSourceCompNo int
	Declare @sCreateLineGrpLevel int, @sCreateLineGrpCodeIn varchar(14)
	SET @message=''
	--SET @sExpSourceCompNo = 90
	----
	IF (@pSourceCompNo = 0) BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'SourceCompNo Must be input'
		raiserror (@pErrMessage, 11, 1)
		goto spReturn;
	END
	IF (@pCreateCompNo = 0) BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'CreateCompNo Must be input'
		raiserror (@pErrMessage, 11, 1)
		goto spReturn;
	END
	IF (Select count(*) from mCompany Where wCompNo = @pCreateCompNo And @pCreateLineGrp = '') > 0 BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'CreateCompNo Already Existed'
		raiserror (@pErrMessage, 11, 1)
		goto spReturn;
	END
	IF (Select count(*) from mCompanyLineGrp Where wCompNo = @pCreateCompNo And wLineGrp = @pCreateLineGrp And wExpireYearMth = '') > 0 BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'CreateCompNo + CreateLineGrp Already Existed'
		raiserror (@pErrMessage, 11, 1)
		goto spReturn;
	END
	-----
	IF (@pCreateLineGrp != '') BEGIN
		Select @sCreateLineGrpLevel=wAgentLevel, @sCreateLineGrpCodeIn=wAgentCodeIn 
			from mAgent Where wType='Agent' And (wAgentCode =@pCreateLineGrp Or wAgentCode_Old=@pCreateLineGrp)
		SET @sCreateLineGrpLevel =isnull(@sCreateLineGrpLevel, -1)
		IF (@sCreateLineGrpLevel = -1) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'CreateLineGrp Not Find'
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
		IF (@sCreateLineGrpLevel not between 1 And 2) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'CreateLineGrpLevel must between 1 And 2'
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
	END

	--IF (Select count(*) from mCompany Where wCompNo = @sExpSourceCompNo) = 0 BEGIN
	--	set @pRtnCode = 1
	--	set @pErrMessage = 'Default Expense CompNo Not Found'	-- 用Compno 90 係因為lee 果 compno gei mExpense RowID 係最完整 (90+ID => 9000000272)
	--	raiserror (@pErrMessage, 11, 1)
	--END

	------------------------------------------------
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	DECLARE @sSeq_IOUPrefix varchar(5)
	DECLARE @sComp_CName nvarchar(30), @sComp_EName nvarchar(40), @sComp_ShortName nvarchar(10), @sComp_SortSeq int, @sComp_RollingSeq int, @sComp_CurrCode varchar(3),
			@sComp_Location varchar(15), @sComp_LocationCode varchar(5), @sComp_LocationGrp varchar(15), @sComp_TimeZoneID varchar(50),
			@sComp_SMSStaff varchar(800), @sComp_SMSStaffCage varchar(500), @sComp_RoomId smallint, @sComp_Tel varchar(30),
			@sComp_Email nvarchar(300), @sComp_CurrCodeAvailable varchar(50), @sComp_EmailMemberDept varchar(100)
	DECLARE @sLookup_CountryTitle nvarchar(50)
	DECLARE @sCompLG_CName nvarchar(40), @sCompLG_EName nvarchar(50), @sCompLG_wSettleSetCopyToRefCompNo int
	DECLARE @sStoreCard_Code nvarchar(20), @sStoreCard_CName nvarchar(30)
	DECLARE @sPlaceShift_wStartDate varchar(30)
	DECLARE @sSettleSet_wPlayType varchar(30), @sSettleSet_wIsCreateTypeI varchar(1)		
	DECLARE @vDocHandle INT	
	EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pInfoXML
	-------
	SELECT	@sSeq_IOUPrefix = wSeq_IOUPrefix
			----
			,@sComp_CName = wComp_CName 
			,@sComp_EName = wComp_EName
			,@sComp_ShortName = wComp_ShortName
			,@sComp_SortSeq = wComp_SortSeq
			,@sComp_RollingSeq = wComp_RollingSeq
			,@sComp_CurrCode = wComp_CurrCode
			,@sComp_Location = wComp_Location
			,@sComp_LocationCode = wComp_LocationCode
			,@sComp_LocationGrp = wComp_LocationGrp
			,@sComp_TimeZoneID = wComp_TimeZoneID
			,@sComp_SMSStaff = wComp_SMSStaff
			,@sComp_SMSStaffCage = wComp_SMSStaffCage
			,@sComp_RoomId = wComp_RoomId
			,@sComp_Tel = wComp_Tel
			,@sComp_Email = wComp_Email
			,@sComp_CurrCodeAvailable = wComp_CurrCodeAvailable
			,@sComp_EmailMemberDept = wComp_EmailMemberDept
			----
			,@sLookup_CountryTitle = wLookup_CountryTitle
			,@sCompLG_CName = wCompLG_CName
			,@sCompLG_EName = wCompLG_EName
			,@sCompLG_wSettleSetCopyToRefCompNo = wCompLG_wSettleSetCopyToRefCompNo
			,@sStoreCard_Code = wStoreCard_Code
			,@sStoreCard_CName = wStoreCard_CName
			,@sPlaceShift_wStartDate = wStartDate_ePlaceShift
			,@sSettleSet_wPlayType = wPlayType_eSettleItemSet
			,@sSettleSet_wIsCreateTypeI = wIsCreateTypeI_eSettleItemSet
	FROM OPENXML (@vDocHandle, 'row', 1)
       WITH (
				wSeq_IOUPrefix varchar(5) '@wIOUPrefix_mSeqNo'
				-----
				,wComp_CName nvarchar(30) '@wCName_mCompany' 
				,wComp_EName nvarchar(40) '@wEName_mCompany'
				,wComp_ShortName nvarchar(10) '@wShortName_mCompany'				
				,wComp_SortSeq int '@wSortSeq_mCompany'
				,wComp_RollingSeq int '@wRollingSeq_mCompany'
				,wComp_CurrCode varchar(3) '@wCurrCode_mCompany'
				,wComp_Location varchar(15) '@wLocation_mCompany'
				,wComp_LocationCode varchar(5) '@wLocationCode_mCompany'
				,wComp_LocationGrp varchar(15) '@wLocationGrp_mCompany'
				,wComp_TimeZoneID varchar(50) '@wTimeZoneID_mCompany'
				,wComp_SMSStaff varchar(800) '@wSMSStaff_mCompany'
				,wComp_SMSStaffCage varchar(500) '@wSMSStaffCage_mCompany'
				,wComp_RoomId smallint '@wRoomId_mCompany'
				,wComp_Tel varchar(30) '@wTel_mCompany'
				,wComp_Email nvarchar(300) '@wEmail_mCompany'
				,wComp_CurrCodeAvailable varchar(50) '@wCurrCodeAvailable_mCompany'
				,wComp_EmailMemberDept varchar(100) '@wEmailMemberDept_mCompany'
				-----
				,wLookup_CountryTitle nvarchar(50) '@wCountryTitle_mLookup'
				-----
				,wCompLG_CName nvarchar(40) '@wLineGrpCompCName_mCompanyLineGrp'
				,wCompLG_EName nvarchar(50) '@wLineGrpCompEName_mCompanyLineGrp'
				,wCompLG_wSettleSetCopyToRefCompNo int '@wSettleSetCopyToRefCompNo_mCompanyLineGrp'
				----- 過數卡
				,wStoreCard_Code nvarchar(20) '@wStoreCardCode_mAgent'
				,wStoreCard_CName nvarchar(30) '@wStoreCardCName_mAgent'
				----- PlaceShift Setting
				,wStartDate_ePlaceShift varchar(30) '@wStartDate_ePlaceShift'
				----- SettleItemSet Setting
				,wPlayType_eSettleItemSet varchar(30) '@wPlayType_eSettleItemSet'
				,wIsCreateTypeI_eSettleItemSet varchar(1) '@wIsCreateTypeI_eSettleItemSet'
		  ) 
/*
	Select @sSeq_IOUPrefix, @sComp_CName, @sComp_EName, @sComp_ShortName, @sComp_SortSeq, @sComp_RollingSeq, @sComp_CurrCode, @sComp_Location
			, @sComp_LocationCode, @sComp_LocationGrp, @sComp_TimeZoneID, @sComp_SMSStaff, @sComp_SMSStaffCage, @sComp_RoomId
			, @sComp_Tel, @sComp_Email, @sComp_CurrCodeAvailable, @sComp_EmailMemberDept, @sLookup_CountryTitle, @sCompLG_CName, @sCompLG_EName, @sStoreCard_Code, @sStoreCard_CName
	goto spReturn; 
*/
	
	--------------------------------------------------------------------------------------
	DECLARE @sBeginTranCount INT
	-- Keep the Last Trancount
	SET @sBeginTranCount = @@trancount
	SET @pSourceCompNo = (CASE WHEN @pSourceCompNo = 0 THEN 10 ELSE @pSourceCompNo END)
	--
	Insert into #sSettleItemSet_PlayTypeList	
		SELECT item FROM dbo.fnSplit(@sSettleSet_wPlayType, '|');
	Update #sSettleItemSet_PlayTypeList Set wPlayType =null Where wPlayType='NULL'

	---------------------------------
	BEGIN TRY
		BEGIN TRAN	

		IF (@pCreateLineGrp ='') BEGIN
			/***** Master (need Config) ****************************************************/
			/***** mSeqNo ****/
			PRINT 'mSeqNo'
			INSERT into mSeqNo (wCompNo, wTableCode, wSeqNo, wPrefix)
				Select @pCreateCompNo, wTableCode, (convert(bigint, @pCreateCompNo) * 100000000)+20000, '' 
					From mSeqNo 
					Where wCompNo=@pSourceCompNo And wTableCode Not In ('IOUREFNO') order by wTableCode	
			---
			Insert into mSeqNo (wCompNo, wTableCode, wSeqNo, wPrefix)
				Select @pCreateCompNo, 'IOUREFNO', 0, @sSeq_IOUPrefix 
						
			/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
			PRINT 'mCompany-1'
			INSERT into mCompany 
					(RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wRollingSeq, wCurrCode, wLocation, 
						wStatus, wTerminateDate, wCageCount, wDrinkGrp, wMapCompNo, wMain, wUpdBy, wUpdDt, wLastUpDt, wLastDownDt, wLastDownRowID, wUserGrp, wSmsStaff, wRoomId, wTel, 
						wHaveStaff, wNotForRolling, wLocationCode, wLocationGrp, wTimeZoneID, wSmsStaffCage, wEmail, 
						wCurrCodeAvailable, wEmailMemberDept)
				Select (convert(bigint, @pCreateCompNo) * 100000000)+1, @pCreateCompNo, @sComp_CName, @sComp_EName, @sComp_ShortName, @sComp_SortSeq, @sComp_RollingSeq, @sComp_CurrCode, @sComp_Location, 
						'A', wTerminateDate, wCageCount, wDrinkGrp, @pCreateCompNo, 0, 1000000001, getdate(), getdate(), null, null, wUserGrp, @sComp_SMSStaff, @sComp_RoomId, @sComp_Tel,
						1 as wHaveStaff, wNotForRolling, @sComp_LocationCode, @sComp_LocationGrp, @sComp_TimeZoneID, @sComp_SMSStaffCage, @sComp_Email, 
						@sComp_CurrCodeAvailable, @sComp_EmailMemberDept
					From mCompany 
					Where wCompNo=@pSourceCompNo
			---
			PRINT 'mCompany-2'
			DECLARE @sMaxSeqNo int
			IF (Select count(*) from mLookUp WHERE wType='COUNTRY' And wCode=@sComp_Location) =0 BEGIN
				Select @sMaxSeqNo=max(wSeqNo) from mLookUp WHERE wType='COUNTRY'
				INSERT dbo.mLookUp
						(wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
					SELECT 'COUNTRY', @sComp_Location, @sMaxSeqNo, @sLookup_CountryTitle, '', 'Y', 1, getdate(), '', ''
			END

			/***** mCage ****/
			PRINT 'mCage'
			Insert into mCage 
					(RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt)
				Select (convert(bigint, @pCreateCompNo) * 100000000)+1, @pCreateCompNo, wCageCode, (convert(bigint, @pCreateCompNo) * 100000000)+1, @sComp_CName, 
						'Cage '+ @sComp_EName, wStatus, null, 1000000001, getdate()
					From mCage 
					Where wCompNo=@pSourceCompNo
					
			/***** mCompanyLineGrp ****/
			PRINT 'mCompanyLineGrp-1'
			Insert into mCompanyLineGrp
					(wCompNo, wCageCodeIn, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
					wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite, wCompCName_IOU )
				Select @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, wLineGrp, @pEffectYearMth, '', wSettleExcludeLineGrp, '', wInstantComm, wHaveCounter, '', '-1' as wSwitchSiteTo, 
						@sCompLG_CName as wLineGrpCompCName, '' as wPlaceExcludeLineGrp, @sCompLG_EName as wLineGrpCompEName, 'N', @sCompLG_CName as wCompCName_IOU
					From mCompanyLineGrp  
					Where wExpireYearMth='' And wLineGrp=N'' And wCompNo=@pSourceCompNo

			--- Clear wSettleExcludeLineGrp if Source LocationGrp <> Create LocationGrp
			PRINT 'mCompanyLineGrp-2'
			/*
			Declare @sSourceLocationGrp varchar(15) 
			SET @sSourceLocationGrp = (Select wLocationGrp From mCompany Where wCompNo=@pSourceCompNo)
			IF (@sSourceLocationGrp <> @sComp_LocationGrp) BEGIN
				Update c Set wSettleExcludeLineGrp =''
					From mCompanyLineGrp c
					Where wExpireYearMth='' And wLineGrp=N'' And wCompNo=@pCreateCompNo
			END
			*/

			--- Update SettleSetCopyTo (remark: some company need not copy)	
			PRINT 'mCompanyLineGrp-2'
			IF (isnull(@sCompLG_wSettleSetCopyToRefCompNo,0) != 0) BEGIN
				/* SunCity */
				Update g Set wSettleSetCopyTo= wSettleSetCopyTo + (CASE WHEN wSettleSetCopyTo='' THEN '' ELSE ',' END) + convert(varchar(10), @pCreateCompNo)
					from mCompanyLineGrp g 
					Where wExpireYearMth='' And wLineGrp=N'' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like '%'+ convert(varchar(10), @sCompLG_wSettleSetCopyToRefCompNo) +'%')							
			
				/* 外線 */
				Update g Set wSettleSetCopyTo= wSettleSetCopyTo + (CASE WHEN wSettleSetCopyTo='' THEN '' ELSE ',' END) + convert(varchar(10), @pCreateCompNo)
					from mCompanyLineGrp g 
					Where wExpireYearMth='' And wLineGrp!=N'' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like '%'+ convert(varchar(10), @sCompLG_wSettleSetCopyToRefCompNo) +'%')
			END
			
			/***** mBank ****/			
			PRINT 'mBank'
			Select @sRecCount = count(*)+1 From mBank Where wCompNo=@pSourceCompNo
			--EXEC spaGetRowID @pCreateCompNo, 'mBank', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mBank',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mBank 
					(RowID, wCompNo, wCageCodeIn, wBankCode, wCName, wEName, wUpdBy, wUpdDt)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, wBankCode, wCName, wEName, 1000000001, getdate()
					From mBank 
					WHERE wCompNo=@pSourceCompNo

			/***** mChip ****/
			PRINT 'mChip'
			IF (SELECT COUNT(*) FROM dbo.mChip WHERE wCompNo=@pCreateCompNo) = 0 BEGIN
				SELECT @sRecCount = COUNT(*)+1 FROM mChip WHERE wCompNo=@pSourceCompNo
				--EXEC spaGetRowID @pCreateCompNo, 'mChip', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'mChip',@sRecCount, @pReturnRID = @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount)
				INSERT INTO mChip 
						(RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType)
					SELECT (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							@pCreateCompNo, (CONVERT(BIGINT, @pCreateCompNo) * 100000000)+1, wChipCode, wCName, wEName, wStatus, wTerminateDate, 1000000001, GETDATE(), wCurrCodeRelate, wSecretPlayGrpChip, wChipType
						FROM mChip 
						WHERE wStatus='A' AND wCompNo=@pSourceCompNo 
            END

			/***** mChipCurrencyPeriod ****/
			/***** mCurrency (all company share one config) ****/
			/***** mCurrencyPeriod (all company share one config) ****/

			/***** mSeqNoRollTran ****/
			PRINT 'mSeqNoRollTran'
			Insert into mSeqNoRollTran 
					(wCompNo, wTableCode, wSeqNo)
				Select @pCreateCompNo, wTableCode, (convert(bigint, @pCreateCompNo) * 100000000)+20000
					From mSeqNoRollTran 
					Where wCompNo=@pSourceCompNo

			/***** mSettlePeriod ****/
			PRINT 'mSettlePeriod'
			Select @sRecCount = count(*)+1 From mSettlePeriod Where wCompNo=@pSourceCompNo
			--EXEC spaGetRowID @pCreateCompNo, 'mSettlePeriod', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mSettlePeriod',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mSettlePeriod 
					(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), 
						wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, 1000000001, getdate()
					From mSettlePeriod 
					Where wCompNo=@pSourceCompNo

			/***** mRollType ****/
			PRINT 'mRollType'
			IF (SELECT COUNT(*) FROM dbo.mRollType WHERE wCompNo=@pCreateCompNo) = 0 BEGIN
				Select @sRecCount = count(*)+1 From mRollType Where wCompNo=@pSourceCompNo
				--EXEC spaGetRowID @pCreateCompNo, 'mRollType', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'mRollType',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into mRollType 
						(RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, wUpdBy, wUpdDt)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							@pCreateCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, 1000000001, getdate()
						From mRollType 
						Where wCompNo=@pSourceCompNo
			END

			/***** mRptLang ****/
			PRINT 'mRptLang'
			IF (SELECT COUNT(*) FROM dbo.mRptLang WHERE wFieldName='txtCompName' AND wItemDesc=CAST(@pCreateCompNo AS NVARCHAR(20))) = 0 BEGIN
				Insert into mRptLang 
						(wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize)
					Select wType, wLang, wFieldName, CAST(@pCreateCompNo AS NVARCHAR(20)), 
							(CASE	WHEN wLang ='zh-TW' THEN @sComp_CName 
									WHEN wLang ='en-US' THEN @sComp_EName
							 ELSE @sComp_EName
							 END) AS wValue,
							wFontName, wFontSize
						From mRptLang 
						Where wFieldName='txtCompName' AND wItemDesc=CAST(@pSourceCompNo AS NVARCHAR(20))
			END

			/***** mLookUpLang ****/
			PRINT 'mLookUpLang'
			IF (SELECT COUNT(*) FROM dbo.mLookUpLang WHERE wType = 'TT_COMPANY' and wCode =CAST(@pCreateCompNo AS NVARCHAR(20))) = 0 BEGIN
				Insert into mLookUpLang 
						(wType, wCode, wTitle, wLang )
					Select wType, CAST(@pCreateCompNo AS NVARCHAR(20)), 
							(CASE	WHEN wLang ='zh-TW' THEN @sComp_CName 
									WHEN wLang ='en-US' THEN @sComp_EName
							 ELSE @sComp_EName
							 END) AS wTitle,
							wLang
						FROM dbo.mLookUpLang 
						WHERE wType = 'TT_COMPANY' and wCode =CAST(@pSourceCompNo AS NVARCHAR(20))
			END

			/***** mAgent (add company 過數卡) ****/
			PRINT 'mAgent'
			Select @sRecCount = count(*)+1 From mAgent Where wType In ('STOREC') And wCompNo=@pSourceCompNo
			--EXEC spaGetRowID @pCreateCompNo, 'mAgent', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mAgent',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mAgent 
					(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, 
						wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, 
						wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, 
						wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, 
						wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, 
						wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark,
						wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wStoreNegativeAmt)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @sStoreCard_Code, wSubCode, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), @sStoreCard_CName, 
						'' as wEName, '' as wNickName, wSex, wBirthDate, wAddress, '' as wTel, '' as wTelSMS, 
						'' as wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, 
						wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, 
						wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, 
						wCurAgentCodeIn, wCurAgentCode, wType, 1000000001, getdate(), wTelSMS_IOU, wStoreLock, wStoreNegative, @sStoreCard_Code, '', '', wShareJoinDate, wIsShareGrp, 
						wShareLevel, wStoreAmt, wStoreNoInt, '' as wTelSMS_Exp, '' as wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark,
						'' as wGroupNo, @sStoreCard_Code, @sStoreCard_Code, @sStoreCard_Code, @sStoreCard_Code, -99999999999999.0000
					From mAgent 
					Where wType In ('STOREC') And wCompNo=@pSourceCompNo	

			/***** mSysTable ****/
			PRINT 'mSysTable'
			Insert into mSysTable 
					(wItemCode, wDesc, wValue, wType, wCompNo)
				Select wItemCode, wDesc, wValue, wType, @pCreateCompNo
					From mSysTable 
					Where wCompNo=@pSourceCompNo

			/***** mTable ****/
			/***** mRole ****/
			/***** mRoleProg ****/
			/***** mUsr ****/

			/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/		
			/*
				Select * From mExpense Where wCompNo=10 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
				Select * From mExpense Where wCompNo=10 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
				Select * from mExpense Where wCompNo=10 and wType In ('EXPITEM') And wExpParentCode='1000000010'
				Select * from mExpense Where wCompNo=10 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
			*/
			PRINT 'mExpense'
			Declare @sFxRateToHKD numeric(12,6)
			Declare @cuLv0_RowID bigint, @cuLv0_ExpCode nvarchar(30), @cuLv0_NewExpCode nvarchar(30)
			Declare @cuLv1_RowID bigint, @cuLv1_ExpCode nvarchar(30), @cuLv1_NewExpCode nvarchar(30)
			Declare @cuLv2_RowID bigint, @cuLv2_ExpCode nvarchar(30), @cuLv2_NewExpCode nvarchar(30)
			Declare @cuLv3_RowID bigint, @cuLv3_ExpCode nvarchar(30), @cuLv3_NewExpCode nvarchar(30)
			SET @sFxRateToHKD = isnull((Select wFxRate from dbo.fnGetCurrList(@sComp_CurrCode, 'HKD', @pEffectYearMth, '', '')),1)
			------------------------------------------------------
			--- Level 0: wType In ('TARGET','TYPE') And wLevel= 0
			DECLARE cuExpV0_cursor CURSOR FOR
				
				Select RowID, wExpTypeCode
					From mExpense 
					Where wCompNo=@pSourceCompNo and wType In ('TARGET','TYPE') And wLevel=0
					Order by RowID
			OPEN cuExpV0_cursor;
			FETCH NEXT FROM cuExpV0_cursor INTO @cuLv0_RowID, @cuLv0_ExpCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--- Insert Level 0
				--EXEC spaGetRowID @pCreateCompNo, 'mExpense', 1, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'mExpense',@sRecCount, @pReturnRID = @sRID output;
				SET @cuLv0_NewExpCode = @cuLv0_ExpCode	-- HOTEL, CAR ....
				Insert into mExpense
						(RowID, wCompNo, wCageCodeIn, wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wExpParentCode, 
						 wCName, wEName, wPrice, wDeductType, wStatus, wTerminateDate, wUpdBy, wUpdDt, wSortNo, wPrtGrp, 
						 wLevel, wType, wCurrCode, wFxRate)
					Select @sRID, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @cuLv0_NewExpCode, wExpTargetCode, @cuLv0_NewExpCode, wExpSubCode1, 
							 wExpParentCode, wCName, wEName, wPrice, wDeductType, wStatus, null, 1000000001, getdate(), 
							 wSortNo, wPrtGrp, wLevel, wType, @sComp_CurrCode, isnull(@sFxRateToHKD,1)
						From mExpense Where RowID=@cuLv0_RowID

				------------------------------------------------------
				--- Level 1: wType In ('TARGET','TYPE') And wLevel= 1
				DECLARE cuExpV1_cursor CURSOR FOR
				
					Select RowID, wExpCode
						From mExpense 
						Where wCompNo=@pSourceCompNo and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode=@cuLv0_ExpCode
						Order by RowID
				OPEN cuExpV1_cursor;
				FETCH NEXT FROM cuExpV1_cursor INTO @cuLv1_RowID, @cuLv1_ExpCode
				WHILE @@FETCH_STATUS = 0
				BEGIN
					--- Insert Level 1
					--EXEC spaGetRowID @pCreateCompNo, 'mExpense', 1, @rtn = @sRID output;
					EXEC spa.GetRowID_Mut @pCreateCompNo, 'mExpense',@sRecCount, @pReturnRID = @sRID output;
					SET @cuLv1_NewExpCode = convert(nvarchar(30), @sRID)
					Insert into mExpense
							(RowID, wCompNo, wCageCodeIn, wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wExpParentCode, 
							 wCName, wEName, wPrice, wDeductType, wStatus, wTerminateDate, wUpdBy, wUpdDt, wSortNo, wPrtGrp, 
							 wLevel, wType, wCurrCode, wFxRate)
						Select @sRID, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @cuLv0_NewExpCode, wExpTargetCode, @cuLv1_NewExpCode, wExpSubCode1, 
								 @cuLv0_NewExpCode, wCName, wEName, wPrice, wDeductType, wStatus, null, 1000000001, getdate(), 
								 wSortNo, wPrtGrp, wLevel, wType, @sComp_CurrCode, isnull(@sFxRateToHKD,1)
							From mExpense Where RowID=@cuLv1_RowID

					------------------------------------------------------
					--- Level 2: wType In ('EXPITEM') And wLevel= 2
					DECLARE cuExpV2_cursor CURSOR FOR
				
						Select RowID, wExpCode
							From mExpense 
							Where wCompNo=@pSourceCompNo and wType In ('EXPITEM') And wLevel=2 And wExpParentCode=@cuLv1_ExpCode
							Order by RowID
					OPEN cuExpV2_cursor;
					FETCH NEXT FROM cuExpV2_cursor INTO @cuLv2_RowID, @cuLv2_ExpCode
					WHILE @@FETCH_STATUS = 0
					BEGIN
						--- Insert Level 2
						--EXEC spaGetRowID @pCreateCompNo, 'mExpense', 1, @rtn = @sRID output;
						EXEC spa.GetRowID_Mut @pCreateCompNo, 'mExpense',@sRecCount, @pReturnRID = @sRID output;
						SET @cuLv2_NewExpCode = convert(nvarchar(30), @sRID)
						Insert into mExpense
								(RowID, wCompNo, wCageCodeIn, wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wExpParentCode, 
								 wCName, wEName, wPrice, wDeductType, wStatus, wTerminateDate, wUpdBy, wUpdDt, wSortNo, wPrtGrp, 
								 wLevel, wType, wCurrCode, wFxRate)
							Select @sRID, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @cuLv0_NewExpCode, @cuLv1_NewExpCode, @cuLv2_NewExpCode, wExpSubCode1, 
									 @cuLv1_NewExpCode, wCName, wEName, wPrice, wDeductType, wStatus, null, 1000000001, getdate(), 
									 wSortNo, wPrtGrp, wLevel, wType, @sComp_CurrCode, isnull(@sFxRateToHKD,1)
								From mExpense Where RowID=@cuLv2_RowID

						------------------------------------------------------
						--- Level 3: wType In ('EXPITEM') And wLevel= 3
						DECLARE cuExpV3_cursor CURSOR FOR
				
							Select RowID, wExpCode
								From mExpense 
								Where wCompNo=@pSourceCompNo and wType In ('EXPITEM') And wLevel=3 And wExpTypeCode=@cuLv0_ExpCode
										And wExpTargetCode = @cuLv1_ExpCode And wExpParentCode = @cuLv2_ExpCode
								Order by RowID
						OPEN cuExpV3_cursor;
						FETCH NEXT FROM cuExpV3_cursor INTO @cuLv3_RowID, @cuLv3_ExpCode
						WHILE @@FETCH_STATUS = 0
						BEGIN
							--- Insert Level 3
							--EXEC spaGetRowID @pCreateCompNo, 'mExpense', 1, @rtn = @sRID output;
							EXEC spa.GetRowID_Mut @pCreateCompNo, 'mExpense',@sRecCount, @pReturnRID = @sRID output;
							SET @cuLv3_NewExpCode = convert(nvarchar(30), @sRID)
							Insert into mExpense
									(RowID, wCompNo, wCageCodeIn, wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wExpParentCode, 
									 wCName, wEName, wPrice, wDeductType, wStatus, wTerminateDate, wUpdBy, wUpdDt, wSortNo, wPrtGrp, 
									 wLevel, wType, wCurrCode, wFxRate)
								Select @sRID, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @cuLv0_NewExpCode, @cuLv1_NewExpCode, @cuLv3_NewExpCode, wExpSubCode1, 
										 @cuLv2_NewExpCode, wCName, wEName, wPrice, wDeductType, wStatus, null, 1000000001, getdate(), 
										 wSortNo, wPrtGrp, wLevel, wType, @sComp_CurrCode, isnull(@sFxRateToHKD,1)
									From mExpense Where RowID=@cuLv3_RowID
										
							------
							FETCH NEXT FROM cuExpV3_cursor INTO @cuLv3_RowID, @cuLv3_ExpCode
						END;
						CLOSE cuExpV3_cursor;
						DEALLOCATE cuExpV3_cursor;
										
						------
						FETCH NEXT FROM cuExpV2_cursor INTO @cuLv2_RowID, @cuLv2_ExpCode
					END;
					CLOSE cuExpV2_cursor;
					DEALLOCATE cuExpV2_cursor;
			
					------
					FETCH NEXT FROM cuExpV1_cursor INTO @cuLv1_RowID, @cuLv1_ExpCode
				END;
				CLOSE cuExpV1_cursor;
				DEALLOCATE cuExpV1_cursor;

				------
				FETCH NEXT FROM cuExpV0_cursor INTO @cuLv0_RowID, @cuLv0_ExpCode
			END;
			CLOSE cuExpV0_cursor;
			DEALLOCATE cuExpV0_cursor;

			-----------------------------------------------------------------
			--- update mSeqNo
			PRINT 'mExpense-mSeqNo'
			Update m Set wSeqNo=ISNULL((Select MAX(rowid) as wMaxRID from mExpense Where wCompNo=@pCreateCompNo), wSeqNo)
				From mSeqNo m 
				Where m.wCompNo =@pCreateCompNo And m.wTableCode ='mExpense'

			/***** Transaction ****************************************************/
			/***** eCompShift (系統更期) ****/
			PRINT 'eCompShift'
			Select top 1 @sRecCount = count(*)+1 From dbo.eCompShift Where wCompNo=@pSourceCompNo
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'eCompShift',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into eCompShift
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @sPlaceShift_wStartDate, '1', @sPlaceShift_wStartDate +' 08:00:00', NULL AS wEndDateTime,
						0 as wComplete, 1000000001, getdate(), ''
					From (Select top 1 * From eCompShift Where wCompNo=@pSourceCompNo order by wDate desc) as a

			/***** ePlaceShift (開場日期) ****/
			PRINT 'ePlaceShift'
			Select top 1 @sRecCount = count(*)+1 From ePlaceShift Where wCompNo=@pSourceCompNo
			--EXEC spaGetRowID @pCreateCompNo, 'ePlaceShift', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'ePlaceShift',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into ePlaceShift
					(RowID, wCompNo, wCageCodeIn, wDate, wEndDateTime, wComplete, wUpdBy, wUpdDt)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, @sPlaceShift_wStartDate, @sPlaceShift_wStartDate +' 04:00:00', 
						0 as wComplete, 1000000001, getdate()
					From (Select top 1 * From ePlaceShift Where wCompNo=@pSourceCompNo order by wDate desc) as a

			/***** eSettleItemSet ****/
			PRINT 'eSettleItemSet'
			--- Default Setting
			Declare @cuPlayType varchar(30)
			DECLARE cuSet_cursor CURSOR FOR				

				Select isnull(wPlayType,'')
					From #sSettleItemSet_PlayTypeList
					Order by wPlayType
			OPEN cuSet_cursor;
			FETCH NEXT FROM cuSet_cursor INTO @cuPlayType
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--- Insert Default Setting
				Select @sRecCount = count(*)+1 From eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType
				--EXEC spaGetRowID @pCreateCompNo, 'eSettleItemSet', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into eSettleItemSet 
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						 wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
   						 wAgentLevel08, wAgentLevel09, wAgentLevel10,
						 wCurrCode, wFxRate, wSettleCurrCode, wPlayType)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							@pCreateCompNo, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
							wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
							wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
							wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
							wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
							wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
							wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
							wAgentLevel08, wAgentLevel09, wAgentLevel10,
							wCurrCode, @sFxRateToHKD, 'HKD', @cuPlayType
						From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType

				--- Insert Agent Individual Setting (linegrp!='') 外線
				Select @sRecCount = count(*)+1 From eSettleItemSet Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType
				--EXEC spaGetRowID @pCreateCompNo, 'eSettleItemSet', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into eSettleItemSet 
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						 wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
   						 wAgentLevel08, wAgentLevel09, wAgentLevel10,
						 wCurrCode, wFxRate, wSettleCurrCode, wPlayType)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							@pCreateCompNo, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
							wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
							wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
							wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
							wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10,  
							wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
							wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
							wAgentLevel08, wAgentLevel09, wAgentLevel10,
							wCurrCode, @sFxRateToHKD, 'HKD', @cuPlayType
						From eSettleItemSet Where wType = 'D' And wLineGrp!=N'' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType
			
				--- Insert Agent Individual Setting (linegrp='')
				IF @sSettleSet_wIsCreateTypeI = 'Y' BEGIN
					Select @sRecCount = count(*)+1 From eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType
					--EXEC spaGetRowID @pCreateCompNo, 'eSettleItemSet', @sRecCount, @rtn = @sRID output;
					EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
					SET @sStartRID = @sRID - (@sRecCount)
					Insert into eSettleItemSet 
							(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
							 wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
							 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
							 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,   
							 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
							 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
							 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
							 wAgentLevel08, wAgentLevel09, wAgentLevel10,
							 wCurrCode, wFxRate, wSettleCurrCode, wPlayType)
						Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
								@pCreateCompNo, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
								wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
								wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 						
								wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
								wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
								wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
								wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
								wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
								wAgentLevel08, wAgentLevel09, wAgentLevel10,
								wCurrCode, @sFxRateToHKD, 'HKD', @cuPlayType
							From eSettleItemSet Where wType = 'I' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pSourceCompNo And isnull(wPlayType,'')=@cuPlayType
				END
										
				------
				FETCH NEXT FROM cuSet_cursor INTO @cuPlayType
			END;
			CLOSE cuSet_cursor;
			DEALLOCATE cuSet_cursor;
		END
		ELSE IF (@pCreateLineGrp !='') BEGIN
			/***** Master (need Config) ****************************************************/
			/***** mCompanyLineGrp ****/
			PRINT 'B-mCompanyLineGrp-1'
			Insert into mCompanyLineGrp
					(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
					wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName)
				Select @pCreateCompNo,  @pCreateLineGrp, @pEffectYearMth, '' as wExpireYearMth, '' as wSettleExcludeLineGrp, '' as wSettleSetCopyTo, wInstantComm, 
						1 as wHaveCounter, '' as wCounterExcludeLineGrp, -1 as wSwitchSiteTo, @sCompLG_CName as wLineGrpCompCName, 
						'' as wPlaceExcludeLineGrp, @sCompLG_EName as wLineGrpCompEName
                    From mCompanyLineGrp  
					Where wExpireYearMth='' And wLineGrp=@pSourceLineGrp And wCompNo=@pSourceCompNo
            ------------------------------------------------------------------
			/*
				Update g Set wSettleSetCopyTo = wSettleSetCopyTo + (CASE WHEN wSettleSetCopyTo='' THEN '' ELSE ',' END) + convert(varchar(10), @pCreateCompNo)	
					From mCompanyLineGrp g
					Where wExpireYearMth='' And wLineGrp=@pCreateLineGrp And wCompNo=@pCreateCompNo
			*/
			------------------------------------------------------------------
			--- Set Settle Exclude LineGrp
			PRINT 'B-mCompanyLineGrp-2'
			Declare @sExpireYearMth varchar(6)
			SET @sExpireYearMth = (Select Convert(varchar(6), DateAdd(d, -1, convert(date, @pEffectYearMth+'01')), 112))
			Update c Set wExpireYearMth = @sExpireYearMth 				
				From mCompanyLineGrp c
				Where wExpireYearMth='' And wLineGrp=N'' And wEffectYearMth < @pEffectYearMth
			---
			Insert into mCompanyLineGrp
					(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
					wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp)
				Select wCompNo, wLineGrp, @pEffectYearMth, '', wSettleExcludeLineGrp = wSettleExcludeLineGrp + (CASE WHEN wSettleExcludeLineGrp='' THEN '' ELSE ',' END) + @pCreateLineGrp, 
						wSettleSetCopyTo, wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp
                    From mCompanyLineGrp  
					Where wExpireYearMth=@sExpireYearMth And wLineGrp=N''
			---
			Update c Set wCounterExcludeLineGrp = wCounterExcludeLineGrp + (CASE WHEN wCounterExcludeLineGrp='' THEN '' ELSE ',' END) + @pCreateLineGrp						 							
				From mCompanyLineGrp c
				Where wEffectYearMth=@pEffectYearMth And wLineGrp=N'' And wCompNo=@pCreateCompNo
		
			/***** mLookup ****/
			PRINT 'B-mLookup'
			Insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
				Select wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, @pCreateLineGrp, null
					From mLookUp Where wType ='DEPT' And wUserLineGrp=@pSourceLineGrp

			/***** mDepartment****/
			PRINT 'B-mDepartment'
			INSERT INTO dbo.mDepartment(
				    --RowID - this column value is auto-generated
				    wCode,wCName,wEName,wDescr,wCreateDate,wActive,wUpdBy,wUpdDt,wUserLineGrp,wSeqNo
				)
				SELECT wCode,wCName,wEName,wDescr,wCreateDate,wActive,wUpdBy,wUpdDt,@pCreateLineGrp,wSeqNo
					FROM dbo.mDepartment mlu WHERE wUserLineGrp=@pSourceLineGrp

			/***** mRole ****/
			PRINT 'B-mRole'
			Select @sRecCount = count(*)+1 From mRole Where wLineGrp =@pSourceLineGrp
			--EXEC spaGetRowID @pCreateCompNo, 'mRole', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mRole',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mRole 
					(RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, replace(wRoleCd, @pSourceLineGrp, @pCreateLineGrp), 
						wTitle, @pCreateLineGrp, wCrtBy, wCrtDt, 1000000001, getdate()
					From mRole Where wLineGrp =@pSourceLineGrp
			Update mRole set wTitle='Admin ' + @pCreateLineGrp where wRoleCd='Admin'+@pCreateLineGrp or wRoleCd='Administrator'+@pCreateLineGrp

			/***** mRoleProg ****/
			PRINT 'B-mRoleProg-1'
			-- Create Admin Record
			Declare @sRoleRid bigint
			SET @sRoleRid = (Select RowID from mRole Where wRoleCd='Admin'+@pCreateLineGrp)
			Select @sRecCount = count(*)+1 from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
								Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='Admin' + @pSourceLineGrp	
			--EXEC spaGetRowID @pCreateCompNo, 'mRoleProg', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mRoleProg',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mRoleProg
					(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
				Select @sRoleRid, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, 'Admin'+@pCreateLineGrp, 
						rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 0, null, 1000000001, getdate()
					From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='Admin'+@pSourceLineGrp

			-- Create CageStaff Record
			PRINT 'B-mRoleProg-2'
			SET @sRoleRid = (Select RowID from mRole Where wRoleCd='CageStaff'+@pCreateLineGrp)
			Select @sRecCount = count(*)+1 from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
								Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='CageStaff'+@pSourceLineGrp	
			--EXEC spaGetRowID @pCreateCompNo, 'mRoleProg', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mRoleProg',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mRoleProg
					(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
				Select @sRoleRid, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, 'CageStaff'+@pCreateLineGrp, 
						rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 0, null, 1000000001, getdate()
					From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='CageStaff'+@pSourceLineGrp	
			
			-- Create CageManager Record
			PRINT 'B-mRoleProg-3'
			SET @sRoleRid = (Select RowID from mRole Where wRoleCd='CageMan'+@pCreateLineGrp)
			Select @sRecCount = count(*)+1 from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
								Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='CageMan'+@pSourceLineGrp	
			--EXEC spaGetRowID @pCreateCompNo, 'mRoleProg', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mRoleProg',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mRoleProg
					(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
				Select @sRoleRid, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, 'CageMan'+@pCreateLineGrp, 
						rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 0, null, 1000000001, getdate()
					From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp=@pSourceLineGrp And r.wRoleCd='CageMan'+@pSourceLineGrp

			/***** mUsr (action: ss9) ****/
			PRINT 'B-mUsr'
			Select @sRecCount = count(*)+1 From mUsr Where wLineGrp=@pSourceLineGrp And wUsrId='admin'+@pSourceLineGrp
			--EXEC spaGetRowID @pCreateCompNo, 'mUsr', @sRecCount, @rtn = @sRID output;
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mUsr',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount)
			Insert into mUsr 
					(RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, 
                     wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept)
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						@pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, replace(wUsrId, @pSourceLineGrp, @pCreateLineGrp), 
						'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Admin'+@pCreateLineGrp, wTitle, @sCompLG_wSettleSetCopyToRefCompNo, wName, wEmail, @pCreateLineGrp, 
						wStatus, null, null, 0, wCrtBy, wCrtDt, 1000000001, getdate(), null, 'sfloBqXBGUUnYfZgAhP/EQ==', wDept
					From mUsr Where wLineGrp=@pSourceLineGrp And wUsrId='admin'+@pSourceLineGrp

			/***** mAgent ****/
			IF (@sCreateLineGrpLevel =2) BEGIN
				PRINT 'B-mAgent'
				Update a Set wViewGrp=@pCreateLineGrp
					From mAgent a
					Where a.wAgentCodeIn In (Select wAgentCodeIn From mAgentLevel Where wExpireYearMth='' And wLvlAgentCodeIn=@sCreateLineGrpCodeIn)
			END

			/***** Transaction ****************************************************/
			/***** eSettleItemSet ****/
			PRINT 'B-eSettleItemSet'
			Declare @cuPlayType_OtherLine varchar(30)
			DECLARE cuSet_cursor CURSOR FOR				

				Select isnull(wPlayType,'')
					From #sSettleItemSet_PlayTypeList
					Order by wPlayType
			OPEN cuSet_cursor;
			FETCH NEXT FROM cuSet_cursor INTO @cuPlayType_OtherLine
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--- Insert Default Setting
				Select @sRecCount = count(*)+1 From eSettleItemSet Where wType = 'D' And wLineGrp=@pSourceLineGrp And wExpireYearMth='' And isnull(wPlayType,'')=@cuPlayType_OtherLine 
				--EXEC spaGetRowID @pCreateCompNo, 'eSettleItemSet', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into eSettleItemSet 
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						 wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
   						 wAgentLevel08, wAgentLevel09, wAgentLevel10,
						 wCurrCode, wFxRate, wSettleCurrCode, wPlayType)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
							wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
							wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
							wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
							wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
							wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
							wDrinkToCashRate_Share, @pCreateLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
							wAgentLevel08, wAgentLevel09, wAgentLevel10,
							'HKD', @sFxRateToHKD, 'HKD', @cuPlayType_OtherLine
						From eSettleItemSet Where wType = 'D' And wLineGrp=@pSourceLineGrp And wExpireYearMth='' And isnull(wPlayType,'')=@cuPlayType_OtherLine 
				------
				FETCH NEXT FROM cuSet_cursor INTO @cuPlayType_OtherLine
			END;
			CLOSE cuSet_cursor;
			DEALLOCATE cuSet_cursor;
		END

		-------------------------------------------
		-- Add Log when update
		DECLARE @sContentNew	NVARCHAR(1000),
				@sUpdDt			DATETIME2(7),
				@sLogRtnCode	NVARCHAR(1000),
				@sLogErrMsg		NVARCHAR(1000)
		SET @sContentNew = 'pSourceCompNo:' + fns.ToString(@pSourceCompNo) + ','  + 
								'pCreateCompNo:' + fns.ToString(@pCreateCompNo) 
		SET @sUpdDt = GETDATE()
		--
		EXEC spa.WriteTableLog 10, N'1000000001', '', 0, N'spzCreateCompany', null, @sContentNew, 'i', 1000000000, @sUpdDt, 
										@sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
		-------------------------------------------
spCommit:
		set @pRtnCode = 0
		set @pErrMessage = 'Success'
		COMMIT
		--ROLLBACK
	END TRY
	BEGIN CATCH		
		SELECT @error = ERROR_NUMBER(), @message = @message + ERROR_MESSAGE(), @xstate = XACT_STATE();
--select 6, @error, @message

		IF @xstate = -1 BEGIN
			IF @sBeginTranCount = 0
				ROLLBACK;
			ELSE
				RAISERROR (@message, 11, 1)
		END

		IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
			ROLLBACK
		END

		set @pRtnCode = 1
		set @pErrMessage = @message 
		GOTO spReturn;
	END CATCH

	--------------------------------------------------------------------------------------
spReturn:
	IF OBJECT_ID('tempdb..#sSettleItemSet_PlayTypeList') IS NOT NULL 
		DROP TABLE #sSettleItemSet_PlayTypeList

	/*  Check Result 
		IF (@pCreateLineGrp ='') BEGIN
			/***** Master (need Config) ****************************************************/
			/***** mSeqNo ****/
				Select * from mSeqNo Where wCompNo In (30,38) order by wCompNo,wTableCode
				Select * from mSeqNo Where wCompNo In (38) and wTableCode='IOUREFNO' order by wCompNo,wTableCode			
	
			/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
				Select * from mCompany Where wCompNo In (30,38) order by wSortSeq
				Select * from mCompany order by wSortSeq	

			/***** mCage ****/		
				Select * from mCage Where wCompNo In (30,38)	
			
			/***** mCompanyLineGrp ****/
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' order by wLineGrp, wCompNo
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' order by wLineGrp, wCompNo
				--- Update SettleSetCopyTo	
				/* SunCity */
					Select * from mCompanyLineGrp --Where wExpireYearMth='' And wLineGrp='' And wCompNo=50
							Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%30%')								
				/* 外線 */
					Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' And (wSettlesetCopyto like'%30%')			

			/***** mBank ****/
				Select * from mBank Where wCompNo In (30,38) order by RowID		

			/***** mChip ****/
				Select * from mChip Where wCompNo In (30,38) order by RowID

			/***** mChipCurrencyPeriod ****/
				Select * from mChipCurrencyPeriod order by RowID
			/***** mCurrency (all company share one config) ****/
				-- Select * from mCurrency Where wCurrCode='HKD' And wCompNo In (10,38) order by RowID
			/***** mCurrencyPeriod (all company share one config) ****/
				-- Select * from mCurrencyPeriod Where wCurrCode='HKD' And wCompNo In (10,38) order by RowID

			/***** mSeqNoRollTran ****/
				Select * from mSeqNoRollTran Where wCompNo In (30,38) 

			/***** mSettlePeriod ****/
				Select * from mSettlePeriod Where wCompNo In (30,38) Order by wCompNo, wYear, wMonth

			/***** mRollType ****/
				Select * from mRollType Where wCompNo In (30,38) Order by wCompNo, RowID

			/***** mAgent (add company 過數卡) ****/
				Select * from mAgent Where wType In ('STOREC') And wCompNo In (30,38) order by wCompNo	

			/***** mSysTable ****/
				Select * from mSysTable Where wCompNo In (30,38)

			/***** mTable ****/
				Select * from mTable Where wCompNo In (30,38)

			/***** mRole ****/
				Select * from mRole Where wLineGrp ='' Order by wCompNo, rowid

			/***** mRoleProg ****/
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp='' And r.wRoleCd='Administrator' Order by rg.wCompNo

			/***** mUsr ****/
				Select * from mUsr Where wLineGrp =''

			/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/
				Select * from mExpense Where wCompNo In (30,38) and wType In ('TARGET','TYPE') Order by wLevel, wCompNo, RowID
				---
				select * from mExpense Where wCompNo=30 and wType In ('EXPITEM') And wExpParentCode In
					(select wExpCode from mExpense Where wCompNo=30 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				select * from mExpense Where wCompNo=38 and wType In ('EXPITEM') And wExpParentCode In
						(select wExpCode from mExpense Where wCompNo=38 and wType In ('TARGET','TYPE')) order by wLevel, wtype	
				---
				select * from mExpense Where wCompNo=30 and wType In ('EXPITEM') And wExpParentCode Not In
					(select wExpCode from mExpense Where wCompNo=30 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				select * from mExpense Where wCompNo=38 and wType In ('EXPITEM') And wExpParentCode Not In
					(select wExpCode from mExpense Where wCompNo=38 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				---
				select * from mExpense Where wCompNo=30 and wType In ('EXP')
				---
				Select MAX(rowid) from mExpense Where wCompNo=38
				select * from mSeqNo Where wCompNo =38 And wTableCode ='mExpense'

				/*
					Select * From mExpense Where wCompNo=38 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
					Select * From mExpense Where wCompNo=38 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
					Select * from mExpense Where wCompNo=38 and wType In ('EXPITEM') And wExpParentCode='1000000010'
					Select * from mExpense Where wCompNo=38 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
					Select * from mExpense Where wCompNo In (38) and wType In ('EXP') And wExpTypeCode='HOTEL' And wExpTargetCode='1000000010' And wExpCode='1000001436' And wExpSubCode1='1000008007' Order by wCompNo, wType
				*/

			/***** Transaction ****************************************************/
			/***** eCompShift (系統日期) ****/
				Select top 1 * From eCompShift Where wCompNo In (30) order by wDate desc
				Select top 1 * From eCompShift Where wCompNo In (38) order by wDate desc

			/***** ePlaceShift (開場日期) ****/
				Select top 1 * From ePlaceShift Where wCompNo In (30) order by wDate desc
				Select top 1 * From ePlaceShift Where wCompNo In (38) order by wDate desc		

			/***** eSettleItemSet ****/
				Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (30)
				Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (38)
				---
				Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (30) order by wLineGrp, wCompno
				Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (38) order by wLineGrp, wCompno
				---
				Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (37)
				Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (38)

			--------------------------------------------------------------------------------------------------
			-- Delete if have problem
			Select * from mSeqNo Where wCompNo In (97) 
			Select * from mCompany Where wCompNo In (97) order by wSortSeq
			Select * from mCage Where wCompNo In (97)	
			Select * from mCompanyLineGrp Where wcompno in (97)
			Select * from mBank Where wCompNo In (97) order by RowID		
			Select * from mChip Where wCompNo In (97) order by RowID
			Select * from mSeqNoRollTran Where wCompNo In (97) 
			Select * from mSettlePeriod Where wCompNo In (97) Order by wCompNo, wYear, wMonth
			Select * from mRollType Where wCompNo In (97) Order by wCompNo, RowID
			Select * from mAgent Where wType In ('STOREC') And wCompNo In (97) order by wCompNo	
			Select * from mSysTable Where wCompNo In (97)
			Select * from mTable Where wCompNo In (97)
			Select * from mExpense Where wCompNo In (97)
			Select * From eCompShift Where wCompNo In (97) order by wDate desc		
			Select * From ePlaceShift Where wCompNo In (97) order by wDate desc		
			Select * from eSettleItemSet Where wType='D' And wCompNo In (97)
			Select * from eSettleItemSet Where wType='I' And wCompNo In (97)
			/*
				Declare @sCompNo int = 97
				Delete from mSeqNo Where wCompNo In (@sCompNo);
				DISABLE TRIGGER trmCompanyDelete ON dbo.mCompany;
				Delete from mCompany Where wCompNo In (@sCompNo);
				ENABLE TRIGGER trmCompanyDelete ON dbo.mCompany;
				Delete from mCage Where wCompNo In (@sCompNo)
				Delete from mCompanyLineGrp Where wCompNo In (@sCompNo)
				Delete from mBank Where wCompNo In (@sCompNo)
				Delete from mChip Where wCompNo In (@sCompNo)
				Delete from mSeqNoRollTran Where wCompNo In (@sCompNo) 
				Delete from mSettlePeriod Where wCompNo In (@sCompNo)
				Delete from mRollType Where wCompNo In (@sCompNo)
				Delete from mAgent Where wType In ('STOREC') And wCompNo In (@sCompNo) 
				Delete from mSysTable Where wCompNo In (@sCompNo)
				Delete from mTable Where wCompNo In (@sCompNo)
				Delete from mExpense Where wCompNo In (@sCompNo) 
				Delete from eCompShift Where wCompNo In (@sCompNo)
				Delete From ePlaceShift Where wCompNo In (@sCompNo)
				Delete from eSettleItemSet Where wCompNo In (@sCompNo)
			*/
		END
		ELSE IF (@pCreateLineGrp !='') BEGIN
			/***** Master (need Config) ****************************************************/
			/***** mCompanyLineGrp ****/
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!=''
				---
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp=''
				Select * from mCompanyLineGrp Where wExpireYearMth='201304' And wLineGrp=''

			/***** mLookup ****/
				Select * from mLookUp Where wType ='DEPT' And wUserLineGrp In ('F','R')

			/***** mRole ****/
				Select * from mRole Where wLineGrp In ('P', 'R')
			/***** mRoleProg ****/
				Select * from mRole Where wRoleCd In ('AdminP', 'AdminR')
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('P') And r.wRoleCd In ('AdminP') Order by r.wLineGrp
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('R') And r.wRoleCd In ('AdminR') Order by r.wLineGrp		
				---
				Select * from mRole Where wRoleCd In ('CageStaffP', 'CageStaffR')
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('P') And r.wRoleCd In ('CageStaffP') Order by r.wLineGrp
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('R') And r.wRoleCd In ('CageStaffR') Order by r.wLineGrp	
				---
				Select * from mRole Where wRoleCd In ('CageManP', 'CageManR')
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('P') And r.wRoleCd In ('CageManP') Order by r.wLineGrp
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp In ('R') And r.wRoleCd In ('CageManR') Order by r.wLineGrp	
				---
				Select * from mUsr Where wLineGrp In ('P', 'R') And wUsrId In ('adminp','adminr')

			/***** mUsr ****/

			/***** Transaction ****************************************************/
			/***** eSettleItemSet ****/
				-- eSettleItemSet (Add this if need to settle Month End individual base on Line)		
				Select wLineGrp as wLine, * from eSettleItemSet Where wType = 'D' And wLineGrp In ('P') And wExpireYearMth='' order by wCompNo
				Select wLineGrp as wLine, * from eSettleItemSet Where wType = 'D' And wLineGrp In ('R') And wExpireYearMth='' order by wCompNo

		END

		----------------------------
		Delete 外線
		/*
			select * from mCompanyLineGrp where wExpireYearMth='' and wLineGrp=''  order by wcompno
			select * from mCompanyLineGrp where wExpireYearMth='201504'  order by wcompno
			select * from mCompanyLineGrp where wEffectYearMth='201505'  order by wcompno
			select * from mLookUp where wUserLineGrp='JO'
			select * from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid where r.wLineGrp='JO'
			select * from mRole where wlinegrp='JO'	
			select * from mUsr where wlinegrp='JO'	
			select * from mAgent where wviewGrp='JO'
			select * from eSettleItemSet where wlinegrp='JO'
			----
			delete mcompanylinegrp where wEffectYearMth='201505'
			update mcompanylinegrp set wexpireYearMth='' where wexpireYearMth='201504'
			delete from mLookUp where wUserLineGrp='JO'
			delete from mRoleProg from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid where r.wLineGrp='JO'
			delete from mRole where wlinegrp='JO'
			delete from mUsr where wlinegrp='JO'	
			update a set wViewGrp=null from mAgent a where wviewGrp='JO'
			delete from eSettleItemSet where wlinegrp='JO'
		*/
	*/


	/*
		-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--- Add New Other Line [ViewGrp] (eg. ZCD line for 星際)
		-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		Select * from mAgent Where wShareGrp='ZCD'
		-- mCompanyLineGrp
			select * from mCompanyLineGrp where wLineGrp In ('ZU','ZCD')
			/* Other Line
				Insert into mCompanyLineGrp
						(wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
						wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite)
					Select 10, 'ZCD', '201610', '' as wExpireYearMth, '', '', wInstantComm, -1, '', -1 as wSwitchSiteTo, N'星際太陽城 ZCD' as wLineGrpCompCName, N'' as wPlaceExcludeLineGrp, 
							N'StarWorld Suncity ZCＤ' as wLineGrpCompEName, wIsTelbSite
						From mCompanyLineGrp  Where wExpireYearMth='' And wLineGrp='ZU' And wCompNo=85   
			*/
		-----------------------------------------------------------------------
		-- mLookup
			Select * from mLookUp Where wType ='DEPT' AND wCode='IT' And wUserLineGrp In ('ZU','ZCD')
			/*
				Insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode)
					Select wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, 'ZCD', null
						From mLookUp Where wType ='DEPT' And wUserLineGrp In ('ZU')	AND wCode='IT'
			*/

		-----------------------------------------------------------------------
		-- mDepartment
			Select * from mDepartment Where wUserLineGrp In ('ZU','ZCD')
			/*
				Insert into mDepartment (wCode, wCName, wEName, wDescr, wCreateDate, wActive, wUpdBy, wUpdDt, wUserLineGrp, wSeqNo)
					Select wCode, wCName, wEName, wDescr, wCreateDate, wActive, 1000000000 as wUpdBy, getdate(), N'ZCD' as wUserLineGrp, wSeqNo
						From mDepartment Where wUserLineGrp In ('ZU') AND wCode='IT'
			*/

		-----------------------------------------------------------------------
		-- mRole
			Select * from mRole Where wLineGrp In ('ZU','ZCD')
			/* Other Line
				Declare @sRecCount int, @sRID bigint, @sStartRID bigint
				Select @sRecCount = count(*)+1 From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
				EXEC spa.GetRowID_Mut 10, 'mRole',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into mRole 
						(RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
						10, (convert(bigint, 10) * 100000000)+1, replace(wRoleCd, 'ZU', 'ZCD'), replace(wTitle, 'ZU', 'ZCD'), 'ZCD', wCrtBy, wCrtDt, 1000000001, getdate()
						From mRole Where wLineGrp ='ZU' And wRoleCD='AdminZU'
			*/	
			Select * from mRole Where wRoleCd In ('AdminZU', 'AdminZCD')		
			Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp In ('ZU') And r.wRoleCd In ('AdminZU') Order by r.wLineGrp
			Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp In ('ZCD') And r.wRoleCd In ('AdminZCD') Order by r.wLineGrp		
			/* Other Line
				Insert into mRoleProg
						(wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
					Select 10000000010035, 10, (convert(bigint, 10) * 100000000)+1, 'AdminZCD', rg.wProgCd, rg.wAdd, rg.wUpd, rg.wDel, rg.wExp, rg.wPnt, 
							0, null, 1000000001, getdate()
						From mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
						Where r.wLineGrp='ZU' And r.wRoleCd='AdminZU'	
			*/
		-----------------------------------------------------------------------
		-- mUsr
			Select * from mUsr Where wLineGrp In ('ZU', 'ZCD') And wUsrId In ('adminzu','adminzcd')
			/* Other Line
				Declare @sRecCount int, @sRID bigint, @sStartRID bigint
				Select @sRecCount = count(*)+1 From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
				EXEC spa.GetRowID_Mut 10, 'mUsr',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount)
				Insert into mUsr 
						(RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, 
							wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode, wDept)
					Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
							10, (convert(bigint, 10) * 100000000)+1, replace(wUsrId, 'zu', 'zcd'), 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 
							'AdminZCD', wTitle, 'adminzcd', wName, wEmail, 'ZCD', wStatus, null, null, 0, wCrtBy, wCrtDt, 1000000001, getdate(), 
							null, 'sfloBqXBGUUnYfZgAhP/EQ==', wDept
						From mUsr Where wLineGrp In ('ZU') And wUsrId In ('adminzu')
			*/	
			-- delete from mUsr where rowid=1000002533
		-----------------------------------------------------------------------
		-- mAgent
			Select * from mAgent Where wShareGrp='ZCD' and wtype ='agent' and wAgentLevel=2
			Select wAgentCode_Display, wViewGrp, a.wLineGrp, a.wShareGrp, a.wStatus, * from magent a
				Where wAgentCodeIn In 
				(select wAgentCodeIn from magentlevel where wExpireYearMth='' and (wLvlAgentCodeIn In ('4000029817', '9500026671'))) 
			Order by a.wLineGrp, a.wShareGrp
			/*
				update a set wViewGrp='ZCD' from magent a
					Where wAgentCodeIn In 
					(select wAgentCodeIn from magentlevel where wExpireYearMth='' and wLvlAgentCodeIn In ('9500026671'))
			*/
		-----------------------------------------------------------------------
		-- mSysTable
			select * from msystable where witemCode='SUPER_ROLE'
			/*
				Update s set wValue=wValue+'AdminZCD|' from msystable s where witemCode='SUPER_ROLE'
			*/
	*/
		
END