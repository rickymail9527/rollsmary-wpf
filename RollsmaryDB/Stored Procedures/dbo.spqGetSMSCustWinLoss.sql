SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetSMSCustWinLoss]
(
	/*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec dbo.spqGetSMSCustWinLoss '1600078309'
		exec dbo.spqGetSMSCustWinLoss '1000135167'
		
		exec dbo.spqGetSMSCustWinLoss '2600028902'
		*/
	@pRowID AS		BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE	
    	@sCustWinLossBatchNo	VARCHAR(14),
		@sRollTranNo			VARCHAR(14),
		@sAgentCodeIn			VARCHAR(14),
		@sAgentCode				NVARCHAR(20),
		@sAgentCode_Display		NVARCHAR(30),
		@sAgentLevel			INT,
		@sAgentName				NVARCHAR(30),
		@sUpAgentCode_Display	NVARCHAR(30) = '',
		@sUpAgentName			NVARCHAR(30) = '',
		@sAgentStaffName		NVARCHAR(50),
		@sCustName				NVARCHAR(30),
		@sRollCount				INT,
        @sThisMthRolling		DECIMAL(22,4) = 0,
		@sCredit				DECIMAL(18,4) = 0 ,
		@sOutStanding			DECIMAL(18,4) = 0 ,
		@sIsShare				VARCHAR(1) ='N',
		@sIsHighDeposit			VARCHAR(1) ='N',
		@sIsShareMth			VARCHAR(1) ='N',
		@sAccountType			nVARCHAR(15),
		@sAgentType				nVARCHAR(50),
		@sAppliedBy				NVARCHAR(30),
		@sLevelType				NVARCHAR(15),
		@sIsCageFirst			VARCHAR(1),
		@sIsGrpFirst			VARCHAR(1),
		@sCapital				DECIMAL(18,4),
		@sStartTime				DATETIME,
		@sEndTime				DATETIME,
		@sDate					DATETIME,
		@sStatus				VARCHAR(5),
		@sOperateType			VARCHAR(5) = '',
		@sWinLoss				DECIMAL(18,4),
		@sRolling				DECIMAL(18,4),
		@sDailyClientCount		INT,
		@sDailyTtlClientCount	INT,
		@sVVIPCount				INT,
		@sVIPCount				INT,
		@sShareCount			INT,
		@sOtherCount			INT,
		@sThisMonthCageCount	INT = 0,
		@sThisMonthGrpCount		INT = 0,
		@sCompNo				INT,
        @sLocationGrp 			varchar(15),
		@sTtlAgentCount			INT,
		@sDaysAfterLastCheckIn	INT,
		@sYearMth 				varchar(6),
		@sCompStaffTel			VARCHAR(800),
        @sAgentLineGrp 			nvarchar(10),
        @sAgentHasOverSea		INT,
        @sCashCapital			NUMERIC(18, 4),
        @sMarketingTel			VARCHAR(4000),
        @sOverseaTeamTel		VARCHAR(4000),
        @sDevelopmentTel		VARCHAR(4000),
		@sUpdtBy				BIGINT,
		@sUpdCName				NVARCHAR(30),
		@sUsrID					VARCHAR(15),
		@sCurrCode varchar(3),
		@sBPlayRefNo varchar(15)='',
		@sBPlayRowID				AS BIGINT,
		@sBPlayDtlRowID			AS BIGINT,
		@sAgentPortionStr NVARCHAR(300) = '',
		@sPlayType				VARCHAR(10)
    
    -- 各部門電話
    --SELECT @sMarketingTel = wValue FROM mSysTable WHERE wItemCode='STAFF_CASHROLLSMS';
    -- Temp Use    
    --SET @sMarketingTel = '+853-63007733,+853-62310033,+853-62243222,+853-62801988,+853-62339821,+853-62255222,+853-66368800,+853-66183800';
    --SET @sMarketingTel = '+853-63356338';
	SELECT @sMarketingTel = wValue FROM mSysTable WHERE wItemCode='MARKETING_STAFF_SMS';
	SELECT @sOverseaTeamTel = wValue FROM mSysTable WHERE wItemCode='OVERSEA_STAFF_SMS';
	--SET @sOverseaTeamTel = '+853-63002080,+853-63369933,+853-63382200,+853-63182299,+853-63006600,+853-63802266,+853-63383366,+853-66199366,+853-63216600,+853-63982299,+853-66169933,+853-63822266,+853-62528686,+853-62782299,+853-63101199,+853-63837711,+853-66935566,+853-62219922,+853-62271100,+853-66199066';
	SET @sDevelopmentTel = '';
                    
    CREATE TABLE #TempList(
		wAgentCode									NVARCHAR(20), 
		wGroupNo									VARCHAR(15), 
		wAgentNo									VARCHAR(20), 
		wAgentCName									NVARCHAR(30),
		wAgentEName									VARCHAR(30) ,
		wIsShareGrp									VARCHAR(1),
		wSmsSingleRoom								VARCHAR(1),
		wLineGrp 									nvarchar(10),
		wAgentCodeIn 								varchar(14),
		wGroupType									NVARCHAR(2),
		wAgentLevel									INT,
		wAgentCode_Display							NVARCHAR(30),
		wWrittenLang								NVARCHAR(20),
        wCurrCode 									varchar(3),
		wLocationGrp 								varchar(15),
		wLocationCName								NVARCHAR(30),
		wLocationEName								NVARCHAR(30),
		wIOUType									VARCHAR(10),
		wType										VARCHAR(10),
		wIOUPenalty									NUMERIC(18, 4),
        wIOULocalOutstandingSole					NUMERIC(18, 4),
		wIOULocalOutstandingSoleLine				NUMERIC(18, 4),
		wIOULocalOutstandingAgent					NUMERIC(18, 4),
		wIOUGlobalOutstandingHKDSole				NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSole					NUMERIC(18, 4),
		wIOUMacauOutstandingHKDSoleLine				NUMERIC(18, 4),
		wIOUMacauOutstandingHKDAgent				NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSole				NUMERIC(18, 4),
		wIOUForeignOutstandingHKDSoleLine			NUMERIC(18, 4),
		wIOUForeignOutstandingHKDAgent				NUMERIC(18, 4),
		wIOULocalOutstanding						NUMERIC(18, 4),
		wIOUGlobalOutstandingHKD					NUMERIC(18, 4),
		wIOUMacauOutstandingHKD						NUMERIC(18, 4),
		wIOUForeignOutstandingHKD					NUMERIC(18, 4),
        wIOULocalOutstandingCashSole				NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDSole			NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDSoleLine		NUMERIC(18, 4),
		wIOUGlobalOutstandingCashHKDAgent			NUMERIC(18, 4),
        wIOULocalOutstandingCash					NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKD				NUMERIC(18, 4),
        wSIOULocalOutstandingYellowSole				NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSole			NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDSoleLine		NUMERIC(18, 4),
		wSIOUGlobalOutstandingYellowHKDAgent		NUMERIC(18, 4),
		wSIOULocalOutstandingYellow					NUMERIC(18, 4),	
		wSIOUGlobalOutstandingYellowHKD				NUMERIC(18, 4),
		wSIOULocalOutstandingForeignSole			NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSole		NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDSoleLine	NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKDAgent		NUMERIC(18, 4),
        wSIOULocalOutstandingForeign				NUMERIC(18, 4),
		wSIOUGlobalOutstandingForeignHKD			NUMERIC(18, 4),
        wFreezeAmtSole								NUMERIC(18, 4),
        wFreezeGlobalAmtSole						NUMERIC(18, 4),
        wFreezeAmtHKDSole							NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSole						NUMERIC(18, 4),
		wFreezeAmt									NUMERIC(18, 4),
        wFreezeGlobalAmt							NUMERIC(18, 4),
        wFreezeAmtHKD								NUMERIC(18, 4),
        wFreezeGlobalAmtHKD							NUMERIC(18, 4),
		wFreezeAmtAgent								NUMERIC(18, 4),
        wFreezeGlobalAmtAgent						NUMERIC(18, 4),
        wFreezeAmtHKDAgent							NUMERIC(18, 4),
        wFreezeGlobalAmtHKDAgent					NUMERIC(18, 4),
		wFreezeAmtSoleLine							NUMERIC(18, 4),
		wFreezeGlobalAmtSoleLine					NUMERIC(18, 4),
        wFreezeAmtHKDSoleLine						NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSoleLine					NUMERIC(18, 4),
		wIOULocalOutstandingSoleStr					NVARCHAR(500),
		wIOULocalOutstandingAgentStr				NVARCHAR(500),
		wIOULocalOutstandingStr						NVARCHAR(500),
		wBPlayRefNo 								varchar(20),
		wBPlayAgentPortionStr						NVARCHAR(300),
		wBPlayCompAgentPortionStr					NVARCHAR(300),
		wBPlayIsSecretPlay							CHAR(1),
		wRemark										NVARCHAR(500)
	)


	CREATE Table #sBPlayShareTelList (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	)

	
	-----------------------------
		SELECT	
			@sRollTranNo = cwt.wRollTranNo,
			@sCustName	 = mc.wCustCName,
			@sStartTime	 = cwt.wStartTime,
			@sEndTime	 = cwt.wEndTime,
			@sStatus	 = cwt.wStatus,
			@sRolling	 = cwt.wRollingAmt,
			@sCompNo	 = cwt.wCompNo,
            @sCustWinLossBatchNo = cwt.wBatchNo,
			@sOperateType = ISNULL(cwt.wOperateType,''),
            @sCompStaffTel = c.wSmsStaff,
            @sLocationGrp = c.wLocationGrp,
			@sUpdtBy	= cwt.wUpdBy,
			@sCurrCode = cwt.wCurrCode,
			@sPlayType	= cwt.wPlayType 
		FROM 
			eCustWinLossTran cwt WITH (NOLOCK)
        LEFT JOIN
        	mCompany c ON cwt.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer mc on mc.RowID = cwt.wCustomerRid
		WHERE	
			cwt.RowID = @pRowID
        

		-- GET BPlayRefNo And Get 佔成數
		SELECT @sBPlayRefNo = ISNULL(ert.wRefNoBPlay,'') FROM eRollTran ert WHERE ert.RowID = @sRollTranNo
		--PRINT @sBPlayRefNo
		IF (@sBPlayRefNo != '') BEGIN
			SELECT @sBPlayRowID = RowID FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo
			SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) FROM dbo.eBPlayTranDtl ebtd WHERE ebtd.wBPlayTranRID = @sBPlayRowID AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
			IF (@sBPlayDtlRowID != -1) BEGIN 
				INSERT INTO #sBPlayShareTelList
				EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;
				
				SELECT @sAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE rowID = -1
			END 

		END 

        -- 要加埋轉更前的上下數
        SELECT 
        	@sWinLoss = SUM(wWinLoss)
        FROM
        	eCustWinLossTran cwt WITH (NOLOCK)
        WHERE
        	wRollTranNo = @sRollTranNo
        -- If need this customer winloss
        -- wBatchNo = @sCustWinLossBatchNo
        
        
        SELECT @sDate = wDate FROM ePlaceShift WHERE wCompNo = @sCompNo AND wComplete = 0
		SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod WHERE wCompNo = @sCompNo and (CONVERT(DATE,@sDate) BETWEEN wStartDate and wEndDate)

        -- 在場戶口人數
        SELECT
        	@sTtlAgentCount = COUNT(DISTINCT wAgentCodeIn)
        FROM
        	eRollTran rt WITH (NOLOCK)
        WHERE
        	rt.wCompNo = @sCompNo
        AND
        	NOT (rt.wStatus = 'C' AND  rt.wStatus_Place = 'C')
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','E')

		-- 集團首次, 本館首次, 本金, 轉碼
		SELECT 
			@sAgentCodeIn = wAgentCodeIn, 
			@sAgentStaffName = wAgentStaffName,
			@sIsCageFirst = wIsCageFirst,
			@sIsGrpFirst  = wIsGrpFirst,
            @sCapital = wRollingKey,
            @sRolling = wRolling
		FROM 
			eRollTran WITH (NOLOCK)
		WHERE 
			RowID = @sRollTranNo
		--AND 
		--	ISNULL(wShowType,'') in ('','BX')
        
        -- 戶口的LineGrp & 現金加彩 (for 巿場部)
		SELECT @sAgentLineGrp = wLineGrp FROM mAgent WHERE wAgentCOdeIn = @sAgentCodeIn
        SELECT 
        	@sCashCapital = SUM(rtdr.wRollRatio)
        FROM 
        	eROllTranDtl rtd WITH (NOLOCK) INNER JOIN eRollTranDtlRatio rtdr WITH (NOLOCK) ON rtd.RowID = rtdr.wReferRID 
        WHERE 
        	rtd.wTranNo = @sRollTranNo
        AND
        	rtd.wSetType = 'KEY'
        AND
        	rtdr.wRollTypeCode = 'C'
            
        
		-- 戶口距上次入場天數
        IF @sIsGrpFirst != 'Y' BEGIN
	        SELECT 
            	TOP 1
    	    	@sDaysAfterLastCheckIn = DATEDIFF(DAY, rt.wInDateTime, @sStartTime) 
        	FROM 
        		eRollTran rt WITH (NOLOCK)
	        WHERE 
        		rt.wAgentCodeIn = @sAgentCodeIn
            AND
    	    	rt.wTranNo != @sRollTranNo 
        	AND 
        		wInDateTime <= @sStartTime 
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX')
	        ORDER BY 
    	    	wInDateTime DESC
		END
        
        -- 本月轉碼場數, 本月轉碼數
		SELECT 
			@sRollCount = COUNT(DISTINCT wTranNo),
            @sThisMthRolling = SUM(wRolling * wFxRate)
		FROM 
			eRollTranDtl WITH (NOLOCK)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
		AND
			wPeriodCodeIn LIKE '%' + @sYearMth +  '%'         

		 -- 本月轉碼場數, 本月轉碼數
		SELECT 
			@sThisMonthCageCount	= SUM(CASE WHEN wCompNo = @sCompNo THEN 1 ELSE 0 END ),
            @sThisMonthGrpCount		= COUNT(*)
		FROM 
			eRollTran WITH (NOLOCK)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
		AND
			wPeriodCodeIn LIKE '%' + @sYearMth +  '%'   
		--AND 
		--	ISNULL(wShowType,'') in ('','BX')
		

		SELECT 
			@sDailyClientCount		=	SUM(CASE WHEN cwt.wStatus = 'O' and cwt.wCompNo = @sCompNo THEN  1 ELSE 0 END) ,
			@sDailyTtlClientCount	=	SUM(CASE WHEN cwt.wCompNo = @sCompNo THEN  1 ELSE 0 END)
		FROM 
			eCustWinLossTran cwt WITH (NOLOCK)
		WHERE 
			cwt.wDate  = @sDate
		
		--VIP,VVIP 股東人數
		;WITH cteAgent AS (
			SELECT
        		DISTINCT wAgentCodeIn
			FROM
        		eRollTran rt WITH (NOLOCK)
			WHERE
        		rt.wCompNo = @sCompNo
			AND
        		NOT (rt.wStatus = 'C' AND  rt.wStatus_Place = 'C')
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX')
		),cteAgentCredit AS(
			SELECT 
				wShareCount = SUM(CASE WHEN ISNULL(wCapitalAmt,0) > 0 THEN  1 ELSE 0 END)
			FROM 
				vwAgentCredit ac WITH (NOLOCK)
			INNER JOIN 
				cteAgent a on	ac.wAgentCodeIn = a.wAgentCodeIn
			WHERE 
				wStatus ='O'
		)
			SELECT 
				@sVIPCount  = SUM(CASE WHEN wAccountType = 'VIP' THEN 1 ELSE 0 END),
				@sVVIPCount  = SUM(CASE WHEN wAccountType = 'VVIP' THEN 1 ELSE 0 END),
				@sShareCount = (SELECT wShareCount FROM cteAgentCredit)
			FROM 
				cteAgent ca 
			INNER JOIN 
				mAgent ma on ca.wAgentCodeIn = ma.wAgentCodeIn


		--其他人數
		;WITH cteAgent AS (
			SELECT
        		DISTINCT wAgentCodeIn
			FROM
        		eRollTran rt WITH (NOLOCK)
			WHERE
        		rt.wCompNo = @sCompNo
			AND
        		NOT (rt.wStatus = 'C' AND  rt.wStatus_Place = 'C')
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX')
		),cteAgentNotCredit AS(
			SELECT 
				a.wAgentCodeIn
			FROM 
				cteAgent a
			LEFT JOIN 
				vwAgentCredit ac WITH (NOLOCK) on ac.wAgentCodeIn = a.wAgentCodeIn and ac.wStatus ='O' and ISNULL(ac.wCapitalAmt,0) > 0 
			WHERE 
				ac.wAgentCodeIn IS NULL
		)
			SELECT 
				@sOtherCount = COUNT(*) 
			FROM 
				cteAgentNotCredit ca 
			LEFT JOIN 
				mAgent ma on ca.wAgentCodeIn = ma.wAgentCodeIn and (ma.wAccountType = 'VIP' or ma.wAccountType = 'VVIP')
			WHERE 
				ma.wAgentCodeIn IS NULL
					

		SELECT 
			@sAgentCode			= wAgentCode,
			@sAgentCode_Display = ma.wAgentCode_Display,
			@sAgentName			= wCName,
			@sAccountType		= wAccountType,
			@sAgentType			= ISNULL(ml.wTitle,''),
			@sLevelType			= ISNULL(mla.wTitle,''),
			@sAppliedBy			= ISNULL(mlb.wTitle,'')
		FROM 
			mAgent ma WITH (NOLOCK)
		LEFT JOIN 
			mLookup ml on ma.wAgentType = ml.wCode and ml.wType='ACCT_AGENTTYPE'
		LEFT JOIN 
			mLookup mla on ma.wLevelType = mla.wCode and mla.wType='AGENTLEVEL'
		LEFT JOIN 
			mLookUp mlb on ma.wAppliedBy = mlb.wCode and mlb.wType = 'ACCT_APPLIEDBY'
		WHERE 
			wAgentCodeIn = @sAgentCodeIn

		SELECT 
			@sCredit			= ISNULL(wCreditAmt,0) + ISNULL(wCreditCapitalAmt,0),  
			@sIsShare			= CASE WHEN ISNULL(wCapitalAmt,0) > 0 THEN 'Y' ELSE 'N' END,
			@sIsHighDeposit		= CASE WHEN ISNULL(wStoreCashChip,0) + ISNULL(wMthInterestAmt,0) >= 10000000 THEN 'Y' ELSE 'N' END,
			@sIsShareMth		= CASE WHEN ISNULL(wMthInterestAmt,0) > 0 THEN 'Y' ELSE 'N' END	
		FROM 
			vwAgentCredit WITH (NOLOCK)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
		And
			wStatus ='O'
            
        -- 海外經驗, @sLocationGrp != 'mac01' 澳門入場唔理會
        SELECT 
        	@sAgentHasOverSea = COUNT(*)
        FROM
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN
        	mCompany c ON c.wLocationGrp != 'mac01'
        WHERE
        	rt.wAgentCodeIn = @sAgentCodeIn
        AND
        	@sLocationGrp != 'mac01'
		--AND 
		--	ISNULL(rt.wShowType,'') in ('','BX')
            
        SELECT
        	@sAgentHasOverSea = @sAgentHasOverSea + COUNT(*)
        FROM
        	eForeignTran ft
        WHERE
        	ft.wAgentCodeIn = @sAgentCodeIn
        

		-- 加巿場部的電話 A,E,X,Z線, 現金轉碼 > 100
        IF (@sAgentLineGrp = 'A' OR @sAgentLineGrp = 'X' OR @sAgentLineGrp = 'Z' OR @sAgentLineGrp = 'E') AND @sCashCapital >= 1000000 BEGIN
        	SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel,'') = '' THEN @sMarketingTel ELSE @sCompStaffTel + ',' + @sMarketingTel END
        END
        -- 加業務發展部電話 VIP / VVIP
        IF @sAccountType IN ('3', '4', '5', '6', '7') OR @sIsShare = 'Y' BEGIN
        	SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel,'') = '' THEN @sDevelopmentTel ELSE @sCompStaffTel + ',' + @sDevelopmentTel END
        END
        -- 加海外部電話 海外ROlling/ 海外團
        IF @sAgentHasOverSea > 0 BEGIN
        	SET @sCompStaffTel = CASE WHEN ISNULL(@sCompStaffTel,'') = '' THEN @sOverseaTeamTel ELSE @sCompStaffTel + ',' + @sOverseaTeamTel END
        END

		INSERT INTO #TempList
		EXEC spqGetSMSLineIOUOutstanding @sCompNo,'','',@sAgentCodeIn,@sCurrCode,'','';
		-- EXEC spqGetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', '';

		SELECT @sAgentLevel = ISNULL(wAgentLevel,1) FROM #TempList WHERE wAgentCodeIn = @sAgentCodeIn AND wGroupType = 'UP'

		IF (@sAgentLevel != 1) BEGIN 
			SELECT TOP 1 @sUpAgentCode_Display = wAgentCode_Display,@sUpAgentName = wAgentCName  FROM #TempList WHERE wAgentLevel = @sAgentLevel -1 AND wGroupType = 'UP'
		END

		SELECT @sOutStanding = wIOUGlobalOutstandingHKD + wIOUGlobalOutstandingCashHKD + wSIOUGlobalOutstandingYellowHKD + wSIOUGlobalOutstandingForeignHKD -wFreezeAmtHKD FROM #TempList WHERE wAgentCodeIn = @sAgentCodeIn AND wGroupType ='UP'
		SELECT @sUpdCName = wCName , @sUsrID = wUsrId FROM mUsr WHERE RowID = @sUpdtBy
		;WITH cteOverShiftFilter AS (
        	SELECT wBatchNo, RowID = MAX(RowID) FROM eCustWinLossTran WHERE wRollTranNo = @sRollTranNo GROUP BY wBatchNo            	
        )

		
		SELECT 
			RowID				=   ROW_NUMBER() OVER (ORDER BY cwt.RowID),
			wAgentCode			=	@sAgentCode,
			wAgentCode_Display	=	@sAgentCode_Display,
			wAgentName			=	@sAgentName,
			wUpAgentCode_Display=	@sUpAgentCode_Display,
			wUpAgentName		=	@sUpAgentName,
			wAgentStaffName		=	@sAgentStaffName,
			wCustName			=	@sCustName,
			wRollCount			=	@sRollCount,
			wBPlayRefNo			=	@sBPlayRefNo,
			wBPlayAgentPortionStr	=	@sAgentPortionStr,
            wThisMthRolling		=	@sThisMthRolling,		
			wCredit				=	@sCredit,  
			wOutStanding		=	@sOutStanding,
			wIsShare			=	@sIsShare,
			wIsHighDeposit		=	@sIsHighDeposit,
			wIsShareMth			=	@sIsShareMth,
			wAccountType		=	@sAccountType,
			wAgentType			=	@sAgentType,
			wLevelType			=	@sLevelType,
			wAppliedBy			=	@sAppliedBy,
			wIsCageFirst		=	@sIsCageFirst,
			wIsGrpFirst			=	@sIsGrpFirst,
			wThisMonthCageCount	=	@sThisMonthCageCount,
            wThisMonthGrpCount	=	@sThisMonthGrpCount,
			wCapital			=	@sCapital,
			wCapitalRemark		=	wCapitalRemark,
			wLeaveRemark		=	wLeaveRemark,
			wCurrCode			=	@sCurrCode,
			wCustWinLoss		=	wWinLoss,
			wStatus				=	@sStatus,
			wOperateType		=	@sOperateType,
			wUpdDt				=	wUpdDt,
			wStartTime			=	@sStartTime,
			wEndTime			=	@sEndTime,
			wWinLoss			=	@sWinLoss,
			wRolling			=	@sRolling,
			wDailyClientCount	=	@sDailyClientCount,
			wDailyTtlClientCount	=	@sDailyTtlClientCount,
            wTtlAgentCount		=	@sTtlAgentCount,
			wVIPCount			=   @sVIPCount,
			wVVIPCount			=	@sVVIPCount,
			wShareCount			=	@sShareCount,
			wOtherCount			=	@sOtherCount,
            wDaysAfterLastCheckIn	=	@sDaysAfterLastCheckIn,
			-- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
            wCompStaffTel		=	@sCompStaffTel + '[INTERNAL]',
			wUpdBy				=	@sUpdCName,
			wUsrID				=	@sUsrID,
			wPlayType			=	@sPlayType
		FROM 
			eCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN
        	cteOverShiftFilter fil ON cwt.RowID = fil.RowID


	IF OBJECT_ID('tempdb..#TempList') IS NOT NULL 
		DROP TABLE #TempList
END


GO
