SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_SpecialIOUStatusDtl]
(
	-- this is use for 查數易, IOU Detail Popup		
	/*		
		exec spqGetAgentSummary_SpecialIOUStatusDtl '1000010180', 0, '', 'Y', 'N', 'Y', 'N', 'Y'	--AA1
		exec spqGetAgentSummary_SpecialIOUStatusDtl '1000010180', 0, '', 'Y', 'N', 'Y', 'N', 'F'	--AA1
		exec spqGetAgentSummary_SpecialIOUStatusDtl '1000010180', 0, '', 'Y', 'N', 'Y', 'N', 'C'	--AA1
	*/
	@pAgentCodeIn as varchar(18),
	@pCompNo as int,
	@pTranType as varchar(5),
	@pWithDownLv as varchar(1),
	@pIsExpire as varchar(1),
	@pShow2ndShareIOU as varchar(1),
	-- 查數易, 'Y' - if Search Agent is level 1, 'N' if Check Agent > level 1
	@pIsSHRMode as varchar(1) = 'N',
	@pType as varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON
 --    Clone for VS get DataStructure ------
 --   DECLARE @sRtnLst TABLE
 --   (
 --   	RowID			BIGINT,
	--	wSiteName			NVARCHAR(50),
	--	wCompShortName		NVARCHAR(20),
	--	--wHasIOUBonusHold	NVARCHAR(1),
	--	wAgentCode		NVARCHAR(20),
	--	wAgentCName		NVARCHAR(30),
	--	wCheckOutDateTime	datetime,
	--	wCurDateTime	datetime,
	--	wBorrower		NVARCHAR(30),
	--	wRefNo			NVARCHAR(15),
	--	wAmount			numeric(18,4) DEFAULT 0,
	--	wPendingAmount	numeric(18,4) DEFAULT 0,
	--	wRemark			NVARCHAR(500),
	--	wCreditDay		int DEFAULT 0,
	--	wDaysPassed		int DEFAULT 0,
	--	wTranType		NVARCHAR(5),
	--	wUserName		NVARCHAR(30),
	--	wCageCName		NVARCHAR(30)
	--);
	--Select * from @sRtnLst; return;
    -- End ---------------------------------------
  

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )    
      
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
	--	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' AND @pIsSHRMode = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
				Where (@pWithDownLv = 'Y' Or (@pWithDownLv = 'N' And wAgentCodeIn=@pAgentCodeIn))
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth='' 
						And (@pWithDownLv = 'Y' Or (@pWithDownLv = 'N' And wAgentCodeIn=@pAgentCodeIn))
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Set @sCutOffDate = CONVERT(date, Getdate())
	--Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
	--	From eIOUPenalty ip 
	--	Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
	--		  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	;With TmpAllIOUTran as (
		Select e.wSite, e.wCompNo, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wCustomerRid, convert(NUMERIC(18,4), e.wAmountHKD) as wAmount, 
			convert(NUMERIC(18,4), (e.wAmountHKD - e.wTotSetAmtHKD)) as wPendingAmount,
			e.wRemark, e.wCreditDay, e.wOrgDate, e.wTranType as wCheckTranType, e.wTranType, e.wUpdBy, va.wLvlAgentCodeIn,
			(datediff(day, CONVERT(date, isnull(e.wCheckOutDateTime,GETDATE())), @sCutOffDate)+1-e.wCreditDay) as wExpireDay,wCheckOutDateTime,e.wCageCodeIn
			From eSpecialIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn			
		WHERE
			e.wTranType In ('IO','CIO','SO','TSO','CWO')  
			And e.wStatus = 'O'
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And e.wType=@pType
		
	)
	,cteIOUBonusHold as (
		SELECT 
			rtd.wIOURefNo, 'Y' AS 'wHasIOUBonusHold'
		FROM
			eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			eIOUBonus iouB ON iouB.wRollTranNo = rtd.wTranNo
		INNER JOIN
			eRollTran rt ON rtd.wTranNo = rt.wTranNo 
		WHERE
			iouB.wStatus='H'
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
		GROUP BY
			rtd.wIOURefNo
	)
	--select * from TmpAllIOUTran 
		--Where (@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
	SELECT ROW_NUMBER() OVER (ORDER BY ag.wAgentCode, e.wCheckOutDateTime) AS RowID,isNull(ML.wTitle ,'') as wSiteName,
			c.wShortName as wCompShortName, 
			ag.wAgentCode, ag.wCName AS wAgentCName, e.wCheckOutDateTime, isnull(mc.wCustCName,'') as  wBorrower, e.wRefNo, e.wAmount, e.wPendingAmount,
			e.wRemark, e.wCreditDay, (datediff(day, Convert(date, isnull(e.wCheckOutDateTime,GETDATE())),getdate())+1) as wDaysPassed, e.wTranType, u.wCName AS wUserName,e.wCurDateTime,
			mcg.wCName AS wCageCName
        FROM
			TmpAllIOUTran e
			inner join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn =e.wAgentCodeIn
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wLvlAgentCodeIn 
			Left Join mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo

			Left Join mCustomer mc WITH (NOLOCK)  on mc.RowID = e.wCustomerRid
			Left Join mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
			LEFT Join mLookUp as ML on e.wSite=ml.wCode and ML.wType='IOUSITE'
			LEFT JOIN dbo.mCage mcg WITH (NOLOCK) ON mcg.wCageCodeIn = e.wCageCodeIn
		WHERE
			(@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
			And (@pTranType = '' Or e.wCheckTranType = @pTranType)
			And 
				(ag2.wShareLevel = ag.wShareLevel or ag2.wShareLevel is null)
				
        Order by 
			ag.wAgentCode, e.wCheckOutDateTime desc

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	
END





GO
