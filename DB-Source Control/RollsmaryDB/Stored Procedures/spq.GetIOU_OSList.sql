SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOU_OSList]
(
/*凍結借貸卡, 股本存款,凍結存款單,月息單*/
	/* Show All Outstanding IOU And Freeze IOU
		exec spqGetIOU_OSList 0, '', '', 'N','Y', 'A33956'
		exec spqGetIOU_OSList 0, '1000010180', '', 'N','Y', ''
		exec spqGetIOU_OSList 0, '1000010180', '', 'N','Y', 'A138106'
		exec spqGetIOU_OSList 0, '1000010180', '1000010180', 'Y','Y', '' ,'Y'
		exec spqGetIOU_OSList 0, '', '', 'Y','Y', 'YS000277' ,'Y'
		exec spqGetIOU_OSList 0, '1000010226', '', 'N','Y', 'A29964' 		
		exec [spq].[GetIOU_OSList] 0, '1000048634', '1000048634', 'N','Y', '','IOU','mac01'
		exec [spq].[GetIOU_OSList] 0, '', '', 'N','Y', 'A150820','IOU','mac01'

	*/
	@pCompNo int,
	@pCageCodeIn VARCHAR(14),
	@pAgentCodeIn varchar(14),
	@pDnAgentCodeIn varchar(14) = '',
	@pIncludeSpecial varchar(1) = 'N',	
	@pIsExpire varchar(1) = '',
	@pWithRefNo varchar(15) = '',
	@pMType	varchar(10)='IOU',
	@pLocationGrp varchar(15)=''
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON
	
	-- Clone for VS get DataStructure (use for edmx) ------
 --   DECLARE @sRtnLst TABLE
 --   (
 --   	RowID			BIGINT identity(1,1) primary key,
	--	wCompShortName		NVARCHAR(20),
	--	wAgentCode		NVARCHAR(20),
	--	wAgentCName		NVARCHAR(50),
	--	wAgentCode_Display NVARCHAR(30),
	--	wCurDateTime	datetime,
	--	wBorrower		NVARCHAR(30),
	--	wIOURid			bigint,
	--	wIOUType		VARCHAR(10),
	--	wRefNo			VARCHAR(15),
	--	wAmount			NUMERIC(18,4) DEFAULT 0,
	--	wOustandingAmount	NUMERIC(18,4) DEFAULT 0,
	--	wFreezeAmount	NUMERIC(18,4) DEFAULT 0,
	--	wRemark			NVARCHAR(500),
	--	wCreditDay		int DEFAULT 0,
	--	wDaysPassed		int DEFAULT 0,
	--	wTranType		VARCHAR(5),
	--	wUserName		NVARCHAR(30),
	--	wRecType		VARCHAR(2),
	--	wCurrCode		VARCHAR(3),
	--	wCageCodeIn		VARCHAR(14),
	--	wCageCName		NVARCHAR(30),
	--	wCounter		VARCHAR(2)
	--);
	--Select * from @sRtnLst; return;
	

	CREATE TABLE #sIOULst
    (
    	RowID			BIGINT identity(1,1) primary key,
		wCompShortName		NVARCHAR(20),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(50),
		wAgentCode_Display NVARCHAR(30),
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
		wCurrCode		VARCHAR(3),
		wCageCodeIn		VARCHAR(14),
		wCageCName		NVARCHAR(30),
		wCounter		VARCHAR(2)
	);

	CREATE TABLE #sFreezeIOU 
	(
		wIOUType		VARCHAR(10),
		wIOURefNo		VARCHAR(15),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wFreezeAmt		NUMERIC(18,4) DEFAULT 0,
		wCurrCode		VARCHAR(3)
	)

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int
	Declare @sDefaultMainCageCodeIn varchar(14)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    );
    
    WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wTranType, wRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wTranType, wRefNo FROM arch.vwIOUTran AS vit
		)
		SELECT cteAllIOUTran.wAgentCodeIn INTO #sIOUTran FROM cteAllIOUTran Where wTranType like '%O%' And wRefNo = @pWithRefNo;
      
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wTranType, wRefNo FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranType, wRefNo FROM arch.vwSpecialIOUTran AS vsit
	)
		SELECT cteAllSpecialIOUTran.wAgentCodeIn INTO #sSpecialIOUTran FROM cteAllSpecialIOUTran Where wTranType like '%O%' And wRefNo = @pWithRefNo;
	--- Get AgentCodeIn, otherwise can find info
	IF (@pAgentCodeIn = '' And @pWithRefNo != '') BEGIN
		SET @pAgentCodeIn = ISNULL((Select wAgentCodeIn From #sIOUTran/* Where wTranType like '%O%' And wRefNo = @pWithRefNo*/), (Select wAgentCodeIn From #sSpecialIOUTran/* Where wTranType like '%O%' And wRefNo = @pWithRefNo */))

	END

	---
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage where wCompNo = @sDefaultMainCompNo and wCageCode='001'
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo AND s.wCageCodeIn = @sDefaultMainCageCodeIn

	--	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', @pDnAgentCodeIn, @pAgentCodeIn, 0, 'Y')
    END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select DISTINCT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where (v.wLvlAgentCodeIn = ISNULL(@pAgentCodeIn,wAgentCodeIn))	And v.wExpireYearMth='' 
						And (ISNULL(@pDnAgentCodeIn,'') = '' Or wAgentCodeIn = @pDnAgentCodeIn)
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------

	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Set @sCutOffDate = CONVERT(date, Getdate())
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	/*
		Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
			From eIOUPenalty ip 
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	*/
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--- add Freeze IOU Detail
	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUType, wIOURefNo, wFreezeAmt, wSettleAmt, wCurrCode, wAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUType, wIOURefNo, wFreezeAmt, wSettleAmt, wCurrCode, wAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	Insert into #sFreezeIOU
		SELECT wIOUType, wIOURefNo, a.wAgentCode, a.wCName as wAgentCName, a.wAgentCode_Display,
			sum(CONVERT(NUMERIC(18,4), isnull(fd.wFreezeAmt,0) - isnull(fd.wSettleAmt, 0))) as wFreezeAmt,fd.wCurrCode
		FROM cteAllCapitalTranFreezeDtl fd 
			inner join mAgent a on a.wAgentCodeIn = fd.wAgentCodeIn
		WHERE isnull(fd.wFreezeAmt - fd.wSettleAmt, 0) <> 0
		Group by wIOUType, wIOURefNo, a.wAgentCode, a.wCName,wAgentCode_Display,fd.wCurrCode;
--select * from #sFreezeIOU
	--------------------------------------------------------------------------------------------------------------------------------
	---- Add IOU Record
	;With cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOURid, wIOUType FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOURid, wIOUType FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	), 
	cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wAgentCodeIn, wRefNo, wCurDateTime, wCheckOutDateTime, wCustomerRid, wAmountHKD, wTotSetAmt,
		  wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wCageCodeIn, wCounter, wStatus, wIOUType, wAmount, wCurrCode
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wAgentCodeIn, wRefNo, wCurDateTime, wCheckOutDateTime, wCustomerRid, wAmountHKD, wTotSetAmt,
		  wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wCageCodeIn, wCounter, wStatus, wIOUType, wAmount, wCurrCode
		  FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wType, wCompNo, wAgentCodeIn, wRefNo, wCurDateTime, wCheckOutDateTime, wCustomerRid, wAmountHKD, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wCageCodeIn, wCounter, wStatus, wSettleCurrCode
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wType, wCompNo, wAgentCodeIn, wRefNo, wCurDateTime, wCheckOutDateTime, wCustomerRid, wAmountHKD, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wCageCodeIn, wCounter, wStatus, wSettleCurrCode 
		FROM arch.vwSpecialIOUTran AS vsit
	),
	TmpAllIOUTran as (
		Select 'IOU' as wTableType, wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCheckOutDateTime, e.wCustomerRid, 
			CONVERT(NUMERIC(18,4),e.wAmount) as wAmount, CONVERT(NUMERIC(18,4),(e.wAmount - e.wTotSetAmt)) as wOustandingAmount,
			e.wRemark, e.wCreditDay, e.wOrgDate, e.wTranType as wCheckTranType, e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
			(datediff(day, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate)+1-e.wCreditDay) as wExpireDay,e.wCurrCode,
			e.wCageCodeIn, mc.wCName AS wCageCName, e.wCounter
			From cteAllIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn		
			INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = e.wCageCodeIn	
		WHERE
			e.wTranType In ('IO','CIO','SO','PO')  
			And (e.wStatus = 'O' Or 
					e.RowId In (Select wIOURid from cteAllCapitalTranFreezeDtl Where wIOUType ='IOU'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And (@pMType = 'IOU' AND (ISNULL(@pWithRefNo,'') ='' Or e.wRefNo = @pWithRefNo))
			AND (@pCageCodeIn = '' OR e.wCageCodeIn = mc.wCageCodeIn)

		Union all
		Select 'SP' as wTableType, e.wType as wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCheckOutDateTime, e.wCustomerRid, 
				CONVERT(NUMERIC(18,4),e.wAmountHKD) as wAmount, CONVERT(NUMERIC(18,4),(e.wAmountHKD - e.wTotSetAmt)) as wOustandingAmount,
				e.wRemark, e.wCreditDay, e.wOrgDate, (CASE WHEN e.wTranType In ('SO','TSO','CWO') THEN 'SO' ELSE e.wTranType END) as wCheckTranType,
				e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
				(datediff(day, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate)+1-e.wCreditDay) as wExpireDay,e.wSettleCurrCode AS wCurrCode,
				e.wCageCodeIn, mc.wCName AS wCageCName, e.wCounter
			From cteAllSpecialIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
			INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = e.wCageCodeIn	
		WHERE
			(@sSHRInterfaceOn = 'Y' Or @pIncludeSpecial = 'Y')
			And e.wType = @pMType
			And e.wTranType In ('IO','CIO','SO','TSO','CWO')  
			And (e.wStatus = 'O' Or
					 e.RowId In (Select wIOURid from cteAllCapitalTranFreezeDtl Where wIOUType ='SP'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)		
			And  (ISNULL(@pWithRefNo,'') ='' Or e.wRefNo = @pWithRefNo)	
			AND (@pCageCodeIn = '' OR e.wCageCodeIn = mc.wCageCodeIn)
	)
	Insert into #sIOULst
		SELECT cg.wShortName as wCompShortName, 
				ag.wAgentCode, ag.wCName AS wAgentCName, ag.wAgentCode_Display, e.wCurDateTime, isnull(mc.wCustCName,'') as  wBorrower, e.wIOURid, e.wIOUType, e.wRefNo, 
				e.wAmount, e.wOustandingAmount, isnull(fd.wFreezeAmt,0) as wFreezeAmount,
				e.wRemark, e.wCreditDay, (datediff(day, Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)),getdate())+1) as wDaysPassed, e.wTranType, u.wCName AS wUserName, '',e.wCurrCode,
				e.wCageCodeIn, cg.wCName AS wCageCName, e.wCounter
			FROM
				TmpAllIOUTran e
				inner join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn =e.wAgentCodeIn
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wLvlAgentCodeIn 
				Left Join mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo
				LEFT JOIn mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = e.wCageCodeIn
				Left Join mCustomer mc WITH (NOLOCK)  on mc.RowID = e.wCustomerRid
				Left Join mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
				Left Join 
					(Select wIOUType, wIOURefNo, sum(wFreezeAmt) as wFreezeAmt From #sFreezeIOU Group by wIOUType, wIOURefNo) as fd 
					ON fd.wIOUType = e.wIOUType And fd.wIOURefNo = e.wRefNo
			WHERE
				--(@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
				-- wExpireDay >0
				-- And 
					((e.wTableType = 'IOU' And (e.wTranType In ('IO','CIO') or  
						(e.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null))
					Or
					(e.wTableType = 'SP' And (e.wTranType In ('IO','CIO') or  
						(e.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)))	
					And (c.wLocationGrp = @pLocationGrp)
			ORDER BY ag.wAgentCode, e.wCurDateTime				        
	---- Add Freeze Record
	Insert into #sIOULst(wCompShortName, wAgentCode, wAgentCName, wAgentCode_Display,wCurDateTime, wBorrower, wIOURid, wIOUType, wRefNo, wAmount, wOustandingAmount, wFreezeAmount, wRemark, wCreditDay, wDaysPassed, wTranType,
		wUserName, wRecType, wCurrCode)
		Select '' as wCompShortName, fd.wAgentCode, fd.wAgentCName, fd.wAgentCode_Display, null as wCurDateTime, '' as wBorrower, wIOURid as wIOURid, fd.wIOUType, fd.wIOURefNo, 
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
     IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran
END









GO
