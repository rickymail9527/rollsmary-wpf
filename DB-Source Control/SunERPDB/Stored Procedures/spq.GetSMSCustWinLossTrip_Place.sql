SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSCustWinLossTrip_Place] (
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '10000000020972'
		*/
    @pTableRid AS  BIGINT	 = 0,
    @pTableName AS VARCHAR(30) = '', -- eCustWinLossTran | eMDContactNotes
    @pTripRid AS   BIGINT	 OUTPUT
)
AS
--DECLARE
--    --@pTableRid AS  BIGINT	 = 1000021365,
--    --@pTableName AS VARCHAR(30) = 'eCustWinLossTran', -- eCustWinLossTran | eMDContactNotes
--    --@pTripRid AS   BIGINT	 = 0;

----@pTableRid AS  BIGINT	 = 10000000020672,
----@pTableName AS VARCHAR(30) = 'eCustWinLossTran', -- eCustWinLossTran | eMDContactNotes
----@pTripRid AS   BIGINT	 = 0;

BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE (
	   RowID				    BIGINT,
	   wTripRid			    BIGINT,
	   wTripTitle			    NVARCHAR(30),
	   wTripStartDateTime	    DATETIME2(7),
	   wTripEndDateTime		    DATETIME2(7),
	   wTripPlayType		    VARCHAR(10),
	   wTripType			    VARCHAR(10),
	   wTripRemark			    NVARCHAR(200),
	   wTripStatus			    VARCHAR(1),
	   wLastTripRid		    BIGINT,
	   wAgentCodeIn		    VARCHAR(14),
	   wAgentCode			    NVARCHAR(20),
	   wAgentCode_Display	    NVARCHAR(30),
	   wAgentName			    NVARCHAR(50),
	   wAgentNickName		    NVARCHAR(40),
	   wAgentWrittenLang	    VARCHAR(50),
	   wCustName			    NVARCHAR(30),
	   wRollCount			    INT,
	   wIsGrpFirst			    VARCHAR(1),
	   wCapital			    DECIMAL(18, 4),
	   wCapitalRemark		    NVARCHAR(1000),
	   wLeaveRemark		    NVARCHAR(200),
	   wCurrCode			    VARCHAR(3),
	   wCustWinLoss		    DECIMAL(18, 4),
	   wStatus			    VARCHAR(1),
	   wUpdDt				    DATETIME2(7),
	   wStartTime			    DATETIME2(7),
	   wEndTime			    DATETIME2(7),
	   wRealStartTime		    DATETIME2(7),
	   wRealEndTime		    DATETIME2(7),
	   wWinLoss			    DECIMAL(18, 4),
	   wRolling			    DECIMAL(18, 4),
	   wDaysAfterLastCheckIn	    INT,
	   wDaysAfterLastCheckInComp NVARCHAR(30),
	   wDaysAfterLastCheckInDate DATETIME2(7),
	   wPlayType			    VARCHAR(10),
	   wDaysAfterAgentCreated    INT,
	   wCountry			    NVARCHAR(100),
	   wProvince			    NVARCHAR(20),
	   wCity				    NVARCHAR(20),
	   wCounty			    NVARCHAR(20),
	   wStreet			    NVARCHAR(20),
	   wCRMAgentIdentity	    VARCHAR(20),
	   --wCheckInCount		    INT,
	   wFinishAdviceComplaint    INT,
	   wTotalAdviceComplaint	    INT,
	   wTotalRolling		    DECIMAL(18, 4),
	   wTotalWinLoss		    DECIMAL(18, 4),
	   wMaxRollingKey		    DECIMAL(18, 4),
	   wLastTripCapital		    DECIMAL(18, 4),
	   wLastTripWinLoss		    DECIMAL(18, 4),
	   wGiftAmount			    DECIMAL(18, 4),
	   wLastGiftAmount		    DECIMAL(18, 4),
	   wAdviceComplaintType	    VARCHAR(30),
	   wAdviceComplaintRowID	    BIGINT,
	   wGiftRid			    BIGINT,
	   wLastGiftRid		    BIGINT,
	   wContactRemark		    NVARCHAR(3800),
	   wOnSiteRemark		    NVARCHAR(3800),
	   wRelateCustWLTranRID	    BIGINT
    );
    SELECT * FROM @sRtn sr;
    RETURN;

    DECLARE
	   --@sCustWinLossBatchNo		VARCHAR(14),
	   --@sRollTranNo			VARCHAR(14),
	   --@sRollTranRID			BIGINT,
	   @sAgentCodeIn			VARCHAR(14),
	   @sAgentCode				NVARCHAR(20),
	   @sAgentCode_Display		NVARCHAR(30),
	   --@sAgentLevel			INT,
	   @sAgentName				NVARCHAR(50),
	   @sAgentNickName			NVARCHAR(40),
	   @sUpAgentCode_Display		NVARCHAR(30)	= '',
	   @sUpAgentName			NVARCHAR(50)	= '',
	   --@sAgentStaffName			NVARCHAR(50),
	   --@sCustName				NVARCHAR(30),
	   @sRollCount				INT,
	   @sThisMthRolling			NUMERIC(22, 4) = 0,
	   @sCredit				NUMERIC(18, 4) = 0,
	   @sOutStanding			NUMERIC(18, 4) = 0,
	   @sIsShare				VARCHAR(1)	= 'N',
	   @sIsHighDeposit			VARCHAR(1)	= 'N',
	   @sIsShareMth			VARCHAR(1)	= 'N',
	   @sAccountType			VARCHAR(15),
	   @sAgentType				NVARCHAR(50),
	   @sAppliedBy				NVARCHAR(50),
	   @sLevelType				NVARCHAR(15),
	   --@sIsCageFirst			VARCHAR(1),
	   @sIsGrpFirst			VARCHAR(1),
	   @sCapital				NUMERIC(18, 4),
	   --@sStartTime				DATETIME2(7),
	   --@sEndTime				DATETIME2(7),
	   --@sDate					DATETIME,
	   --@sStatus				VARCHAR(5),
	   @sOperateType			VARCHAR(5)	= '',
	   @sWinLoss				NUMERIC(18, 4),
	   @sRolling				NUMERIC(18, 4),
	   @sTotalWinLoss			NUMERIC(18, 4),
	   @sTotalRolling			NUMERIC(18, 4),
	   @sMaxRollingKey			NUMERIC(18, 4),
	   --@sDailyClientCount		INT,
	   --@sDailyTtlClientCount		INT,
	   --@sVVIPCount				INT,
	   --@sVIPCount				INT,
	   --@sShareCount			INT,
	   --@sOtherCount			INT,
	   @sThisMonthCageCount		INT			= 0,
	   @sThisMonthGrpCount		INT			= 0,
	   --@sCompNo				INT,
	   --@sCageCodeIn			VARCHAR(14),
	   --@sLocationGrp			VARCHAR(15),
	   --@sTtlAgentCount			INT,
	   @sDaysAfterLastCheckIn	INT,
	   --@sCheckInCount			INT,
	   @sDaysAfterLastCheckInComp NVARCHAR(30),
	   @sDaysAfterLastCheckInDate DATETIME2(7),
	   @sYearMth				VARCHAR(6),
	   --@sCompStaffTel			VARCHAR(500),
	   --@sAgentLineGrp			NVARCHAR(10),
	   --@sAgentHasOverSea		INT,
	   --@sCashCapital			NUMERIC(18, 4),
	   --@sMarketingTel			VARCHAR(4000),
	   --@sOverseaTeamTel			VARCHAR(4000),
	   --@sDevelopmentTel			VARCHAR(4000),
	   --@sUpdtBy				BIGINT,
	   --@sUpdCName				NVARCHAR(30),
	   --@sUsrID				VARCHAR(15),
	   --@sCurrCode				VARCHAR(3),
	   --@sBPlayRefNo			VARCHAR(15)	= '',
	   --@sBPlayRowID AS			BIGINT,
	   --@sBPlayDtlRowID AS		BIGINT,
	   @sAgentPortionStr		NVARCHAR(300)	= '',
	   @sAgentWrittenLang		VARCHAR(50)	= '',
	   --@sCompCName				NVARCHAR(30),
	   --@sCompEName				NVARCHAR(40),
	   --@sCageCName				NVARCHAR(30),
	   --@sCageEName				NVARCHAR(40),
	   --@sPlayType				VARCHAR(10),
	   --@sCapitalRemark			NVARCHAR(200),
	   --@sLeaveRemark			NVARCHAR(200),
	   --@sShowType				VARCHAR(10),
	   --@sCapitalIOU			NUMERIC(18, 4),
	   --@sRelateCustWLTranRID		BIGINT,
	   --@sPotentialSMS			CHAR(1),
	   --@sIsShareGame			CHAR(1),
	   --@sIsGambleTableUp		CHAR(1),
	   --@sGambleTableUpAmt		NUMERIC(18, 4),
	   --@sSMSRemark				NVARCHAR(200),
	   --@sShowSMSRemark			CHAR(1),
	   @sDaysAfterAgentCreated	INT,
	   --@sLikeRemark			NVARCHAR(200),
	   --@sCustAgentType			NVARCHAR(30),
	   --@sCustRemark			NVARCHAR(200),
	   @sCountry				NVARCHAR(100),
	   @sProvince				NVARCHAR(20),
	   @sCity					NVARCHAR(20),
	   @sCounty				NVARCHAR(20),
	   @sStreet				NVARCHAR(20),
	   @sAgentIdentity			VARCHAR(20),
	   @sFinishAdviceComplaint	INT,
	   @sTotalAdviceComplaint	INT,
	   @sLastTripWinLoss		NUMERIC(18, 4),
	   @sLastTripCapital		NUMERIC(18, 4),
	   @sGiftAmount			NUMERIC(18, 4),
	   @sLastGiftAmount			NUMERIC(18, 4),
	   @sAdviceComplaintType		VARCHAR(30),
	   @sAdviceComplaintRowID	BIGINT,
	   @sGiftRid				BIGINT,
	   @sLastGiftRid			BIGINT,
	   @sContactRemark			NVARCHAR(3800),
	   @sOnSiteRemark			NVARCHAR(3800);

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    SELECT * INTO #sTmpCustWinLossTran FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WHERE 1 = 0;

    SELECT
	   fgcla.wCurrCode,
	   fgcla.wCName,
	   fgcla.wEName,
	   fgcla.wFxRate,
	   fgcla.wFxRateDivide,
	   fgcla.wFxRate_Mth,
	   fgcla.wFxRateDivide_Mth,
	   fgcla.wToCurrCode,
	   fgcla.wCurrCodeAvailable
    INTO #sAllCurrList
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    DECLARE
	   @sTripRid		   BIGINT,
	   @sTripTitle		   NVARCHAR(30),
	   @sTripStartDateTime DATETIME2(7),
	   @sTripEndDateTime   DATETIME2(7),
	   @sTripPlayType	   VARCHAR(10),
	   @sTripType		   VARCHAR(10),
	   @sTripRemark	   NVARCHAR(200),
	   @sTripStatus	   CHAR(1),
	   @sLastTripRid	   BIGINT = 0;

    SET @sYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(95);

    -----------------------------
    IF (@pTableName NOT IN ('eCustWinLossTran', 'eMDContactNotes'))
    BEGIN
	   SELECT * FROM @sRtn AS sr;
	   RETURN;
    END;
    ELSE
    BEGIN
	   SELECT
		  et.RowID,
		  et.wAgentCodeIn,
		  et.wTripTitle,
		  et.wLocationGrp,
		  et.wStartDateTime,
		  et.wEndDateTime,
		  et.wType,
		  et.wTripType,
		  et.wRemark,
		  et.wStatus,
		  et.wCreateDateTime,
		  et.wCreateBy,
		  et.wUpdBy,
		  et.wUpdDt
	   INTO #sTmpTrip
	   FROM RollsMary.dbo.eTripDtl AS etd
	   INNER JOIN RollsMary.dbo.eTrip AS et ON et.RowID = etd.wTripRid
	   LEFT JOIN RollsMary.dbo.eCustWinLossTran AS ecwlt ON ecwlt.RowID = @pTableRid
										 AND @pTableName = 'eCustWinLossTran'
	   WHERE ((   etd.wTableName = @pTableName
			    AND etd.wTableRid = @pTableRid
			)
			OR (	  ISNULL(ecwlt.wRelateCustWLTranRID, 0) = etd.wTableRid
				  AND etd.wTableRid <> 0
				  AND @pTableName = 'eCustWinLossTran'
			)
		    )
		    AND ISNULL(et.wType, '') IN ('BOOKING', 'WALKIN');

	   --SELECT * FROM #sTmpTrip AS stt;

	   SELECT
		  @sAgentCodeIn = stt.wAgentCodeIn,
		  @pTripRid = stt.RowID,
		  @sTripRid = stt.RowID,
		  @sTripStartDateTime = stt.wStartDateTime,
		  @sTripEndDateTime = stt.wEndDateTime,
		  @sTripPlayType = stt.wType
	   FROM #sTmpTrip AS stt;

	   -- No Booking Trip
	   WITH cteData AS
	   (
		  SELECT ecwlt.*
		  FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		  WHERE ISNULL(@sTripRid, 0) = 0
			   AND ecwlt.RowID = @pTableRid
			   AND @pTableName = 'eCustWinLossTran'
		  UNION
		  SELECT ecwlt.*
		  FROM RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
		  INNER JOIN RollsMary.dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = emcn.wRollTranNo
		  INNER JOIN RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = ert.wTranNo
		  WHERE ISNULL(@sTripRid, 0) = 0
			   AND emcn.RowID = @pTableRid
			   AND @pTableName = 'eMDContactNotes'
	   )
	   INSERT INTO #sTmpCustWinLossTran SELECT * FROM cteData AS d WHERE ISNULL(@sTripRid, 0) = 0;

	   SELECT
		  @sContactRemark = emcn.wContactRemark,
		  @sOnSiteRemark = emcn.wOnSiteRemark
	   FROM RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
	   WHERE ISNULL(@sTripRid, 0) = 0
		    AND emcn.RowID = @pTableRid;

	   --SELECT * FROM #sTmpCustWinLossTran AS stcwlt;

	   WITH cteData AS
	   (
		  SELECT
			 ert.wAgentCodeIn,
			 ecwlt.wRealStartTime,
			 ecwlt.wRealEndTime
		  FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		  INNER JOIN RollsMary.dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
		  WHERE ISNULL(@sTripRid, 0) = 0
			   AND ecwlt.RowID = @pTableRid
			   AND @pTableName = 'eCustWinLossTran'
		  UNION
		  SELECT
			 MAX(ert.wAgentCodeIn) AS wAgentCodeIn,
			 MIN(ecwlt.wRealStartTime) AS wRealStartTime,
			 MAX(ecwlt.wRealEndTime) AS wRealEndTime
		  FROM RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
		  INNER JOIN RollsMary.dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = emcn.wRollTranNo
		  LEFT JOIN RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = ert.wTranNo
		  WHERE ISNULL(@sTripRid, 0) = 0
			   AND emcn.RowID = @pTableRid
			   AND @pTableName = 'eMDContactNotes'
	   )
	   SELECT
		  @sAgentCodeIn = d.wAgentCodeIn,
		  @sTripStartDateTime = ISNULL(d.wRealStartTime, @sNow),
		  @sTripEndDateTime = ISNULL(d.wRealEndTime, @sNow),
		  @sTripPlayType = ''
	   FROM cteData AS d
	   WHERE ISNULL(@sTripRid, 0) = 0;

	   --SELECT @sAgentCodeIn, @sTripStartDateTime, @sTripEndDateTime, @sTripPlayType;


	   SELECT TOP 1
		  *
	   INTO #sLastTrip
	   FROM RollsMary.dbo.eTrip AS et
	   WHERE et.wAgentCodeIn = @sAgentCodeIn
		    AND et.wType IN ('BOOKING', 'WALKIN')
		    --AND et.wTripType = 'GAMING'
		    AND et.wStartDateTime < @sTripStartDateTime
	   ORDER BY et.wStartDateTime DESC;

	   SELECT @sLastTripRid = ISNULL(slt.RowID, 0)FROM #sLastTrip AS slt;

    --SELECT * FROM #sLastTrip AS slt;
    END;

    -- Agent Info
    SELECT
	   @sAgentCode = ma.wAgentCode,
	   @sAgentCode_Display = ma.wAgentCode_Display,
	   @sAgentName = ma.wCName,
	   @sAgentNickName = ma.wNickName,
	   @sAgentWrittenLang = ma.wWrittenLang,
	   @sAccountType = ma.wAccountType,
	   @sAgentType = ISNULL(ma.wAgentType, ''), --ISNULL(ml.wTitle, ''),
	   @sLevelType = ISNULL(mla.wTitle, ''),
	   @sAppliedBy = ISNULL(mlb.wTitle, ''),
	   @sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, dbo.fnUTC8Now()),
	   @sCountry = mc.wCName,
	   @sProvince = mcd.wCName + mcd.wCSuffix,
	   @sCity = mcd2.wCName + mcd2.wCSuffix,
	   @sCounty = mcd3.wCName + mcd3.wCSuffix,
	   @sStreet = mae.wStreetCode
    FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
    LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    --LEFT JOIN mLookup ml
    --	ON ma.wAgentType = ml.wCode
    --		AND ml.wType = 'ACCT_AGENTTYPE'
    LEFT JOIN RollsMary.dbo.mLookUp mla ON ma.wLevelType = mla.wCode
						   AND mla.wType = 'AGENTLEVEL'
    LEFT JOIN RollsMary.dbo.mLookUp mlb ON ma.wAppliedBy = mlb.wCode
						   AND mlb.wType = 'ACCT_APPLIEDBY'
    LEFT JOIN RollsMary.dbo.mCountry AS mc ON mc.wCountryCode = ma.wNationality
    LEFT JOIN RollsMary.dbo.mCountryDtl mcd ON mcd.wCountryDtlCode = mae.wProvinceCode
    LEFT JOIN RollsMary.dbo.mCountryDtl mcd2 ON mcd2.wCountryDtlCode = mae.wCityCode
    LEFT JOIN RollsMary.dbo.mCountryDtl mcd3 ON mcd3.wCountryDtlCode = mae.wCountyCode
    WHERE ma.wAgentCodeIn = @sAgentCodeIn;

    SELECT
	   @sAgentIdentity = ai.wAgentIdentity,
	   @sAgentType = ai.wAgentIdentity
    FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

    -- Get CustWinLossTran
    WITH cteData AS
    (
	   SELECT cwt.*
	   FROM RollsMary.dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
	   INNER JOIN RollsMary.dbo.eTripDtl AS etd ON etd.wTableName = 'eCustWinLossTran'
								  AND etd.wTableRid = cwt.RowID
	   INNER JOIN #sTmpTrip AS stt ON stt.RowID = etd.wTripRid
	   WHERE etd.wStatus = 'A'
	   UNION
	   SELECT cwt.*
	   FROM RollsMary.dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
	   INNER JOIN #sTmpCustWinLossTran AS stcwlt ON stcwlt.RowID = cwt.RowID
	   WHERE ISNULL(@sTripRid, 0) = 0
    )
    SELECT
	   cwt.RowID,
	   cwt.wRollTranNo,
	   cwt.wRealStartTime,
	   cwt.wRealEndTime,
	   cwt.wStatus,
	   cwt.wRollingAmt,
	   cwt.wCompNo,
	   cwt.wBatchNo,
	   cwt.wOperateType,
	   cwt.wUpdBy,
	   cwt.wCurrCode,
	   cwt.wPlayType,
	   cwt.wCapitalRemark,
	   cwt.wLeaveRemark,
	   wRelateCustWLTranRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END),
	   cwt.wPotentialSMS,
	   cwt.wIsShareGame,
	   cwt.wIsGambleTableUp,
	   cwt.wGambleTableUpAmt,
	   cwt.wAgentType,
	   cwt.wLikeRemark,
	   cwt.wCustRemark,
	   cwt.wShowSMSRemark,
	   cwt.wSMSRemark,
	   cwt.wCageCodeIn,
	   cwt.wCustomerRid,
	   cwt.wDate
    INTO #sCustWinLossTran
    FROM cteData AS cwt WITH (NOLOCK);

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- 上個Trip All CustWinLoss
    WITH cteAllCustWinLossTran AS
    (
	   SELECT
		  RowID,
		  wRollTranNo,
		  wRealStartTime,
		  wRealEndTime,
		  wStatus,
		  wRollingAmt,
		  wCompNo,
		  wBatchNo,
		  wOperateType,
		  wUpdBy,
		  wCurrCode,
		  wPlayType,
		  wCapitalRemark,
		  wLeaveRemark,
		  wRelateCustWLTranRID,
		  wPotentialSMS,
		  wIsShareGame,
		  wIsGambleTableUp,
		  wGambleTableUpAmt,
		  wAgentType,
		  wLikeRemark,
		  wCustRemark,
		  wShowSMSRemark,
		  wSMSRemark,
		  wCageCodeIn,
		  wCustomerRid,
		  wDate,
		  wWinLoss
	   FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wRollTranNo,
		  wRealStartTime,
		  wRealEndTime,
		  wStatus,
		  wRollingAmt,
		  wCompNo,
		  wBatchNo,
		  wOperateType,
		  wUpdBy,
		  wCurrCode,
		  wPlayType,
		  wCapitalRemark,
		  wLeaveRemark,
		  wRelateCustWLTranRID,
		  wPotentialSMS,
		  wIsShareGame,
		  wIsGambleTableUp,
		  wGambleTableUpAmt,
		  wAgentType,
		  wLikeRemark,
		  wCustRemark,
		  wShowSMSRemark,
		  wSMSRemark,
		  wCageCodeIn,
		  wCustomerRid,
		  wDate,
		  wWinLoss
	   FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    )
    SELECT
	   cwt.RowID,
	   cwt.wRollTranNo,
	   cwt.wRealStartTime,
	   cwt.wRealEndTime,
	   cwt.wStatus,
	   cwt.wRollingAmt,
	   cwt.wCompNo,
	   cwt.wBatchNo,
	   cwt.wOperateType,
	   cwt.wUpdBy,
	   cwt.wCurrCode,
	   cwt.wPlayType,
	   cwt.wCapitalRemark,
	   cwt.wLeaveRemark,
	   wRelateCustWLTranRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END),
	   cwt.wPotentialSMS,
	   cwt.wIsShareGame,
	   cwt.wIsGambleTableUp,
	   cwt.wGambleTableUpAmt,
	   cwt.wAgentType,
	   cwt.wLikeRemark,
	   cwt.wCustRemark,
	   cwt.wShowSMSRemark,
	   cwt.wSMSRemark,
	   cwt.wCageCodeIn,
	   cwt.wCustomerRid,
	   cwt.wDate,
	   cwt.wWinLoss
    INTO #sLastTripCustWinLossTran
    FROM cteAllCustWinLossTran AS cwt
    INNER JOIN RollsMary.dbo.eTripDtl AS etd ON etd.wTableName = 'eCustWinLossTran'
							   AND etd.wTableRid = cwt.RowID
    INNER JOIN #sLastTrip AS stt ON stt.RowID = etd.wTripRid
    WHERE etd.wStatus = 'A';

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- 集團首次, 本館首次, 本金, 轉碼
    WITH cteAllRollTran AS
    (
	   SELECT
		  vwrt.RowID,
		  vwrt.wAgentCodeIn,
		  vwrt.wAgentStaffName,
		  vwrt.wIsCageFirst,
		  vwrt.wIsGrpFirst,
		  vwrt.wRollingKey,
		  vwrt.wRolling,
		  vwrt.wShowType,
		  vwrt.wCurrCode,
		  vwrt.wChipCode,
		  vwrt.wTranNo,
		  vwrt.wCageCodeIn
	   FROM #sCustWinLossTran AS scwlt
	   INNER JOIN RollsMary.arch.vwRollTran vwrt WITH (NOLOCK) ON scwlt.wRollTranNo = vwrt.wTranNo
	   UNION ALL
	   SELECT
		  ert.RowID,
		  ert.wAgentCodeIn,
		  ert.wAgentStaffName,
		  ert.wIsCageFirst,
		  ert.wIsGrpFirst,
		  ert.wRollingKey,
		  ert.wRolling,
		  ert.wShowType,
		  ert.wCurrCode,
		  ert.wChipCode,
		  ert.wTranNo,
		  ert.wCageCodeIn
	   FROM #sCustWinLossTran AS scwlt
	   INNER JOIN RollsMary.dbo.eRollTran ert WITH (NOLOCK) ON scwlt.wRollTranNo = ert.wTranNo
    ),
	    cteRollTranDtl AS
    (
	   SELECT
		  art.RowID AS RollTranRID,
		  SUM(ertd.wRolling) AS wRolling
	   FROM cteAllRollTran art
	   INNER JOIN RollsMary.dbo.eRollTranDtl ertd ON art.wTranNo = ertd.wTranNo
	   WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
	   GROUP BY art.wTranNo,
			  art.RowID
	   UNION ALL
	   SELECT
		  art.RowID AS RollTranRID,
		  SUM(vwrd.wRolling) AS wRolling
	   FROM cteAllRollTran art
	   INNER JOIN RollsMary.arch.vwRollTranDtl vwrd ON art.wTranNo = vwrd.wTranNo
	   WHERE ISNULL(vwrd.wSettleInstantTranNo, '') = ''
	   GROUP BY art.RowID
    ),
	    cteRelatedRollTran AS
    (
	   SELECT DISTINCT
		  art.*
	   FROM cteAllRollTran AS art
	   INNER JOIN #sCustWinLossTran AS scwlt ON scwlt.wRollTranNo = art.wTranNo
    )
    SELECT
	   @sIsGrpFirst = MAX(r.wIsGrpFirst),
	   --@sCapital = SUM(r.wRollingKey * sacl.wFxRate),
	   @sRolling = SUM(CASE WHEN @sRolling <> 0 THEN @sRolling ELSE crtd.wRolling * ISNULL(ccp.wFxRate, 1) * sacl.wFxRate END)
    FROM cteRelatedRollTran r WITH (NOLOCK)
    INNER JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = r.wCurrCode
    LEFT JOIN cteRollTranDtl crtd ON crtd.RollTranRID = r.RowID
    LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod ccp ON r.wCurrCode = ccp.wToCurrCode
									AND r.wChipCode = ccp.wChipCode
									AND ccp.wCageCodeIn = r.wCageCodeIn;

    --SELECT * FROM #sLastTripCustWinLossTran AS sltcwlt;

    -- 上個Trip 本金, 上下數
    WITH cteAllCustWinLossTran AS
    (
	   SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wWinLoss, wCurrCode FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wWinLoss, wCurrCode FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
	    cteAllRelatedTran AS
    (
	   SELECT
		  cwt.*,
		  sacl.wFxRate
	   FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
	   INNER JOIN #sAllCurrList AS sacl ON cwt.wCurrCode = sacl.wCurrCode
	   INNER JOIN #sLastTripCustWinLossTran AS scwlt ON scwlt.wRollTranNo = cwt.wRollTranNo
											  AND (	cwt.RowID = scwlt.wRelateCustWLTranRID
													OR cwt.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
												 )
    ),
	    cteWinLoss AS
    (
	   SELECT wWinLoss = SUM(rt.wWinLoss * rt.wFxRate)FROM cteAllRelatedTran AS rt
    ),
	    cteCapital AS
    (
	   SELECT wCapital = SUM(ecwlr.wAmt * rt.wFxRate)
	   FROM RollsMary.dbo.eCustWinLossRemark AS ecwlr
	   INNER JOIN cteAllRelatedTran AS rt ON rt.RowID = ecwlr.wCustWinLossTranRID
	   WHERE ecwlr.wRemarkType = 'CAPITAL'
		    AND ecwlr.wIsAddCapital = 'Y'
		    AND ISNULL(ecwlr.wDate, '') = ''
    )
    SELECT
	   @sLastTripWinLoss = wl.wWinLoss,
	   @sLastTripCapital = ISNULL(c.wCapital * 10000.0, 0)
    FROM cteWinLoss AS wl,
	    cteCapital AS c;

    -- 要加埋轉更前的上下數
    WITH cteAllCustWinLossTran AS
    (
	   SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wWinLoss, wCurrCode FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRollTranNo, wRelateCustWLTranRID, wWinLoss, wCurrCode FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
	    cteAllRelatedTran AS
    (
	   SELECT
		  cwt.*,
		  sacl.wFxRate
	   FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
	   INNER JOIN #sAllCurrList AS sacl ON cwt.wCurrCode = sacl.wCurrCode
	   INNER JOIN #sCustWinLossTran AS scwlt ON scwlt.wRollTranNo = cwt.wRollTranNo
									    AND (	  cwt.RowID = scwlt.wRelateCustWLTranRID
											  OR cwt.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
										   )
    ),
	    cteWinLoss AS
    (
	   SELECT wWinLoss = SUM(rt.wWinLoss * rt.wFxRate)FROM cteAllRelatedTran AS rt
    ),
	    cteCapital AS
    (
	   SELECT wCapital = SUM(ecwlr.wAmt * rt.wFxRate)
	   FROM RollsMary.dbo.eCustWinLossRemark AS ecwlr
	   INNER JOIN cteAllRelatedTran AS rt ON rt.RowID = ecwlr.wCustWinLossTranRID
	   WHERE ecwlr.wRemarkType = 'CAPITAL'
		    AND ecwlr.wIsAddCapital = 'Y'
		    AND ISNULL(ecwlr.wDate, '') = ''
    )
    SELECT @sWinLoss = wl.wWinLoss, @sCapital = ISNULL(c.wCapital * 10000.0, 0)FROM cteWinLoss AS wl, cteCapital AS c;

    --Condition Checking
    IF (	 @sTripPlayType NOT IN ('BOOKING', 'WALKIN')
		 AND @sCapital < 1000000
	  )
	  OR @sAgentType <> 'GAMBLERS'
    BEGIN
	   SELECT * FROM @sRtn AS sr;
	   RETURN;
    END;

    -- 總轉碼, 上下數
    WITH cteRollingData AS
    (
	   SELECT
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  0 AS wWinLossHKD
	   FROM RollsMary.opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sAllCurrList AS tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND otds.wAgentCodeIn = @sAgentCodeIn
	   GROUP BY otds.wAgentCodeIn
	   UNION ALL
	   SELECT
		  ISNULL(SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
	   FROM RollsMary.dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   WHERE mabrd.wAgentCodeIn = @sAgentCodeIn
	   GROUP BY mabrd.wAgentCodeIn
    )
    SELECT @sTotalRolling = SUM(rd.wRollingHKD), @sTotalWinLoss = SUM(rd.wWinLossHKD)FROM cteRollingData AS rd;

    -- If need this customer winloss
    -- wBatchNo = @sCustWinLossBatchNo
    --SELECT @sDate = wDate
    --FROM dbo.ePlaceShift WITH (NOLOCK)
    --WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn
    --	AND wComplete = 0

    --SELECT @sYearMth = wYear + wMonth
    --FROM dbo.mSettlePeriod WITH (NOLOCK)
    --WHERE wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn
    --	AND (CONVERT(DATE, @sStartTime) BETWEEN wStartDateTime AND wEndDateTime)

    --DECLARE @sUseArch VARCHAR(1) = 'Y';
    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

    -- 在場戶口人數
    --SELECT @sTtlAgentCount = COUNT(DISTINCT rt.wAgentCodeIn)
    --FROM #sAllRollTranByCompNo rt WITH (NOLOCK)
    --WHERE rt.wCompNo = @sCompNo AND rt.wCageCodeIn = @sCageCodeIn
    --	AND NOT (
    --		rt.wStatus = 'C'
    --		AND rt.wStatus_Place = 'C'
    --		)
    --	AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')    
    WITH cteAllRollTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wInDateTime,
		  wRolling,
		  wRollingKey,
		  wCurrCode,
		  wCompNo,
		  wCageCodeIn,
		  wFxRate,
		  wTranNo,
		  wPeriodCodeIn
	   FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wInDateTime,
		  wRolling,
		  wRollingKey,
		  wCurrCode,
		  wCompNo,
		  wCageCodeIn,
		  wFxRate,
		  wTranNo,
		  wPeriodCodeIn
	   FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
    )
    SELECT DISTINCT rt.* INTO #sAllRollTranByAgentCodeIn FROM cteAllRollTran rt WHERE rt.wAgentCodeIn = @sAgentCodeIn;
    --AND 
    --	ISNULL(wShowType,'') in ('','BX')
    -- 戶口的LineGrp & 現金加彩 (for 巿場部)
    --SELECT @sAgentLineGrp = wLineGrp
    --FROM dbo.mAgent WITH (NOLOCK)
    --WHERE wAgentCodeIn = @sAgentCodeIn

    --;WITH cteAllRollTranDtlRatio AS (
    --	SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
    --	UNION ALL
    --	SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
    --)
    --SELECT 
    --   	@sCashCapital = SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END),
    --       @sCapitalIOU = SUM(CASE WHEN rtdr.wRollTypeCode != 'C' THEN rtdr.wRollRatio ELSE 0 END)
    --FROM #sAllRollTranDtl rtd WITH (NOLOCK)
    --INNER JOIN cteAllRollTranDtlRatio rtdr
    --	ON rtd.RowID = rtdr.wReferRID
    --WHERE rtd.wTranNo = @sRollTranNo
    --	AND rtd.wSetType = 'KEY'

    -- 歷史最高本金
    SELECT @sMaxRollingKey = MAX(sartbaci.wRollingKey * sacl.wFxRate)
    FROM #sAllRollTranByAgentCodeIn AS sartbaci
    LEFT JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = sartbaci.wCurrCode;

    -- 戶口距上次入場天數
    IF @sIsGrpFirst != 'Y'
    BEGIN
	   /* old version > OP#12360
		SELECT TOP 1 @sDaysAfterLastCheckIn = DATEDIFF(DAY, rt.wInDateTime, @sStartTime)
		FROM #sAllRollTranByAgentCodeIn rt WITH (NOLOCK)
		WHERE rt.wAgentCodeIn = @sAgentCodeIn
			AND rt.RowID != @sRollTranRID
			AND wInDateTime <= @sStartTime
		--AND 
		--	ISNULL(rt.wShowType,'') in ('','BX')
		ORDER BY wInDateTime DESC
	*/
	   ;WITH cteAllCustWinLossTran AS
	    (
		   SELECT RowID, wRealStartTime, wRollTranNo, wRelateCustWLTranRID FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		   UNION ALL
		   SELECT RowID, wRealStartTime, wRollTranNo, wRelateCustWLTranRID FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	    ),
		    cteLastCustWinLossInTrip AS
	    (
		   SELECT TOP 1 * FROM #sCustWinLossTran AS scwlt ORDER BY scwlt.wRealStartTime
	    )
	   SELECT TOP 1
		  @sDaysAfterLastCheckIn = DATEDIFF(DAY, ecwlt.wRealStartTime, lcwl.wRealStartTime),
		  @sDaysAfterLastCheckInComp = mc.wCName,
		  @sDaysAfterLastCheckInDate = ecwlt.wRealStartTime
	   FROM #sAllRollTranByAgentCodeIn rt WITH (NOLOCK)
	   INNER JOIN cteAllCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = rt.wTranNo
	   INNER JOIN cteLastCustWinLossInTrip lcwl ON 1 = 1
	   INNER JOIN RollsMary.dbo.mCompany mc ON rt.wCompNo = mc.wCompNo
	   WHERE rt.wAgentCodeIn = @sAgentCodeIn
		    AND ISNULL(ecwlt.wRelateCustWLTranRID, 0) <> lcwl.wRelateCustWLTranRID
		    AND ecwlt.RowID <> lcwl.wRelateCustWLTranRID
		    AND ecwlt.wRealStartTime <= lcwl.wRealStartTime
	   ORDER BY ecwlt.wRealStartTime DESC;
    END;
    ELSE
    BEGIN
	   SET @sDaysAfterLastCheckIn = -1;
    END;

    -- 本月入場次數
    --WITH cteAllCustWinLossTran AS
    --(
    --SELECT RowID, wRealStartTime, wRollTranNo, wRelateCustWLTranRID FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
    --UNION ALL
    --SELECT RowID, wRealStartTime, wRollTranNo, wRelateCustWLTranRID FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    --)
    --SELECT @sCheckInCount = COUNT(DISTINCT acwl.RowID)
    --FROM cteAllCustWinLossTran AS acwl
    --INNER JOIN #sAllRollTranByAgentCodeIn AS sartbaci ON sartbaci.wTranNo = acwl.wRollTranNo
    --WHERE sartbaci.wPeriodCodeIn LIKE '%' + @sYearMth + '%';

    -- 本月轉碼場數, 本月轉碼數
    SELECT
	   @sRollCount = COUNT(DISTINCT wTranNo),
	   @sThisMthRolling = SUM(wRolling * wFxRate)
    FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'

    -- 本月轉碼場數, 本月轉碼數
    /* old version > OP#12360
	SELECT @sThisMonthCageCount = SUM(CASE WHEN wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END),
		@sThisMonthGrpCount = COUNT(*)
	FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'
	*/
    ;
    --  WITH cteAllCustWinLossTran AS
    --  (
    --  SELECT RowID, wRollTranNo, wRelateCustWLTranRID FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
    --  UNION ALL
    --  SELECT
    --  RowID,
    --  wRollTranNo,
    --  wRelateCustWLTranRID
    --  FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    --  WHERE @sUseArch = 'Y'
    --  )
    --  SELECT
    --  @sThisMonthCageCount = SUM(CASE WHEN art.wCompNo = @sCompNo AND art.wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END),
    --  @sThisMonthGrpCount = COUNT(1)
    --  FROM #sAllRollTranByAgentCodeIn art WITH (NOLOCK)
    --  INNER JOIN cteAllCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = art.wTranNo
    --  WHERE art.wAgentCodeIn = @sAgentCodeIn
    --AND art.wPeriodCodeIn LIKE '%' + @sYearMth + '%'
    --AND ecwlt.wRelateCustWLTranRID = 0;
    --AND 
    --	ISNULL(wShowType,'') in ('','BX')

    --SELECT @sUseArch = dbo.fnGetUseArch(@sDate);

    WITH cteAdviceAndComplaint AS
    (
	   SELECT
		  a.RowID,
		  IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
			 'CLOSE',
			 'OPEN') AS wOCStatus,
		  a.wAgentCodeIn,
		  'COMPLAIN,REQUEST' AS wType,
		  a.wAdviceStatus AS wStatus,
		  a.wUpdDt
	   FROM CRM.dbo.eAdvice a WITH (NOLOCK)
	   WHERE (a.wDate
		    BETWEEN CAST(@sTripStartDateTime AS DATE) AND CAST(@sTripEndDateTime AS DATE)
		    )
		    AND a.wStatus = 'A'
		    AND a.wAgentCodeIn = @sAgentCodeIn
	   UNION ALL
	   SELECT
		  c.RowID,
		  IIF(c.wComplaintStatus IN ('RESOLVED', 'CANCEL'),
			 'CLOSE',
			 'OPEN') AS wOCStatus,
		  c.wAgentCodeIn,
		  'COMPLAIN,REQUEST' AS wType,
		  c.wComplaintStatus AS wStatus,
		  c.wUpdDt
	   FROM CRM.dbo.eComplaint c WITH (NOLOCK)
	   WHERE (c.wTranDt
		    BETWEEN @sTripStartDateTime AND @sTripEndDateTime
		    )
		    AND c.wStatus = 'A'
		    AND c.wAgentCodeIn = @sAgentCodeIn
    ),
	    cteLastRecord AS
    (
	   SELECT TOP 1 ac.RowID, ac.wType FROM cteAdviceAndComplaint AS ac ORDER BY ac.wUpdDt DESC
    ),
	    cteCount AS
    (
	   SELECT
		  wFinishAdviceComplaint = COUNT(IIF(ac.wOCStatus = 'CLOSE', 1, NULL)),
		  wTotalAdviceComplaint = COUNT(1)
	   FROM cteAdviceAndComplaint AS ac
    )
    SELECT
	   @sFinishAdviceComplaint = wFinishAdviceComplaint,
	   @sTotalAdviceComplaint = wTotalAdviceComplaint,
	   @sAdviceComplaintType = wType,
	   @sAdviceComplaintRowID = RowID
    FROM cteCount AS c,
	    cteLastRecord AS lr;

    WITH cteData AS
    (
	   SELECT
		  eg.*,
		  sacl.wFxRate
	   FROM CRM.dbo.eGift AS eg
	   LEFT JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = eg.wCurrCode
	   WHERE eg.wCrtDt
		    BETWEEN @sTripStartDateTime AND @sTripEndDateTime
		    AND eg.wReqAgentCodeIn = @sAgentCodeIn
    ),
	    cteLastRecord AS
    (
	   SELECT TOP 1 d.RowID FROM cteData AS d ORDER BY d.wUpdDt DESC
    ),
	    cteGiftAmount AS
    (
	   SELECT wGiftAmount = ISNULL(SUM(d.wAmount * d.wFxRate), 0)FROM cteData AS d
    )
    SELECT @sGiftAmount = a.wGiftAmount, @sGiftRid = ISNULL(lr.RowID, 0)FROM cteLastRecord AS lr, cteGiftAmount AS a;

    WITH cteData AS
    (
	   SELECT
		  eg.*,
		  sacl.wFxRate
	   FROM #sLastTrip AS stt
	   INNER JOIN CRM.dbo.eGift AS eg ON eg.wCrtDt
								  BETWEEN stt.wStartDateTime AND stt.wEndDateTime
	   LEFT JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = eg.wCurrCode
	   WHERE eg.wReqAgentCodeIn = @sAgentCodeIn
    ),
	    cteLastRecord AS
    (
	   SELECT TOP 1 d.RowID FROM cteData AS d ORDER BY d.wUpdDt DESC
    ),
	    cteGiftAmount AS
    (
	   SELECT wGiftAmount = ISNULL(SUM(d.wAmount * d.wFxRate), 0)FROM cteData AS d
    )
    SELECT
	   @sLastGiftAmount = a.wGiftAmount,
	   @sLastGiftRid = ISNULL(lr.RowID, 0)
    FROM cteLastRecord AS lr,
	    cteGiftAmount AS a;

    --SELECT @sLastGiftAmount = ISNULL(SUM(eg.wAmount * sacl.wFxRate), 0)
    --FROM dbo.eTripDtl AS etd
    --INNER JOIN #sLastTrip AS stt ON stt.RowID = etd.wTripRid
    --INNER JOIN CRM.dbo.eGift AS eg ON eg.RowID = etd.wTableRid
    --			   AND etd.wTableName = 'eGift'
    --LEFT JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = eg.wCurrCode;

    WITH cteAllCustWinLossTran AS
    (
	   SELECT
		  RowID,
		  wRollTranNo,
		  wRealStartTime,
		  wRealEndTime,
		  wStatus,
		  wRollingAmt,
		  wCompNo,
		  wBatchNo,
		  wOperateType,
		  wUpdBy,
		  wCurrCode,
		  wPlayType,
		  wCapitalRemark,
		  wLeaveRemark,
		  wRelateCustWLTranRID,
		  wPotentialSMS,
		  wIsShareGame,
		  wIsGambleTableUp,
		  wGambleTableUpAmt,
		  wAgentType,
		  wLikeRemark,
		  wCustRemark,
		  wShowSMSRemark,
		  wSMSRemark,
		  wCageCodeIn,
		  wCustomerRid,
		  wDate,
		  wWinLoss,
		  wUpdDt,
		  ecwlt.wStartTime,
		  ecwlt.wEndTime
	   FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID,
		  wRollTranNo,
		  wRealStartTime,
		  wRealEndTime,
		  wStatus,
		  wRollingAmt,
		  wCompNo,
		  wBatchNo,
		  wOperateType,
		  wUpdBy,
		  wCurrCode,
		  wPlayType,
		  wCapitalRemark,
		  wLeaveRemark,
		  wRelateCustWLTranRID,
		  wPotentialSMS,
		  wIsShareGame,
		  wIsGambleTableUp,
		  wGambleTableUpAmt,
		  wAgentType,
		  wLikeRemark,
		  wCustRemark,
		  wShowSMSRemark,
		  wSMSRemark,
		  wCageCodeIn,
		  wCustomerRid,
		  wDate,
		  wWinLoss,
		  wUpdDt,
		  wStartTime,
		  wEndTime
	   FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
	    cteOverShiftFilter AS
    (
	   SELECT
		  acwl.RowID,
		  acwl.wDate,
		  wRelateCustWLTranRID = (CASE WHEN ISNULL(acwl.wRelateCustWLTranRID, 0) = 0 THEN acwl.RowID ELSE acwl.wRelateCustWLTranRID END)
	   FROM cteAllCustWinLossTran acwl
	   INNER JOIN #sCustWinLossTran AS scwlt ON scwlt.wRollTranNo = acwl.wRollTranNo
									    AND (	  acwl.RowID = scwlt.wRelateCustWLTranRID
											  OR acwl.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
										   )
    )
    SELECT
	   RowID = cwt.RowID,
	   wTripRid = @sTripRid,
	   wTripTitle = @sTripTitle,
	   wTripStartDateTime = (CASE WHEN ISNULL(@sTripPlayType, '') <> '' THEN @sTripStartDateTime ELSE cwt.wRealStartTime END),
	   wTripEndDateTime = (CASE WHEN ISNULL(@sTripPlayType, '') <> '' THEN @sTripEndDateTime ELSE @sNow END),
	   wTripPlayType = IIF(@sTripPlayType = 'BOOKING', N'預約', @sTripPlayType),
	   wTripType = @sTripType,
	   wTripRemark = @sTripRemark,
	   wTripStatus = @sTripStatus,
	   wLastTripRid = ISNULL(@sLastTripRid, 0),
	   wAgentCodeIn = @sAgentCodeIn,
	   wAgentCode = @sAgentCode,
	   wAgentCode_Display = @sAgentCode_Display,
	   wAgentName = @sAgentName,
	   wAgentNickName = ISNULL(@sAgentNickName, ''),
	   wAgentWrittenLang = @sAgentWrittenLang,
	   --wUpAgentCode_Display = @sUpAgentCode_Display,
	   --wUpAgentName = @sUpAgentName,
	   --wAgentStaffName = @sAgentStaffName,
	   wCustName = mc.wCustCName,
	   wRollCount = @sRollCount,
	   --wBPlayRefNo = @sBPlayRefNo,
	   --wBPlayAgentPortionStr = @sAgentPortionStr,
	   --wThisMthRolling = @sThisMthRolling,
	   --wCredit = @sCredit,
	   --wOutStanding = @sOutStanding,
	   --wIsShare = @sIsShare,
	   --wIsHighDeposit = @sIsHighDeposit,
	   --wIsShareMth = @sIsShareMth,
	   --wAccountType = @sAccountType,
	   --wAgentType = @sAgentType,
	   --wLevelType = @sLevelType,
	   --wAppliedBy = @sAppliedBy,
	   --wIsCageFirst = @sIsCageFirst,
	   wIsGrpFirst = @sIsGrpFirst,
	   --wThisMonthCageCount = @sThisMonthCageCount,
	   --wThisMonthGrpCount = @sThisMonthGrpCount,
	   wCapital = @sCapital,
	   wCapitalRemark = cwt.wCapitalRemark,
	   wLeaveRemark = cwt.wLeaveRemark,
	   wCurrCode = cwt.wCurrCode,
	   wCustWinLoss = cwt.wWinLoss,
	   wStatus = cwt.wStatus,
	   --wOperateType = @sOperateType,
	   wUpdDt = cwt.wUpdDt,
	   wStartTime = cwt.wStartTime,
	   wEndTime = ISNULL(cwt.wEndTime, @sNow),
	   cwt.wRealStartTime,
	   cwt.wRealEndTime,
	   wWinLoss = ISNULL(@sWinLoss, 0),
	   wRolling = ISNULL(@sRolling, 0),
	   --wDailyClientCount = @sDailyClientCount,
	   --wDailyTtlClientCount = @sDailyTtlClientCount,
	   --wTtlAgentCount = @sTtlAgentCount,
	   --wVIPCount = @sVIPCount,
	   --wVVIPCount = @sVVIPCount,
	   --wShareCount = @sShareCount,
	   --wOtherCount = @sOtherCount,
	   wDaysAfterLastCheckIn = ISNULL(@sDaysAfterLastCheckIn, 0),
	   wDaysAfterLastCheckInComp = ISNULL(@sDaysAfterLastCheckInComp, ''),
	   wDaysAfterLastCheckInDate = @sDaysAfterLastCheckInDate,
	   -- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
	   --wCompStaffTel = @sCompStaffTel + '[INTERNAL]',
	   --wUpdByCName = ISNULL(@sUsrID, '') + ' ' + ISNULL(@sUpdCName, ''),
	   --wUsrID = @sUsrID,
	   --wCompCName = @sCompCName,
	   --wCompEName = @sCompEName,
	   --wCageCName = @sCageCName,
	   --wCageEName = @sCageEName,
	   wPlayType = cwt.wPlayType,
	   --wShowType = cwt.wShowType,
	   --wCapitalIOU = ISNULL(@sCapitalIOU, 0),
	   --wBPlayDtlRowID = ISNULL(@sBPlayDtlRowID, 0),
	   --wPotentialSMS = @sPotentialSMS,
	   --wIsShareGame = @sIsShareGame,
	   --wIsGambleTableUp = @sIsGambleTableUp,
	   --wGambleTableUpAmt = @sGambleTableUpAmt,
	   --wSMSRemark = @sSMSRemark,
	   --wShowSMSRemark = @sShowSMSRemark,
	   wDaysAfterAgentCreated = @sDaysAfterAgentCreated,
	   --wCustAgentType = ISNULL(@sCustAgentType, ''),
	   --wLikeRemark = ISNULL(@sLikeRemark, ''),
	   --wCustRemark = ISNULL(@sCustRemark, ''),
	   wCountry = ISNULL(@sCountry, ''),
	   wProvince = ISNULL(@sProvince, ''),
	   wCity = ISNULL(@sCity, ''),
	   wCounty = ISNULL(@sCounty, ''),
	   wStreet = ISNULL(@sStreet, ''),
	   wCRMAgentIdentity = @sAgentIdentity,
	   --wCheckInCount = @sCheckInCount,
	   wFinishAdviceComplaint = @sFinishAdviceComplaint,
	   wTotalAdviceComplaint = @sTotalAdviceComplaint,
	   wTotalRolling = @sTotalRolling,
	   wTotalWinLoss = @sTotalWinLoss,
	   wMaxRollingKey = @sMaxRollingKey,
	   wLastTripCapital = @sLastTripCapital,
	   wLastTripWinLoss = @sLastTripWinLoss,
	   wGiftAmount = ISNULL(@sGiftAmount, 0),
	   wLastGiftAmount = ISNULL(@sLastGiftAmount, 0),
	   wAdviceComplaintType = ISNULL(@sAdviceComplaintType, ''),
	   wAdviceComplaintRowID = ISNULL(@sAdviceComplaintRowID, 0),
	   wGiftRid = ISNULL(@sGiftRid, 0),
	   wLastGiftRid = ISNULL(@sLastGiftRid, 0),
	   wContactRemark = ISNULL(@sContactRemark, ''),
	   wOnSiteRemark = ISNULL(@sOnSiteRemark, ''),
	   wRelateCustWLTranRID = fil.wRelateCustWLTranRID
    FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
    INNER JOIN cteOverShiftFilter fil ON cwt.RowID = fil.RowID
    LEFT JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = cwt.wCustomerRid
    LEFT JOIN RollsMary.dbo.eRollTran AS ert ON cwt.wRollTranNo = ert.wTranNo
    WHERE ISNULL(ert.wTelbSessionID, 0) = 0
    ORDER BY fil.wDate;

    IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
	   DROP TABLE #sAllRollTranByAgentCodeIn;
    IF OBJECT_ID('tempdb..#sAllRollTranByCompNo') IS NOT NULL
	   DROP TABLE #sAllRollTranByCompNo;
    IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
	   DROP TABLE #sAllRollTranDtl;
    IF OBJECT_ID('tempdb..#sTmpTrip') IS NOT NULL
	   DROP TABLE #sTmpTrip;
    IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
	   DROP TABLE #sAllCurrList;
    IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
	   DROP TABLE #sCustWinLossTran;
    IF OBJECT_ID('tempdb..#sLastTrip') IS NOT NULL
	   DROP TABLE #sLastTrip;
    IF OBJECT_ID('tempdb..#sLastTripCustWinLossTran') IS NOT NULL
	   DROP TABLE #sLastTripCustWinLossTran;
    IF OBJECT_ID('tempdb..#sTmpCustWinLossTran') IS NOT NULL
	   DROP TABLE #sTmpCustWinLossTran;
    IF OBJECT_ID('tempdb..#sTmpMDContactNotes') IS NOT NULL
	   DROP TABLE #sTmpMDContactNotes;
END;















GO
