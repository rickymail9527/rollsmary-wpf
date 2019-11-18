SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_IOUStatusDtl2]
(
	-- this is use for 查數易, IOU Detail Popup		
	/*		
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010039', 0, '', 'Y', 'N', 'Y', 'N', 'N', 'macau'	-- Z
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010039', 10, 'CIO', 'Y', 'Y', 'Y', 'N', 'macau'	-- Z
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010016', 0, '', 'Y', 'Y', 'Y', 'Y', 'macau'	-- A
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010180', 0, '', 'Y', 'Y', 'Y', 'Y', 'macau'	-- AA1
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010600', 0, '', 'Y', '', 'Y', 'N', 'macau'	-- ZX1
		exec spqGetAgentSummary_IOUStatusDtl2 '1000010600', 0, '', 'Y', '', 'N', 'N', 'macau'	-- ZX1
	*/
	@pAgentCodeIn as varchar(14),
	@pCompNo as int,
	@pCageCodeIn as varchar(14),
	@pTranType as varchar(5),
	@pWithDownLv as varchar(1),
	@pIsExpire as varchar(1),
	@pShow2ndShareIOU as varchar(1),
	-- 查數易, 'Y' - if Search Agent is level 1, 'N' if Check Agent > level 1
	@pIsSHRMode as varchar(1) = 'N',
	@pIOUType as varchar(5), -- IOUType ='IOU' show IOU tran, ='CH' show cash, '' show both
	@pLocation as varchar(50) ='macau'
	,@pYear AS VARCHAR(4)
	,@pMonth AS VARCHAR(2)
)
AS
BEGIN

	SET NOCOUNT ON
    -- Clone for VS get DataStructure ------
 --   DECLARE @sRtnLst TABLE
 --   (
 --   	RowID			BIGINT,
	--	wCompName		NVARCHAR(20),
	--	wCageCName		NVARCHAR(20), --Mod by Ivan Tsang 2017/02/23
	--	wHasIOUBonusHold	NVARCHAR(1),
	--	wAgentCode		NVARCHAR(20),
	--	wAgentCName		NVARCHAR(50),
	--	wCurDateTime	datetime,
	--	wBorrower		NVARCHAR(30),
	--	wRefNo			VARCHAR(15),
	--	wAmount			numeric(18,4) DEFAULT 0,
	--	wPendingAmount	numeric(18,4) DEFAULT 0,
	--	wCurrCode		VARCHAR(3),
	--	wRemark			NVARCHAR(500),
	--	wCreditDay		int DEFAULT 0,
	--	wDaysPassed		int DEFAULT 0,
	--	wTranType		VARCHAR(5),
	--	wUpdByCName		NVARCHAR(30)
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
      
	--find shift?
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	--Select @sYearMth=wYear+wMonth from mSettlePeriod s
	--	inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
	--	on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
	SET @sYearMth = @pYear + @pMonth

	--	
	--Dont know what IsSHRMOde is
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

	--seems the sTmplevelList will contain the agentcode list (pWithdownlv = y -> find all agents with hierarchy, 
	-- if pWithdownlv = n -> only find the that agent from the parameter)

    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	--------------------------------------------------------------------------------------------------------------------------------
	--Find all the Penalty amount for that agent
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Set @sCutOffDate = CONVERT(date, Getdate())
	--Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
	--	From eIOUPenalty ip 
	--	Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
	--		  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	--Get IOU tran records based on the criteria
	;With cteAllIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurDateTime, wCurrCode, wCustomerRid, wAmount, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wIOUType, wCheckOutDateTime, wStatus  
		FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurDateTime, wCurrCode, wCustomerRid, wAmount, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wIOUType, wCheckOutDateTime, wStatus   
		FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurDateTime, wSettleCurrCode, wCustomerRid, wAmountHKD, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wIOUType, wType, wStatus 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurDateTime, wSettleCurrCode, wCustomerRid, wAmountHKD, wTotSetAmt,
		wRemark, wCreditDay, wOrgDate, wTranType, wUpdBy, wIOUType, wType, wStatus  
		FROM arch.vwSpecialIOUTran AS vsit
	),
	TmpAllIOUTran as (
		Select 'I' as wType, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wRefNo, 
        	wCurDateTime = ISNULL(e.wCheckOutDateTime, e.wCurDateTime), 
			e.wCurrCode,
        	e.wCustomerRid, convert(NUMERIC(18,4), e.wAmount) as wAmount, 
			convert(NUMERIC(18,4), (e.wAmount - e.wTotSetAmt)) as wPendingAmount,
			e.wRemark, e.wCreditDay, e.wOrgDate, e.wTranType as wCheckTranType, e.wTranType, e.wUpdBy,
			(datediff(day, CONVERT(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)), @sCutOffDate)+1-e.wCreditDay) as wExpireDay, wIOUType
			From cteAllIOUTran e
        	--inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn			
		WHERE
			e.wTranType In ('IO','CIO','SO','PO')  
			And e.wStatus = 'O'
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And (@pCageCodeIn = 0 Or e.wCageCodeIn = @pCageCodeIn)
			AND e.wAgentCodeIn = @pAgentCodeIn
			
					
			--				and (@pIOUType='1' OR 
			--@pIOUType='IOU' OR e.wIOUType = 'IOU')
			--and (@pIOUType='1' OR @pIOUType='CH' OR e.wIOUType = 'CH')
			
			
		Union all

		--get special IOU tran records based on citeria
		Select 'SP' as wType, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wRefNo, e.wCurDateTime, e.wSettleCurrCode AS wCurrCode,
		e.wCustomerRid, e.wAmountHKD as wAmount, (e.wAmountHKD - e.wTotSetAmt) as wPendingAmount,
				e.wRemark, e.wCreditDay, e.wOrgDate, (CASE WHEN e.wTranType In ('SO','TSO') THEN 'SO' ELSE e.wTranType END) as wCheckTranType,
				e.wTranType, e.wUpdBy,
				(datediff(day, CONVERT(date, e.wCurDateTime), @sCutOffDate)+1-e.wCreditDay) as wExpireDay, wIOUType
			From cteAllSpecialIOUTran e
        	--inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
		WHERE
			@sSHRInterfaceOn = 'Y'        	
			And e.wType In ('F','Y','C')
			And e.wTranType In ('IO','CIO','SO','TSO','CWO')  
			And e.wStatus = 'O'	
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)	
			And (@pCageCodeIn = 0 Or e.wCageCodeIn = @pCageCodeIn)
			AND e.wAgentCodeIn = @pAgentCodeIn
			--				and (@pIOUType='1' OR 
			--@pIOUType='IOU' OR e.wIOUType = 'IOU')
			--and (@pIOUType='1' OR @pIOUType='CH' OR e.wIOUType = 'CH')
			
			
	)

	--select * from TmpAllIOUTran
	--Bonus IOU?
	,cteAllRollTranDtl AS
	(
		Select vrtd.RowID, vrtd.wTranNo, vrtd.wIOURefNo from arch.vwRollTranDtl vrtd WITH (nolock)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=vrtd.RowID
		UNION ALL
		Select rtd.RowID, rtd.wTranNo, ertdi.wIOURefNo from dbo.eRollTranDtl rtd WITH (nolock)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=rtd.RowID
	),
	cteAllIOUBonus AS (
	   SELECT wRollTranNo, wStatus FROM dbo.eIOUBonus AS eib
	   UNION ALL
	   SELECT wRollTranNo, wStatus FROM arch.vwIOUBonus AS vib
     )
	,cteIOUBonusHold as (
		SELECT 
			rtd.wIOURefNo, 'Y' AS 'wHasIOUBonusHold'
		FROM
			cteAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			cteAllIOUBonus iouB ON iouB.wRollTranNo = rtd.wTranNo
		WHERE
			iouB.wStatus='H'
		GROUP BY
			rtd.wIOURefNo
	)
	--select * from TmpAllIOUTran 
		--Where (@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
	SELECT --e.wIOUType,
		ROW_NUMBER() OVER (ORDER BY ag.wAgentCode, e.wCurDateTime) AS RowID,
			wCompName = c.wCName, wCageCodeIn = cg.wCName, ISNULL(iouBH.wHasIOUBonusHold,'') AS wHasIOUBonusHold,
			ag.wAgentCode, ag.wCName AS wAgentCName, e.wCurDateTime, isnull(mc.wCustCName,'') as  wBorrower, e.wRefNo, e.wAmount, e.wPendingAmount,e.wCurrCode,
			e.wRemark, e.wCreditDay, (datediff(day, Convert(date, e.wCurDateTime),getdate())+1) as wDaysPassed, e.wTranType, wUpdByCName = u.wCName
        FROM
			TmpAllIOUTran e
			inner join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn =e.wAgentCodeIn
			--inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wLvlAgentCodeIn 
			Left Join mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo
			Left Join mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = e.wCageCodeIn
			Left Join cteIOUBonusHold iouBH ON e.wType='I' And iouBH.wIOURefNo = e.wRefNo
			Left Join mCustomer mc WITH (NOLOCK)  on mc.RowID = e.wCustomerRid
			Left Join mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
		WHERE
			--(@pIsExpire = '' Or (@pIsExpire ='Y' And wExpireDay >0) Or (@pIsExpire ='N' And wExpireDay <=0))	
			--And (@pTranType = '' Or e.wCheckTranType = @pTranType)
			--And 
			--	((e.wType = 'I' And (e.wTranType In ('IO','CIO') or  
			--		(e.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null or @pShow2ndShareIOU = 'Y'))
			--	Or
			--	(e.wType = 'SP' And (e.wTranType In ('IO','CIO') or  
			--		(e.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null or @pShow2ndShareIOU = 'Y')))
			--AND
            	(@pIOUType='' OR e.wIOUType = @pIOUType)
			And
				(c.wLocation = @pLocation OR @pLocation = '') 
		
		
        Order by 
			ag.wAgentCode, e.wCurDateTime desc
	
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END




GO
