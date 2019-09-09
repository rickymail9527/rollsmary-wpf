SELECT * FROM dbo.mCompany WHERE wcname LIKE N'%晨麗%'
--SELECT * FROM dbo.mCompany order by wcompno

-----------------------------------------------------------
--- Create 晨麗3
	/* (Run)
		-- SMS room id: 69
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		declare @sInfoXML as nvarchar(max);
		Set @sInfoXML = (Select 
							----- IOU Prefix 
								'G' as wIOUPrefix_mSeqNo 
							----- mCompany Setting
								,N'晨麗3' as wCName_mCompany 
								,N'Solaire3' as wEName_mCompany
								,N'晨麗3' as wShortName_mCompany
								,216 as wSortSeq_mCompany
								,null as wRollingSeq_mCompany
								,'PHP' as wCurrCode_mCompany
								,N'manila' as wLocation_mCompany
								,'E' as wLocationCode_mCompany
								,'philip02' as wLocationGrp_mCompany
								,'China Standard Time' as wTimeZoneID_mCompany
								,'' as wSMSStaff_mCompany
								,'' as wSMSStaffCage_mCompany
								,69 as wRoomId_mCompany 
								,'' as wTel_mCompany
								,null as wEmail_mCompany
								,'PHP,HKD,CNY' as wCurrCodeAvailable_mCompany
								,null as wEmailMemberDept_mCompany
							----- mLookup.wType = 'country'
								,N'馬尼拉' as wCountryTitle_mLookup
							----- LineGrp Setting
								,N'馬尼拉晨麗3太陽城 ' as wLineGrpCompCName_mCompanyLineGrp
								,N'Manila Solaire 3 Suncity' as wLineGrpCompEName_mCompanyLineGrp
								--,'Y' as wHaveCounter_mCompanyLineGrp
								,null as wSettleSetCopyToRefCompNo_mCompanyLineGrp								
							----- 過數卡
								,N'晨3' as wStoreCardCode_mAgent
								,N'晨麗3太陽城過數咭' as wStoreCardCName_mAgent
							----- PlaceShift Setting
								,'2016/12/30' as wStartDate_ePlaceShift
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
				@pSourceCompNo = 34,
				@pCreateCompNo = 39,
				@pSourceLineGrp = N'',
				@pCreateLineGrp = N'',
				@pEffectYearMth = N'201701',
				@pInfoXML = @sInfoXML,
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value
		GO	

		---------------------------------------
		Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%34%')	
			update c Set wSettleSetCopyTo='34,36,37,38,39' from mCompanyLineGrp c Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%34%')	
		Select * from mCompany Order by wSortSeq
			update c set wSortSeq=92 from mCompany c Where wCompNo=29
			update c set wSortSeq=94 from mCompany c Where wCompNo=24
			update c set wSortSeq=130 from mCompany c Where wCompNo=61
			update c set wSortSeq=132 from mCompany c Where wCompNo=18
			update c set wSortSeq=160 from mCompany c Where wCompNo=26
			update c set wSortSeq=162 from mCompany c Where wCompNo=25
			update c set wSortSeq=213 from mCompany c Where wCompNo=39
			update c set wSortSeq=214 from mCompany c Where wCompNo=36
			update c set wSortSeq=215 from mCompany c Where wCompNo=37
			update c set wSortSeq=216 from mCompany c Where wCompNo=38
		select * from mSettlePeriod where wCompNo=39 order by wYear desc, wMonth desc
			exec spqGetCompPeriod 39, 39, '2016/12/30', 'Y', 'Y'	
		Select * from mSysTable Where wItemCode='ALLSELECT_ROLLMODE_COMP' -- if rolling need to select chip, currenct, playtype
			Update s set wValue=N'33,34,36,37,38,39,30,51' from mSysTable s Where wItemCode='ALLSELECT_ROLLMODE_COMP'
	*/
	/* Testing
		/***** Master (need Config) ****************************************************/
		/***** mSeqNo ****/
			Select * from mSeqNo Where wCompNo In (34,39) order by wCompNo,wTableCode
			Select * from mSeqNo Where wCompNo In (39) and wTableCode='IOUREFNO' order by wCompNo,wTableCode			
	
		/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
			Select * from mCompany Where wCompNo In (34,39) order by wSortSeq
			Select * from mCompany order by wSortSeq	

		/***** mCage ****/		
			Select * from mCage Where wCompNo In (34,39)	
			
		/***** mCompanyLineGrp ****/
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' order by wLineGrp, wCompNo
			Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' order by wLineGrp, wCompNo
			--- Update SettleSetCopyTo	
			/* SunCity */
				Select * from mCompanyLineGrp --Where wExpireYearMth='' And wLineGrp='' And wCompNo=50
						Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%34%')								
			/* 外線 */
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' And (wSettlesetCopyto like'%34%')			

		/***** mBank ****/
			Select * from mBank Where wCompNo In (34,39) order by RowID		

		/***** mChip ****/
			Select * from mChip Where wCompNo In (34,39) order by RowID

		/***** mChipCurrencyPeriod ****/
			Select * from mChipCurrencyPeriod order by RowID
		/***** mCurrency (all company share one config) ****/
			-- Select * from mCurrency Where wCurrCode='HKD' And wCompNo In (10,39) order by RowID
		/***** mCurrencyPeriod (all company share one config) ****/
			-- Select * from mCurrencyPeriod Where wCurrCode='HKD' And wCompNo In (10,39) order by RowID

		/***** mSeqNoRollTran ****/
			Select * from mSeqNoRollTran Where wCompNo In (34,39) 

		/***** mSettlePeriod ****/
			Select * from mSettlePeriod Where wCompNo In (34,39) Order by wCompNo, wYear, wMonth

		/***** mRollType ****/
			Select * from mRollType Where wCompNo In (34,39) Order by wCompNo, RowID

		/***** mAgent (add company 過數卡) ****/
			Select * from mAgent Where wType In ('STOREC') And wCompNo In (34,39) order by wCompNo	

		/***** mSysTable ****/
			Select * from mSysTable Where wCompNo In (34,39)

		/***** mTable ****/
			Select * from mTable Where wCompNo In (34,39)

		/***** mRole ****/
			Select * from mRole Where wLineGrp ='' Order by wCompNo, rowid

		/***** mRoleProg ****/
			Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
				Where r.wLineGrp='' And r.wRoleCd='Administrator' Order by rg.wCompNo

		/***** mUsr ****/
			Select * from mUsr Where wLineGrp =''

		/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/
			Select * from mExpense Where wCompNo In (34,39) and wType In ('TARGET','TYPE') Order by wLevel, wCompNo, RowID
			---
			select * from mExpense Where wCompNo=34 and wType In ('EXPITEM') And wExpParentCode In
				(select wExpCode from mExpense Where wCompNo=34 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=39 and wType In ('EXPITEM') And wExpParentCode In
					(select wExpCode from mExpense Where wCompNo=39 and wType In ('TARGET','TYPE')) order by wLevel, wtype	
			---
			select * from mExpense Where wCompNo=34 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=34 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			select * from mExpense Where wCompNo=39 and wType In ('EXPITEM') And wExpParentCode Not In
				(select wExpCode from mExpense Where wCompNo=39 and wType In ('TARGET','TYPE')) order by wLevel, wtype
			---
			select * from mExpense Where wCompNo=34 and wType In ('EXP')
			---
			Select MAX(rowid) from mExpense Where wCompNo=39
			select * from mSeqNo Where wCompNo =39 And wTableCode ='mExpense'

			/*
				Select * From mExpense Where wCompNo=39 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
				Select * From mExpense Where wCompNo=39 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
				Select * from mExpense Where wCompNo=39 and wType In ('EXPITEM') And wExpParentCode='1000000010'
				Select * from mExpense Where wCompNo=39 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
				Select * from mExpense Where wCompNo In (39) and wType In ('EXP') And wExpTypeCode='HOTEL' And wExpTargetCode='1000000010' And wExpCode='1000001436' And wExpSubCode1='1000008007' Order by wCompNo, wType
			*/

		/***** Transaction ****************************************************/
		/***** eCompShift (系統日期) ****/
			Select top 1 * From eCompShift Where wCompNo In (34) order by wDate desc
			Select top 1 * From eCompShift Where wCompNo In (39) order by wDate desc

		/***** ePlaceShift (開場日期) ****/
			Select top 1 * From ePlaceShift Where wCompNo In (34) order by wDate desc
			Select top 1 * From ePlaceShift Where wCompNo In (39) order by wDate desc		

		/***** eSettleItemSet ****/
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (34)
			Select wplaytype, * from eSettleItemSet Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (39)
			---
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (34) order by wLineGrp, wCompno
			Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (39) order by wLineGrp, wCompno
			---
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (34)
			Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (39)

		--------------------------------------------------------------------------------------------------
		-- Delete if have problem
		Select * from mSeqNo Where wCompNo In (39) 
		Select * from mCompany Where wCompNo In (39) order by wSortSeq
		Select * from mCage Where wCompNo In (39)	
		Select * from mCompanyLineGrp Where wcompno in (39)
		Select * from mBank Where wCompNo In (39) order by RowID		
		Select * from mChip Where wCompNo In (39) order by RowID
		Select * from mSeqNoRollTran Where wCompNo In (39) 
		Select * from mSettlePeriod Where wCompNo In (39) Order by wCompNo, wYear, wMonth
		Select * from mRollType Where wCompNo In (39) Order by wCompNo, RowID
		Select * from mAgent Where wType In ('STOREC') And wCompNo In (39) order by wCompNo	
		Select * from mSysTable Where wCompNo In (39)
		Select * from mTable Where wCompNo In (39)
		Select * from mExpense Where wCompNo In (39)
		Select * From eCompShift Where wCompNo In (39) order by wDate desc		
		Select * From ePlaceShift Where wCompNo In (39) order by wDate desc		
		Select * from eSettleItemSet Where wType='D' And wCompNo In (39)
		Select * from eSettleItemSet Where wType='I' And wCompNo In (39)
		/*
			Declare @sCompNo int = 39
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
	*/

-----------------------------------------------------------
--- 即出 setting (已有) [mSettleInstantSet - INST_CARD, I, Instant Card JJ1224 即出 for Line JJ1']
	/*
		市場部線: JJ1(馬尼拉新濠太陽城)
		市場部即出咭: JJ1224(馬尼拉新濠太陽城即出咭)
	*/

-----------------------------------------------------------
--- 轉碼類 [mChip Copy from Source util.spzCreateCompany]
	/*
		A數出碼類: 
		港/人A賭港幣(港幣/港/人A)，港/人A賭人民幣(人民幣/港/人A)，披索A碼賭披索(披索/披索A碼)
		B數出碼類: 
		港/人B賭港幣(港幣/港/人B)，港/人B賭人民幣(人民幣/港/人B)，披索B碼賭披索(披索/披索B碼)
	*/
	/* (run)
		Select * from mSysTable Where wItemCode='MANILA_COMP'	
			-- Update s Set wValue ='33,34,36,37,38,39,30' FROM mSysTable s Where wItemCode='MANILA_COMP'	
		SELECT * FROM dbo.mChip mc WHERE mc.wCompNo = '39'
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
			fnGetCompRollMode
	*/

-----------------------------------------------------------
--- Marker 天期Setting (User可以set)
	/*
		代理25天/股東30天
	*/
	/*
		SELECT * FROM dbo.mCreditDaySet mcds WHERE mcds.wLocation = 'manila' Order by wAgentType, wCurrCode, wRollSource
		SELECT * FROM dbo.eIouPenaltySet Where wCompNo=39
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
--- SunPeople send group setting
	/*		
		場面/大額
		sunpeople group id (Live): =bw58f / =bw5Ah
		sunpeople group id (UAT): =bw58g / ??
	*/
	/*  (Run)
		select * from eUsrSMSTel where wtel In ('=bw58f', '=bw5Ah')
			-- exec [util].[CreateCompSMSGroupSet] 39, '=bw58f', '=bw5Ah'
	*/