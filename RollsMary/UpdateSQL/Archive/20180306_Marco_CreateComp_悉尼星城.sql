-- select c.wLocationGrp, * from mCompany c where wlocationGrp='aust01' order by c.wlocationgrp, wSortSeq
-- select * from mCompanyLineGrp c Where wExpireYearMth=''

/***********************************************************************************/
/* Create Company */
/***********************************************************************************/
/*
	悉尼星城太陽城, 
	CompNo: 53
	LocationGrp: aust01
	Prefix: C
	LocationCode: A
	-----
	>> ??		
	wLineGrpCompEName
*/
--- Create 悉尼星城
Declare @sRtnCode int, @sErrMessage nvarchar(2000)
declare @sInfoXML as nvarchar(max);
Set @sInfoXML = (Select 
					----- IOU Prefix 
						'C' as wIOUPrefix_mSeqNo 
					----- mCompany Setting
						,N'悉尼星城' as wCName_mCompany 
						,N'Star City' as wEName_mCompany
						,N'星城' as wShortName_mCompany
						,410 as wSortSeq_mCompany
						,null as wRollingSeq_mCompany
						,'AUD' as wCurrCode_mCompany
						,N'australia' as wLocation_mCompany
						,'A' as wLocationCode_mCompany
						,'aust01' as wLocationGrp_mCompany
						,'AUS Eastern Standard Time' as wTimeZoneID_mCompany
						,'' as wSMSStaff_mCompany
						,'' as wSMSStaffCage_mCompany
						,79 as wRoomId_mCompany 
						,'' as wTel_mCompany
						,null as wEmail_mCompany
						,'AUD,HKD,CNY' as wCurrCodeAvailable_mCompany
						,null as wEmailMemberDept_mCompany
						,'Sydney' AS wCity_mCompany
					----- mLookup.wType = 'country'
						,N'澳洲' as wCountryTitle_mLookup
					----- LineGrp Setting
						,N'悉尼星城太陽城' as wLineGrpCompCName_mCompanyLineGrp
						,N'Star City Suncity' as wLineGrpCompEName_mCompanyLineGrp
						,null as wSettleSetCopyToRefCompNo_mCompanyLineGrp								
					----- 過數卡
						,N'悉1' as wStoreCardCode_mAgent
						,N'悉尼星城太陽城過數咭' as wStoreCardCName_mAgent
					----- PlaceShift Setting
						,'2018/03/06' as wStartDate_ePlaceShift
					----- SettleItemSet Setting
						,'NULL' as wPlayType_eSettleItemSet				--- 'NULL|LIVE|TEL'
						,'N' as wIsCreateTypeI_eSettleItemSet
					----- OtherLineGrp Setting
					----- eUsrSMSTel Setting
						/*UAT*/
						,'=bw5J2' as wSunPeopleID_eUsrSMSTel
						,'=bw5J2' as wSunPeopleID_Potential_eUsrSMSTel														
						/*Live*
						,'=bw5J1' as wSunPeopleID_eUsrSMSTel
						,'=bw5Jy' as wSunPeopleID_Potential_eUsrSMSTel						
						*/ 
					FOR XML RAW)
-----------------------------------
DECLARE	@return_value int,
		@pRtnCode int,
		@pErrMessage nvarchar(2000)

EXEC	@return_value = [util].[spzCreateCompany]
		@pSourceCompNo = 31,
		@pCreateCompNo = 53,
		@pSourceLineGrp = N'',
		@pCreateLineGrp = N'',
		@pEffectYearMth = N'201803',
		@pInfoXML = @sInfoXML,
		@pRtnCode = @pRtnCode OUTPUT,
		@pErrMessage = @pErrMessage OUTPUT

SELECT	@pRtnCode as N'@pRtnCode',
		@pErrMessage as N'@pErrMessage'

SELECT	'Return Value' = @return_value
GO

/***********************************************************************************/
/* Add Default Setting */
/***********************************************************************************/
-----------------------------------------------------------
--- Company Period
	select * from mSettlePeriod where wCompNo=53 order by wYear desc, wMonth desc
	--exec spq.GetCompPeriod 53, 53, '5300000001', '2018/03/06', 'Y', 'Y'	

---------------------------------------	
---	佣金設定 (default)
	Select s.wChipCode, s.wCurrCode, s.wPlayType, * 
		from eSettleItemSet s
		Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (53)
			and wPlayType=''
		Order by s.wChipCode, s.wCurrCode, s.wPlaytype
	----
	/* no need at compno 53
		DECLARE @pCreateCompNo INT = 53
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 
			from eSettleItemSet s
			Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (53) and wPlayType='LIVE' AND wCurrCode='HKD'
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
					@pCreateCompNo, '53_201802_001', 'USDA' wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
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
				Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (53) and wPlayType='LIVE' AND wCurrCode='HKD'
	*/

