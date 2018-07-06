SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetCreditControlAgent_UpLvl_Dtl]
(
	/*
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010180','Y'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010266'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '3000010218'
		
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010181'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000014967'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010291'
		
		exec [spq].[GetCreditControlAgent_UpLvl_Dtl] '1000010180','Y'
		
	*/
	
	@pAgentCodeIn	    varchar(14) = null,
	@pIsUpAgent			VARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
)
AS
BEGIN
	SET NOCOUNT ON	
	
	CREATE table #sTmpLevelList (		
		wAgentCodeIn			varchar(14),
		wLvlAgentCodeIn			varchar(14),
		wLevel					int,
        wIsShare				BIT,
        wShareLevel				INT DEFAULT 1,
		wGroupHasCapital		BIT
	);
	
	--Declare  @Rtn table(
	--	RowID					BIGINT,
	--	wCompName				NVARCHAR(30) ,
	--  wCageCName				NVARCHAR(30) , 
	--	wSite					NVARCHAR(30) , 
	--	wAgentCodeIn			VARCHAR(14) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wFreezeAgentCode		NVARCHAR(20) , 
	--	wFreezeAgentCName		NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					VARCHAR(15) , 
	--	wIOUType				VARCHAR(5) , 
	--	wType					VARCHAR(10) , 
	--	wTranType				VARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				VARCHAR(3) , 
	--	wAmount					NUMERIC(18,4),
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				VARCHAR(1),
	--	wIsCheckOut				VARCHAR(1),
	--	wIsFreeze				VARCHAR(1),
	--	wUpdBy					VARCHAR(30)
	--);
	--SELECT * FROM @Rtn
	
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
   ;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wAgentCodeIn, wStartDate, wIOURefNo, wCurrCode, wFreezeAmt, wSettleAmt , wFreezeAmtHKD, wSettleAmtHKD,
		wIOUAgentCodeIn, wEndDate, wIOUType
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wStartDate, wIOURefNo, wCurrCode, wFreezeAmt, wSettleAmt , wFreezeAmtHKD, wSettleAmtHKD,
		wIOUAgentCodeIn, wEndDate, wIOUType 
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),	
	cteAllIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wIOUType, wTranType, wCustomerRid, wCurrCode, wAmountHKD, wTotSetAmtHKD,
		wRemark, wCreditDay, wUpdBy, wCurDateTime, wCompNo, wCageCodeIn, wStatus 
		FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wIOUType, wTranType, wCustomerRid, wCurrCode, wAmountHKD, wTotSetAmtHKD,
		wRemark, wCreditDay, wUpdBy, wCurDateTime, wCompNo, wCageCodeIn, wStatus 
		FROM arch.vwIOUTran AS vit
     ), 
	 cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wType, wTranType, wCustomerRid, wSettleCurrCode, wAmountHKD, wTotSetAmtHKD,
		wRemark, wCreditDay, wUpdBy, wSite, wCompNo, wCageCodeIn, wStatus
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCheckOutDateTime, wRefNo, wType, wTranType, wCustomerRid, wSettleCurrCode, wAmountHKD, wTotSetAmtHKD,
		wRemark, wCreditDay, wUpdBy, wSite, wCompNo, wCageCodeIn, wStatus 
		FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOU AS (
			--NORMAL Marker 
   			-- 2014年8月, 津津email話唔洗分係咪股本單, 過股本就供上上線
			SELECT
				wSite = '',
				wCompName = mc.wCName,
				wCageCName = cg.wCName,
				iou.wAgentCodeIn,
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
				wAmount = iou.wAmountHKD,
				wOutstanding = (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)),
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
				LEFT JOIN
					mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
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
					cteAllSpecialIOUTran iou		
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo =mc.wCompNo
				LEFT JOIN
					mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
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
				wCageCName ='',
				--wAgentCodeIn = ecf.wIOUAgentCodeIn,
				wAgentCodeIn = ecf.wAgentCodeIn,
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
				wAmount = ecf.wFreezeAmtHKD,
				wOutStanding = ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD,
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
				WHERE
					ecf.wEndDate IS NULL
				AND 
					(ecf.wFreezeAmtHKD-ecf.wSettleAmtHKD) != 0
				AND 
					ecf.wIOUType = 'IOU'
				
			)
			
	SELECT ROW_NUMBER() OVER(ORDER BY wRefNo ) as RowID,
			iou.wSite,
			iou.wCompName, 
			iou.wCageCName,
			iou.wAgentCodeIn, 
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
			wUpdBy = mu.wCName
		
	 FROM 
		cteIOU iou
	LEFT JOIN 
		mCustomer mc on iou.wCustomerRid=mc.RowID 
	LEFT JOIN 
		mUsr mu on iou.wUpdBy = mu.RowID

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END






GO
