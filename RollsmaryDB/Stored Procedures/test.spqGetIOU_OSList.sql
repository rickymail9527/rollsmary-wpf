SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetIOU_OSList]
(
	/* Show All Outstanding IOU And Freeze IOU
		exec test.spqGetIOU_OSList 0, '1600030929', '', 'N','Y', ''  --- BB113	
	*/
	@pCompNo int,
	@pAgentCodeIn varchar(18),
	@pDnAgentCodeIn varchar(18) = '',
	@pIncludeSpecial nvarchar(1) = 'N',	
	@pIsExpire nvarchar(1) = '',
	@pWithRefNo nvarchar(15) = ''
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
		wAmount			numeric(18,4) DEFAULT 0,
		wOustandingAmount	numeric(18,4) DEFAULT 0,
		wFreezeAmount	numeric(18,4) DEFAULT 0,
		wRemark			NVARCHAR(500),
		wCreditDay		int DEFAULT 0,
		wDaysPassed		int DEFAULT 0,
		wTranType		NVARCHAR(5),
		wUserName		NVARCHAR(30)
	);
	Select * from @sRtnLst; return;
	*/

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaltMainCompNo int
	Declare @sYearMth nvarchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wShareLevel int
    )    
	--- Get AgentCodeIn, otherwise can find info
	IF (@pAgentCodeIn = '' And @pWithRefNo != '') BEGIN
		SET @pAgentCodeIn = (Select wAgentCodeIn From eIOUTran Where wTranType like '%O%' And wRefNo = @pWithRefNo)
	END
	---
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)		
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaltMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaltMainCompNo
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
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty float 
	Set @sCutOffDate = CONVERT(date, Getdate())
	/*
		Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
			From eIOUPenalty ip 
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	*/
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	;With TmpAllIOUTran as (
		Select 'IOU' as wTableType, 'IOU' as wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCustomerRid, 
			convert(numeric, e.wAmount) as wAmount, convert(numeric, (e.wAmount - e.wTotSetAmt)) as wOustandingAmount,
			e.wRemark, e.wCreditDay, e.wOrgDate, e.wTranType as wCheckTranType, e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
			(datediff(day, CONVERT(date, e.wCurDateTime), @sCutOffDate)+1-e.wCreditDay) as wExpireDay
			From eIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn			
		WHERE
			e.wTranType In ('IO','CIO','SO')  
			And (e.wStatus = 'O' Or 
					e.RowId In (Select wIOURid from eCapitalTranFreezeDtl Where wIOUType ='IOU'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And (@pWithRefNo ='' Or e.wRefNo = @pWithRefNo)
			
		Union all
		Select 'SP' as wTableType, 'SP_' + e.wType as wIOUType, e.RowID as wIOURid, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCustomerRid, e.wAmount, 
				(e.wAmount - e.wTotSetAmt) as wOustandingAmount,
				e.wRemark, e.wCreditDay, e.wOrgDate, (CASE WHEN e.wTranType In ('SO','TSO') THEN 'SO' ELSE e.wTranType END) as wCheckTranType,
				e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
				(datediff(day, CONVERT(date, e.wCurDateTime), @sCutOffDate)+1-e.wCreditDay) as wExpireDay
			From eSpecialIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
		WHERE
			(@sSHRInterfaceOn = 'Y' Or @pIncludeSpecial = 'Y')
			And e.wType In ('F','Y')
			And e.wTranType In ('IO','CIO','SO','TSO')  
			And (e.wStatus = 'O' Or
					 e.RowId In (Select wIOURid from eCapitalTranFreezeDtl Where wIOUType ='SP'))
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)		
			And (@pWithRefNo ='' Or e.wRefNo = @pWithRefNo)				
	)
	--	Where (@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))		
	SELECT ROW_NUMBER() OVER (ORDER BY ag.wAgentCode, e.wCurDateTime) AS RowID,
			c.wShortName as wCompShortName, 
			ag.wAgentCode, ag.wCName AS wAgentCName, e.wCurDateTime, isnull(mc.wCustCName,'') as  wBorrower, e.wIOURid, e.wIOUType, e.wRefNo, 
			e.wAmount, e.wOustandingAmount, isnull(fd.wFreezeAmt - fd.wSettleAmt, 0) as wFreezeAmount,
			e.wRemark, e.wCreditDay, (datediff(day, Convert(date, e.wCurDateTime),getdate())+1) as wDaysPassed, e.wTranType, u.wCName AS wUserName
        FROM
			TmpAllIOUTran e
			inner join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn =e.wAgentCodeIn
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wLvlAgentCodeIn 
			Left Join mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo
			Left Join mCustomer mc WITH (NOLOCK)  on mc.RowID = e.wCustomerRid
			Left Join mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
			Left Join eCapitalTranFreezeDtl fd WITH (NOLOCK) ON fd.wIOUType = e.wIOUType And fd.wIOURefNo = e.wRefNo
		WHERE
			--(@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
			-- wExpireDay >0
			-- And 
				((e.wTableType = 'IOU' And (e.wTranType In ('IO','CIO') or  
					(e.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null))
				Or
				(e.wTableType = 'SP' And (e.wTranType In ('IO','CIO') or  
					(e.wTranType IN ('SO','TSO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)))			
        Order by 
			ag.wAgentCode, e.wCurDateTime desc
						
END



GO
