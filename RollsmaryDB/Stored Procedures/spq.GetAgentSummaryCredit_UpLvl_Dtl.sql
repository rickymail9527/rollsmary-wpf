SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetAgentSummaryCredit_UpLvl_Dtl]
(
	/*
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '1000010180','Y'
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '1000010266'
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '3000010218'
		
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '1000010181'
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '1000014967'
		exec spq.GetAgentSummaryCredit_UpLvl_Dtl '1000010291'
		
		
	*/
	
	@pAgentCodeIn	    varchar(14) = null,
	@pIsUpAgent			VARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
)
AS
BEGIN
	SET NOCOUNT ON	
    --SET FMTONLY OFF
	
	CREATE table #sTmpLevelList (		
		wAgentCodeIn			varchar(14),
		wLvlAgentCodeIn			varchar(14),
		wLevel					int,
        wIsShare				BIT,
        wShareLevel				INT DEFAULT 1,
		wGroupHasCapital		BIT
	);
	
	/*
	Declare  @Rtn table(
		RowID					BIGINT,
		wSite					NVARCHAR(30) ,
		wCompName				NVARCHAR(30) , 
		wCageCName				NVARCHAR(30), 
		wAgentCodeIn			VARCHAR(14) , 
		wAgentCodeIn_Display	VARCHAR(14) , 
		wAgentCode				NVARCHAR(20) , 
		wAgentCode_Display		NVARCHAR(40) , 
		wAgentCName				NVARCHAR(30) , 
		wFreezeAgentCode		NVARCHAR(20) , 
		wFreezeAgentCName		NVARCHAR(30) , 
		wCurDateTime			DATETIME,
		wCheckOutDateTime		DATETIME,
		wRefNo					VARCHAR(15) , 
		wIOUType				VARCHAR(5) , 
		wType					VARCHAR(10) , 
		wTranType				VARCHAR(5) , 
		wBorrower				NVARCHAR(100) , 
		wCurrCode				VARCHAR(3) , 
		wAmount					NUMERIC(18,4),
		wOutstanding			NUMERIC(18,4),
		wDaysPassed				INT,
		wRemark					NVARCHAR(500) , 
		wCreditDay				INT,
		wIsNormalM				VARCHAR(1),
		wIsCheckOut				VARCHAR(1),
		wIsFreeze				VARCHAR(1),
		wUpdBy					VARCHAR(30),
		wDaysLeft				INT	
	);
	SELECT * FROM @Rtn
	--*/
	
	--CREATE   table #Rtn(
	--	wCompName				NVARCHAR(30) , 
	--	wAgentCodeIn			VARCHAR(14) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					VARCHAR(15) , 
	--	wIOUType				VARCHAR(5) , 
	--	wType					VARCHAR(10) , 
	--	wTranType				VARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				VARCHAR(3) , 
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				VARCHAR(1),
	--	wIsCheckOut				VARCHAR(1),
	--	wIsFreeze				VARCHAR(1),
	--	wUpdBy					VARCHAR(30)

	--);
    ---------------------------------------------------------------------
    
    DECLARE @sCurrentDate DATETIME=GETDATE(),  @sYearMth varchar(6)
    DECLARE @sAgentCodeIn	varchar(14), @sShareLevel INT
       
	
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'	    
	SELECT @sYearMth=max(wYear+wMonth) FROM mSettlePeriod s
		inner Join (SELECT Max(wDate) as wDate FROM eCompShift WHERE wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	 
		SET @sSHRInterfaceOn = 'Y';
	END
	SELECT 
		@sAgentCodeIn = wLvlAgentCodeIn  
	FROM 
		mAgentLevel 
	WHERE 
		wAgentCodeIn =  @pAgentCodeIn AND wAgentLevel = 1
	
	IF (@pIsUpAgent = 'N') BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END
    ----------------------------------------------------------------------------
	-- SHR_MODE ---------------------------------------------------------------- 
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel, wIsShare, wShareLevel, wGroupHasCapital
		FROM 
			dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,0,'Y') vs 
	END 
	ELSE BEGIN
		
		INSERT INTO #sTmpLevelList	
			--Select wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM mAgentLevel WHERE wLvlAgentCodeIn = @sAgentCodeIn
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel, wIsShare, wShareLevel, wGroupHasCapital
		FROM
			dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@sAgentCodeIn,0,'N') vs 
	END 
    
