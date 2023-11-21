SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOU_OSList]
(
	/* Show All Outstanding IOU And Freeze IOU
		exec spqGetIOU_OSList 0, '', '', 'N','Y', 'A33956'
		exec spqGetIOU_OSList 0, '1000010180', '', 'N','Y', ''
		exec spqGetIOU_OSList 0, '1000010180', '', 'N','Y', 'A138106'
		exec spqGetIOU_OSList 0, '1000010180', '1000010180', 'Y','Y', '' ,'Y'
		exec spqGetIOU_OSList 0, '', '', 'Y','Y', 'YS000277' ,'Y'
		exec spqGetIOU_OSList 0, '1000010226', '', 'N','Y', 'A29964' 		
		exec spqGetIOU_OSList 0, '1000010180', '1000010180', 'N','Y', '','IOU','mac01'
	*/
	@pCompNo int,
	@pAgentCodeIn varchar(14),
	@pDnAgentCodeIn varchar(14) = '',
	@pIncludeSpecial varchar(1) = 'N',	
	@pIsExpire varchar(1) = '',
	@pWithRefNo varchar(15) = '',
	@pMType	varchar(10)='IOU',
	@pLocationGrp varchar(15)=''
)
AS
BEGIN

	SET NOCOUNT ON
	/*
	-- Clone for VS get DataStructure (use for edmx) ------
    DECLARE @sRtnLst TABLE
    (
    	RowID			BIGINT,
		wCompShortName		NVARCHAR(20),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wCurDateTime	datetime,
		wBorrower		NVARCHAR(30),
		wIOURid			bigint,
		wIOUType		NVARCHAR(10),
		wRefNo			NVARCHAR(15),
		wAmount			NUMERIC(18,4) DEFAULT 0,
		wOustandingAmount	NUMERIC(18,4) DEFAULT 0,
		wFreezeAmount	NUMERIC(18,4) DEFAULT 0,
		wRemark			NVARCHAR(500),
		wCreditDay		int DEFAULT 0,
		wDaysPassed		int DEFAULT 0,
		wTranType		NVARCHAR(5),
		wUserName		NVARCHAR(30),
		wRecType		VARCHAR(1),
		wCurrCode		NVARCHAR(5)
	);
	Select * from @sRtnLst; return;
	*/

	CREATE TABLE #sIOULst
    (
    	RowID			BIGINT identity(1,1) primary key,
		wCompShortName		NVARCHAR(20),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wCurDateTime	datetime,
		wBorrower		NVARCHAR(30),
		wIOURid			bigint,
		wIOUType		VARCHAR(10),
		wRefNo			VARCHAR(15),
		wAmount			NUMERIC(18,4) DEFAULT 0,
		wOustandingAmount	NUMERIC(18,4) DEFAULT 0,
		wFreezeAmount	NUMERIC(18,4) DEFAULT 0,
		wRemark			NVARCHAR(500),
		wCreditDay		int DEFAULT 0,
		wDaysPassed		int DEFAULT 0,
		wTranType		VARCHAR(5),
		wUserName		NVARCHAR(30),
		wRecType		VARCHAR(2),
		wCurrCode		VARCHAR(3)
	);
	CREATE TABLE #sFreezeIOU 
	(
		wIOUType		VARCHAR(10),
		wIOURefNo		VARCHAR(15),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wFreezeAmt		NUMERIC(18,4) DEFAULT 0,
		wCurrCode		VARCHAR(3)
	)

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )    
	--- Get AgentCodeIn, otherwise can find info
	IF (@pAgentCodeIn = '' And @pWithRefNo != '') BEGIN
		SET @pAgentCodeIn = ISNULL((Select wAgentCodeIn From eIOUTran Where wTranType like '%O%' And wRefNo = @pWithRefNo), (Select wAgentCodeIn From eSpecialIOUTran Where wTranType like '%O%' And wRefNo = @pWithRefNo))
		
	END
	
	---
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
	--	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', @pDnAgentCodeIn, @pAgentCodeIn, 0, 'Y')
    END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth='' 
						And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------

	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Set @sCutOffDate = CONVERT(date, Getdate())
	/*
		Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
			From eIOUPenalty ip 
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	*/
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--- add Freeze IOU Detail
	Insert into #sFreezeIOU
		SELECT wIOUType, wIOURefNo, a.wAgentCode, a.wCName as wAgentCName, 
			sum(CONVERT(NUMERIC(18,4), isnull(fd.wFreezeAmt,0) - isnull(fd.wSettleAmt, 0))) as wFreezeAmt,fd.wCurrCode
		FROM eCapitalTranFreezeDtl fd 
			inner join mAgent a on a.wAgentCodeIn = fd.wAgentCodeIn
		WHERE isnull(fd.wFreezeAmt - fd.wSettleAmt, 0) <> 0
		Group by wIOUType, wIOURefNo, a.wAgentCode, a.wCName,fd.wCurrCode;