-----------------------------------------------------------
--- 即出 setting (已有) [mSettleInstantSet - INST_CARD, I, Instant Card ??']
	SELECT * FROM dbo.mSettleInstantSet
	WHERE wType like 'CommRate%' AND wCompNo IN (31, 53)

	/*
		市場部線: JJ?
		市場部即出咭: ??
	*/

-----------------------------------------------------------
--- 轉碼類 [mChip Copy from Source util.spzCreateCompany]
	/*
		A數出碼類: 
		港幣A碼賭人民幣/ 港幣A碼賭港幣/ 港幣A碼賭澳幣

		B數出碼類: 
		港幣B碼賭人民幣/ 港幣B碼賭澳幣/ 港幣B碼賭港幣
	*/

	SELECT * 
	FROM dbo.mRollCombo
	WHERE wLocationGrp = 'aust01' OR wCompNoAvailable LIKE '%31%' OR wCompNoAvailable LIKE '%53%'

	/*
	SELECT wLocationGrp, wPlayType, wChipCode, wCurrCode, wShowType, wCounterChipCode, wIOUCurrCode, wRollComboCName, wRollComboEName,
	        wRollCombo, wCompNoAvailable 
		-- UPDATE r SET r.wCompNoAvailable = '31'
		FROM dbo.mRollCombo r
		WHERE wLocationGrp = 'aust01' AND wChipCode = 'AUD' AND wCurrCode = 'AUD'

	----
	INSERT INTO dbo.mRollCombo ( wLocationGrp, wPlayType, wChipCode, wCurrCode, wShowType, wCounterChipCode, wIOUCurrCode, wRollComboCName, wRollComboEName,
	                             wRollCombo, wCompNoAvailable )
	SELECT wLocationGrp, wPlayType, wChipCode, 'AUD' AS wCurrCode, wShowType, 'HKD' AS wCounterChipCode, 'AUD' AS wIOUCurrCode, N'港幣碼賭澳洲幣' AS wRollComboCName, N'HKD Chip Play AUD' AS wRollComboEName,
	        'HKD|AUD' AS wRollCombo, '53' AS wCompNoAvailable 
		FROM dbo.mRollCombo r
		WHERE wLocationGrp = 'aust01' AND wChipCode = 'HKD' AND wCurrCode = 'HKD'	
	*/
	
	SELECT *
	FROM dbo.mChip 
	WHERE wCompNo IN (31, 53)

	/*
	SELECT *
	--DELETE c 
	FROM dbo.mChip c
	WHERE c.wCompNo=53 AND c.wChipCode='AUD'

	----
	SELECT *
	--UPDATE c SET wCurrCodeRelate = 'HKD,CNY,AUD'
	FROM dbo.mChip c
	WHERE c.wCompNo=53 AND c.wChipCode='HKD'
	*/

	SELECT *
	FROM dbo.mChipCurrencyPeriod
	WHERE wChipCode = 'HKD' AND wToCurrCode='AUD'

	/*
	DECLARE @sRecCount INT, @sRID BIGINT, @sStartRID BIGINT
	EXEC spa.GetRowID_Mut 10, 'mChipCurrencyPeriod', 1, @pReturnRID = @sRID output;
	SET @sStartRID = @sRID - (1)
	INSERT INTO dbo.mChipCurrencyPeriod ( RowID, wCompNo, wCageCodeIn, wChipCode, wPeriodCodeIn, wFxRate, wToCurrCode, wYearMth, wUpdBy, wUpdDt )
	    SELECT @sStartRID, 10, '1000000001', 'HKD', '', 1, 'AUD', '', 0, GETDATE()
	*/

	-----
	/* 	no need at compno 53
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
	*/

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
	SELECT * FROM mCreditDaySet WHERE wLocation='australia'
	
	/* 	no need at compno 53
		INSERT INTO dbo.mCreditDaySet
				( wLocation, wAgentType, wCurrCode, wRollSource, wCreditDay, wIsDefault )
			SELECT 
				 wLocation, wAgentType, wCurrCode, wRollSource, 30 as wCreditDay, wIsDefault 
			FROM dbo.mCreditDaySet
			WHERE wLocation='manila' AND wIsDefault='Y'

		-----------
		SELECT * FROM dbo.eIouPenaltySet Where wCompNo=53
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
		WHERE s.wCompNo = 53 AND s.wType = 'D' AND s.wExpireYearMth = '' AND s.wLineGrp=''
		ORDER BY s.wCurrCode, s.wChipCode;


	SELECT s.wCurrCode, s.wChipCode, s.wPlayType, s.wRollTypeCode, s.* 
		FROM eSettleItemSet s 
		WHERE s.wCompNo = 31 AND s.wType = 'D' AND s.wExpireYearMth = '' AND s.wLineGrp=''
		ORDER BY s.wCurrCode, s.wChipCode, s.wPlayType, s.wRollTypeCode

	/* Add TWDA Chip Default Setting, 	no need at compno 53

		--DECLARE @sSourceCompNo INT = 31
		--DECLARE @sCreateCompNo INT = 53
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
		
		/*	no need at compno 53
			update mst SET mst.wValue = '33,34,36,37,38,39,30,51,41,43,52'
				FROM dbo.mSysTable mst
				WHERE mst.wItemCode = 'ALLSELECT_ROLLMODE_COMP'
		*/

	
-----------------------------------------------------------
--- SunPeople send group setting
	/*		
		場面/大額
		sunpeople group id (Live): =bw5J1 / =bw5Jy
		sunpeople group id (UAT): =bw5J2
	*/
	/*  (Run)
		-- UAT
		select * from eUsrSMSTel where wtel In ('=bw5J2')
			-- exec [util].[CreateCompSMSGroupSet] 53, '=bw5J2', '=bw5J2'

		-- Live
		select * from eUsrSMSTel where wtel In ('=bw5J1', '=bw5Jy')
			-- exec [util].[CreateCompSMSGroupSet] 53, '=bw5J1', '=bw5Jy'
	*/

-----------------------------------------------------------
--- CISCO Setting (CTD)
	/*
		電話setting: 用Yealink, 跟越南的domain
		- Domain: Voipsrv-osea.suncity-group.com
		- Prefix: 0061
	*/
	SELECT *
	FROM dbo.mSysTable
	WHERE
		wItemCode In ('IS_USE_IVR_QUEUE', 'CISCO_CLICK_TO_CALL_URL', 'ALLOW_CISCO_IVR')
		and (wcompno=53 or wLocationGrp='aust01')
	ORDER BY wItemCode DESC, wCompNo
	/*
		INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
			SELECT 'CISCO_CLICK_TO_CALL_URL', N'CISCO click to dial URL', N'http://Voipsrv-osea.suncity-group.com:8888', 'SYS', 53, 1, '[PREFIX]61' 
			
		/*
		INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )			
			SELECT 'ALLOW_CISCO_IVR', N'Whether or not enable Cisco IVR function ', N'Y', 'SYS', 53, 0, ''
		*/
		
		select *
		-- update s set wValue='T'
		from msysTable s
		where wItemCode='IS_USE_IVR_QUEUE' and wcompno=53

		select *
		-- update s set wValue='Y'
		from msysTable s
		where wItemCode='ALLOW_CISCO_IVR' and wcompno=53
	*/

/***********************************************************************************/
/*  Check Result */
/***********************************************************************************/
/*
	IF (@pCreateLineGrp ='') BEGIN
		/***** Master (need Config) ****************************************************/
		/***** mSeqNo ****/
			Select * from mSeqNo Where wCompNo In (31,53) order by wCompNo,wTableCode
			Select * from mSeqNo Where wCompNo In (53) and wTableCode='IOUREFNO' order by wCompNo,wTableCode			
	
		/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
			Select * from mCompany Where wCompNo In (31,53) order by wSortSeq
			Select * from mCompany order by wSortSeq	

		/***** mCage ****/		
			Select * from mCage Where wCompNo In (31,53)	
			
		/***** mCompanyLineGrp ****/
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' order by wLineGrp, wCompNo
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' order by wLineGrp, wCompNo
			--- Update SettleSetCopyTo	
			/* SunCity */
				Select * from mCompanyLineGrp --Where wExpireYearMth='' And wLineGrp='' And wCompNo=50
						Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%31%')								
			/* 外線 */
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' And (wSettlesetCopyto like'%31%')			

		/***** mBank ****/
			Select * from mBank Where wCompNo In (31,53) order by RowID		

		/***** mChip ****/
			Select * from mChip Where wCompNo In (31,53) order by RowID

		/***** mChipCurrencyPeriod ****/
			Select * from mChipCurrencyPeriod order by RowID
		/***** mCurrency (all company share one config) ****/
			-- Select * from mCurrency Where wCurrCode='HKD' And wCompNo In (10,53) order by RowID
		/***** mCurrencyPeriod (all company share one config) ****/
			-- Select * from mCurrencyPeriod Where wCurrCode='HKD' And wCompNo In (10,53) order by RowID

		/***** mSeqNoRollTran ****/
			Select * from mSeqNoRollTran Where wCompNo In (31,53) 

		/***** mSettlePeriod ****/
			Select * from mSettlePeriod Where wCompNo In (31,53) Order by wCompNo, wYear, wMonth

		/***** mRollType ****/
			Select * from mRollType Where wCompNo In (31,53) Order by wCompNo, RowID

		/***** mAgent (add company 過數卡) ****/
			Select * from mAgent Where wType In ('STOREC') And wCompNo In (31,53) order by wCompNo	
			
		/***** mSysTable ****/
			Select * from mSysTable Where wCompNo In (31,53)

		/***** mTable ****/
			Select * from mTable Where wCompNo In (31,53)

		/***** mRole ****/
			Select * from mRole Where wLineGrp ='' Order by wCompNo, rowid

		/***** mRoleProg ****/
			Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp='' And r.wRoleCd='Administrator' Order by rg.wCompNo

		/***** mUsr ****/
			Select * from mUsr Where wLineGrp =''

		/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/
			Select * from mExpense Where wCompNo In (31,53) and wType In ('TARGET','TYPE') Order by wLevel, wCompNo, RowID
			---
			select * from mExpense Where wCompNo=31 and wType In ('EXPITEM') And wExpParentCode In
				(select wExpCode from mExpense Where wCompNo=31 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=53 and wType In ('EXPITEM') And wExpParentCode In
					(select wExpCode from mExpense Where wCompNo=53 and wType In ('TARGET','TYPE')) order by wLevel, wtype	
			---
			select * from mExpense Where wCompNo=31 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=31 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=53 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=53 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			---
			select * from mExpense Where wCompNo=31 and wType In ('EXP')
			---
			Select MAX(rowid) from mExpense Where wCompNo=53
			select * from mSeqNo Where wCompNo =53 And wTableCode ='mExpense'

			/*
				Select * From mExpense Where wCompNo=53 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
				Select * From mExpense Where wCompNo=53 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
				Select * from mExpense Where wCompNo=53 and wType In ('EXPITEM') And wExpParentCode='1000000010'
				Select * from mExpense Where wCompNo=53 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
				Select * from mExpense Where wCompNo In (53) and wType In ('EXP') And wExpTypeCode='HOTEL' And wExpTargetCode='1000000010' And wExpCode='1000001436' And wExpSubCode1='1000008007' Order by wCompNo, wType
			*/

		/***** Transaction ****************************************************/
		/***** eCompShift (系統日期) ****/
			Select top 1 * From eCompShift Where wCompNo In (31) order by wDate desc
			Select top 1 * From eCompShift Where wCompNo In (53) order by wDate desc

		/***** ePlaceShift (開場日期) ****/
			Select top 1 * From ePlaceShift Where wCompNo In (31) order by wDate desc
			Select top 1 * From ePlaceShift Where wCompNo In (53) order by wDate desc		

		/***** eSettleItemSet ****/
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (31)
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (53)
			---
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (31) order by wLineGrp, wCompno
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (53) order by wLineGrp, wCompno
			---
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (31)
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (53)

		/***** eUsrSMSTel ****/
			SELECT * FROM mUsrSMSGroup WHERE wcompno =53
			SELECT * FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%53'
			SELECT * FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%53'

		--------------------------------------------------------------------------------------------------
		-- Delete if have problem
		Select * from mSeqNo Where wCompNo In (53) 
		Select * from mCompany Where wCompNo In (53) order by wSortSeq
		Select * from mCage Where wCompNo In (53)	
		Select * from mCompanyLineGrp Where wcompno in (53)
		Select * from mBank Where wCompNo In (53) order by RowID		
		Select * from mChip Where wCompNo In (53) order by RowID
		Select * from mSeqNoRollTran Where wCompNo In (53) 
		Select * from mSettlePeriod Where wCompNo In (53) Order by wCompNo, wYear, wMonth
		Select * from mRollType Where wCompNo In (53) Order by wCompNo, RowID
		Select * from mAgent Where wType In ('STOREC') And wCompNo In (53) order by wCompNo	
		Select * from mSysTable Where wCompNo In (53)
		Select * from mTable Where wCompNo In (53)
		Select * from mExpense Where wCompNo In (53)
		Select * From eCompShift Where wCompNo In (53) order by wDate desc		
		Select * From ePlaceShift Where wCompNo In (53) order by wDate desc		
		Select * from eSettleItemSet Where wType='D' And wCompNo In (53)
		Select * from eSettleItemSet Where wType='I' And wCompNo In (53)
		SELECT * FROM mUsrSMSGroup WHERE wcompno =53
		SELECT * FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%_53'
		SELECT * FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%_53'
		/*
			Declare @sCompNo int = 53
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
			Delete FROM eUsrSMSGroupSet WHERE wSMSGrp LIKE '%_'+CAST(53 AS VARCHAR(10))
			Delete FROM eUsrSMSTel WHERE wType='MANAGE' AND wSMSGrp LIKE '%_'+CAST(53 AS VARCHAR(10))
		*/
	END
*/		