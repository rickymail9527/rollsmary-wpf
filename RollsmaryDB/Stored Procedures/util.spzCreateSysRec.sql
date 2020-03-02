SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [util].[spzCreateSysRec]
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sRID bigint, @sRecCount int, @sDefaultMainCompNo int
	Declare @sCompNo int, @sCompCName nvarchar(30), @sCompShortName nvarchar(40), @sCageCodeIn varchar(14)	,@sCurrCode varchar(3),@sFxRate numeric(12,6)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	------------------------------------------------------------------------------------------------
	/* mAgent ------------*/
	------------------------------------------------------------------------------------------------
	-- if SunCity Ver, need to Add Company Record (for 月結 - 公司U)			
	Insert into mAgent (RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, 
			wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, 
			wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn,
			wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, 
			wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1,
			wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt)
		Select 100000000, @sDefaultMainCompNo, '1000000001', 'COMPANY', 'A', '100000000', N'公司', '', '', 
			'M' as wSex, null, '', '', '', '', '', '', '', '', '' as wLang1, '', '', '', '', '', 0, '', '', 
			'' as wIntroducerCodeIn2, '', '', '', '' as wAuComm, '', '', '', 
			'' as wAuTicket, '', '', '', '', '', 'NORMAL', '',
			convert(datetime, convert(varchar(8), getdate(), 112)) as wCreateDate, null, '', 'A', '', '', 'SYS', 0, getdate()
	------------------------------------------------
	-- if SunCity Ver, need to Add Company 過數卡 (for 存卡)
	Set @sRecCount =1;
	DECLARE t_cursor CURSOR FOR
		SELECT wCompNo, wCName, wShortName FROM mCompany Where wStatus='A' Order by wSortSeq
	OPEN t_cursor;
	FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		EXEC spaGetRowID @sCompNo, 'mAgent', @sRecCount, @rtn = @sRID output ;
		Insert into mAgent (RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, 
				wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, 
				wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn,
				wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, 
				wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1,
				wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt)
			Select @sRID, @sCompNo, '', @sCompShortName+N'卡', '', Convert(varchar(14), @sRID), @sCompCName+N'過數卡', '', '',
				'' as wSex, null, '', '', '', '', '', '', '', '', '' as wLang1, '', '', '', '', '', 0, '', '', 
				'' as wIntroducerCodeIn2, '', '', '', '' as wAuComm, '', 'NORMAL', '', 
				'' as wAuTicket, '', '', '', '', '', '', '',
				convert(datetime, convert(varchar(8), getdate(), 112)) as wCreateDate, null, '', 'A', '', '', 'STORE', 0, getdate()
		---					
		FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName;
	END;
	CLOSE t_cursor;	
	DEALLOCATE t_cursor;					
	------------------------------------------------------------------------------------------------
	/* mUsr (Create Admin, Testing account)
	   ** if have different Line Group, need to create that admin account base on Line Grp **	*/
	------------------------------------------------------------------------------------------------
	Set @sRecCount =1;
	DECLARE t_cursor CURSOR FOR
		select m.wCompNo, m.wCName, m.wShortName, g.wCageCodeIn from mCompany m Left Join mCage g 
			on g.wCompNo=m.wCompNo  Where m.wStatus='A' And g.wStatus='A' Order by m.wSortSeq, g.wCageCode
	OPEN t_cursor;
	FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		IF (@sCompNo = @sDefaultMainCompNo)
		BEGIN
			-- default pass to abc123
			Insert into mUsr (RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, 
					wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode)
				Select 1000000000, @sCompNo, @sCageCodeIn, 'SYSTEM', 'II4zm1o7Dpo19wrZ1/s3/5i2mvQ=', 'Administrator', '',
					N'系統' as wCName, 'System', '', '', 'ACTIVE', null, null, 0, 0, getdate(), 0, getdate(), null, ''
			-- default pass to abc123, action to aa01				
			EXEC spaGetRowID @sCompNo, 'mUsr', @sRecCount, @rtn = @sRID output ;		
			Insert into mUsr (RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, 
					wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode)
				Select @sRID, @sCompNo, @sCageCodeIn, 'Taimai', 'II4zm1o7Dpo19wrZ1/s3/5i2mvQ=', 'Administrator', '',
					N'陳大文' as wCName, 'Chan Tai Man', '', '', 'ACTIVE', null, null, 0, 0, getdate(), 0, getdate(), null, 
					'ZzsxHngV8twvUtqK6mlOOg=='
		END
		---
		EXEC spaGetRowID @sCompNo, 'mUsr', @sRecCount, @rtn = @sRID output ;		
		Insert into mUsr (RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail, wLineGrp, 
					wStatus, wLstLogin, wLstFailed, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wTerminationDate, wActionCode)
			Select @sRID, @sCompNo, @sCageCodeIn, 'admin', 'II4zm1o7Dpo19wrZ1/s3/5i2mvQ=', 'Administrator', '',
				N'總管' as wCName, 'Administrator', '', '', 'ACTIVE', null, null, 0, 0, getdate(), 0, getdate(), null, ''
		---
		/*
			-- IF Need Other Line Grp (eg. SunCity V Line)
			Add Code to here
		*/		 
		---
		FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn;
	END;
	CLOSE t_cursor;	
	DEALLOCATE t_cursor; 
	------------------------------------------------------------------------------------------------
	/* mBank, mChip, mCurrCode, mCurrencyPeriod, mExpense ------------*/
	------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	SET @sYearMth = convert(varchar(6), getdate(), 112);
	Set @sRecCount =1;
	;With CurrPeriodSet as (
				Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
			)
				select m.wCompNo, m.wCName, m.wShortName, g.wCageCodeIn,m.wCurrCode,cps.wFxRate 
				into #tmpCompany
				from mCompany m Left Join mCage g on g.wCompNo=m.wCompNo 
					left join CurrPeriodSet cps on  m.wCurrCode = cps.wCurr
				Where m.wStatus='A' And g.wStatus='A' And g.wCageCode='001' 
				Order by m.wSortSeq, g.wCageCode
	DECLARE t_cursor CURSOR FOR
		SELECT * FROM #tmpCompany
	OPEN t_cursor;
	FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn,@sCurrCode,@sFxRate;
	WHILE @@FETCH_STATUS = 0
	BEGIN		
		--------------------------------------------------------
		-- mBank
		EXEC spaGetRowID @sCompNo, 'mBank', 2, @rtn = @sRID output ;
		Insert into mBank (RowID, wCompNo, wCageCodeIn, wBankCode, wCName, wEName, wUpdBy, wUpdDt)
			Select @sRID-1, @sCompNo, @sCageCodeIn, 'HS', N'恒生銀行', 'Hang Seng Bank', 0, getdate()
			union all
			Select @sRID, @sCompNo, @sCageCodeIn, 'HKBC', N'匯豐銀行', 'HSBC', 0, getdate()			
		--------------------------------------------------------
		-- mChip
		EXEC spaGetRowID @sCompNo, 'mChip', @sRecCount, @rtn = @sRID output ;
		Insert into mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt)
			Select @sRID, @sCompNo, @sCageCodeIn, 'HKD', N'港碼', 'HK Chip', 'A', null, 0, getdate()
		--------------------------------------------------------
		-- mCurrency
			--EXEC spaGetRowID @sCompNo, 'mCurrency', @sRecCount, @rtn = @sRID output ;
			--Insert into mCurrency (RowID, wCompNo, wCageCodeIn, wCurrCode, wCName, wEName, wFxRate, wUpdBy, wUpdDt)
			--	Select @sRID, @sCompNo, @sCageCodeIn, 'HKD', '港幣', 'Hong Kong Dollar', 1, 0, getdate()
		-- mCurrencyPeriod
			--EXEC spaGetRowID @sCompNo, 'mCurrencyPeriod', @sRecCount, @rtn = @sRID output ;
			--Insert into mCurrencyPeriod (RowID, wCompNo, wCageCodeIn, wCurrCode, wPeriodCodeIn, wFxRate, wUpdBy, wUpdDt)
			--	Select @sRID, @sCompNo, @sCageCodeIn, 'HKD', '10_201001_00', 1, 0, getdate()
		--------------------------------------------------------
		-- mExpense
		EXEC spaGetRowID @sCompNo, 'mExpense', 13, @rtn = @sRID output ;
		Insert into mExpense (RowID, wCompNo,wCurrCode,wFxRate, wCageCodeIn, wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, 
				wExpParentCode, wCName, wEName, wPrice, wDeductType, wStatus, wTerminateDate, wUpdBy, wUpdDt, wSortNo, 
				wPrtGrp, wLevel, wType)
			Select @sRID-12, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HOTEL', '', 'HOTEL', '', '', N'酒店', 'Hotel', 0, 'DC', 'A', null, 0, getdate(), 1, '', 0, 'TYPE'
			union all
			Select @sRID-11, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'SHIP', '', 'SHIP', '', '', N'船票', 'Ship', 0, 'DC', 'A', null, 0, getdate(), 2, '', 0, 'TYPE'
			union all
			Select @sRID-10, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HP_CAR', '', 'HP_CAR', '', '', N'直昇機/車', 'Helicopter/Car', 0, 'DC', 'A', null, 0, getdate(), 3, '', 0, 'TYPE'
			union all
			Select @sRID-9, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'DRINK', '', 'DRINK', '', '', N'飲食類', 'Drink', 0, 'DC', 'A', null, 0, getdate(), 4, '', 0, 'TYPE'
			union all
			Select @sRID-8, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'OTHER', '', 'OTHER', '', '', N'什支', 'Other', 0, 'DC', 'A', null, 0, getdate(), 5, '', 0, 'TYPE'			
			union all
			Select @sRID-7, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HOTEL', '', Convert(varchar(14), @sRID-7), '', 'HOTEL', N'本館', 'Hotel', 
					0, 'DC', 'A', null, 0, getdate(), 5, 'HO01', 0, 'TARGET'			
			union all
			Select @sRID-6, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HOTEL', '', Convert(varchar(14), @sRID-6), '', 'HOTEL', N'外館', 'Hotel', 
					0, 'DC', 'A', null, 0, getdate(), 5, 'HO02', 0, 'TARGET'			
			union all
			Select @sRID-5, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HOTEL', '', Convert(varchar(14), @sRID-5), '', 'HOTEL', N'V線本廳', 'V Line Local', 
					0, 'DC', 'A', null, 0, getdate(), 5, 'HO03', 0, 'TARGET'			
			union all
			Select @sRID-4, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HOTEL', '', Convert(varchar(14), @sRID-4), '', 'HOTEL', N'V線外館', 'V Line OutSide', 
					0, 'DC', 'A', null, 0, getdate(), 5, 'HO04', 0, 'TARGET'																		
			union all
			Select @sRID-3, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'SHIP', '', Convert(varchar(14), @sRID-3), '', 'SHIP', '', '', 
					0, 'DC', 'A', null, 0, getdate(), 5, '', 0, 'TARGET'	
			union all
			Select @sRID-2, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'HP_CAR', '', Convert(varchar(14), @sRID-2), '', 'HP_CAR', '', '', 
					0, 'DC', 'A', null, 0, getdate(), 5, '', 0, 'TARGET'	
			union all
			Select @sRID-1, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'DRINK', '', Convert(varchar(14), @sRID-1), '', 'DRINK', '', '', 
					0, 'DC', 'A', null, 0, getdate(), 5, '', 0, 'TARGET'	
			union all
			Select @sRID, @sCompNo,@sCurrCode,@sFxRate, @sCageCodeIn, 'OTHER', '', Convert(varchar(14), @sRID), '', 'OTHER', '', '', 
					0, 'DC', 'A', null, 0, getdate(), 5, '', 0, 'TARGET'																					
		--------------------------------------------------------
		-- mRollType
		EXEC spaGetRowID @sCompNo, 'mRollType', 2, @rtn = @sRID output ;
		Insert into mRollType (RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt)
			Select @sRID-1, @sCompNo, 'C', N'現金', 'Cash', 'A', null, 0, getdate()
			union all
			Select @sRID, @sCompNo, 'I', 'IOU', 'IOU', 'A', null, 0, getdate()
		---		
		FETCH NEXT FROM t_cursor INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn,@sCurrCode,@sFxRate;
	END;
	CLOSE t_cursor;	
	DEALLOCATE t_cursor; 	
	------------------------------------------------------------------------------------------------
END




GO
