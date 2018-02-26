-- select c.wLocationGrp, * from mCompany c where wlocationGrp='viet01' order by c.wlocationgrp, wSortSeq
-- select * from mCompanyLineGrp c Where wExpireYearMth=''

/***********************************************************************************/
/* Create Company */
/***********************************************************************************/
/*
	柬埔寨金界太陽城, 
	CompNo: 52
	LocationGrp: camb01
	Prefix: A
	LocationCode: G
	-----
	>> ??
	wEName_mCompany
	wRoomId_mCompany	
	wLineGrpCompEName
*/
--- Create 柬埔寨金界
Declare @sRtnCode int, @sErrMessage nvarchar(2000)
declare @sInfoXML as nvarchar(max);
Set @sInfoXML = (Select 
					----- IOU Prefix 
						'A' as wIOUPrefix_mSeqNo 
					----- mCompany Setting
						,N'柬埔寨金界' as wCName_mCompany 
						,N'NagaWorld' as wEName_mCompany
						,N'金界' as wShortName_mCompany
						,400 as wSortSeq_mCompany
						,null as wRollingSeq_mCompany
						,'CNY' as wCurrCode_mCompany
						,N'cambodia' as wLocation_mCompany
						,'G' as wLocationCode_mCompany
						,'camb01' as wLocationGrp_mCompany
						,'North Asia Standard Time' as wTimeZoneID_mCompany
						,'' as wSMSStaff_mCompany
						,'' as wSMSStaffCage_mCompany
						,null as wRoomId_mCompany 
						,'' as wTel_mCompany
						,null as wEmail_mCompany
						,'HKD,CNY,USD' as wCurrCodeAvailable_mCompany
						,null as wEmailMemberDept_mCompany
						,'Phnom Penh' AS wCity_mCompany
					----- mLookup.wType = 'country'
						,N'柬埔寨' as wCountryTitle_mLookup
					----- LineGrp Setting
						,N'柬埔寨金界太陽城' as wLineGrpCompCName_mCompanyLineGrp
						,N'NagaWorld Suncity' as wLineGrpCompEName_mCompanyLineGrp
						,null as wSettleSetCopyToRefCompNo_mCompanyLineGrp								
					----- 過數卡
						,N'金界' as wStoreCardCode_mAgent
						,N'柬埔寨金界太陽城過數咭' as wStoreCardCName_mAgent
					----- PlaceShift Setting
						,'2018/02/26' as wStartDate_ePlaceShift
					----- SettleItemSet Setting
						,'LIVE|TEL' as wPlayType_eSettleItemSet				--- 'NULL|LIVE|TEL'
						,'N' as wIsCreateTypeI_eSettleItemSet
					----- OtherLineGrp Setting
					----- eUsrSMSTel Setting
						/*UAT*/
						,'=bw5J6' as wSunPeopleID_eUsrSMSTel
						,'=bw5J6' as wSunPeopleID_Potential_eUsrSMSTel														
						/*Live*
						,'=bw5J5' as wSunPeopleID_eUsrSMSTel
						,'=bw5J0' as wSunPeopleID_Potential_eUsrSMSTel						
						*/ 
					FOR XML RAW)
-----------------------------------
DECLARE	@return_value int,
		@pRtnCode int,
		@pErrMessage nvarchar(2000)

EXEC	@return_value = [util].[spzCreateCompany]
		@pSourceCompNo = 51,
		@pCreateCompNo = 52,
		@pSourceLineGrp = N'',
		@pCreateLineGrp = N'',
		@pEffectYearMth = N'201802',
		@pInfoXML = @sInfoXML,
		@pRtnCode = @pRtnCode OUTPUT,
		@pErrMessage = @pErrMessage OUTPUT

SELECT	@pRtnCode as N'@pRtnCode',
		@pErrMessage as N'@pErrMessage'