--select * from #sFreezeIOU
	--------------------------------------------------------------------------------------------------------------------------------
	---- Add IOU Record
	;With TmpAllIOUTran as (
		Select 'IOU' as wTableType, 'IOU' as wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCheckOutDateTime, e.wCustomerRid, 
			CONVERT(NUMERIC(18,4),e.wAmount) as wAmount, CONVERT(NUMERIC(18,4),(e.wAmount - e.wTotSetAmt)) as wOustandingAmount,
			e.wRemark, e.wCreditDay, e.wOrgDate, e.wTranType as wCheckTranType, e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
			(datediff(day, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate)+1-e.wCreditDay) as wExpireDay,e.wCurrCode
			From eIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn			
		WHERE
			e.wTranType In ('IO','CIO','SO','PO')  
			And (e.wStatus = 'O' Or 
					e.RowId In (Select wIOURid from eCapitalTranFreezeDtl Where wIOUType ='IOU'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And (@pMType = 'IOU' AND (@pWithRefNo ='' Or e.wRefNo = @pWithRefNo))

		Union all
		Select 'SP' as wTableType, e.wType as wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCheckOutDateTime, e.wCustomerRid, 
				CONVERT(NUMERIC(18,4),e.wAmountHKD) as wAmount, CONVERT(NUMERIC(18,4),(e.wAmountHKD - e.wTotSetAmt)) as wOustandingAmount,
				e.wRemark, e.wCreditDay, e.wOrgDate, (CASE WHEN e.wTranType In ('SO','TSO','CWO') THEN 'SO' ELSE e.wTranType END) as wCheckTranType,
				e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
				(datediff(day, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate)+1-e.wCreditDay) as wExpireDay,e.wSettleCurrCode AS wCurrCode
			From eSpecialIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
		WHERE
			(@sSHRInterfaceOn = 'Y' Or @pIncludeSpecial = 'Y')
			And e.wType = @pMType
			And e.wTranType In ('IO','CIO','SO','TSO','CWO')  
			And (e.wStatus = 'O' Or
					 e.RowId In (Select wIOURid from eCapitalTranFreezeDtl Where wIOUType ='SP'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)		
			And  (@pWithRefNo ='' Or e.wRefNo = @pWithRefNo)	
	)
	Insert into #sIOULst
		SELECT c.wShortName as wCompShortName, 
				ag.wAgentCode, ag.wCName AS wAgentCName, e.wCurDateTime, isnull(mc.wCustCName,'') as  wBorrower, e.wIOURid, e.wIOUType, e.wRefNo, 
				e.wAmount, e.wOustandingAmount, isnull(fd.wFreezeAmt,0) as wFreezeAmount,
				e.wRemark, e.wCreditDay, (datediff(day, Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)),getdate())+1) as wDaysPassed, e.wTranType, u.wCName AS wUserName, '',e.wCurrCode
			FROM
				TmpAllIOUTran e
				inner join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn =e.wAgentCodeIn
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wLvlAgentCodeIn 
				Left Join mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo
				Left Join mCustomer mc WITH (NOLOCK)  on mc.RowID = e.wCustomerRid
				Left Join mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
				Left Join 
					(Select wIOUType, wIOURefNo, sum(wFreezeAmt) as wFreezeAmt From #sFreezeIOU Group by wIOUType, wIOURefNo) as fd 
					ON fd.wIOUType = e.wIOUType And fd.wIOURefNo = e.wRefNo
			WHERE
				--(@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
				-- wExpireDay >0
				-- And 
					((e.wTableType = 'IOU' And (e.wTranType In ('IO','CIO','PO') or  
						(e.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null))
					Or
					(e.wTableType = 'SP' And (e.wTranType In ('IO','CIO') or  
						(e.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)))	
					And (c.wLocationGrp = @pLocationGrp)
			ORDER BY ag.wAgentCode, e.wCurDateTime				        
	---- Add Freeze Record
	Insert into #sIOULst
		Select '' as wCompShortName, fd.wAgentCode, fd.wAgentCName, null as wCurDateTime, '' as wBorrower, wIOURid as wIOURid, fd.wIOUType, fd.wIOURefNo, 
				0 as wAmount, 0 as wOutstandingAmount, fd.wFreezeAmt as FreezeAmount, '' as wRemark, 0 as wCreditDay, '' as wDaysPassed, 
				'' as wTranType, '' as UserName, 'FD' as wRecType,fd.wCurrCode
			From #sFreezeIOU fd
				inner join #sIOULst iou on iou.wIOUType = fd.wIOUType And iou.wRefNo = fd.wIOURefNo
	---------------	
	Select * from #sIOULst
		Order by wAgentCode, wRefNo, wRecType, wCurDateTime desc

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sIOULst') IS NOT NULL
		DROP TABLE #sIOULst
	IF OBJECT_ID('tempdb..#sFreezeIOU') IS NOT NULL
		DROP TABLE #sFreezeIOU

END






GO
