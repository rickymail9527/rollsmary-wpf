--SELECT * FROM dbo.mSeqNo WHERE wTableCode = 'IOUREFNO' ORDER BY wPrefix
--SELECT * FROM mCompany WHERE wCompno In (34)
--SELECT * FROM dbo.mAgent WHERE wType='STOREC'

--- Create 越南皇冠
	Declare @sRtnCode int, @sErrMessage nvarchar(2000)
	declare @sInfoXML as nvarchar(max);
	Set @sInfoXML = (Select 
						----- IOU Prefix 
							'AE' as wIOUPrefix_mSeqNo 
						----- mCompany Setting
							,N'越南皇冠' as wCName_mCompany 
							,N'Crowne Plaza Danang' as wEName_mCompany
							,N'越南皇冠' as wShortName_mCompany
							,270 as wSortSeq_mCompany
							,null as wRollingSeq_mCompany
							,'HKD' as wCurrCode_mCompany
							,N'vietnam' as wLocation_mCompany
							,'F' as wLocationCode_mCompany
							,'viet01' as wLocationGrp_mCompany
							,'North Asia Standard Time' as wTimeZoneID_mCompany
							,'' as wSMSStaff_mCompany
							,'' as wSMSStaffCage_mCompany
							,null as wRoomId_mCompany 
							,'' as wTel_mCompany
							,null as wEmail_mCompany
							,'HKD,CNY' as wCurrCodeAvailable_mCompany
							,null as wEmailMemberDept_mCompany
						----- mLookup.wType = 'country'
							,N'越南' as wCountryTitle_mLookup
						----- LineGrp Setting
							,N'越南皇冠太陽城' as wLineGrpCompCName_mCompanyLineGrp
							,N'Crowne Plaza Danang Suncity' as wLineGrpCompEName_mCompanyLineGrp
							--,'Y' as wHaveCounter_mCompanyLineGrp
							,null as wSettleSetCopyToRefCompNo_mCompanyLineGrp								
						----- 過數卡
							,N'越南皇冠' as wStoreCardCode_mAgent
							,N'越南皇冠太陽城過數咭' as wStoreCardCName_mAgent
						----- PlaceShift Setting
							,'2016/10/24' as wStartDate_ePlaceShift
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
			@pSourceCompNo = 33,
			@pCreateCompNo = 51,
			@pSourceLineGrp = N'',
			@pCreateLineGrp = N'',
			@pEffectYearMth = N'201610',
			@pInfoXML = @sInfoXML,
			@pRtnCode = @pRtnCode OUTPUT,
			@pErrMessage = @pErrMessage OUTPUT

	SELECT	@pRtnCode as N'@pRtnCode',
			@pErrMessage as N'@pErrMessage'

	SELECT	'Return Value' = @return_value
	GO
	
	---------------------------------------------------------------------------------------
	Select * from mSysTable Where wItemCode IN ('MANILA_COMP', 'VIETNAM_COMP')
	IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'VIETNAM_COMP') = 0
	BEGIN
		INSERT INTO dbo.mSysTable
				( wItemCode ,
				  wDesc ,
				  wValue ,
				  wType ,
				  wCompNo ,
				  wIsEditByUser ,
				  wLocationGrp
				)
		VALUES  ( 'VIETNAM_COMP' , -- wItemCode - varchar(50)
				  N'Vietnam CompNo' , -- wDesc - nvarchar(100)
				  N'51' , -- wValue - nvarchar(3000)
				  'SYS' , -- wType - varchar(10)
				  0 , -- wCompNo - int
				  0 , -- wIsEditByUser - smallint
				  ''  -- wLocationGrp - varchar(15)
				)
	END
			
	---------------------------------------------------------------------------------------
	SELECT * FROM dbo.mSysTable mst WHERE mst.wItemCode = 'ALLSELECT_ROLLMODE_COMP'
	IF (SELECT COUNT(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'ALLSELECT_ROLLMODE_COMP') = 0
	BEGIN
		INSERT INTO mSysTable
				(wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
			SELECT 'ALLSELECT_ROLLMODE_COMP', N'Rolling Need Select Currency, ChipCode, PlayType', N'33,34,36,37,38,30,51', 'SYS', '0', '0', ''
	END

	---------------------------------------------------------------------------------------
	EXEC [util].[RecalSequences] 'mBank,mChip,mSettlePeriod,mRollType,mAgent,mExpense,eCompShift,ePlaceShift,eSettleItemSet'

	/*
		Tune:
		--
		/* already sync
			Delete From mChip Where wCompNo=51
			--			
			SELECT * FROM dbo.mChip mc
			Declare @sRID bigint, @sStartRID bigint
			Declare @pCreateCompNo int = 51
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'mChip', 3, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (3-1)
			Insert into mChip 
					(RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType)
				Select @sStartRID + 1, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, N'HKDCNYA', N'港/人A', N'HKD/CNY A Chip', 'A', NULL, 1000000001, getdate(), N'HKD,CNY', N'HKDCNYA', NULL UNION ALL
				Select @sStartRID + 2, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, N'HKDB', N'港幣B', N'HKD B Chip', 'A', NULL, 1000000001, getdate(), N'HKD', N'HKDCNYA', NULL UNION ALL
				Select @sStartRID + 3, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, N'CNYB', N'人民幣B', N'CNY B Chip', 'A', NULL, 1000000001, getdate(), N'CNY', N'HKDCNYA', NULL		
		
			---
			Declare @sRID bigint
			EXEC spa.GetRowID_Mut 10, 'mChipCurrencyPeriod', 1, @pReturnRID = @sRID output;
			Insert into mChipCurrencyPeriod (RowID, wCompNo, wCageCodeIn, wChipCode, wPeriodCodeIn, wFxRate, wToCurrCode, wYearMth, wUpdBy, wUpdDt)
				Select  @sRID, 10, (convert(bigint, 10) * 100000000)+1, 'HKDB', '', 1, 'HKD', '', 0, getdate()
			---
			SELECT * FROM dbo.mRollCombo mrc
			Insert into mRollCombo 
					(wLocationGrp, wPlayType, wChipCode, wCurrCode, wShowType, wCounterChipCode, wIOUCurrCode, wRollComboCName, wRollComboEName, wRollCombo, wCompNoAvailable)
				Select 'viet01', 'LIVE', 'HKDCNYA', 'CNY', '', 'HKDCNYA', 'CNY', N'港/人A賭人民幣', N'HKD/CNY A Chip Play RMB', N'HKDCNYA|CNY', ''  UNION ALL
				Select 'viet01', 'LIVE', 'HKDCNYA', 'HKD', '', 'HKDCNYA', 'HKD', N'港/人A賭港幣', N'HKD/CNY A Chip Play Hong Kong Dollar', N'HKDCNYA|HKD', ''  UNION ALL
				Select 'viet01', 'TEL', 'HKDCNYA', 'CNY', '', 'HKDCNYA', 'CNY', N'港/人A賭人民幣', N'HKD/CNY A Chip Play RMB', N'HKDCNYA|CNY', ''  UNION ALL
				Select 'viet01', 'TEL', 'HKDCNYA', 'HKD', '', 'HKDCNYA', 'HKD', N'港/人A賭港幣', N'HKD/CNY A Chip Play Hong Kong Dollar', N'HKDCNYA|HKD', ''  UNION ALL
				--
				Select 'viet01', 'LIVE', 'HKDB', 'HKD', 'B', 'HKDB', 'HKD', N'港幣B碼賭港幣', N'HKD B Chip Play HKD', N'HKDB|HKD', ''  UNION ALL
				Select 'viet01', 'LIVE', 'HKDB', 'HKD', 'BX', 'HKDB', 'HKD', N'港幣B碼賭港幣', N'HKD B Chip Play HKD', N'HKDB|HKD', ''  UNION ALL
				Select 'viet01', 'TEL', 'HKDB', 'HKD', 'B', 'HKDB', 'HKD', N'港幣B碼賭港幣', N'HKD B Chip Play HKD', N'HKDB|HKD', ''  UNION ALL
				Select 'viet01', 'TEL', 'HKDB', 'HKD', 'BX', 'HKDB', 'HKD', N'港幣B碼賭港幣', N'HKD B Chip Play HKD', N'HKDB|HKD', ''  UNION ALL
				--
				Select 'viet01', 'LIVE', 'CNYB', 'CNY', 'B', 'CNYB', 'CNY', N'人民幣B碼賭人民幣', N'CNY B Chip Play CNY', N'CNYB|CNY', ''  UNION ALL
				Select 'viet01', 'LIVE', 'CNYB', 'CNY', 'BX', 'CNYB', 'CNY', N'人民幣B碼賭人民幣', N'CNY B Chip Play CNY', N'CNYB|CNY', ''  UNION ALL
				Select 'viet01', 'TEL', 'CNYB', 'CNY', 'B', 'CNYB', 'CNY', N'人民幣B碼賭人民幣', N'CNY B Chip Play CNY', N'CNYB|CNY', ''  UNION ALL
				Select 'viet01', 'TEL', 'CNYB', 'CNY', 'BX', 'CNYB', 'CNY', N'人民幣B碼賭人民幣', N'CNY B Chip Play CNY', N'CNYB|CNY', '' 
		*/
		---
		Delete From eSettleItemSet Where wCompNo=51 And wChipCode!='HKDCNYA'
		Update s Set wSettleCurrCode=NULL From eSettleItemSet s Where wCompNo=51 And wChipCode='HKDCNYA'
		---
		/* No Need to Create B Chip
			Declare @sRecCount int, @sRID bigint, @sStartRID bigint
			Declare @pCreateCompNo int = 51
			Select @sRecCount=Count(*) From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pCreateCompNo And wChipCode='HKDCNYA'
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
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
						@pCreateCompNo, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), N'HKDB' as wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
						wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
						wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
						wAgentLevel08, wAgentLevel09, wAgentLevel10,
						wCurrCode, 1, NULL, wPlayType
					From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pCreateCompNo And wChipCode='HKDCNYA'
			---
			Declare @sRecCount int, @sRID bigint, @sStartRID bigint
			Declare @pCreateCompNo int = 51
			Select @sRecCount=Count(*) From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pCreateCompNo And wChipCode='HKDCNYA'
			EXEC spa.GetRowID_Mut @pCreateCompNo, 'eSettleItemSet',@sRecCount, @pReturnRID = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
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
						@pCreateCompNo, convert(varchar(10), @pCreateCompNo)+substring(wPeriodCodeIn,3,10), N'CNYB' as wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
						wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						wIntroDrinkRate01, wIntroDrinkRate02, wStatus, 1000000001, getdate(), wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 1000000001, getdate(), wEffectYearMth, wExpireYearMth, 
						wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07,
						wAgentLevel08, wAgentLevel09, wAgentLevel10,
						wCurrCode, 1, NULL, wPlayType
					From eSettleItemSet Where wType = 'D' And wLineGrp=N'' And wExpireYearMth='' And wCompNo=@pCreateCompNo And wChipCode='HKDCNYA'
		*/
		--
		select * from mBPlaySet where wcompno In (33,51) and wexpiredate is null
		INSERT INTO mBPlaySet
				(wCompNo, wCapitalType, wCustType, wAgentRatio, wShareRatio, wCommRate, wEffectDate, wExpireDate, wUpdBy, wUpdDt, wForeignType, wForeignCommRate, wPlayType, wChipCode, wCurrCode, wConsumeRate)
			SELECT 51, 'C', 'N', 0, 0, 0, getdate(), null, 1000000001, getdate(), 'N', 0, 'LIVE', 'HKDB', 'HKD', 0

	*/


	/*
	
				/***** Master (need Config) ****************************************************/
			/***** mSeqNo ****/
				Select * from mSeqNo Where wCompNo In (33,51) order by wCompNo,wTableCode
				Select * from mSeqNo Where wCompNo In (51) and wTableCode='IOUREFNO' order by wCompNo,wTableCode			
	
			/***** mCompany (remember to add wSMSStaff, wRoomId, wTel) ****/
				Select * from mCompany Where wCompNo In (33,51) order by wSortSeq
				Select * from mCompany order by wSortSeq	

			/***** mCage ****/		
				Select * from mCage Where wCompNo In (33,51)	
			
			/***** mCompanyLineGrp ****/
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp='' order by wLineGrp, wCompNo
				Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' order by wLineGrp, wCompNo
				--- Update SettleSetCopyTo					
				/* SunCity */
					Select * from mCompanyLineGrp --Where wExpireYearMth='' And wLineGrp='' And wCompNo=50
							Where wExpireYearMth='' And wLineGrp='' And wSettleSetCopyTo <> '' And (wSettlesetCopyto like'%33%')								
				/* 外線 */
					Select * from mCompanyLineGrp Where wExpireYearMth='' And wLineGrp!='' And (wSettlesetCopyto like'%33%')			

			/***** mBank ****/
				Select * from mBank Where wCompNo In (33,51) order by RowID		

			/***** mChip ****/
				Select * from mChip Where wCompNo In (33,51) order by RowID

			/***** mChipCurrencyPeriod ****/
				Select * from mChipCurrencyPeriod order by RowID
			/***** mCurrency (all company share one config) ****/
				-- Select * from mCurrency Where wCurrCode='HKD' And wCompNo In (10,51) order by RowID
			/***** mCurrencyPeriod (all company share one config) ****/
				-- Select * from mCurrencyPeriod Where wCurrCode='HKD' And wCompNo In (10,51) order by RowID

			/***** mSeqNoRollTran ****/
				Select * from mSeqNoRollTran Where wCompNo In (33,51) 

			/***** mSettlePeriod ****/
				Select * from mSettlePeriod Where wCompNo In (33,51) Order by wCompNo, wYear, wMonth

			/***** mRollType ****/
				Select * from mRollType Where wCompNo In (33,51) Order by wCompNo, RowID

			/***** mAgent (add company 過數卡) ****/
				Select * from mAgent Where wType In ('STOREC') And wCompNo In (33,51) order by wCompNo	

			/***** mSysTable ****/
				Select * from mSysTable Where wCompNo In (33,51)

			/***** mTable ****/
				Select * from mTable Where wCompNo In (33,51)

			/***** mRole ****/
				Select * from mRole Where wLineGrp ='' Order by wCompNo, rowid

			/***** mRoleProg ****/
				Select rg.* from mRoleProg rg inner join mRole r on r.RowID=rg.wRoleRid 
					Where r.wLineGrp='' And r.wRoleCd='Administrator' Order by rg.wCompNo

			/***** mUsr ****/
				Select * from mUsr Where wLineGrp =''

			/***** mExpense	(use CompNo 90 for copy because other Company may duplicate the Rowid after change first two digit of rowid) ****/
				Select * from mExpense Where wCompNo In (33,51) and wType In ('TARGET','TYPE') Order by wLevel, wCompNo, RowID
				---
				select * from mExpense Where wCompNo=33 and wType In ('EXPITEM') And wExpParentCode In
					(select wExpCode from mExpense Where wCompNo=33 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wExpParentCode In
						(select wExpCode from mExpense Where wCompNo=51 and wType In ('TARGET','TYPE')) order by wLevel, wtype	
				---
				select * from mExpense Where wCompNo=33 and wType In ('EXPITEM') And wExpParentCode Not In
					(select wExpCode from mExpense Where wCompNo=33 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wExpParentCode Not In
					(select wExpCode from mExpense Where wCompNo=51 and wType In ('TARGET','TYPE')) order by wLevel, wtype
				---
				select * from mExpense Where wCompNo=33 and wType In ('EXP')
				---
				Select MAX(rowid) from mExpense Where wCompNo=51
				select * from mSeqNo Where wCompNo =51 And wTableCode ='mExpense'

				/*
					Select * From mExpense Where wCompNo=51 and wType In ('TARGET','TYPE') And wLevel=0 And wExpTypeCode='HOTEL' Order by wLevel, RowID
					Select * From mExpense Where wCompNo=51 and wType In ('TARGET','TYPE') And wLevel=1 And wExpParentCode='HOTEL' Order by wLevel, RowID
					Select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wExpParentCode='1000000010'
					Select * from mExpense Where wCompNo=51 and wType In ('EXPITEM') And wlevel=3 And wExpTypeCode='HOTEL' And wExpTargetCode = '1000000010' And wExpParentCode = '1000001436'
					Select * from mExpense Where wCompNo In (51) and wType In ('EXP') And wExpTypeCode='HOTEL' And wExpTargetCode='1000000010' And wExpCode='1000001436' And wExpSubCode1='1000008007' Order by wCompNo, wType
				*/

			/***** Transaction ****************************************************/
			/***** eCompShift (系統日期) ****/
				Select top 1 * From eCompShift Where wCompNo In (33) order by wDate desc
				Select top 1 * From eCompShift Where wCompNo In (51) order by wDate desc

			/***** ePlaceShift (開場日期) ****/
				Select top 1 * From ePlaceShift Where wCompNo In (33) order by wDate desc
				Select top 1 * From ePlaceShift Where wCompNo In (51) order by wDate desc		

			/***** eSettleItemSet ****/
				Select s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth, * from eSettleItemSet s Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (33) 
						Order by s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth
				Select s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth, * from eSettleItemSet s Where wType = 'D' And wLineGrp='' And wExpireYearMth='' And wCompNo In (51) 
						Order by s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth
				---
				Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (33) order by wLineGrp, wCompno
				Select wLineGrp as wLine, * from eSettleItemSet s Where wType = 'D' And wLineGrp!='' And wExpireYearMth='' And wCompNo In (51) order by wLineGrp, wCompno
				---
				Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (37)
				Select COUNT(*) from eSettleItemSet Where wType = 'I' And wLineGrp='' And wExpireYearMth='' And wCompNo In (51)

			--------------------------------------------------------------------------------------------------
			-- Delete
			Select * from mSeqNo Where wCompNo In (51) 
			Select * from mCompany Where wCompNo In (51) order by wSortSeq
			Select * from mCage Where wCompNo In (51)	
			Select * from mCompanyLineGrp Where wcompno in (51)
			Select * from mBank Where wCompNo In (51) order by RowID		
			Select * from mChip Where wCompNo In (51) order by RowID
			Select * from mSeqNoRollTran Where wCompNo In (51) 
			Select * from mSettlePeriod Where wCompNo In (51) Order by wCompNo, wYear, wMonth
			Select * from mRollType Where wCompNo In (51) Order by wCompNo, RowID
			Select * from mAgent Where wType In ('STOREC') And wCompNo In (51) order by wCompNo	
			Select * from mSysTable Where wCompNo In (51)
			Select * from mTable Where wCompNo In (51)
			Select * from mExpense Where wCompNo In (51)
			Select * From eCompShift Where wCompNo In (51) order by wDate desc		
			Select * From ePlaceShift Where wCompNo In (51) order by wDate desc		
			Select * from eSettleItemSet Where wType='D' And wCompNo In (51)
			Select * from eSettleItemSet Where wType='I' And wCompNo In (51)
			/*
				Declare @sCompNo int = 51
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