SELECT	'Return Value' = @return_value
GO

	---------------------------------------	
	select * from mSettlePeriod where wCompNo=52 order by wYear desc, wMonth desc
		 exec spq.GetCompPeriod 52, 52, '5200000001', '2018/02/21', 'Y', 'Y'	
	/*
		DELETE s FROM msettleperiod s WHERE wcompno=52 AND wYear IN ('2017','2018')
	*/

	----	
	Select s.wChipCode, s.wCurrCode, s.wPlayType, * 
		-- update s Set wChipCode='HKDCNYT'
		from eSettleItemSet s
		Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (52)
			and wPlayType='TEL'
		Order by s.wChipCode, s.wCurrCode, s.wPlaytype
	----
	DECLARE @pCreateCompNo INT = 52
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Select @sRecCount = count(*)+1 
		from eSettleItemSet s
		Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (52) and wPlayType='LIVE' AND wCurrCode='HKD'
	EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
	SET @sStartRID = @sRID - (@sRecCount)

	Insert into dbo.eSettleItemSet 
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
				@pCreateCompNo, '52_201802_001', 'USDA' wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
				wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, 'O' as wDrinkStatus, 1000000001, getdate(), '201802' as wEffectYearMth, wExpireYearMth, 
				wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
				wAgentLevel08, wAgentLevel09, wAgentLevel10,
				'USD' as wCurrCode, 7.800000, 'HKD', 'LIVE'
			From eSettleItemSet 
			Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (52) and wPlayType='LIVE' AND wCurrCode='HKD'

