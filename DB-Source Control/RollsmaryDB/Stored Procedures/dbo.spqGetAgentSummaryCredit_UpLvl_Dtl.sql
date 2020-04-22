SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [dbo].[spqGetAgentSummaryCredit_UpLvl_Dtl]
(
	/*
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010180','Y'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010266'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '3000010218'
		
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010181'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000014967'
		exec dbo.spqGetAgentSummaryCredit_UpLvl_Dtl '1000010291'
		
		
	*/
	
	@pAgentCodeIn	    VARCHAR(14) = null,
	@pIsUpAgent			VARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
)
AS
BEGIN
	SET NOCOUNT ON	
	
	Create table #sTmpLevelList (		
		wAgentCodeIn			VARCHAR(14),
		wLvlAgentCodeIn			VARCHAR(14),
		wLevel					int,
        wIsShare				BIT,
        wShareLevel				INT DEFAULT 1,
		wGroupHasCapital		BIT
	);
	
	--Declare  @Rtn table(
	--	RowID					BIGINT,
	--	wCompName				NVARCHAR(30) , 
	--	wSite					NVARCHAR(30) , 
	--	wAgentCodeIn			NVARCHAR(30) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wFreezeAgentCode		NVARCHAR(20) , 
	--	wFreezeAgentCName		NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					NVARCHAR(15) , 
	--	wIOUType				NVARCHAR(5) , 
	--	wType					NVARCHAR(10) , 
	--	wTranType				NVARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				NVARCHAR(5) , 
	--	wAmount					NUMERIC(18,4),
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				NVARCHAR(1),
	--	wIsCheckOut				NVARCHAR(1),
	--	wIsFreeze				NVARCHAR(1),
	--	wUpdBy					NVARCHAR(30),
	--  wCageCName				NVARCHAR(30)
	--);
	--SELECT * FROM @Rtn
	
	--CREATE   table #Rtn(
	--	wCompName				NVARCHAR(30) , 
	--	wAgentCodeIn			NVARCHAR(30) , 
	--	wAgentCode				NVARCHAR(20) , 
	--	wAgentCode_Display		NVARCHAR(40) , 
	--	wAgentCName				NVARCHAR(30) , 
	--	wCurDateTime			DATETIME,
	--	wCheckOutDateTime		DATETIME,
	--	wRefNo					NVARCHAR(15) , 
	--	wIOUType				NVARCHAR(5) , 
	--	wType					NVARCHAR(10) , 
	--	wTranType				NVARCHAR(5) , 
	--	wBorrower				NVARCHAR(100) , 
	--	wCurrCode				NVARCHAR(5) , 
	--	wOutstanding			NUMERIC(18,4),
	--	wDaysPassed				INT,
	--	wRemark					NVARCHAR(500) , 
	--	wCreditDay				INT,
	--	wIsNormalM				NVARCHAR(1),
	--	wIsCheckOut				NVARCHAR(1),
	--	wIsFreeze				NVARCHAR(1),
	--	wUpdBy					NVARCHAR(30)
	--	wCageCName				NVARCHAR(30)
	--);
    ---------------------------------------------------------------------
    
    DECLARE @sCurrentDate DATETIME=GETDATE(),  @sYearMth varchar(6)
    DECLARE @sAgentCodeIn	VARCHAR(14), @sShareLevel INT
       
	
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
   ;WITH cteIOU AS (
			--NORMAL Marker 
   			-- 2014年8月, 津津email話唔洗分係咪股本單, 過股本就供上上線
			SELECT
				wSite = '',
				wCompName = mc.wCName,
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
				iou.wUpdBy,
				mcg.wCName AS wCageCName
			FROM
					eIOUTran iou		
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo = mc.wCompNo
				LEFT JOIN
					dbo.mCage mcg ON mcg.wCageCodeIn = iou.wCageCodeIn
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
				iou.wUpdBy,
				mcg.wCName AS wCageCName
			FROM
					eSpecialIOUTran iou		
				INNER JOIN 
					#sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				INNER JOIN 
					mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType='AGENT'
				LEFT JOIN 
					mCompany mc on iou.wCompNo =mc.wCompNo
				LEFT JOIN
					 mLookup lk on lk.wCode=iou.wSite  and lk.wType ='IOUSITE'
				LEFT JOIN 
					dbo.mCage mcg ON mcg.wCageCodeIn = iou.wCageCodeIn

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
				wUpdBy = -1,
				wCageCName = ''
			FROM
					eCapitalTranFreezeDtl  ecf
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
			wSite,
			wCompName, 
			iou.wAgentCodeIn, 
			wAgentCode, 
			wAgentCode_Display, 
			wAgentCName, 
			wFreezeAgentCode,
			wFreezeAgentCName,
			wCurDateTime,
			wCheckOutDateTime,
			wRefNo, 
			wIOUType, 
			iou.wType, 
			wTranType, 
			wBorrower = mc.wCustCName, 
			wCurrCode, 
			wAmount,
			wOutstanding,
			wDaysPassed,
			iou.wRemark, 
			wCreditDay,
			wIsNormalM,
			wIsCheckOut,
			wIsFreeze,
			wUpdBy = mu.wCName,
			iou.wCageCName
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
