SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentSummary] (
    /*
		exec spq.GetAgentSummary '','aa1', '','','1000010180','', 1000002505
		exec spq.GetAgentSummary '','aa1', '','','1000010180','', 1000000263 -- Jay: Luis 要求巿場部睇唔到 V 線戶口 
	*/
    @pCageCodeIn	VARCHAR(14),
    @pAgentCode AS	NVARCHAR(20),
    @pAgentCName AS NVARCHAR(60),
    @pAgentEName AS NVARCHAR(80),
    @pAgentCodeIn	VARCHAR(14),
    @pLocation		NVARCHAR(50),
	@pUsrId			BIGINT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -- For DBML
    /*
    DECLARE @sRtn TABLE (
	   RowID				  BIGINT		  NOT NULL,
	   wCompNo			  INT		  NOT NULL,
	   wCageCodeIn		  VARCHAR(14)	  NOT NULL,
	   wGroupNo			  NVARCHAR(15),
	   wAgentNo			  NVARCHAR(20),
	   wAgentCode			  NVARCHAR(20)	  NOT NULL,
	   wAgentCode_Src		  NVARCHAR(20),
	   wAgentCode_Old		  NVARCHAR(20),
	   wAgentCode_Display	  NVARCHAR(42),
	   wSubCode			  NVARCHAR(5),
	   wAgentCodeIn		  VARCHAR(14)	  NOT NULL,
	   wCName			  NVARCHAR(30),
	   wEName			  NVARCHAR(40),
	   wNickName			  NVARCHAR(40),
	   wSex				  CHAR(1)		  NOT NULL,
	   wBirthDate			  DATE,
	   wAddress			  NVARCHAR(200),
	   wTel				  NVARCHAR(150),
	   wTelSMS			  VARCHAR(200),
	   wTelSMS_Roll		  VARCHAR(200),
	   wIDType			  VARCHAR(50),
	   wIDNo				  VARCHAR(50),
	   wNationality		  VARCHAR(3),
	   wProvince			  NVARCHAR(210),
	   wCounty			  NVARCHAR(50),
	   wLang1			  VARCHAR(50),
	   wLang2			  VARCHAR(50),
	   wRemark			  NVARCHAR(500),
	   wWebPassword		  VARCHAR(64),
	   wAgentLevel		  INT		  NOT NULL,
	   wUpLvlAgentCodeIn	  VARCHAR(14),
	   wRelateAgentCodeIn	  VARCHAR(14),
	   wAccountType		  VARCHAR(10),
	   wCreateDate		  DATETIME2(7)	  NOT NULL,
	   wTerminateDate		  DATETIME2(7),
	   wStatus			  CHAR(1)		  NOT NULL,
	   wType				  VARCHAR(50),
	   wSort1			  NVARCHAR(20),
	   wSort2			  NVARCHAR(20),
	   wSort3			  NVARCHAR(20),
	   wShareJoinDate		  DATETIME2(7),
	   wIsShareGrp		  CHAR(1),
	   wShareLevel		  INT,
	   wLineGrp			  NVARCHAR(10),
	   wUpdBy			  BIGINT,
	   wUpdDt			  DATETIME2(7),
	   wPassptExpiry		  DATE,
	   wHasIVRPwd			  VARCHAR(1),
	   wUpLvAgentCode		  NVARCHAR(20),
	   wUpLvAgentCName		  NVARCHAR(30),
	   wUpLvCreateDate		  DATETIME2(7),
	   wIAgentCode		  NVARCHAR(20),
	   wIAgentCName		  NVARCHAR(30),
	   wI2AgentCode		  NVARCHAR(20),
	   wI2AgentCName		  NVARCHAR(30),
	   wCountAuth			  INT,
	   wCageCName			  NVARCHAR(30),
	   wCompCName			  NVARCHAR(30),
	   wLang1CName		  NVARCHAR(20),
	   wCardNo			  VARCHAR(50),
	   wCountryCName		  NVARCHAR(100),
	   wProvinceName		  NVARCHAR(100),
	   wAgentType			  VARCHAR(15),
	   wLevelType			  NVARCHAR(50),
	   wAccountTypeName	  NVARCHAR(100),
	   wStoreCashChip		  NUMERIC(18, 4) NOT NULL,
	   wHoldChipAmt		  NUMERIC(18, 4) NOT NULL,
	   wCapitalAmt		  NUMERIC(18, 4) NOT NULL,
	   wUpLvStoreCashChip	  NUMERIC(18, 4) NOT NULL,
	   wUpLvHoldChipAmt	  NUMERIC(18, 4) NOT NULL,
	   wUpLvCapitalAmt		  NUMERIC(18, 4) NOT NULL,
	   wUpLvMthInterestAmt	  NUMERIC(18, 4) NOT NULL,
	   wIOUPenalty		  NUMERIC(18, 4) NOT NULL,
	   wIOUYPenalty		  NUMERIC(18, 4) NOT NULL,
	   wIOUFPenalty		  NUMERIC(18, 4) NOT NULL,
	   wIDExpireDate		  DATE,
	   wIsDirectCreditAcc	  CHAR(1),
	   wExpTerminate		  CHAR(1),
	   wExpAutoTransfer	  CHAR(1),
	   wFollowGroup		  NVARCHAR(209),
	   wMainResponseStaff	  NVARCHAR(50),
	   wBdGroup			  NVARCHAR(50),
	   wMarketResponseStaff	  NVARCHAR(50),
	   wOverseaResponseStaff  NVARCHAR(50),
	   wRatioGambler		  INT,
	   wGrpTotAmt_Cash		  NUMERIC(18, 4) NOT NULL,
	   wMthInterestAmt		  NUMERIC(18, 4) NOT NULL,
	   wShareGrp			  NVARCHAR(10),
	   wStopM			  CHAR(1),
	   wStopSettleTran		  CHAR(1),
	   wMarketLevelType	  VARCHAR(20),
	   wIsPatron			  CHAR(1),
	   wIsExtGrp			  CHAR(1),
	   wRollingToNextLv	  NUMERIC(18, 4) NOT NULL,
	   wRollingPercentToNextLv	  NUMERIC(18, 4) NOT NULL,
	   wLastValidDateToNextLv DATE,
	   wRollingToKeepLv	  NUMERIC(22, 4) NOT NULL,
	   wRollingToPercentKeepLv	  NUMERIC(22, 4) NOT NULL,
	   wLastValidDateToKeepLv DATE,
	   wIsShowMDBoss		  VARCHAR(1),
	   wCreditExpiryDate DATE,
	   wCommCondition NVARCHAR(20),
	   wIsMDAgent VARCHAR(1)
    );

    SELECT * FROM @sRtn AS sr;
    RETURN;
	*/

    -- SHR_MODE ----------------------------------------------------------------
    DECLARE
	   @sDefaultMainCompNo	  INT,
	   @sLocationGrp		  VARCHAR(15),
	   @sDefaultMainCageCodeIn VARCHAR(14);
    DECLARE @sYearMth VARCHAR(6);
    DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N';

    SET @pAgentCode = ISNULL(@pAgentCode, '');
    SET @pAgentCName = ISNULL(@pAgentCName, '');
    SET @pAgentEName = ISNULL(@pAgentEName, '');


    IF ISNULL(@pAgentCodeIn, '') = ''
	  AND (	NOT ISNULL(@pAgentCode, '') = ''
			OR NOT ISNULL(@pAgentCName, '') = ''
			OR NOT ISNULL(@pAgentEName, '') = ''
		 )
    BEGIN
	   SELECT TOP 1
		  @pAgentCodeIn = wAgentCodeIn
	   FROM mAgent
	   WHERE wStatus IN ('A', 'I')
		    AND (	  wAgentCode = @pAgentCode
				  OR wAgentCode_Old = @pAgentCode
				  OR wAgentCode_Src = @pAgentCode
				  OR wCName = @pAgentCName
				  OR wEName = @pAgentEName
			   )
		    AND wType NOT IN ('AUTH');
    END;

	-- 特別檢查, 巿場部不能使用查數易查 V 線 ----------------------------------------------
	IF EXISTS(SELECT 1 FROM dbo.mUsr u WHERE wDept = 'DEVELOP' AND wLineGrp = '' AND RowID = @pUsrId) BEGIN
		IF EXISTS(SELECT 1 FROM dbo.mAgent a WHERE wAgentCodeIn = @pAgentCodeIn AND wLineGrp = 'V') BEGIN
			THROW 60000, N'沒有權限, 如有疑問, 請找資訊科技部協助', 1
			RETURN;
		END
	END
	------------------------------------------------------------------------------------

    SET @sLocationGrp = (SELECT TOP 1 wLocationGrp FROM mCompany WHERE wLocation = @pLocation);
    SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);
    SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo AND wCageCode = '001';

    SELECT @sYearMth = wYear + wMonth
    FROM mSettlePeriod s
    INNER JOIN
	    (   SELECT wDate
		   FROM eCompShift
		   WHERE wCompNo = @sDefaultMainCompNo
			    AND wCageCodeIn = @sDefaultMainCageCodeIn
			    AND wComplete = 0
	    ) f ON f.wDate
			 BETWEEN s.wStartDate AND s.wEndDate
			 AND s.wCompNo = @sDefaultMainCompNo
			 AND s.wCageCodeIn = @sDefaultMainCompNo;


    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    DECLARE
	   @sIOUPenalty		 NUMERIC(18, 4),
	   @sIOUPenaltyForeignHKD NUMERIC(18, 4);
    DECLARE
	   @sIOUYPenalty		  NUMERIC(18, 4),
	   @sIOUYPenaltyForeignHKD NUMERIC(18, 4);
    DECLARE
	   @sIOUFPenalty		  NUMERIC(18, 4),
	   @sIOUFPenaltyForeignHKD NUMERIC(18, 4);

    -- Remark: if location is macau, then need to include foreign Penalty (in HKD)
    IF @sSHRInterfaceOn = 'Y'
    BEGIN
	   WITH cteAllIOUPenalty AS (
		  SELECT RowID, wMType, wCurPenalty, wCurPenaltyHKD, wCompNo, wCageCodeIn, wActionType, wDisable_Current, wDisable_Permanent,
		  wStatus, wAgentCodeIn, wTotSettleAmt , wTotSettleAmtHKD 
		  FROM dbo.eIOUPenalty AS eip
		--   UNION ALL
		--   SELECT RowID, wMType, wCurPenalty, wCurPenaltyHKD, wCompNo, wCageCodeIn, wActionType, wDisable_Current, wDisable_Permanent,
		--   wStatus, wAgentCodeIn, wTotSettleAmt , wTotSettleAmtHKD  
		--   FROM arch.vwIOUPenalty AS vip
	   )
	   SELECT
		  @sIOUPenalty = SUM(CASE WHEN wMType = 'IOU' AND mc.wLocation = @pLocation THEN (ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)) ELSE 0 END),
		  @sIOUYPenalty = SUM(CASE WHEN wMType = 'Y' AND mc.wLocation = @pLocation THEN (ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) ELSE 0 END),
		  @sIOUFPenalty = SUM(CASE WHEN wMType = 'F' AND mc.wLocation = @pLocation THEN (ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) ELSE 0 END),
		  @sIOUPenaltyForeignHKD = SUM(CASE WHEN wMType = 'IOU' AND mc.wLocation != @pLocation THEN (ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) ELSE 0 END),
		  @sIOUYPenaltyForeignHKD = SUM(CASE WHEN wMType = 'Y' AND mc.wLocation != @pLocation THEN (ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) ELSE 0 END),
		  @sIOUFPenaltyForeignHKD = SUM(CASE WHEN wMType = 'F' AND mc.wLocation != @pLocation THEN (ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) ELSE 0 END)
	   FROM cteAllIOUPenalty ip
	   LEFT JOIN mCompany mc ON ip.wCompNo = mc.wCompNo
	   LEFT JOIN mCage cg ON cg.wCageCodeIn = ip.wCageCodeIn
	   WHERE ip.wActionType = ''
		    AND ip.wDisable_Current != 1
		    AND ip.wDisable_Permanent != 1
		    AND ip.wStatus = 'O'
		    AND ip.wAgentCodeIn = @pAgentCodeIn
		    AND (	  @pLocation IN ('', 'macau')
				  OR mc.wLocation = @pLocation
			   );
    END;

    DECLARE @sCountAuth INT;
    DECLARE @sAgentCode NVARCHAR(20);

    SELECT @sAgentCode = wAgentCode FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn;

    SELECT @sCountAuth = COUNT(*)FROM mAgent WHERE wAgentCode = @sAgentCode AND wType = 'AUTH' AND wStatus = 'A';

    --INSERT INTO @temp SELECT wAgentCodeIn FROM mAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn;
    -- For Agent customer type ratio -----------------------------------
    DECLARE @sRatioGambler NUMERIC(18, 4);
    CREATE TABLE #sTableRatio (
	   wRowID		INT,
	   wYearMth	VARCHAR(6),
	   wCntGambler INT,
	   wCntAgent	INT
    );

    INSERT INTO #sTableRatio EXEC spq.GetAgentSummaryCustRatio '', '', @pAgentCodeIn, 0, '', @pLocation, @sYearMth;

    SELECT
	   --@sRatioGambler = SUM(wCntGambler) / SUM(wCntGambler + wCntAgent)
	   @sRatioGambler = CAST(SUM(wCntGambler) AS NUMERIC(18, 4)) / CAST(SUM(wCntGambler + wCntAgent) AS NUMERIC(18, 4))
    FROM #sTableRatio
    WHERE wCntGambler + wCntAgent > 0;

    SET @sRatioGambler = ISNULL(@sRatioGambler * 100, 0);
    --------------------------------------------------------------------

    DECLARE @sIsShowMDBoss VARCHAR(1) = 'N';

    SELECT @sIsShowMDBoss = mae.wIsPatron
    FROM dbo.mAgentExt mae
    INNER JOIN dbo.mAgent ma ON ma.wUpLvlAgentCodeIn = mae.wAgentCodeIn
						  AND ma.wType = 'AUTH'
						  AND ma.wAuthIdentity = 'MDBOSS'
						  AND ma.wStatus = 'A'
    WHERE mae.wIsPatron = 'Y'
		AND mae.wAgentCodeIn = @pAgentCodeIn;

	CREATE TABLE #sMDAgent ( [wAgentCodeIn] varchar(14), [wUpdDt] datetime2(7) )
	
	INSERT INTO #sMDAgent
	EXEC spq.GetMDAgentLst @pAgentCodeIn


    /**************************************************Rolling Needed to Next Level******************************************************/
    /*DECLARE @sAccountTypeReq TABLE (
	   wAccountType VARCHAR(5),
	   wAmount	 NUMERIC(22, 4)
    );

    INSERT INTO @sAccountTypeReq (wAccountType, wAmount) SELECT wAccountType, wAmount FROM dbo.fnAccountTypeReq();

    DECLARE
	   @sTopAgentCodeIn	 VARCHAR(18),
	   @sRollingToNextLv NUMERIC(22, 4),
	   @sRollingPercentToNextLv NUMERIC(22, 4),
	   @sLastValidDateToNextLv DATE,
	   @sRollingToKeepLv NUMERIC(22, 4),
	   @sRollingPercentToKeepLv NUMERIC(22, 4),
	   @sLastValidDateToKeepLv DATE;

    SET @sLastValidDateToNextLv = CAST(DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, GETDATE()) + 1, 0)) AS DATE);

    SELECT @sLastValidDateToKeepLv = MAX(eaatt.wValidDate)
    FROM dbo.eAgentAccountTypeTran AS eaatt
    WHERE eaatt.wAgentCodeIn = @pAgentCodeIn;

    CREATE TABLE #sFilterSubAgent (wAgentCodeIn VARCHAR(14));

    CREATE TABLE #sFilterAgent (wAgentCodeIn VARCHAR(14));

    SELECT @sTopAgentCodeIn = wLvlAgentCodeIn
    FROM mAgentLevel al
    WHERE wExpireYearMth = ''
		AND al.wAgentLevel = 1
		AND wAgentCodeIn = @pAgentCodeIn;

    INSERT INTO #sFilterSubAgent (wAgentCodeIn)
    SELECT wAgentCodeIn
    FROM mAgentLevel al WITH (NOLOCK)
    WHERE al.wExpireYearMth = ''
		AND (   ISNULL(@sTopAgentCodeIn, '') = ''
			   OR al.wLvlAgentCodeIn = @sTopAgentCodeIn
		    )
    GROUP BY al.wAgentCodeIn;

    INSERT INTO #sFilterAgent (wAgentCodeIn)
    SELECT wLvlAgentCodeIn
    FROM mAgentLevel al WITH (NOLOCK)
    WHERE al.wExpireYearMth = ''
		AND wAgentCodeIn = @pAgentCodeIn
    GROUP BY al.wLvlAgentCodeIn;

    -- Exclude LineGrp
    SELECT wLineGrp
    INTO #sOtherLineGrp
    FROM mCompanyLineGrp cl
    WHERE cl.wLineGrp != ''
		AND cl.wExpireYearMth = ''
    GROUP BY cl.wLineGrp;

    -- Exclude ViewGrp (ZCD)
    SELECT 'ZCD' AS wViewGrp INTO #sOtherViewGrp;

    ;WITH cteAgentSoleRolling AS
    (
	   SELECT
		  rtd.wAgentCodeIn,
		  wRolling = ISNULL(SUM(rtd.wRollingClosedAPlayHKD - rtd.wRollingInstantSettledAPlayHKD), 0)
	   FROM dbo.mAgentBalRollingDay rtd WITH (NOLOCK)
	   INNER JOIN mAgent a WITH (NOLOCK) ON rtd.wAgentCodeIn = a.wAgentCodeIn
	   INNER JOIN #sFilterSubAgent filAgent ON filAgent.wAgentCodeIn = rtd.wAgentCodeIn
	   LEFT JOIN #sOtherLineGrp filLG ON a.wLineGrp = filLG.wLineGrp
	   LEFT JOIN #sOtherViewGrp vg ON a.wViewGrp = vg.wViewGrp
	   WHERE rtd.wYearMth = @sYearMth
		    AND filLG.wLineGrp IS NULL
		    AND vg.wViewGrp IS NULL
	   GROUP BY rtd.wAgentCodeIn
    ),
		cteAgentLineRolling AS
    (
	   SELECT
		  a.wAgentCodeIn,
		  wRolling = ISNULL(SUM(r.wRolling), 0)
	   FROM mAgent a WITH (NOLOCK)
	   INNER JOIN mAgentLevel al WITH (NOLOCK) ON a.wAgentCodeIn = al.wLvlAgentCodeIn
										 AND al.wExpireYearMth = ''
										 AND (	a.wShareLevel = al.wShareLevel
											    OR al.wGroupHasCapital = 0
											)
	   LEFT JOIN #sOtherLineGrp fil ON a.wLineGrp = fil.wLineGrp
	   LEFT JOIN #sOtherViewGrp vg ON a.wViewGrp = vg.wViewGrp
	   LEFT JOIN cteAgentSoleRolling r ON r.wAgentCodeIn = al.wAgentCodeIn
	   WHERE a.wAgentLevel >= 3
		    AND a.wType = 'AGENT'
		    AND fil.wLineGrp IS NULL
		    AND vg.wViewGrp IS NULL
		    AND (SELECT COUNT(*)FROM #sFilterAgent) = 0
		    OR a.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY a.wAgentCodeIn
    )
    SELECT
	   @sRollingToNextLv = (ISNULL(atr.wAmount, 0) - ISNULL(r.wRolling, 0)),
	   @sRollingToKeepLv = (ISNULL(atr2.wAmount, 0) - ISNULL(r.wRolling, 0)),
	   @sRollingPercentToNextLv = CASE
								WHEN @sRollingToNextLv <= 0 THEN 100
								WHEN ISNULL(atr.wAmount, 0.0000) = 0 THEN 0
								ELSE (ISNULL(r.wRolling, 0.0000) / (ISNULL(atr.wAmount, 0.0000)) * 100)
							END,
	   @sRollingPercentToKeepLv = CASE
								WHEN @sRollingToKeepLv <= 0 THEN 100
								WHEN ISNULL(atr2.wAmount, 0.0000) = 0 THEN 0
								ELSE (ISNULL(r.wRolling, 0.0000) / (ISNULL(atr2.wAmount, 0.0000)) * 100)
							END
    FROM cteAgentLineRolling r
    INNER JOIN mAgent a WITH (NOLOCK) ON r.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN @sAccountTypeReq atr ON a.wAccountType + 1 = atr.wAccountType
    LEFT JOIN @sAccountTypeReq atr2 ON a.wAccountType = atr.wAccountType
							    AND @sYearMth = FORMAT(@sLastValidDateToKeepLv, 'yyyyMM');

    
	*/
    /**************************************************END Rolling Needed to Next Level******************************************************/





    ;WITH cteAgentBal AS
    (
	   SELECT
		  ab.wAgentCodeIn,
		  wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
		  wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
		  wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
		  wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
	   FROM mAgentBal ab WITH (NOLOCK)
	   LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
	   INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
	   INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = ab.wCageCodeIn
	   INNER JOIN (SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn
																							   OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
	   GROUP BY ab.wAgentCodeIn
    ), cteAgentCreditTranPreset AS
	(
		Select wAgentCodeIn, MIN(wCreditEndDate) AS wLastCreditPresetDay from eCreditTranPreset 
		where wAgentCodeIn = @pAgentCodeIn AND wStatus in ('P','D','A') AND wCurrCode = 'HKD' AND wCreditEndDate > CAST(GETDATE() AS DATE)
		Group by wAgentCodeIn
	)
    SELECT
	   a.RowID,
	   a.wCompNo,
	   a.wCageCodeIn,
	   a.wGroupNo,
	   a.wAgentNo,
				  --a.wAgentCode,
	   (CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
	   a.wAgentCode_Src,
	   a.wAgentCode_Old,
				  --a.wAgentCode_Display,
	   (CASE WHEN a.wLineGrp = 'V' THEN '(' + a.wAgentCode_Old + ')' + a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
	   a.wSubCode,
	   a.wAgentCodeIn,
	   CASE WHEN ISNULL(a.wCName, '') = '' THEN a.wEName ELSE a.wCName END AS wCName,
	   a.wEName,
	   a.wNickName,
	   a.wSex,
	   a.wBirthDate,
	   a.wAddress,
	   a.wTel,
	   a.wTelSMS,
	   a.wTelSMS_Roll,
	   a.wIDType,
	   a.wIDNo,
	   a.wNationality,
	   country.wCName + (CASE WHEN (a.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wProvince,
	   a.wCounty,
	   a.wLang1,
	   a.wLang2,
	   a.wRemark,
	   a.wWebPassword,
	   a.wAgentLevel,
	   a.wUpLvlAgentCodeIn,
				  --a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wAllLevelAgentCodeIn, 
				  --		a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
	   a.wRelateAgentCodeIn,
	   a.wAccountType,
	   a.wCreateDate,
	   a.wTerminateDate,
	   a.wStatus,
	   a.wType,
	   a.wSort1,
	   a.wSort2,
	   a.wSort3,
	   a.wShareJoinDate,
	   a.wIsShareGrp,
	   a.wShareLevel,
	   a.wLineGrp,
	   a.wUpdBy,
	   a.wUpdDt,
	   a.wPassptExpiry,
	   wHasIVRPwd = CASE WHEN ISNULL(a.wIVRPwd, '') != '' THEN 'Y' ELSE 'N' END,
				  --upLv.wAgentCode AS wUpLvAgentCode,
	   (CASE WHEN upLv.wLineGrp = 'V' THEN upLv.wAgentCode_Old ELSE upLv.wAgentCode END) AS wUpLvAgentCode,
	   upLv.wCName AS wUpLvAgentCName,
	   wUpLvCreateDate = upLv.wCreateDate,
	   aI.wAgentCode AS wIAgentCode,
	   aI.wCName AS wIAgentCName,
	   aI2.wAgentCode AS wI2AgentCode,
	   aI2.wCName AS wI2AgentCName,
	   ISNULL(@sCountAuth, 0) AS wCountAuth,
	   c.wCName AS wCageCName,
	   CASE WHEN ISNULL(a.wLineGrp_CompCName,'') = ''  THEN comp.wCName ELSE a.wLineGrp_CompCName END AS wCompCName,
	   al.wCName AS wLang1CName,
	   ac.wCardNo,
	   country.wCName AS wCountryCName,
	   cd_Pro.wCName AS wProvinceName,
	   a.wAgentType, --luAgentType.wTitle,
	   wLevelType = luLevelType.wTitle,
	   wAccountTypeName = luAccountType.wTitle + ISNULL(luAccountTypeName.wTitle, ''),
	   ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
	   ISNULL(ab.wHoldChipAmt, 0) AS wHoldChipAmt,
	   ISNULL(ab.wCapitalAmt, 0) AS wCapitalAmt,
	   wUpLvStoreCashChip = ISNULL(abUpLv.wStoreCashChip, 0),
	   wUpLvHoldChipAmt = ISNULL(abUpLv.wHoldChipAmt, 0),
	   wUpLvCapitalAmt = ISNULL(abUpLv.wCapitalAmt, 0),
	   wUpLvMthInterestAmt = ISNULL(abUpLv.wMthInterestAmt, 0),
	   ISNULL(@sIOUPenalty, 0) + ISNULL(@sIOUPenaltyForeignHKD, 0) AS wIOUPenalty,
	   ISNULL(@sIOUYPenalty, 0) + ISNULL(@sIOUYPenaltyForeignHKD, 0) AS wIOUYPenalty,
	   ISNULL(@sIOUFPenalty, 0) + ISNULL(@sIOUFPenaltyForeignHKD, 0) AS wIOUFPenalty,
	   (ISNULL(a.wIDExpireDate, a.wPassptExpiry)) AS wIDExpireDate,
	   a.wIsDirectCreditAcc AS wIsDirectCreditAcc,
	   a.wExpTerminate AS wExpTerminate,
	   a.wExpAutoTransfer AS wExpAutoTransfer,
	   (CASE
		    WHEN ass.wMainResponseStaff IS NULL
			    AND ass.wBdGroup IS NULL
			    AND ass.wMarketResponseStaff IS NULL
			    AND ass.wOverseaResponseStaff IS NULL THEN ''
		    ELSE ISNULL(ass.wMainResponseStaff, '') + ' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | ' + ISNULL(ass.wOverseaResponseStaff, '')
	    END
	   ) AS wFollowGroup,
	   ISNULL(ass.wMainResponseStaff, '') AS wMainResponseStaff,
	   ISNULL(ass.wBdGroup, '') AS wBdGroup,
	   ISNULL(ass.wMarketResponseStaff, '') AS wMarketResponseStaff,
	   ISNULL(ass.wOverseaResponseStaff, '') AS wOverseaResponseStaff,
	   wRatioGambler = CAST(@sRatioGambler AS INT),
	   wGrpTotAmt_Cash = ISNULL(ab.wStoreCashChip, 0),
	   wMthInterestAmt = ISNULL(ab.wMthInterestAmt, 0),
	   a.wShareGrp,
	   wStopM = ISNULL(ae.wStopM, 'N'),
	   wStopSettleTran = ISNULL(ae.wStopSettleTran, 'N'),
	   wMarketLevelType = CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end,
	   ae.wIsPatron,
	   ae.wIsExtGrp,
	   --@sRollingToNextLv AS wRollingToNextLv,
	   --@sRollingPercentToNextLv AS wRollingPercentToNextLv,
	   --@sLastValidDateToNextLv AS wLastValidDateToNextLv,
	   --@sRollingToKeepLv AS wRollingToKeepLv,
	   --@sRollingPercentToKeepLv AS wRollingPercentToKeepLv,
	   --@sLastValidDateToKeepLv AS wLastValidDateToKeepLv,
	   @sIsShowMDBoss AS wIsShowMDBoss,
	   CASE WHEN actp.wLastCreditPresetDay > ct.wCreditExpiryDate  OR actp.wLastCreditPresetDay IS NULL THEN ct.wCreditExpiryDate ELSE actp.wLastCreditPresetDay END AS wCreditExpiryDate,
	   N'股東條件' AS wCommCondition,
	   CASE WHEN mda.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END AS wIsMDAgent
    FROM (SELECT * FROM mAgent (NOLOCK) WHERE wAgentCodeIn = @pAgentCodeIn) AS a
    LEFT JOIN mAgent aI ON a.wIntroducerCodeIn = aI.wAgentCodeIn
    LEFT JOIN mAgent aI2 ON a.wIntroducerCodeIn2 = aI2.wAgentCodeIn
    LEFT JOIN mAgent upLv ON a.wUpLvlAgentCodeIn = upLv.wAgentCodeIn
	LEFT JOIN mAgentExt ae (NOLOCK) ON a.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
    LEFT JOIN mCage c ON a.wCageCodeIn = c.wCageCodeIn
    LEFT JOIN mCompany comp ON a.wCompNo = comp.wCompNo
    LEFT JOIN mAgentLang al ON a.wLang1 = al.wLangCode
    LEFT JOIN mAgentCard ac ON a.wAgentCodeIn = ac.wAgentCodeIn
						 AND ac.wType = 30
						 AND ac.wStatus = 'A'
    LEFT JOIN mCountry country ON a.wNationality = country.wCountryCode
    LEFT JOIN mCountryDtl cd_Pro ON ae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_City ON ae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Coun ON ae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Street ON ae.wStreetCode = cd_Street.wCountryDtlCode
    LEFT JOIN mLookUp luAgentType ON a.wAgentType = luAgentType.wCode
							  AND luAgentType.wType = 'AGENTTYPE'
							  AND luAgentType.wActive = 'Y'
    LEFT JOIN mLookUp luLevelType ON a.wLevelType = luLevelType.wCode
							  AND luLevelType.wType = 'AGENTLEVEL'
							  AND luLevelType.wActive = 'Y'
    LEFT JOIN mLookUp luAccountType ON a.wAccountType = luAccountType.wCode
							    AND luAccountType.wType = 'AGENT_ACCT_TYPE'
							    AND luAccountType.wActive = 'Y'
    LEFT JOIN mLookUp luAccountTypeName ON a.wAccountType = luAccountTypeName.wCode
								   AND luAccountTypeName.wType = 'ACCT_TYPE_AMT'
								   AND luAccountTypeName.wActive = 'Y'
    LEFT JOIN cteAgentBal ab ON ab.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN cteAgentBal abUpLv ON abUpLv.wAgentCodeIn = a.wUpLvlAgentCodeIn
    LEFT JOIN mAgentAssistance ass ON ass.wAgentCodeIn = a.wAgentCodeIn    
	LEFT JOIN eCreditTran ct 
	ON ct.wAgentCodeIn = a.wAgentCodeIn AND ct.wstatus ='O' AND ct.wCurrCode ='HKD'
	LEFT JOIN cteAgentCreditTranPreset actp
	ON actp.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN #sMDAgent mda
	ON a.wAgentCodeIn = mda.wAgentCodeIn
	;

    IF OBJECT_ID('tempdb..#sMDAgent') IS NOT NULL
	   DROP TABLE #sMDAgent;
    IF OBJECT_ID('tempdb..#sTableRatio') IS NOT NULL
	   DROP TABLE #sTableRatio;
END
GO