/***********************************************************************************/
/* Add Default Setting */
/***********************************************************************************/
--- 即出 setting (已有) [mSettleInstantSet - INST_CARD, I, Instant Card ??']
	SELECT * FROM dbo.mSettleInstantSet
	WHERE wType like 'CommRateCamb%'

	/*
		市場部線: JJ?
		市場部即出咭: ??
	*/

-----------------------------------------------------------
--- 轉碼類 [mChip Copy from Source util.spzCreateCompany]
	/*
		A數出碼類: 
		港/人A賭港幣(港幣/港/人A)，港/人A賭人民幣(人民幣/港/人A)，
		披索A碼賭披索(披索/披索A碼)，台幣A碼賭台幣(台幣/台幣A碼)
		B數出碼類: 
		港/人B賭港幣(港幣/港/人B)，港/人B賭人民幣(人民幣/港/人B)，
		披索B碼賭披索(披索/披索B碼，台幣B碼賭台幣(台幣/台幣B碼)
	*/

	SELECT * 
		FROM mSysTable s 
		WHERE wItemCode='MANILA_COMP' 
	/*
		update s SET wValue = '33,34,36,37,38,39,41,30,43'
			FROM mSysTable s 
			WHERE wItemCode='MANILA_COMP' 
	*/

	SELECT * 
		FROM mSysTable s 
		WHERE wItemCode='MANILA_LOCGRP' 

-----------------------------------------------------------
--- 柜數表 [coding already have, no need update]
	/*
		Relate class CounterBalChipCodeTypeOptLst
	*/

-----------------------------------------------------------
--- 綜合SP, function (Need Update)
	/*  (Run)
		sync sp:
			[spa].[SetBPlaySettle]
			[spa].[SetTransferCentre]
		sync function:
			--fnGetCompRollMode
	*/
	
-----------------------------------------------------------
--- Marker 天期Setting (User可以set)
	/*
		代理25天/股東30天
	*/
	SELECT * FROM mCreditDaySet WHERE wLocation='cambodia'
	/*
		INSERT INTO dbo.mCreditDaySet
				( wLocation, wAgentType, wCurrCode, wRollSource, wCreditDay, wIsDefault )
			SELECT 
				 wLocation, wAgentType, wCurrCode, wRollSource, 30 as wCreditDay, wIsDefault 
			FROM dbo.mCreditDaySet
			WHERE wLocation='manila' AND wIsDefault='Y'

			--SELECT 
			--	 wLocation, wAgentType, 'TWD' AS wCurrCode, wRollSource, wCreditDay, wIsDefault 
			--FROM dbo.mCreditDaySet
			--WHERE wLocation='manila' AND wCurrCode='PHP' 
		-----------
		SELECT * FROM dbo.eIouPenaltySet Where wCompNo=52
	*/

-----------------------------------------------------------
--- 電投 (不用)

-----------------------------------------------------------
--- A數佣金設定 (不用)

-----------------------------------------------------------
--- B數佣金設定 (User可以set)

-----------------------------------------------------------
--- 即出佣金設定 (不用)

-----------------------------------------------------------
-- 佣金defalt設定 (TWD)
	SELECT * FROM dbo.mChip ORDER BY wCompNo, wChipCode
	SELECT s.wCurrCode, s.wChipCode, s.wPlayType, s.wRollTypeCode, s.* 
		FROM eSettleItemSet s 
		WHERE s.wCompNo = 52 AND s.wType = 'D' AND s.wExpireYearMth = ''
		ORDER BY s.wCurrCode, s.wChipCode;


	SELECT s.wCurrCode, s.wChipCode, s.wPlayType, s.wRollTypeCode, s.* 
		FROM eSettleItemSet s 
		WHERE s.wCompNo = 51 AND s.wType = 'D' AND s.wExpireYearMth = '' 
		ORDER BY s.wCurrCode, s.wChipCode, s.wPlayType, s.wRollTypeCode

	/* Add TWDA Chip Default Setting

		--DECLARE @sSourceCompNo INT = 51
		--DECLARE @sCreateCompNo INT = 52
		--Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		--Select @sRecCount = count(*)+1 From eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo=@sSourceCompNo And isnull(wCurrCode,'')='PHP' And isnull(wChipCode,'')='PHP'
		--EXEC spa.GetRowID_Mut @sCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
		--SET @sStartRID = @sRID - (@sRecCount)

		---- SELECT isnull((Select wFxRate from dbo.fnGetCurrList('TWD', 'HKD', '201712', '', '')),1)
		---- 0.240000

		--Insert into dbo.eSettleItemSet 
		--		(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
		--			wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
		--			wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
		--			wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
		--			wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
		--			wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
		--			wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
		--			wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
  -- 					wAgentLevel08, wAgentLevel09, wAgentLevel10,
		--			wCurrCode, wFxRate, wSettleCurrCode, wPlayType)
		--	Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), (@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID))), 
		--			@sCreateCompNo, convert(varchar(10), @sCreateCompNo)+substring(wPeriodCodeIn,3,10), 'TWDA', wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
		--			wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
		--			wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
		--			wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
		--			wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
		--			wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
		--			wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
		--			wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
		--			wAgentLevel08, wAgentLevel09, wAgentLevel10,
		--			'TWD',  0.240000, 'HKD', wPlayType
		--		From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@sSourceCompNo And isnull(wCurrCode,'')='PHP' And isnull(wChipCode,'')='PHPA'
	*/

-----------------------------------------------------------
-- Set rolling RollCombo Drop Down
	SELECT * 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'ALLSELECT_ROLLMODE_COMP'
		
		/*	
			update mst SET mst.wValue = '33,34,36,37,38,39,30,51,41,43,52'
				FROM dbo.mSysTable mst
				WHERE mst.wItemCode = 'ALLSELECT_ROLLMODE_COMP'
		*/

-----------------------------------------------------------
--- SunPeople send group setting
	/*		
		場面/大額
		sunpeople group id (Live): =bw5J5 / =bw5J0
		sunpeople group id (UAT): =bw5J6	
	*/
	/*  (Run)
		-- UAT
		select * from eUsrSMSTel where wtel In ('=bw5J6')
			-- exec [util].[CreateCompSMSGroupSet] 52, '=bw5J6', '=bw5J6'

		-- Live
		select * from eUsrSMSTel where wtel In ('=bw5J5', '=bw5J0')
			-- exec [util].[CreateCompSMSGroupSet] 52, '=bw5J5', '=bw5J0'
	*/

-----------------------------------------------------------
--- CISCO Setting (CTD)
	/*
		電話setting: 用Yealink, 跟越南的domain
		- Domain: Voipsrv-ossa.suncity-group.com 
		- Prefix: 0855
	*/
	SELECT *
	FROM dbo.mSysTable
	WHERE
		wItemCode In ('IS_USE_IVR_QUEUE', 'CISCO_CLICK_TO_CALL_URL', 'ALLOW_CISCO_IVR')
		and (wcompno=52 or wLocationGrp='camb01')
	ORDER BY wItemCode DESC, wCompNo
	/*
		INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
			SELECT 'CISCO_CLICK_TO_CALL_URL', N'CISCO click to dial URL', N'http://Voipsrv-ossa.suncity-group.com:8888', 'SYS', 0, 0, 'camb01' union all
			SELECT 'CISCO_CLICK_TO_CALL_URL', N'CISCO click to dial URL', N'http://Voipsrv-ossa.suncity-group.com:8888', 'SYS', 52, 1, '[PREFIX]855' union all
			SELECT 'ALLOW_CISCO_IVR', N'Whether or not enable Cisco IVR function ', N'Y', 'SYS', 52, 0, ''
	*/

/***********************************************************************************/
/*  Check Result */
/***********************************************************************************/
/*
	IF (@pCreateLineGrp ='') BEGIN
		/***** Master (need Config) ****************************************************/
		/***** mSeqNo ****/
			Select * from mSeqNo Where wCompNo In (51,52) order by wCompNo,wTableCode
			Select * from mSeqNo Where wCompNo In (52) and wTableCode='IOUREFNO' order by wCompNo,wTableCode			
	
		/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
			Select * from mCompany Where wCompNo In (51,52) order by wSortSeq
			Select * from mCompany order by wSortSeq	

		/***** mCage ****/		
			Select * from mCage Where wCompNo In (51,52)	
			
		/***** mCompanyLineGrp ****/
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' order by wLineGrp, wCompNo
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' order by wLineGrp, wCompNo
			--- Update SettleSetCopyTo	
			/* SunCity */
				Select * from mCompanyLineGrp --Where wExpireYearMth='' And wLineGrp='' And wCompNo=50
						Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%51%')								
			/* 外線 */
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' And (wSettlesetCopyto like'%51%')			

		/***** mBank ****/
			Select * from mBank Where wCompNo In (51,52) order by RowID		

		/***** mChip ****/
			Select * from mChip Where wCompNo In (51,52) order by RowID

		/***** mChipCurrencyPeriod ****/
			Select * from mChipCurrencyPeriod order by RowID
		/***** mCurrency (all company share one config) ****/
			-- Select * from mCurrency Where wCurrCode='HKD' And wCompNo In (10,52) order by RowID
		/***** mCurrencyPeriod (all company share one config) ****/
			-- Select * from mCurrencyPeriod Where wCurrCode='HKD' And wCompNo In (10,52) order by RowID

		/***** mSeqNoRollTran ****/
			Select * from mSeqNoRollTran Where wCompNo In (51,52) 

		/***** mSettlePeriod ****/
			Select * from mSettlePeriod Where wCompNo In (51,52) Order by wCompNo, wYear, wMonth

		/***** mRollType ****/
			Select * from mRollType Where wCompNo In (51,52) Order by wCompNo, RowID

		/***** mAgent (add company 過數卡) ****/
			Select * from mAgent Where wType In ('STOREC') And wCompNo In (51,52) order by wCompNo	

		/***** mSysTable ****/
			Select * from mSysTable Where wCompNo In (51,52)

		/***** mTable ****/
			Select * from mTable Where wCompNo In (51,52)

		/***** mRole ****/
			Select * from mRole Where wLineGrp ='' Order by wCompNo, rowid

		/***** mRoleProg ****/
			Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp='' And r.wRoleCd='Administrator' Order by rg.wCompNo

		/***** mUsr ****/
			Select * from mUsr Where wLineGrp =''

		/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/
			Select * from mExpense Where wCompNo In (51,52) and wType In ('TARGET','TYPE') Order by wLevel, wCompNo, RowID
			---
			select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wExpParentCode In
				(select wExpCode from mExpense Where wCompNo=51 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=52 and wType In ('EXPITEM') And wExpParentCode In
					(select wExpCode from mExpense Where wCompNo=52 and wType In ('TARGET','TYPE')) order by wLevel, wtype	
			---
			select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=51 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=52 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=52 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			---
			select * from mExpense Where wCompNo=51 and wType In ('EXP')
			---
			Select MAX(rowid) from mExpense Where wCompNo=52
			select * from mSeqNo Where wCompNo =52 And wTableCode ='mExpense'

			/*
				Select * From mExpense Where wCompNo=52 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
				Select * From mExpense Where wCompNo=52 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
				Select * from mExpense Where wCompNo=52 and wType In ('EXPITEM') And wExpParentCode='1000000010'
				Select * from mExpense Where wCompNo=52 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
				Select * from mExpense Where wCompNo In (52) and wType In ('EXP') And wExpTypeCode='HOTEL' And wExpTargetCode='1000000010' And wExpCode='1000001436' And wExpSubCode1='1000008007' Order by wCompNo, wType
			*/

		/***** Transaction ****************************************************/
		/***** eCompShift (系統日期) ****/
			Select top 1 * From eCompShift Where wCompNo In (51) order by wDate desc
			Select top 1 * From eCompShift Where wCompNo In (52) order by wDate desc

		/***** ePlaceShift (開場日期) ****/
			Select top 1 * From ePlaceShift Where wCompNo In (51) order by wDate desc
			Select top 1 * From ePlaceShift Where wCompNo In (52) order by wDate desc		

		/***** eSettleItemSet ****/
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (51)
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (52)
			---
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (51) order by wLineGrp, wCompno
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (52) order by wLineGrp, wCompno
			---
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (51)
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (52)

		/***** eUsrSMSTel ****/
			SELECT * FROM mUsrSMSGroup WHERE wcompno =52
			SELECT * FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%52'
			SELECT * FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%52'

		--------------------------------------------------------------------------------------------------
		-- Delete if have problem
		Select * from mSeqNo Where wCompNo In (52) 
		Select * from mCompany Where wCompNo In (52) order by wSortSeq
		Select * from mCage Where wCompNo In (52)	
		Select * from mCompanyLineGrp Where wcompno in (52)
		Select * from mBank Where wCompNo In (52) order by RowID		
		Select * from mChip Where wCompNo In (52) order by RowID
		Select * from mSeqNoRollTran Where wCompNo In (52) 
		Select * from mSettlePeriod Where wCompNo In (52) Order by wCompNo, wYear, wMonth
		Select * from mRollType Where wCompNo In (52) Order by wCompNo, RowID
		Select * from mAgent Where wType In ('STOREC') And wCompNo In (52) order by wCompNo	
		Select * from mSysTable Where wCompNo In (52)
		Select * from mTable Where wCompNo In (52)
		Select * from mExpense Where wCompNo In (52)
		Select * From eCompShift Where wCompNo In (52) order by wDate desc		
		Select * From ePlaceShift Where wCompNo In (52) order by wDate desc		
		Select * from eSettleItemSet Where wType='D' And wCompNo In (52)
		Select * from eSettleItemSet Where wType='I' And wCompNo In (52)
		SELECT * FROM mUsrSMSGroup WHERE wcompno =52
		SELECT * FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%_52'
		SELECT * FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%_52'
		/*
			Declare @sCompNo int = 52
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
			Delete FROM mUsrSMSGroup WHERE wcompno In (@sCompNo)
			Delete FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%_'+CAST(52 AS VARCHAR(10))
			Delete FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%_'+CAST(52 AS VARCHAR(10))
		*/
	END
*/		