/*
	UPDATE
    	al
    SET
    	al.wGroupHasCapital = sub.wGroupHasCapital
    FROM
		#sTmpLevelList al 
	INNER join
		(SELECT wAgentCodeIn,wGroupHasCapital FROM mAgentLevel WHERE  wExpireYearMth ='' GROUP BY wAgentCodeIn,wGroupHasCapital) sub ON al.wAgentCodeIn = sub.wAgentCodeIn 
*/
    SELECT @sShareLevel = a.wShareLevel FROM mAgent a WHERE wAgentCodeIn = @sAgentCodeIn   
--Select * from #sAfterRtnList order by wRefNo
--Select * from @sCompList
--Select * from @sAgentList
--select * from #sTmpLevelList
--SELECT * FROM cteSubShareHolder
--RETURN;
    ---------------------------------------------------------------------
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

   ;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wAgentCodeIn, wStartDate, wCurrCode, wFreezeAmt, wSettleAmt , wFreezeAmtHKD, wSettleAmtHKD, wEndDate,
		wIOUAgentCodeIn, wIOURefNo, wIOURid, wIOUType
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wStartDate, wCurrCode, wFreezeAmt, wSettleAmt , wFreezeAmtHKD, wSettleAmtHKD, wEndDate,
		wIOUAgentCodeIn, wIOURefNo, wIOURid, wIOUType 
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),
	cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wRefNo, wIOUType, wTranType, wCustomerRid, wCurrCode,
		  wAmount, wRateType, wFxRate, wTotSetAmt, wRemark, wCreditDay, wUpdBy, wCompNo, wCageCodeIn, wStatus, wAmountHKD,
		  wTotSetAmtHKD
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wCurDateTime, wRefNo, wIOUType, wTranType, wCustomerRid, wCurrCode,
		  wAmount, wRateType, wFxRate, wTotSetAmt, wRemark, wCreditDay, wUpdBy, wCompNo, wCageCodeIn, wStatus, wAmountHKD,
		  wTotSetAmtHKD 
		  FROM arch.vwIOUTran AS vit WITH (nolock)
	),
	cteIOU AS (
			--NORMAL Marker 
   			-- 2014年8月, 津津email話唔洗分係咪股本單, 過股本就供上上線
			SELECT
				wSite = '',
				wCompName = mc.wCName,
				wCageCName = cg.wCName,
				iou.wAgentCodeIn,
				wAgentCodeIn_Display = ag.wAgentCodeIn,
				ag.wAgentCode,
				ag.wAgentCode_Display,
				wAgentCName = ag.wCName ,
				wFreezeAgentCode = '',
				wFreezeAgentCName = '',
				wCurDateTime =ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime),
				wCheckOutDateTime =ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime),
				iou.wRefNo,
				wIOUType,
				wType = 'N',
				wTranType = iou.wTranType,
				iou.wCustomerRid,
				iou.wCurrCode,
				wAmount = iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN scr.wFxRate ELSE iou.wFxRate END,
				wOutstanding = (iou.wAmount - ISNULL(iou.wTotSetAmt, 0)) * CASE WHEN iou.wRateType = 'D' THEN scr.wFxRate ELSE iou.wFxRate END,
				wDaysPassed = (datediff(day, Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)),getdate())+1),
				iou.wRemark,
				iou.wCreditDay,
				wIsNormalM = 'Y',
				wIsCheckOut = 'Y',
				wIsFreeze = 'N',
				iou.wUpdBy
			FROM
					cteAllIOUTran iou		
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo = mc.wCompNo
				LEFT JOIN mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN #sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
				

			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND
				(iou.wIOUType ='IOU' OR iou.wIOUType='CH')
			--AND 
			--	(@pLocation='' or mc.wLocation = @pLocation)
			
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) != 0) 

			UNION 
			--Special Macker !SO
			SELECT
				wSite = lk.wTitle,
				wCompName = mc.wCName,
				wCageCName = cg.wCName,
				iou.wAgentCodeIn,
				wAgentCodeIn_Display = ag.wAgentCodeIn,
				ag.wAgentCode,
				ag.wAgentCode_Display,
				wAgentCName = ag.wCName,
				wFreezeAgentCode = '',
				wFreezeAgentCName = '',
				wCurrDateTime = ISNULL(iou.wCheckOutDateTime,GETDATE()) ,
				wCheckOutDateTime = iou.wCheckOutDateTime ,
				iou.wRefNo,
				wIOUType =  CASE WHEN iou.wType = 'F' THEN 'FIOU' ELSE 'YIOU' END,
				iou.wType,
				iou.wTranType,
				iou.wCustomerRid,
				wCurrCode = iou.wSettleCurrCode,
				wAmount = iou.wAmountHKD,
				wOutstanding = (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
				wDaysPassed = (datediff(day, Convert(date, ISNULL(iou.wCheckOutDateTime,getdate())),getdate())+1),
				iou.wRemark,
				iou.wCreditDay,
				wIsNormalM = 'N',
				wIsCheckOut = CASE WHEN wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END ,
				wIsFreeze = 'N',
				iou.wUpdBy
			FROM
					eSpecialIOUTran iou		
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo =mc.wCompNo
				LEFT JOIN mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN
					 mLookup lk on lk.wCode=iou.wSite  and lk.wType IN ('IOUSITE','F_GAMESITE')

			WHERE		
				RIGHT(iou.wTranType, 1) = 'O'
			AND
				iou.wStatus = 'O' 
			AND
				(iou.wType ='F' OR iou.wType='Y')
			AND 
				(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)!= 0) 
			
			UNION
			--Freeze
			SELECT 
				wSite = '',
				wCompName = '',
				wCageName = '',
				--wAgentCodeIn = ecf.wIOUAgentCodeIn,
				wAgentCodeIn = ecf.wAgentCodeIn,
				wAgentCodeIn_Display = ag.wAgentCodeIn,
				ag.wAgentCode,
				ag.wAgentCode_Display,
				wAgentCName = ag.wCName,
				wFreezeAgentCode = ag2.wAgentCode,
				wFreezeAgentCName = ag2.wCName,
				wCurrDateTime = ecf.wStartDate,
				wCheckOutDateTime = ecf.wStartDate,
				wRefNo = ecf.wIOURefNo,
				wIOUType = 'FM',
				wType = 'N',
				wTranType = '',
				wCustomerRid = -1 ,
				ecf.wCurrCode,
				wAmount = ecf.wFreezeAmt * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN scr.wFxRate ELSE ISNULL(iou.wFxRate,spiou.wFxRate) END,
				wOutStanding = (ecf.wFreezeAmt-ecf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN scr.wFxRate ELSE ISNULL(iou.wFxRate,spiou.wFxRate) END,
				wDaysPassed = 0 ,
				wRemark = '',
				wCreditDay = 0,
				wIsNormalM = 'N',
				wIsCheckOut = 'Y',
				wIsFreeze = 'Y',
				wUpdBy = -1
			FROM
					cteAllCapitalTranFreezeDtl  ecf
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = ecf.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = ecf.wIOUAgentCodeIn
				INNER JOIN
					mAgent ag2 on ag2.wAgentCodeIn = ecf.wAgentCodeIn 
				LEFT JOIN 
					#sCurrRate scr ON ecf.wCurrCode = scr.wCurrCode
				LEFT JOIN
					cteAllIOUTran iou ON ecf.wIOURefNo = iou.wRefNo AND ecf.wIOURid = iou.RowID
				LEFT JOIN
					dbo.eSpecialIOUTran spiou ON ecf.wIOURefNo = spiou.wRefNo AND ecf.wIOURid = spiou.RowID
				WHERE
					ecf.wEndDate IS NULL
				AND 
					(ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD) != 0
				AND 
					ecf.wIOUType = 'IOU'
				
			)
			
	SELECT ROW_NUMBER() OVER(ORDER BY iou.wRefNo ) as RowID,
			iou.wSite,
			iou.wCompName, 
			iou.wCageCName,
			iou.wAgentCodeIn, 
			iou.wAgentCodeIn_Display,
			iou.wAgentCode, 
			iou.wAgentCode_Display, 
			iou.wAgentCName, 
			iou.wFreezeAgentCode,
			iou.wFreezeAgentCName,
			iou.wCurDateTime,
			iou.wCheckOutDateTime,
			iou.wRefNo, 
			iou.wIOUType, 
			iou.wType, 
			iou.wTranType, 
			wBorrower = mc.wCustCName, 
			iou.wCurrCode, 
			iou.wAmount,
			iou.wOutstanding,
			iou.wDaysPassed,
			iou.wRemark, 
			iou.wCreditDay,
			iou.wIsNormalM,
			iou.wIsCheckOut,
			iou.wIsFreeze,
			wUpdBy = mu.wCName,
		    (iou.wCreditDay - iou.wDaysPassed) AS wDaysLeft
	 FROM 
		cteIOU iou
	LEFT JOIN 
		mCustomer mc on iou.wCustomerRid=mc.RowID 
	LEFT JOIN 
		mUsr mu on iou.wUpdBy = mu.RowID

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END

GO
