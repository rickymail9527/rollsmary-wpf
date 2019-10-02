SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [test].[GetSMSCustWinLossTrip_tuning]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '10000000020972'
		*/
    @pTableRid AS BIGINT = 0,
    @pTableName AS VARCHAR(30) = '', -- eCustWinLossTran | eMDContactNotes
	@pSMSType AS VARCHAR(100) = 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2',
    @pTripRid AS BIGINT OUTPUT
)
AS

--DECLARE @pTableRid AS BIGINT = 50000000063834,
--        @pTableName AS VARCHAR(30) = 'eCustWinLossTran', -- eCustWinLossTran | eMDContactNotes
--        @pTripRid AS BIGINT = 0;

--@pTableRid AS  BIGINT	 = 10000000020672,
--@pTableName AS VARCHAR(30) = 'eCustWinLossTran', -- eCustWinLossTran | eMDContactNotes
--@pTripRid AS   BIGINT	 = 0;

BEGIN
    SET NOCOUNT ON;

	-- Jay: Gonna check back to use main db to ensure data exists, remove following block in next update
	if exists(select * from sys.servers where name = N'RMDB-RLM-DB01' and [catalog] = 'Rollsmary') BEGIN
		exec [RMDB-RLM-DB01].[Rollsmary].[spq].[GetSMSCustWinLossTrip] @pTableRid, @pTableName, @pSMSType, @pTripRid OUTPUT
		Return;
	END
	--
    --PRINT dbo.fnUTC8Now();

    DECLARE @sRtn TABLE
    (
        RowID BIGINT,
        wTripRid BIGINT,
        wTripTitle NVARCHAR(30),
        wTripStartDateTime DATETIME2(7),
        wTripEndDateTime DATETIME2(7),
        wTripPlayType VARCHAR(10),
        wTripType VARCHAR(10),
        wTripRemark NVARCHAR(200),
        wTripStatus VARCHAR(1),
        wLastTripRid BIGINT,
        wAgentCodeIn VARCHAR(14),
        wAgentCode NVARCHAR(20),
        wAgentCode_Display NVARCHAR(30),
        wAgentName NVARCHAR(30),
        wAgentNickName NVARCHAR(40),
        wAgentWrittenLang VARCHAR(50),
        wCustName NVARCHAR(30),
        wRollCount INT,
        wIsGrpFirst VARCHAR(1),
        wCapital NUMERIC(18, 4),
        wCapitalRemark NVARCHAR(1000),
        wLeaveRemark NVARCHAR(200),
        wCurrCode VARCHAR(3),
        wCustWinLoss NUMERIC(18, 4),
        wStatus VARCHAR(1),
        wUpdDt DATETIME2(7),
        wStartTime DATETIME2(7),
        wEndTime DATETIME2(7),
        wRealStartTime DATETIME2(7),
        wRealEndTime DATETIME2(7),
        wThisWinLoss NUMERIC(18, 4),
        wWinLoss NUMERIC(18, 4),
        wRolling NUMERIC(18, 4),
        wDaysAfterLastCheckIn INT,
        wDaysAfterLastCheckInComp NVARCHAR(30),
        wDaysAfterLastCheckInDate DATETIME2(7),
        wPlayType VARCHAR(10),
        wDaysAfterAgentCreated INT,
        wCountry NVARCHAR(100),
        wProvince NVARCHAR(20),
        wCity NVARCHAR(20),
        wCounty NVARCHAR(20),
        wStreet NVARCHAR(20),
        wCRMAgentIdentity VARCHAR(20),
        --wCheckInCount		    INT,
        wFinishAdviceComplaint INT,
        wTotalAdviceComplaint INT,
        wTotalRolling NUMERIC(18, 4),
        wTotalWinLoss NUMERIC(18, 4),
        wMaxRollingKey NUMERIC(18, 4),
        wLastTripCapital NUMERIC(18, 4),
        wLastTripWinLoss NUMERIC(18, 4),
        wLastTripRolling NUMERIC(22, 4),
        wGiftAmount NUMERIC(18, 4),
        wLastGiftAmount NUMERIC(18, 4),
        wAdviceComplaintType VARCHAR(30),
        wAdviceComplaintRowID BIGINT,
        wGiftRid BIGINT,
        wLastGiftRid BIGINT,
        wContactRemark NVARCHAR(3800),
        wOnSiteRemark NVARCHAR(3800),
        wRelateCustWLTranRID BIGINT,
        wLikeRemark NVARCHAR(200),
        wOnSiteUsrId VARCHAR(15),
        wOnSiteUsrCName NVARCHAR(30),
        wOnSiteContactDatetime DATETIME2(7),
        wFollowUsrId VARCHAR(15),
        wFollowUsrCName NVARCHAR(30),
        wFollowContactDatetime DATETIME2(7),
        wFollowTeam NVARCHAR(30),
        wBPlayRefNo VARCHAR(15),
        wBPlayAgentPortionStr NVARCHAR(300),
		wThisRolling NUMERIC(18, 4),
		wOperateType VARCHAR(5),
		wSuggestCompAmt	NUMERIC(18, 4)
    );
    --SELECT * FROM @sRtn sr;
    --RETURN;

	SET @pSMSType = IIF(ISNULL(@pSMSType, '') = '', 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2', @pSMSType);

    DECLARE @sAgentCodeIn VARCHAR(14),
            @sAgentCode NVARCHAR(20),
            @sAgentCode_Display NVARCHAR(30),
            @sAgentName NVARCHAR(30),
            @sAgentNickName NVARCHAR(40),
            @sUpAgentCode_Display NVARCHAR(30) = '',
            @sUpAgentName NVARCHAR(30) = '',
            @sRollCount INT,
            @sThisMthRolling NUMERIC(22, 4) = 0,
            @sCredit NUMERIC(18, 4) = 0,
            @sOutStanding NUMERIC(18, 4) = 0,
            @sIsShare VARCHAR(1) = 'N',
            @sIsHighDeposit VARCHAR(1) = 'N',
            @sIsShareMth VARCHAR(1) = 'N',
            @sAccountType VARCHAR(15),
            @sAgentType NVARCHAR(50),
            @sAppliedBy NVARCHAR(50),
            @sLevelType NVARCHAR(15),
            @sIsGrpFirst VARCHAR(1),
            @sCapital NUMERIC(18, 4),
            @sOperateType VARCHAR(5) = '',
            @sThisWinLoss NUMERIC(18, 4),
            @sWinLoss NUMERIC(18, 4),
            @sRolling NUMERIC(18, 4),
            @sTotalWinLoss NUMERIC(18, 4),
            @sTotalRolling NUMERIC(18, 4),
            @sMaxRollingKey NUMERIC(18, 4),
            @sThisMonthCageCount INT = 0,
            @sThisMonthGrpCount INT = 0,
            @sDaysAfterLastCheckIn INT,
            @sDaysAfterLastCheckInComp NVARCHAR(30),
            @sDaysAfterLastCheckInDate DATETIME2(7),
            @sYearMth VARCHAR(6),
            @sAgentPortionStr NVARCHAR(300) = '',
            @sAgentWrittenLang VARCHAR(50) = '',
            @sDaysAfterAgentCreated INT,
            @sCountry NVARCHAR(100),
            @sProvince NVARCHAR(20),
            @sCity NVARCHAR(20),
            @sCounty NVARCHAR(20),
            @sStreet NVARCHAR(20),
            @sAgentIdentity VARCHAR(20),
            @sFinishAdviceComplaint INT,
            @sTotalAdviceComplaint INT,
            @sLastTripWinLoss NUMERIC(18, 4),
            @sLastTripCapital NUMERIC(18, 4),
            @sLastTripRolling NUMERIC(22, 4),
            @sGiftAmount NUMERIC(18, 4),
            @sLastGiftAmount NUMERIC(18, 4),
            @sAdviceComplaintType VARCHAR(30),
            @sAdviceComplaintRowID BIGINT,
            @sGiftRid BIGINT,
            @sLastGiftRid BIGINT,
            @sContactRemark NVARCHAR(3800),
            @sOnSiteRemark NVARCHAR(3800),
            @sOnSiteUsrId VARCHAR(15),
            @sOnSiteUsrCName NVARCHAR(30),
            @sOnSiteContactDatetime DATETIME2(7),
            @sFollowUsrId VARCHAR(15),
            @sFollowUsrCName NVARCHAR(30),
            @sFollowContactDatetime DATETIME2(7),
            @sFollowTeam NVARCHAR(30),
            @sBPlayRefNo VARCHAR(15) = '',
            @sBPlayRowID AS BIGINT,
            @sBPlayDtlRowID AS BIGINT,
			@sThisRolling NUMERIC(18, 4),
			@pCompAmount			NUMERIC(18, 4),
			@pThisMthCompAmount		NUMERIC(18, 4);

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sBPlayShareTelList TABLE
    (
        rowID BIGINT,
        wBPlayTranRID BIGINT,
        wAgentCName NVARCHAR(50),
        wType VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
        wAgentCodeIn VARCHAR(14),
        wShareCName NVARCHAR(50),
        wTelSMS NVARCHAR(1000),
        wIsSMSShowAllRatio VARCHAR(1),
        wIsSMSShowAgent VARCHAR(1),
        wIsManagement VARCHAR(1),
        wAgentPortionStr NVARCHAR(100),
        wBPlayAgent NVARCHAR(100),
        wCustomerCName NVARCHAR(30)
    );

	DECLARE @sAllCurrList TABLE 
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	);

	DECLARE @sTmpCustWinLossTran TABLE
	(
		[RowID] BIGINT,
		[wRollTranNo] VARCHAR(14),	
		[wRealStartTime] DATETIME2(7),
		[wRealEndTime] DATETIME2(7),	
		[wStatus] CHAR(1),	
		[wRollingAmt] NUMERIC(18, 4),	
		[wCompNo] INT,
		[wBatchNo] VARCHAR(14),
		[wOperateType] VARCHAR(5),
		[wUpdBy] BIGINT,
		[wCurrCode] VARCHAR(3),
		[wPlayType] VARCHAR(10),
		[wCapitalRemark] NVARCHAR(1000),
		[wLeaveRemark] NVARCHAR(200),
		[wRelateCustWLTranRID] BIGINT,
		[wPotentialSMS] CHAR(1),
		[wIsShareGame] CHAR(1),
		[wIsGambleTableUp] CHAR(1),
		[wGambleTableUpAmt] NUMERIC(18, 4),
		[wAgentType] VARCHAR(15),
		[wLikeRemark] NVARCHAR(200),
		[wCustRemark] NVARCHAR(200),
		[wShowSMSRemark] CHAR(1),
		[wSMSRemark] NVARCHAR(200),
		[wCageCodeIn] VARCHAR(14),
		[wCustomerRid] BIGINT,
		[wDate] DATE,
		[wEndTime] DATETIME2(7)
	)

	CREATE TABLE #sAllRollTranByAgentCodeIn
	(
		[RowID] BIGINT,
		[wInDateTime] DATETIME2(7),
		[wRolling] NUMERIC(22, 4),
		[wRollingKey] NUMERIC(22, 4),
		[wCurrCode] VARCHAR(3),
		[wCompNo] INT,
		[wCageCodeIn] VARCHAR(14),
		[wFxRate] NUMERIC(12, 6),
		[wTranNo] VARCHAR(14),
		[wPeriodCodeIn] VARCHAR(14)
	)
	CREATE CLUSTERED INDEX idx_sAllRollTranByAgentCodeIn ON #sAllRollTranByAgentCodeIn([wTranNo])

    --SELECT	   ecwlt.RowID,
			 --  ecwlt.wRollTranNo,
			 --  ecwlt.wRealStartTime,
			 --  ecwlt.wRealEndTime,
			 --  ecwlt.wStatus,
			 --  ecwlt.wRollingAmt,
			 --  ecwlt.wCompNo,
			 --  ecwlt.wBatchNo,
			 --  ecwlt.wOperateType,
			 --  ecwlt.wUpdBy,
			 --  ecwlt.wCurrCode,
			 --  ecwlt.wPlayType,
			 --  ecwlt.wCapitalRemark,
			 --  ecwlt.wLeaveRemark,
			 --  ecwlt.wRelateCustWLTranRID,
			 --  ecwlt.wPotentialSMS,
			 --  ecwlt.wIsShareGame,
			 --  ecwlt.wIsGambleTableUp,
			 --  ecwlt.wGambleTableUpAmt,
			 --  ecwlt.wAgentType,
			 --  ecwlt.wLikeRemark,
			 --  ecwlt.wCustRemark,
			 --  ecwlt.wShowSMSRemark,
			 --  ecwlt.wSMSRemark,
			 --  ecwlt.wCageCodeIn,
			 --  ecwlt.wCustomerRid,
			 --  ecwlt.wDate,
			 --  ecwlt.wEndTime
    --INTO #sTmpCustWinLossTran
    --FROM dbo.eCustWinLossTran AS ecwlt
    --WHERE 1 = 0;

	INSERT INTO @sAllCurrList
    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    DECLARE @sTripRid BIGINT,
			@slTripRid BIGINT,
            @sTripTitle NVARCHAR(30),
            @sTripStartDateTime DATETIME2(7),
            @sTripEndDateTime DATETIME2(7),
            @sTripPlayType VARCHAR(10),
            @sTripType VARCHAR(10),
            @sTripRemark NVARCHAR(200),
            @sTripStatus CHAR(1),
            @sLastTripRid BIGINT = 0;

    SET @sYearMth = dbo.fnGetNowPeriodYearMonth(95);

    -----------------------------
    IF (@pTableName NOT IN ( 'eCustWinLossTran', 'eMDContactNotes' ))
    BEGIN
        SELECT *
        FROM @sRtn AS sr;
        RETURN;
    END;
    ELSE
    BEGIN

        SELECT @sAgentCodeIn = et.wAgentCodeIn,
               @pTripRid = et.RowID,
               @sTripRid = et.RowID,
               @sTripStartDateTime = et.wStartDateTime,
               @sTripEndDateTime = et.wEndDateTime,
               @sTripPlayType = et.wType
        FROM dbo.eTripDtl AS etd
        INNER JOIN dbo.eTrip AS et
            ON et.RowID = etd.wTripRid
        LEFT JOIN dbo.eCustWinLossTran AS ecwlt
            ON ecwlt.RowID = @pTableRid
		LEFT JOIN dbo.eRollTran AS ert ON ert.wTranNo = ecwlt.wRollTranNo
               AND @pTableName = 'eCustWinLossTran'
        WHERE (
                  (
                      etd.wTableName = @pTableName
                      AND etd.wTableRid = @pTableRid
                  )
                  OR
                  (
                      ISNULL(ecwlt.wRelateCustWLTranRID, 0) = etd.wTableRid
                      AND etd.wTableRid <> 0
                      AND @pTableName = 'eCustWinLossTran'
                  )
              )
              AND et.wType IN ( 'BOOKING', 'WALKIN' )
			  AND etd.wStatus <> 'T'
			  AND ISNULL(ert.wTelbSessionID, '') = '';

		SET @slTripRid = ISNULL(@sTripRid, 0)
		IF @slTripRid = 0
		BEGIN
			-- No Booking Trip
			WITH cteData AS
			(
				SELECT ecwlt.RowID,
				   ecwlt.wRollTranNo,
				   ecwlt.wRealStartTime,
				   ecwlt.wRealEndTime,
				   ecwlt.wStatus,
				   ecwlt.wRollingAmt,
				   ecwlt.wCompNo,
				   ecwlt.wBatchNo,
				   ecwlt.wOperateType,
				   ecwlt.wUpdBy,
				   ecwlt.wCurrCode,
				   ecwlt.wPlayType,
				   ecwlt.wCapitalRemark,
				   ecwlt.wLeaveRemark,
				   ecwlt.wRelateCustWLTranRID,
				   ecwlt.wPotentialSMS,
				   ecwlt.wIsShareGame,
				   ecwlt.wIsGambleTableUp,
				   ecwlt.wGambleTableUpAmt,
				   ecwlt.wAgentType,
				   ecwlt.wLikeRemark,
				   ecwlt.wCustRemark,
				   ecwlt.wShowSMSRemark,
				   ecwlt.wSMSRemark,
				   ecwlt.wCageCodeIn,
				   ecwlt.wCustomerRid,
				   ecwlt.wDate,
				   ecwlt.wEndTime
				FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
				INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
				WHERE --@slTripRid = 0
					  --AND 
					  ecwlt.RowID = @pTableRid
					  AND @pTableName = 'eCustWinLossTran'
					  AND ISNULL(ert.wTelbSessionID, '') = ''
				UNION
				SELECT ecwlt.RowID,
				   ecwlt.wRollTranNo,
				   ecwlt.wRealStartTime,
				   ecwlt.wRealEndTime,
				   ecwlt.wStatus,
				   ecwlt.wRollingAmt,
				   ecwlt.wCompNo,
				   ecwlt.wBatchNo,
				   ecwlt.wOperateType,
				   ecwlt.wUpdBy,
				   ecwlt.wCurrCode,
				   ecwlt.wPlayType,
				   ecwlt.wCapitalRemark,
				   ecwlt.wLeaveRemark,
				   ecwlt.wRelateCustWLTranRID,
				   ecwlt.wPotentialSMS,
				   ecwlt.wIsShareGame,
				   ecwlt.wIsGambleTableUp,
				   ecwlt.wGambleTableUpAmt,
				   ecwlt.wAgentType,
				   ecwlt.wLikeRemark,
				   ecwlt.wCustRemark,
				   ecwlt.wShowSMSRemark,
				   ecwlt.wSMSRemark,
				   ecwlt.wCageCodeIn,
				   ecwlt.wCustomerRid,
				   ecwlt.wDate,
				   ecwlt.wEndTime
				FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
				--INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = emcn.wRollTranNo
				INNER JOIN dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
					ON ecwlt.wRollTranNo = emcn.wRollTranNo
				WHERE --@slTripRid = 0
					  --AND 
					  emcn.RowID = @pTableRid
					  AND @pTableName = 'eMDContactNotes'
			)
			INSERT INTO @sTmpCustWinLossTran
			SELECT *
			FROM cteData AS d
			--WHERE @slTripRid = 0
			;

			SELECT @sContactRemark = emcn.wContactRemark,
				   @sOnSiteRemark = emcn.wOnSiteRemark
			FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
			WHERE --@slTripRid = 0
				  --AND 
				  emcn.RowID = @pTableRid;
		END
        --SELECT * FROM #sTmpCustWinLossTran AS stcwlt;

        --WITH cteData AS
        --(
        --SELECT
        --ert.wAgentCodeIn,
        --ecwlt.wRealStartTime,
        --ecwlt.wRealEndTime
        --FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        --INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
        --WHERE @slTripRid = 0
        --  AND ecwlt.RowID = @pTableRid
        --  AND @pTableName = 'eCustWinLossTran'
        --UNION
        --SELECT
        --MAX(ert.wAgentCodeIn) AS wAgentCodeIn,
        --MIN(ecwlt.wRealStartTime) AS wRealStartTime,
        --MAX(ecwlt.wRealEndTime) AS wRealEndTime
        --FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
        --INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = emcn.wRollTranNo
        --LEFT JOIN dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = ert.wTranNo
        --WHERE @slTripRid = 0
        --  AND emcn.RowID = @pTableRid
        --  AND @pTableName = 'eMDContactNotes'
        --)

        --SELECT @sAgentCodeIn, @sTripStartDateTime, @sTripEndDateTime, @sTripPlayType;

        SELECT @sAgentCodeIn = ISNULL(ert.wAgentCodeIn, @sAgentCodeIn),
               @sTripPlayType = ''
        FROM @sTmpCustWinLossTran AS d
        INNER JOIN dbo.eRollTran AS ert
            ON ert.wTranNo = d.wRollTranNo
        WHERE @slTripRid = 0;

        --SELECT * FROM @sTmpCustWinLossTran AS stcwlt;

        -- Get All CustWinLossTran with same DATE and same Location
		-- OP#22253, SunPeople 新玩家TRIP訊息 WALKIN Logic 優化, 2018-10-02
        BEGIN
            --INSERT INTO @sTmpCustWinLossTran
            --SELECT ecwlt.*
            --FROM @sTmpCustWinLossTran AS stcwlt
            --INNER JOIN dbo.eCustWinLossTran AS ecwlt
            --    ON (/*CAST(ISNULL(ecwlt.wRealEndTime, '1900-01-01') AS DATE) = CAST(ISNULL(stcwlt.wRealEndTime, @sNow) AS DATE)
		          --                                     	  												OR */
            --           (ecwlt.wRealStartTime
            --       BETWEEN DATEADD(HOUR, -24, @sNow) AND @sNow
            --           )
            --           OR (ISNULL(ecwlt.wRealEndTime, '1900-01-01')
            --       BETWEEN DATEADD(HOUR, -24, @sNow) AND @sNow
            --              )
            --           OR ecwlt.wStatus = 'O'
            --       )
            --       AND stcwlt.RowID <> ecwlt.RowID
            --       AND stcwlt.RowID <> ecwlt.wRelateCustWLTranRID
            --       AND stcwlt.wRelateCustWLTranRID <> ecwlt.RowID
            --INNER JOIN dbo.eRollTran AS ert
            --    ON ert.wTranNo = ecwlt.wRollTranNo
            --LEFT JOIN dbo.mCompany AS mc
            --    ON mc.wCompNo = stcwlt.wCompNo
            --LEFT JOIN dbo.mCompany AS mc2
            --    ON mc2.wCompNo = ecwlt.wCompNo
            --WHERE ert.wAgentCodeIn = @sAgentCodeIn
            --      AND ISNULL(mc.wLocationGrp, '') = ISNULL(mc2.wLocationGrp, '');

			DECLARE @sToCheckDateTime DATETIME2 = dbo.fnUTC8Now(),
					@sPreCheckDateTime DATETIME2 = '1900-01-01';

			--SELECT ecwlt.RowID,
			--   ecwlt.wRollTranNo,
			--   ecwlt.wRealStartTime,
			--   ecwlt.wRealEndTime,
			--   ecwlt.wStatus,
			--   ecwlt.wRollingAmt,
			--   ecwlt.wCompNo,
			--   ecwlt.wBatchNo,
			--   ecwlt.wOperateType,
			--   ecwlt.wUpdBy,
			--   ecwlt.wCurrCode,
			--   ecwlt.wPlayType,
			--   ecwlt.wCapitalRemark,
			--   ecwlt.wLeaveRemark,
			--   ecwlt.wRelateCustWLTranRID,
			--   ecwlt.wPotentialSMS,
			--   ecwlt.wIsShareGame,
			--   ecwlt.wIsGambleTableUp,
			--   ecwlt.wGambleTableUpAmt,
			--   ecwlt.wAgentType,
			--   ecwlt.wLikeRemark,
			--   ecwlt.wCustRemark,
			--   ecwlt.wShowSMSRemark,
			--   ecwlt.wSMSRemark,
			--   ecwlt.wCageCodeIn,
			--   ecwlt.wCustomerRid,
			--   ecwlt.wDate,
			--   ecwlt.wEndTime,
			--   ecwlt.wAgentCodeIn
			--INTO #tmpAgentCustWinLoss
			--from dbo.eCustWinLossTran ecwlt
			--where wagentCodeIn = @sAgentCodeIn

			IF (@sPreCheckDateTime <> @sToCheckDateTime)
			BEGIN
				--SET @sPreCheckDateTime = @sToCheckDateTime;

				SELECT @sToCheckDateTime = IIF(MIN(stcwlt.wRealStartTime) < @sToCheckDateTime, MIN(stcwlt.wRealStartTime), @sToCheckDateTime)
				FROM @sTmpCustWinLossTran AS stcwlt;

				INSERT INTO @sTmpCustWinLossTran
				SELECT relcust.RowID,
					relcust.wRollTranNo,
					relcust.wRealStartTime,
					relcust.wRealEndTime,
					relcust.wStatus,
					relcust.wRollingAmt,
					relcust.wCompNo,
					relcust.wBatchNo,
					relcust.wOperateType,
					relcust.wUpdBy,
					relcust.wCurrCode,
					relcust.wPlayType,
					relcust.wCapitalRemark,
					relcust.wLeaveRemark,
					relcust.wRelateCustWLTranRID,
					relcust.wPotentialSMS,
					relcust.wIsShareGame,
					relcust.wIsGambleTableUp,
					relcust.wGambleTableUpAmt,
					relcust.wAgentType,
					relcust.wLikeRemark,
					relcust.wCustRemark,
					relcust.wShowSMSRemark,
					relcust.wSMSRemark,
					relcust.wCageCodeIn,
					relcust.wCustomerRid,
					relcust.wDate,
					relcust.wEndTime
				FROM dbo.eCustWinLossTran relcust WITH (NOLOCK) 
				WHERE  wagentCodeIn = @sAgentCodeIn
					   AND (
						   (relcust.wRealStartTime
					   BETWEEN DATEADD(HOUR, -24, @sToCheckDateTime) AND @sToCheckDateTime
						   )
						   OR (ISNULL(relcust.wRealEndTime, '1900-01-01')
					   BETWEEN DATEADD(HOUR, -24, @sToCheckDateTime) AND @sToCheckDateTime
							  )
						   OR
						   (
							   relcust.wStatus = 'O'
							   AND relcust.wRealStartTime < @sToCheckDateTime
						   )
					   )
					   AND relcust.wAgentCodeIn = @sAgentCodeIn

			END;
		END;

        --SELECT * FROM @sTmpCustWinLossTran AS stcwlt;

        SELECT @sTripStartDateTime = ISNULL(MIN(ISNULL(d.wRealStartTime, @sNow)), @sTripStartDateTime),
               @sTripEndDateTime = ISNULL(MAX(ISNULL(d.wRealEndTime, @sNow)), @sTripEndDateTime)
        FROM @sTmpCustWinLossTran AS d
        WHERE @slTripRid = 0;

		DECLARE
			@lLastTripRowID BIGINT = 0,
			@lLastTripStartDateTime DATETIME2(7),
			@lLastTripEndDateTime DATETIME2(7),

			@lLastCustWinLossTranBeforeTripStartDateTime DATETIME2(7), 
			@lLastCustWinLossTranBeforeTripEndDateTime DATETIME2(7),
			@lLastCustWinLossTranBeforeTripTripRid BIGINT = 0


        SELECT TOP 1
               @lLastTripRowID = ISNULL(RowID, 0),
			   @lLastTripStartDateTime = wStartDateTime,
			   @lLastTripEndDateTime = wEndDateTime
        FROM dbo.eTrip AS et
        WHERE et.wAgentCodeIn = @sAgentCodeIn
              AND et.wType IN ( 'BOOKING', 'WALKIN' )
              --AND et.wTripType = 'GAMING'
              AND et.wStartDateTime < @sTripStartDateTime
        ORDER BY et.wStartDateTime DESC;

        SELECT @sLastTripRid = ISNULL(@lLastTripRowID, 0)

        SELECT TOP 1
			   @sLastTripRid = ISNULL(etd.wTripRid, IIF(ISNULL( ecwlt.RowID, 0) = 0, 0, -1)),
			   @lLastCustWinLossTranBeforeTripStartDateTime = ecwlt.wRealStartTime,
			   @lLastCustWinLossTranBeforeTripEndDateTime = ecwlt.wRealEndTime,
               @lLastCustWinLossTranBeforeTripTripRid = etd.wTripRid
        FROM dbo.eCustWinLossTran AS ecwlt
        INNER JOIN dbo.eRollTran AS ert
            ON ert.wTranNo = ecwlt.wRollTranNo
        LEFT JOIN dbo.eTripDtl AS etd
            ON (
                   ecwlt.RowID = etd.wTableRid
                   OR ecwlt.wRelateCustWLTranRID = etd.wTableRid
               )
               AND etd.wTableName = 'eCustWinLossTran'
               AND etd.wTripRid = @sLastTripRid
        WHERE ecwlt.wStartTime < @sTripStartDateTime
              AND ert.wAgentCodeIn = @sAgentCodeIn
        ORDER BY ecwlt.wStartTime DESC;

		--SELECT @sLastTripRid = ISNULL(slt.wTripRid, IIF(ISNULL(slt.RowID, 0) = 0, 0, -1))
        --FROM @sLastCustWinLossTranBeforeTrip AS slt;

        SET @sLastTripRid = ISNULL(
                            (
                                SELECT ISNULL(@lLastCustWinLossTranBeforeTripTripRid, -1)
                            ),
                            0
                                  );

    --SELECT * FROM @sLastCustWinLossTranBeforeTrip AS slcwltbt;

    --SELECT * FROM #sLastTrip AS slt;
    END;

    -- Agent Info
    SELECT @sAgentCode = ma.wAgentCode,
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
    FROM dbo.mAgent ma WITH (NOLOCK)
    INNER JOIN dbo.mAgentExt mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    --LEFT JOIN mLookup ml
    --	ON ma.wAgentType = ml.wCode
    --		AND ml.wType = 'ACCT_AGENTTYPE'
    LEFT JOIN dbo.mLookUp mla
        ON ma.wLevelType = mla.wCode
           AND mla.wType = 'AGENTLEVEL'
    LEFT JOIN dbo.mLookUp mlb
        ON ma.wAppliedBy = mlb.wCode
           AND mlb.wType = 'ACCT_APPLIEDBY'
    LEFT JOIN dbo.mCountry AS mc
        ON mc.wCountryCode = ma.wNationality
    LEFT JOIN dbo.mCountryDtl mcd
        ON mcd.wCountryDtlCode = mae.wProvinceCode
    LEFT JOIN dbo.mCountryDtl mcd2
        ON mcd2.wCountryDtlCode = mae.wCityCode
    LEFT JOIN dbo.mCountryDtl mcd3
        ON mcd3.wCountryDtlCode = mae.wCountyCode
    WHERE ma.wAgentCodeIn = @sAgentCodeIn;

    SELECT @sAgentIdentity = ai.wAgentIdentity,
           @sAgentType = ai.wAgentIdentity
    FROM dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

    -- Get CustWinLossTran
    WITH cteData AS
    (
        SELECT cwt.RowID,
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
			   cwt.wRelateCustWLTranRID,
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
			   cwt.wEndTime
        FROM dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
        INNER JOIN dbo.eTripDtl AS etd
            ON etd.wTableName = 'eCustWinLossTran'
               AND etd.wTableRid = cwt.RowID
        --INNER JOIN #sTmpTrip AS stt ON stt.RowID = etd.wTripRid
        WHERE etd.wStatus = 'A'
              AND etd.wTripRid = @slTripRid
        UNION
        SELECT stcwlt.RowID,
			   stcwlt.wRollTranNo,
			   stcwlt.wRealStartTime,
			   stcwlt.wRealEndTime,
			   stcwlt.wStatus,
			   stcwlt.wRollingAmt,
			   stcwlt.wCompNo,
			   stcwlt.wBatchNo,
			   stcwlt.wOperateType,
			   stcwlt.wUpdBy,
			   stcwlt.wCurrCode,
			   stcwlt.wPlayType,
			   stcwlt.wCapitalRemark,
			   stcwlt.wLeaveRemark,
			   stcwlt.wRelateCustWLTranRID,
			   stcwlt.wPotentialSMS,
			   stcwlt.wIsShareGame,
			   stcwlt.wIsGambleTableUp,
			   stcwlt.wGambleTableUpAmt,
			   stcwlt.wAgentType,
			   stcwlt.wLikeRemark,
			   stcwlt.wCustRemark,
			   stcwlt.wShowSMSRemark,
			   stcwlt.wSMSRemark,
			   stcwlt.wCageCodeIn,
			   stcwlt.wCustomerRid,
			   stcwlt.wDate,
			   stcwlt.wEndTime
        FROM @sTmpCustWinLossTran AS stcwlt
        WHERE @slTripRid = 0
    --SELECT cwt.*
    --FROM dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
    --INNER JOIN @sTmpCustWinLossTran AS stcwlt ON stcwlt.RowID = cwt.RowID
    --WHERE @slTripRid = 0
    ),
         cteTmpResult AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY (CASE
                                                    WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN
                                                        cwt.RowID
                                                    ELSE
                                                        cwt.wRelateCustWLTranRID
                                                END
                                               )
                                  ORDER BY cwt.wEndTime DESC
                                 ) AS RN,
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
               (CASE
                    WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN
                        cwt.RowID
                    ELSE
                        cwt.wRelateCustWLTranRID
                END
               ) AS wRelateCustWLTranRID,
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
        FROM cteData AS cwt WITH (NOLOCK)
    )
    SELECT ctr.*
    INTO #sCustWinLossTran
    FROM cteTmpResult AS ctr
	INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ctr.wRollTranNo
    WHERE ctr.RN = 1 AND ISNULL(ert.wTelbSessionID, '') = '';

    --SELECT * FROM #sCustWinLossTran AS scwlt;

	-- GET BPlayRefNo And Get 佔成數
	SELECT @sBPlayRefNo = ert.wRefNoBPlay
	FROM #sCustWinLossTran AS scwlt
	INNER JOIN dbo.eRollTran AS ert
		ON ert.wTranNo = scwlt.wRollTranNo
		   AND scwlt.RowID = @pTableRid;

    IF (@sBPlayRefNo != '')
    BEGIN;
        WITH cteAllBPlayTran AS
        (
            SELECT ebpt.RowID,
                   ebpt.wRefNo
            FROM dbo.eBPlayTran AS ebpt
            UNION ALL
            SELECT vbpt.RowID,
                   vbpt.wRefNo
            FROM arch.vwBPlayTran AS vbpt
        )
        SELECT @sBPlayRowID = ebt.RowID
        FROM cteAllBPlayTran ebt WITH (NOLOCK)
        WHERE ebt.wRefNo = @sBPlayRefNo;

        WITH cteAllBPlayTranDtl AS
        (
            SELECT ebptd.RowID,
                   ebptd.wBPlayTranRID,
                   ebptd.wStatusPlace,
                   ebptd.wSeqNo
            FROM dbo.eBPlayTranDtl AS ebptd
            UNION ALL
            SELECT vbptd.RowID,
                   vbptd.wBPlayTranRID,
                   vbptd.wStatusPlace,
                   vbptd.wSeqNo
            FROM arch.vwBPlayTranDtl AS vbptd
        )
        SELECT TOP 1
               @sBPlayDtlRowID = ISNULL(ebtd.RowID, -1)
        FROM cteAllBPlayTranDtl ebtd WITH (NOLOCK)
        WHERE ebtd.wBPlayTranRID = @sBPlayRowID
              AND
              (
                  ebtd.wStatusPlace != '1'
                  AND ebtd.wStatusPlace != '9'
              )
        ORDER BY ebtd.wSeqNo DESC;

        IF (@sBPlayDtlRowID != -1)
        BEGIN
            INSERT INTO @sBPlayShareTelList
            EXEC spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;

            SELECT @sAgentPortionStr = wAgentPortionStr
            FROM @sBPlayShareTelList
            WHERE rowID = -1;
        END;
    END;

    -- 上個Trip All CustWinLoss
    WITH cteAllRollTran AS (
		SELECT ert.wTranNo FROM dbo.eRollTran AS ert WITH (NOLOCK) WHERE ISNULL(ert.wTelbSessionID, '') = ''
		UNION ALL
		SELECT vrt.wTranNo FROM arch.vwRollTran AS vrt WITH (NOLOCK) WHERE ISNULL(vrt.wTelbSessionID, '') = ''
	),
	cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.wRollTranNo,
               ecwlt.wRealStartTime,
               ecwlt.wRealEndTime,
               ecwlt.wStatus,
               ecwlt.wRollingAmt,
               ecwlt.wCompNo,
               ecwlt.wBatchNo,
               ecwlt.wOperateType,
               ecwlt.wUpdBy,
               ecwlt.wCurrCode,
               ecwlt.wPlayType,
               ecwlt.wCapitalRemark,
               ecwlt.wLeaveRemark,
               ecwlt.wRelateCustWLTranRID,
               ecwlt.wPotentialSMS,
               ecwlt.wIsShareGame,
               ecwlt.wIsGambleTableUp,
               ecwlt.wGambleTableUpAmt,
               ecwlt.wAgentType,
               ecwlt.wLikeRemark,
               ecwlt.wCustRemark,
               ecwlt.wShowSMSRemark,
               ecwlt.wSMSRemark,
               ecwlt.wCageCodeIn,
               ecwlt.wCustomerRid,
               ecwlt.wDate,
               ecwlt.wWinLoss
        FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		INNER JOIN cteAllRollTran AS cart ON cart.wTranNo = ecwlt.wRollTranNo		
        UNION ALL
        SELECT vcwlt.RowID,
               vcwlt.wRollTranNo,
               vcwlt.wRealStartTime,
               vcwlt.wRealEndTime,
               vcwlt.wStatus,
               vcwlt.wRollingAmt,
               vcwlt.wCompNo,
               vcwlt.wBatchNo,
               vcwlt.wOperateType,
               vcwlt.wUpdBy,
               vcwlt.wCurrCode,
               vcwlt.wPlayType,
               vcwlt.wCapitalRemark,
               vcwlt.wLeaveRemark,
               vcwlt.wRelateCustWLTranRID,
               vcwlt.wPotentialSMS,
               vcwlt.wIsShareGame,
               vcwlt.wIsGambleTableUp,
               vcwlt.wGambleTableUpAmt,
               vcwlt.wAgentType,
               vcwlt.wLikeRemark,
               vcwlt.wCustRemark,
               vcwlt.wShowSMSRemark,
               vcwlt.wSMSRemark,
               vcwlt.wCageCodeIn,
               vcwlt.wCustomerRid,
               vcwlt.wDate,
               vcwlt.wWinLoss
        FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		INNER JOIN cteAllRollTran AS cart ON cart.wTranNo = vcwlt.wRollTranNo
    )
    SELECT *
    INTO #sLastTripCustWinLossTran
    FROM
    (
        SELECT cwt.RowID,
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
               (CASE
                    WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN
                        cwt.RowID
                    ELSE
                        cwt.wRelateCustWLTranRID
                END
               ) AS wRelateCustWLTranRID,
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
        FROM cteAllCustWinLossTran AS cwt
        INNER JOIN dbo.eTripDtl AS etd
            ON etd.wTableName = 'eCustWinLossTran'
               AND etd.wTableRid = cwt.RowID
        WHERE etd.wTripRid = @lLastTripRowID AND etd.wStatus = 'A' AND etd.wTripRid = @sLastTripRid -- get last trip record only if last custwinlosstran is within the last trip
        UNION
        SELECT cwt.RowID,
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
               (CASE
                    WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN
                        cwt.RowID
                    ELSE
                        cwt.wRelateCustWLTranRID
                END
               ) AS wRelateCustWLTranRID,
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
        FROM cteAllCustWinLossTran AS cwt
        WHERE cwt.RowID = @sLastTripRid
    ) AS d;

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- 集團首次, 本館首次, 本金, 轉碼
    WITH cteAllRollTran AS
    (
        SELECT DISTINCT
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
        INNER JOIN arch.vwRollTran vwrt WITH (NOLOCK)
            ON scwlt.wRollTranNo = vwrt.wTranNo
        UNION ALL
        SELECT DISTINCT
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
        INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
            ON scwlt.wRollTranNo = ert.wTranNo
    ),
         cteRollTranDtl AS
    (
        SELECT art.wTranNo,
               ertd.wRolling
        FROM cteAllRollTran art
        INNER JOIN dbo.eRollTranDtl ertd
            ON art.wTranNo = ertd.wTranNo
        WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
        UNION ALL
        SELECT art.wTranNo,
               vwrd.wRolling
        FROM cteAllRollTran art
        INNER JOIN arch.vwRollTranDtl vwrd
            ON art.wTranNo = vwrd.wTranNo
        WHERE ISNULL(vwrd.wSettleInstantTranNo, '') = ''
    ),
         cteRelatedRollTran AS
    (
        SELECT DISTINCT
               art.*
        FROM cteAllRollTran AS art
        INNER JOIN #sCustWinLossTran AS scwlt
            ON scwlt.wRollTranNo = art.wTranNo
    )
    SELECT @sIsGrpFirst = MAX(r.wIsGrpFirst),
           --@sCapital = SUM(r.wRollingKey * sacl.wFxRate),
           @sRolling = SUM(   CASE
                                  WHEN @sRolling <> 0 THEN
                                      @sRolling
                                  ELSE
                                      crtd.wRolling * ISNULL(ccp.wFxRate, 1) * sacl.wFxRate
                              END
                          )
    FROM cteRelatedRollTran r WITH (NOLOCK)
    INNER JOIN @sAllCurrList AS sacl
        ON sacl.wCurrCode = r.wCurrCode
    LEFT JOIN cteRollTranDtl crtd
        ON crtd.wTranNo = r.wTranNo
    LEFT JOIN dbo.mChipCurrencyPeriod ccp
        ON r.wCurrCode = ccp.wToCurrCode
           AND r.wChipCode = ccp.wChipCode
           AND ccp.wCageCodeIn = r.wCageCodeIn;

    --SELECT * FROM #sLastTripCustWinLossTran AS sltcwlt;

    -- 上個Trip 本金, 上下數
    WITH cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.wRollTranNo,
               ecwlt.wRelateCustWLTranRID,
               ecwlt.wWinLoss,
               ecwlt.wCurrCode,
               ecwlt.wRollingAmt
        FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        UNION ALL
        SELECT vcwlt.RowID,
               vcwlt.wRollTranNo,
               vcwlt.wRelateCustWLTranRID,
               vcwlt.wWinLoss,
               vcwlt.wCurrCode,
               vcwlt.wRollingAmt
        FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
         cteAllRelatedTran AS
    (
        SELECT cwt.*,
               sacl.wFxRate
        FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN @sAllCurrList AS sacl
            ON cwt.wCurrCode = sacl.wCurrCode
        INNER JOIN #sLastTripCustWinLossTran AS scwlt
            ON scwlt.wRollTranNo = cwt.wRollTranNo
               AND
               (
                   cwt.RowID = scwlt.wRelateCustWLTranRID
                   OR cwt.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
               )
    ),
         cteWinLoss AS
    (
        SELECT SUM(rt.wWinLoss * rt.wFxRate) AS wWinLoss,
               SUM(rt.wRollingAmt) AS wRolling
        FROM cteAllRelatedTran AS rt
    ),
         cteCapital AS
    (
        SELECT SUM(ecwlr.wAmt * rt.wFxRate) AS wCapital
        FROM dbo.eCustWinLossRemark AS ecwlr
        INNER JOIN cteAllRelatedTran AS rt
            ON rt.RowID = ecwlr.wCustWinLossTranRID
        WHERE ecwlr.wRemarkType = 'CAPITAL'
              AND ecwlr.wIsAddCapital = 'Y'
              AND ISNULL(ecwlr.wDate, '') = ''
              AND ecwlr.wInputType = ''
    )
    SELECT @sLastTripWinLoss = wl.wWinLoss,
           @sLastTripCapital = ISNULL(c.wCapital * 10000.0, 0),
           @sLastTripRolling = ISNULL(wl.wRolling, 0)
    FROM cteWinLoss AS wl,
         cteCapital AS c;

    IF @sLastTripRolling = 0
    BEGIN
        SELECT @sLastTripRolling = SUM(ert.wRolling * ISNULL(ccp.wFxRate, 1))
        FROM #sLastTripCustWinLossTran AS scwlt
        INNER JOIN dbo.eRollTran ert
            ON scwlt.wRollTranNo = ert.wTranNo
        LEFT JOIN dbo.mChipCurrencyPeriod ccp
            ON ert.wCurrCode = ccp.wToCurrCode
               AND ert.wChipCode = ccp.wChipCode;
    END

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- 要加埋轉更前的上下數
    ;
    WITH cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.wRollTranNo,
               ecwlt.wRelateCustWLTranRID,
               ecwlt.wWinLoss,
               ecwlt.wCurrCode
        FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        UNION ALL
        SELECT vcwlt.RowID,
               vcwlt.wRollTranNo,
               vcwlt.wRelateCustWLTranRID,
               vcwlt.wWinLoss,
               vcwlt.wCurrCode
        FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
         cteAllRelatedTran AS
    (
        SELECT cwt.*,
               sacl.wFxRate
        FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN @sAllCurrList AS sacl
            ON cwt.wCurrCode = sacl.wCurrCode
        INNER JOIN #sCustWinLossTran AS scwlt
            ON scwlt.wRollTranNo = cwt.wRollTranNo
               AND
               (
                   cwt.RowID = scwlt.wRelateCustWLTranRID
                   OR cwt.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
               )
    ),
         cteWinLoss AS
    (
        SELECT SUM(rt.wWinLoss * rt.wFxRate) AS wWinLoss
        FROM cteAllRelatedTran AS rt
    ),
         cteCapital AS
    (
        SELECT SUM(ecwlr.wAmt * rt.wFxRate) AS wCapital
        FROM dbo.eCustWinLossRemark AS ecwlr
        INNER JOIN cteAllRelatedTran AS rt
            ON rt.RowID = ecwlr.wCustWinLossTranRID
        WHERE ecwlr.wRemarkType = 'CAPITAL'
              AND ecwlr.wIsAddCapital = 'Y'
              --AND ISNULL(ecwlr.wDate, '') = ''
              AND ecwlr.wInputType = ''
              AND
              (
                  rt.RowID = @pTableRid
                  OR rt.wRelateCustWLTranRID = @pTableRid
              ) -- 只計本場獨立本金
    )
    SELECT @sWinLoss = wl.wWinLoss,
           @sCapital = ISNULL(c.wCapital * 10000.0, 0)
    FROM cteWinLoss AS wl,
         cteCapital AS c;

    --Trigger SMS 的 WINLOSS 的獨立上下數, ROLLING數
	WITH cteAllCustWinLossTran AS
	(
		SELECT ecwlt.RowID,
			   ecwlt.wRollTranNo,
			   ecwlt.wRelateCustWLTranRID,
			   ecwlt.wWinLoss,
			   ecwlt.wCurrCode
		FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT vcwlt.RowID,
			   vcwlt.wRollTranNo,
			   vcwlt.wRelateCustWLTranRID,
			   vcwlt.wWinLoss,
			   vcwlt.wCurrCode
		FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	),
		 cteThisWinLossTran AS
	(
		SELECT *
		FROM cteAllCustWinLossTran AS scwlt
		WHERE scwlt.RowID = @pTableRid
	),
		 cteThisRollTran AS
	(
		SELECT DISTINCT
			   ertd.RowID,
			   ertd.wRolling
		FROM dbo.eRollTranDtl AS ertd
		INNER JOIN cteThisWinLossTran AS wl
			ON wl.wRollTranNo = ertd.wTranNo
		WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
	),
		 cteAllRelatedTran AS
	(
		SELECT cwt.*,
			   sacl.wFxRate
		FROM cteAllCustWinLossTran AS cwt WITH (NOLOCK)
		INNER JOIN @sAllCurrList AS sacl
			ON cwt.wCurrCode = sacl.wCurrCode
		INNER JOIN #sCustWinLossTran AS scwlt
			ON scwlt.wRollTranNo = cwt.wRollTranNo
			   AND
			   (
				   cwt.RowID = scwlt.wRelateCustWLTranRID
				   OR cwt.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
			   )
		INNER JOIN cteThisWinLossTran AS twl
			ON twl.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
			   OR twl.RowID = scwlt.wRelateCustWLTranRID
	),
		 cteThisWinLossSum AS
	(
		SELECT SUM(rt.wWinLoss) AS wTtlWinLoss
		FROM cteAllRelatedTran AS rt
	),
		 cteThisRollTranSum AS
	(
		SELECT SUM(rt.wRolling) AS wTtlRolling
		FROM cteThisRollTran AS rt
	)
	SELECT @sThisRolling = rt.wTtlRolling,
		   @sThisWinLoss = wl.wTtlWinLoss
	FROM cteThisRollTranSum AS rt
	JOIN cteThisWinLossSum AS wl
		ON 1 = 1;

    --SELECT @sThisWinLoss;

    --SELECT * FROM #sCustWinLossTran AS scwlt WHERE scwlt.RowID = @pTableRid;

    --Condition Checking
	/*
		SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2: AgentType = (GAMBLERS OR CREDIT_GAMBLERS) AND Capital >= 1000000
		SMS_MD_TRIP: AgentType = (GAMBLERS OR CREDIT_GAMBLERS)
	*/
	IF /*(	 @sTripPlayType NOT IN ('BOOKING', 'WALKIN')
         			 AND @sCapital < 1000000
         		  )
         		  OR*/
		(
			@sAgentType <> 'GAMBLERS'
			AND @sAgentType <> 'CREDIT_GAMBLERS'
		)
		OR (@sCapital < 1000000 AND @pSMSType = 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2')
	BEGIN
		PRINT @sAgentType;
		PRINT @sCapital;

		SELECT *
		FROM @sRtn AS sr;
		RETURN;
	END;

    -- 總轉碼, 上下數
    WITH cteRollingData AS
    (
        SELECT ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
               0 AS wWinLossHKD
        FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
        INNER JOIN @sAllCurrList AS tcr
            ON tcr.wCurrCode = otds.wSettleCurrCode
        WHERE otds.wStatusOperate NOT IN ( '4', '9' )
              AND otds.wAgentCodeIn = @sAgentCodeIn
        GROUP BY otds.wAgentCodeIn
        UNION ALL
        SELECT ISNULL(SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
               ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
        FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
        WHERE mabrd.wAgentCodeIn = @sAgentCodeIn
        GROUP BY mabrd.wAgentCodeIn
    )
    SELECT @sTotalRolling = SUM(rd.wRollingHKD),
           @sTotalWinLoss = SUM(rd.wWinLossHKD)
    FROM cteRollingData AS rd;

    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wInDateTime,
               wRolling,
               wRollingKey,
               wCurrCode,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM arch.vwRollTran WITH (NOLOCK)
		WHERE wAgentCodeIn = @sAgentCodeIn
        UNION
        SELECT RowID,
               wInDateTime,
               wRolling,
               wRollingKey,
               wCurrCode,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM dbo.eRollTran WITH (NOLOCK)
		WHERE wAgentCodeIn = @sAgentCodeIn
    )
	INSERT INTO
	#sAllRollTranByAgentCodeIn
    SELECT rt.*
    FROM cteAllRollTran rt;

    -- 歷史最高本金
    WITH cteRolltranDtl AS
    (
        SELECT wRolling, wFxRateChip, wCurrCode, wSetType, wTranNo
        FROM dbo.eRollTranDtl AS ertd
        WHERE ertd.wAgentCodeIn = @sAgentCodeIn
        UNION ALL
        SELECT wRolling, wFxRateChip, wCurrCode, wSetType, wTranNo
        FROM arch.vwRollTranDtl AS vrtd
        WHERE vrtd.wAgentCodeIn = @sAgentCodeIn
    )
    SELECT TOP 1
           @sMaxRollingKey = SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip)
    FROM cteRolltranDtl AS sartbaci
    LEFT JOIN @sAllCurrList AS sacl
        ON sacl.wCurrCode = sartbaci.wCurrCode
    WHERE sartbaci.wSetType = 'KEY'
    GROUP BY sartbaci.wTranNo
    ORDER BY SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip) DESC;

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
             SELECT ecwlt.RowID,
                    ecwlt.wRealStartTime,
                    ecwlt.wRollTranNo,
                    ecwlt.wRelateCustWLTranRID
             FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
             UNION ALL
             SELECT vcwlt.RowID,
                    vcwlt.wRealStartTime,
                    vcwlt.wRollTranNo,
                    vcwlt.wRelateCustWLTranRID
             FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
         ),
              cteLastCustWinLossInTrip AS
         (
             SELECT TOP 1
                    *
             FROM #sCustWinLossTran AS scwlt
             ORDER BY scwlt.wRealStartTime
         )
        SELECT TOP 1
               @sDaysAfterLastCheckIn = DATEDIFF(DAY, ecwlt.wRealStartTime, lcwl.wRealStartTime),
               @sDaysAfterLastCheckInComp = mc.wCName,
               @sDaysAfterLastCheckInDate = ecwlt.wRealStartTime
        FROM #sAllRollTranByAgentCodeIn rt WITH (NOLOCK)
        INNER JOIN cteAllCustWinLossTran ecwlt WITH (NOLOCK)
            ON ecwlt.wRollTranNo = rt.wTranNo
        INNER JOIN cteLastCustWinLossInTrip lcwl
            ON 1 = 1
        INNER JOIN dbo.mCompany mc
            ON rt.wCompNo = mc.wCompNo
        WHERE --rt.wAgentCodeIn = @sAgentCodeIn
              --AND 
			  ISNULL(ecwlt.wRelateCustWLTranRID, 0) <> lcwl.wRelateCustWLTranRID
              AND ecwlt.RowID <> lcwl.wRelateCustWLTranRID
              AND ecwlt.wRealStartTime <= lcwl.wRealStartTime
        ORDER BY ecwlt.wRealStartTime DESC;
    END;
    ELSE
    BEGIN
        SET @sDaysAfterLastCheckIn = -1;
    END;

    -- 本月轉碼場數, 本月轉碼數
    SELECT @sRollCount = COUNT(DISTINCT wTranNo),
           @sThisMthRolling = SUM(wRolling * wFxRate)
    FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
    WHERE 
	--wAgentCodeIn = @sAgentCodeIn
    --      AND 
		wPeriodCodeIn LIKE '%' + @sYearMth + '%';

    WITH cteAdviceAndComplaint AS
    (
        SELECT a.RowID,
               IIF(a.wAdviceStatus IN ( 'CLOSE', 'CANCEL', 'REJECT' ), 'CLOSE', 'OPEN') AS wOCStatus,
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
        SELECT c.RowID,
               IIF(c.wComplaintStatus IN ( 'RESOLVED', 'CANCEL' ), 'CLOSE', 'OPEN') AS wOCStatus,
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
        SELECT TOP 1
               ac.RowID,
               ac.wType
        FROM cteAdviceAndComplaint AS ac
        ORDER BY ac.wUpdDt DESC
    ),
         cteCount AS
    (
        SELECT COUNT(IIF(ac.wOCStatus = 'CLOSE', 1, NULL)) AS wFinishAdviceComplaint,
               COUNT(1) AS wTotalAdviceComplaint
        FROM cteAdviceAndComplaint AS ac
    )
    SELECT @sFinishAdviceComplaint = c.wFinishAdviceComplaint,
           @sTotalAdviceComplaint = c.wTotalAdviceComplaint,
           @sAdviceComplaintType = lr.wType,
           @sAdviceComplaintRowID = lr.RowID
    FROM cteCount AS c,
         cteLastRecord AS lr;

    WITH cteData AS
    (
        SELECT eg.RowID,
				eg.wAmount,
				eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift AS eg
        LEFT JOIN @sAllCurrList AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wCrtDt
              BETWEEN @sTripStartDateTime AND @sTripEndDateTime
              AND eg.wReqAgentCodeIn = @sAgentCodeIn
    ),
         cteLastRecord AS
    (
        SELECT TOP 1
               d.RowID
        FROM cteData AS d
        ORDER BY d.wUpdDt DESC
    ),
         cteGiftAmount AS
    (
        SELECT ISNULL(SUM(d.wAmount * d.wFxRate), 0) AS wGiftAmount
        FROM cteData AS d
    )
    SELECT @sGiftAmount = a.wGiftAmount,
           @sGiftRid = ISNULL(lr.RowID, 0)
    FROM cteLastRecord AS lr,
         cteGiftAmount AS a;

    WITH cteData AS
    (
        SELECT eg.RowID,
				eg.wAmount,
				eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift AS eg
        LEFT JOIN @sAllCurrList AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wCrtDt
               BETWEEN @lLastTripStartDateTime AND @lLastTripEndDateTime
		AND
			eg.wReqAgentCodeIn = @sAgentCodeIn AND @lLastCustWinLossTranBeforeTripTripRid = @lLastTripRowID -- get last trip record only if last custwinlosstran is within the last trip
        UNION
        SELECT eg.RowID,
				eg.wAmount,
				eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift AS eg
        LEFT JOIN @sAllCurrList AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wReqAgentCodeIn = @sAgentCodeIn
		AND eg.wCrtDt
             BETWEEN @lLastCustWinLossTranBeforeTripStartDateTime AND @lLastCustWinLossTranBeforeTripEndDateTime
    ),
         cteLastRecord AS
    (
        SELECT TOP 1
               d.RowID
        FROM cteData AS d
        ORDER BY d.wUpdDt DESC
    ),
         cteGiftAmount AS
    (
        SELECT ISNULL(SUM(d.wAmount * d.wFxRate), 0) AS wGiftAmount
        FROM cteData AS d
    )
    SELECT @sLastGiftAmount = a.wGiftAmount,
           @sLastGiftRid = ISNULL(lr.RowID, 0)
    FROM cteLastRecord AS lr,
         cteGiftAmount AS a;

	EXEC spq.GetSuggestCompAmount @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
        @pYearMth = @sYearMth, -- varchar(6)
        @pCompAmount = @pCompAmount OUTPUT, -- numeric(18, 4)
        @pThisMthCompAmount = @pThisMthCompAmount OUTPUT; -- numeric(18, 4)

    --PRINT dbo.fnUTC8Now();

    WITH cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.wRollTranNo,
               ecwlt.wRealStartTime,
               ecwlt.wRealEndTime,
               ecwlt.wStatus,
               ecwlt.wCurrCode,
               ecwlt.wPlayType,
               ecwlt.wCapitalRemark,
               ecwlt.wLeaveRemark,
               ecwlt.wLikeRemark,
               ecwlt.wCustomerRid,
               ecwlt.wWinLoss,
               ecwlt.wUpdDt,
               ecwlt.wStartTime,
               ecwlt.wEndTime,
               ecwlt.wRelateCustWLTranRID,
			   ecwlt.wOperateType
        FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        UNION ALL
        SELECT vcwlt.RowID,
               vcwlt.wRollTranNo,
               vcwlt.wRealStartTime,
               vcwlt.wRealEndTime,
               vcwlt.wStatus,
               vcwlt.wCurrCode,
               vcwlt.wPlayType,
               vcwlt.wCapitalRemark,
               vcwlt.wLeaveRemark,
               vcwlt.wLikeRemark,
               vcwlt.wCustomerRid,
               vcwlt.wWinLoss,
               vcwlt.wUpdDt,
               vcwlt.wStartTime,
               vcwlt.wEndTime,
               vcwlt.wRelateCustWLTranRID,
			   vcwlt.wOperateType
        FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
         cteOverShiftFilter AS
    (
        SELECT acwl.RowID,
               acwl.wRollTranNo,
               acwl.wRealStartTime,
               acwl.wRealEndTime,
               acwl.wStatus,
               acwl.wCurrCode,
               acwl.wPlayType,
               acwl.wCapitalRemark,
               acwl.wLeaveRemark,
               acwl.wLikeRemark,
               acwl.wCustomerRid,
               acwl.wWinLoss,
               acwl.wUpdDt,
               acwl.wStartTime,
               acwl.wEndTime,
               (CASE
                    WHEN ISNULL(acwl.wRelateCustWLTranRID, 0) = 0 THEN
                        acwl.RowID
                    ELSE
                        acwl.wRelateCustWLTranRID
                END
               ) AS wRelateCustWLTranRID,
			   acwl.wOperateType
        FROM cteAllCustWinLossTran acwl
        INNER JOIN #sCustWinLossTran AS scwlt
            ON scwlt.wRollTranNo = acwl.wRollTranNo
               AND
               (
                   acwl.RowID = scwlt.wRelateCustWLTranRID
                   OR acwl.wRelateCustWLTranRID = scwlt.wRelateCustWLTranRID
               )
    )
    SELECT *
    INTO #sOverShiftFilter
    FROM cteOverShiftFilter;

    --OP#20495 & 20658 Trip 在離場時加要加上MD跟進的接觸資訊
    SELECT @sOnSiteUsrCName = ISNULL(mu.wCName, ''),
           @sOnSiteContactDatetime = emn.wOnSiteContactDt,
           @sOnSiteUsrId = ISNULL(mu.wUsrId, ''),
           @sFollowUsrCName = ISNULL(mu2.wCName, ''),
           @sFollowContactDatetime = emn.wFollowDt,
           @sFollowUsrId = ISNULL(mu2.wUsrId, ''),
           @sFollowTeam = ISNULL(mt.wName, '')
    FROM dbo.eCustWinLossTran AS ecwlt
    INNER JOIN dbo.eMDContactNotes emn
        ON ecwlt.wRollTranNo = emn.wRollTranNo
    LEFT JOIN dbo.mUsr mu
        ON emn.wOnSiteContactBy = mu.RowID
    LEFT JOIN dbo.mUsr mu2
        ON emn.wFollowBy = mu2.RowID
    LEFT JOIN dbo.eTeamMembers etm
        ON etm.wUsrRID = emn.wFollowBy
           AND etm.wStatus = 'A'
           AND etm.wYearMth = ''
    LEFT JOIN dbo.mTeam mt
        ON mt.RowId = etm.wTeamRID
    WHERE ecwlt.RowID = @pTableRid
          AND @pTableName = 'eCustWinLossTran';

    SELECT cwt.RowID AS RowID,
           @sTripRid AS wTripRid,
           @sTripTitle AS wTripTitle,
           @sTripStartDateTime AS wTripStartDateTime, /*(CASE WHEN ISNULL(@sTripPlayType, '') <> '' THEN @sTripStartDateTime ELSE cwt.wRealStartTime END)*/
           (CASE
                WHEN ISNULL(@sTripPlayType, '') <> '' THEN
                    @sTripEndDateTime
                ELSE
                    @sNow
            END
           ) AS wTripEndDateTime,
           IIF(@sTripPlayType = 'BOOKING', N'預約', @sTripPlayType) AS wTripPlayType,
           @sTripType AS wTripType,
           @sTripRemark AS wTripRemark,
           @sTripStatus AS wTripStatus,
           ISNULL(@sLastTripRid, 0) AS wLastTripRid,
           @sAgentCodeIn AS wAgentCodeIn,
           @sAgentCode AS wAgentCode,
           @sAgentCode_Display AS wAgentCode_Display,
           @sAgentName AS wAgentName,
           ISNULL(@sAgentNickName, '') AS wAgentNickName,
           @sAgentWrittenLang AS wAgentWrittenLang,
           mc.wCustCName AS wCustName,
           @sRollCount AS wRollCount,
           @sIsGrpFirst AS wIsGrpFirst,
           @sCapital AS wCapital,
           cwt.wCapitalRemark AS wCapitalRemark,
           cwt.wLeaveRemark AS wLeaveRemark,
           cwt.wCurrCode AS wCurrCode,
           cwt.wWinLoss AS wCustWinLoss,
           cwt.wStatus AS wStatus,
           cwt.wUpdDt AS wUpdDt,
           cwt.wStartTime AS wStartTime,
           ISNULL(cwt.wEndTime, @sNow) AS wEndTime,
           cwt.wRealStartTime,
           cwt.wRealEndTime,
           ISNULL(@sThisWinLoss, 0) AS wThisWinLoss,
           ISNULL(@sWinLoss, 0) AS wWinLoss,
           ISNULL(@sRolling, 0) AS wRolling,
           ISNULL(@sDaysAfterLastCheckIn, 0) AS wDaysAfterLastCheckIn,
           ISNULL(@sDaysAfterLastCheckInComp, '') AS wDaysAfterLastCheckInComp,
           @sDaysAfterLastCheckInDate AS wDaysAfterLastCheckInDate,
           cwt.wPlayType AS wPlayType,
           @sDaysAfterAgentCreated AS wDaysAfterAgentCreated,
           ISNULL(@sCountry, '') AS wCountry,
           ISNULL(@sProvince, '') AS wProvince,
           ISNULL(@sCity, '') AS wCity,
           ISNULL(@sCounty, '') AS wCounty,
           ISNULL(@sStreet, '') AS wStreet,
           @sAgentIdentity AS wCRMAgentIdentity,
           @sFinishAdviceComplaint AS wFinishAdviceComplaint,
           @sTotalAdviceComplaint AS wTotalAdviceComplaint,
           @sTotalRolling AS wTotalRolling,
           @sTotalWinLoss AS wTotalWinLoss,
           @sMaxRollingKey AS wMaxRollingKey,
           @sLastTripCapital AS wLastTripCapital,
           @sLastTripWinLoss AS wLastTripWinLoss,
           @sLastTripRolling AS wLastTripRolling,
           ISNULL(@sGiftAmount, 0) AS wGiftAmount,
           ISNULL(@sLastGiftAmount, 0) AS wLastGiftAmount,
           ISNULL(@sAdviceComplaintType, '') AS wAdviceComplaintType,
           ISNULL(@sAdviceComplaintRowID, 0) AS wAdviceComplaintRowID,
           ISNULL(@sGiftRid, 0) AS wGiftRid,
           ISNULL(@sLastGiftRid, 0) AS wLastGiftRid,
           ISNULL(@sContactRemark, '') AS wContactRemark,
           ISNULL(@sOnSiteRemark, '') AS wOnSiteRemark,
           cwt.wRelateCustWLTranRID AS wRelateCustWLTranRID,
           cwt.wLikeRemark AS wLikeRemark,
           @sOnSiteContactDatetime AS wOnSiteContactDatetime,
           @sOnSiteUsrCName AS wOnSiteUsrCName,
           @sOnSiteUsrId AS wOnSiteUsrId,
           @sFollowContactDatetime AS wFollowContactDatetime,
           @sFollowUsrCName AS wFollowUsrCName,
           @sFollowUsrId AS wFollowUsrId,
           @sBPlayRefNo AS wBPlayRefNo,
           @sAgentPortionStr AS wBPlayAgentPortionStr,
		   ISNULL(@sThisRolling, 0) AS wThisRolling,
		   ISNULL(cwt.wOperateType, '') AS wOperateType,
		   wSuggestCompAmt = @pThisMthCompAmount
    FROM #sOverShiftFilter cwt
    LEFT JOIN dbo.mCustomer mc
        ON mc.RowID = cwt.wCustomerRid
    LEFT JOIN dbo.eRollTran AS ert
        ON cwt.wRollTranNo = ert.wTranNo
    WHERE ISNULL(ert.wTelbSessionID, 0) = 0;
    --ORDER BY fil.wDate;

    --PRINT dbo.fnUTC8Now();

    IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
        DROP TABLE #sAllRollTranByAgentCodeIn;
    --IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
    --    DROP TABLE #sAllCurrList;
    IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
        DROP TABLE #sCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sLastTrip') IS NOT NULL
    --    DROP TABLE #sLastTrip;
    IF OBJECT_ID('tempdb..#sLastTripCustWinLossTran') IS NOT NULL
        DROP TABLE #sLastTripCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sTmpCustWinLossTran') IS NOT NULL
    --    DROP TABLE #sTmpCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sTmpMDContactNotes') IS NOT NULL
    --    DROP TABLE #sTmpMDContactNotes;
    IF OBJECT_ID('tempdb..#sOverShiftFilter') IS NOT NULL
        DROP TABLE #sOverShiftFilter;
    --IF OBJECT_ID('tempdb..#sLastCustWinLossTranBeforeTrip') IS NOT NULL
    --    DROP TABLE #sLastCustWinLossTranBeforeTrip;
    --IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
    --    DROP TABLE #sBPlayShareTelList;
	--IF OBJECT_ID('tempdb..#tmpAgentCustWinLoss') IS NOT NULL
	--	DROP TABLE #tmpAgentCustWinLoss;
END;




GO
