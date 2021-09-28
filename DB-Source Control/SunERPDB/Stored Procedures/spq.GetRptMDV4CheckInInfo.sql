SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptMDV4CheckInInfo] (
    /*MD殺數報表 V4 - 入場資訊*/
    /*
	   EXEC [spq].[GetRptMDV4CheckInInfo] '1000010180';
		*/
    @pAgentCodeIn VARCHAR(14)
)
AS

--DECLARE @pAgentCodeIn VARCHAR(14) = '2100040755'

BEGIN
    SET NOCOUNT ON;

	DECLARE @sRtn TABLE
	(
		wRollCount                INT,
		wTotalWinLoss             NUMERIC(18, 4),
		wTotalRolling             NUMERIC(18, 4),
		wMaxRollingKey            NUMERIC(18, 4),
		wDaysAfterLastCheckIn     INT,
		wDaysAfterLastCheckInDate DATETIME2(7),
		wTotalWinLossRolling      NUMERIC(18, 4),
		wActivePeriodInDays       INT,
		wAvgCheckinStayInDays     INT,
		wAvgCheckinAmountHKD      NUMERIC(18, 4),
		wCheckinCnt               INT,
		wLabel                    NVARCHAR(100),
		wLabelTextColor           VARCHAR(20),
		wLabelBGColor             VARCHAR(20),
		wTripStartDateTime        DATETIME2(7),
		wTripEndDateTime          DATETIME2(7),
		wTripPlayType             VARCHAR(10),
		wCompCName                NVARCHAR(50),
		wIsCageFirst              VARCHAR(1),
		wTripRolling              NUMERIC(18, 4),
		wTripWinLoss              NUMERIC(18, 4),
		wTripCapital              NUMERIC(18, 4),
		wTripWinLossRollingRatio  NUMERIC(18, 4),
		wGiftAmount               NUMERIC(18, 4),
		wHotelLst                 NVARCHAR(4000)
	);
    --SELECT * FROM @sRtn sr;
    --RETURN;

	CREATE TABLE #sRtn
	(
		wRollCount                INT,
		wTotalWinLoss             NUMERIC(18, 4),
		wTotalRolling             NUMERIC(18, 4),
		wMaxRollingKey            NUMERIC(18, 4),
		wDaysAfterLastCheckIn     INT,
		wDaysAfterLastCheckInDate DATETIME2(7),
		wTotalWinLossRolling      NUMERIC(18, 4),
		wActivePeriodInDays       INT,
		wAvgCheckinStayInDays     INT,
		wAvgCheckinAmountHKD      NUMERIC(18, 4),
		wCheckinCnt               INT,
		wLabel                    NVARCHAR(100),
		wLabelTextColor           VARCHAR(20),
		wLabelBGColor             VARCHAR(20),
		wTripStartDateTime        DATETIME2(7),
		wTripEndDateTime          DATETIME2(7),
		wTripPlayType             VARCHAR(10),
		wCompCName                NVARCHAR(50),
		wIsCageFirst              VARCHAR(1),
		wTripRolling              NUMERIC(18, 4),
		wTripWinLoss              NUMERIC(18, 4),
		wTripCapital              NUMERIC(18, 4),
		wTripWinLossRollingRatio  NUMERIC(18, 4),
		wGiftAmount               NUMERIC(18, 4),
		wHotelLst                 NVARCHAR(4000)
	);

    CREATE TABLE #sPeriodInOutLabel
    (
        wTitle     NVARCHAR(100),
        wTextColor VARCHAR(20),
        wBGColor   VARCHAR(20)
    );

    DECLARE @sRollCount INT,
            --@sThisMthRolling NUMERIC(22, 4) = 0,
            @sTotalWinLoss NUMERIC(18, 4),
            @sTotalRolling NUMERIC(18, 4),
            @sMaxRollingKey NUMERIC(18, 4),
            @sDaysAfterLastCheckIn INT,
            @sDaysAfterLastCheckInComp NVARCHAR(30),
            @sDaysAfterLastCheckInDate DATETIME2(7),
            @sYearMth VARCHAR(6),
            @sActivePeriodInDays INT,
            @sAvgCheckinStayInDays INT,
            @sAvgCheckinAmountHKD DECIMAL(18, 4),
            @sCheckinCnt INT,
            @sLabel NVARCHAR(100),
            @sLabelTextColor VARCHAR(20),
            @sLabelBGColor VARCHAR(20);

    DECLARE @sLastWinLossTranRid BIGINT;

    DECLARE @sAgentCodeIn VARCHAR(14),
            @sIsCageFirst VARCHAR(1),
            @sCapital NUMERIC(18, 4),
            @sWinLoss NUMERIC(18, 4),
            @sRolling NUMERIC(18, 4),
            @sGiftAmount NUMERIC(18, 4),
            @sCompCName NVARCHAR(50),
			@sHotelLst NVARCHAR(4000);

    DECLARE @sTripRid BIGINT,
            @sTripTitle NVARCHAR(30),
            @sTripStartDateTime DATETIME2(7),
            @sTripEndDateTime DATETIME2(7),
            @sTripPlayType VARCHAR(10),
            @sTripType VARCHAR(10),
            @sTripRemark NVARCHAR(200),
            @sTripStatus CHAR(1),
            @sLastTripRid BIGINT = 0;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(10);

    SELECT fgcla.wCurrCode,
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

	CREATE TABLE #sAllYearMonth (
		wRowID  INT,
		wYearMth VARCHAR(6),
		wStartDateTime DATETIME2,
		wEndDateTime DATETIME2
	)
   CREATE CLUSTERED INDEX idx_AllYearMonth
    ON #sAllYearMonth (wYearMth);

	DECLARE @AllStartDate DATE
	SELECT @AllStartDate = wCreateDate FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
	DECLARE @LastDate  DATE = DATEADD(yy, DATEDIFF(yy,0,GETDATE()) + 1, -1);

	WITH cteDateRange AS (
	SELECT 0 AS RowID, @AllStartDate AS dt
	UNION ALL
	SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, s.dt) <= @sNow
	)
	INSERT INTO #sAllYearMonth (wRowID, wYearMth)
	SELECT cteDateRange.RowID, CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(cteDateRange.dt)),2) AS wYearMTH
	FROM cteDateRange 
	OPTION (maxrecursion 0)
	;

	CREATE TABLE #tmpCurrRate(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	INSERT INTO #tmpCurrRate
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct SY.wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From RollsMary.dbo.mCurrencyPeriod CP1, #sAllYearMonth SY
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  RollsMary.dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode;

	--SELECT * FROM #sAllYearMonth
	--SELECT * FROM #tmpCurrRate

	DECLARE @sAgentType VARCHAR(15)

	SELECT @sAgentType = IIF(ma.wAgentType IN ('AGENT','GAMBLERS'), ma.wAgentType, 'GAMBLERS')
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn 

    -------------------------------------------------------------------------------------------------------------------------------------------
	;WITH 
	 --ctePitTranCapitalAmt AS (
		--SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		--FROM  dbo.PitTranCapital  ptc 
		--WHERE ptc.RecType='Capital'
		--GROUP BY ptc.PitTranRID
  --   ),
	 --ctePitTranLevelAmt AS (
		--SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		--FROM  dbo.PitTranCapital  ptc 
		--WHERE ptc.RecType='Leave'
		--GROUP BY ptc.PitTranRID
  --   ),
     ctePitTranSummary AS
	(
	    SELECT pt.RowID, /*(ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS WinLoss,*/ ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		--LEFT JOIN  ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		--LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <> 'D'
	),    cteData AS
        (
    SELECT pt.RowID,
           pt.RollTranNo AS wRollTranNo,
           pt.CheckInDT AS wRealStartTime,
           pt.CheckOutDT AS wRealEndTime,
           pt.RecStatus AS wStatus,
           ptsy.Rolling AS wRollingAmt,
           pt.CompNo AS wCompNo,
           '' AS wBatchNo,
           pt.OperateType AS wOperateType,
           pt.UpdBy AS wUpdBy,
           pt.CurrCode AS wCurrCode,
           pt.PlayType AS wPlayType,
           '' AS wCapitalRemark,
           '' AS wLeaveRemark,
           '' AS wRelateCustWLTranRID,
           pts.PotentialSMS AS wPotentialSMS,
           '' AS wIsShareGame,
           ptst.IsTableUp AS wIsGambleTableUp,
           ptst.TableUpAmt AS wGambleTableUpAmt,
           pt.AgentType AS wAgentType,
           '' AS wLikeRemark,
           c.CustRemark AS wCustRemark,
           '' AS wShowSMSRemark,
           pt.SMSRemark AS wSMSRemark,
           pt.CageCodeIn AS wCageCodeIn,
           ptc.ReferRID AS wCustomerRid,
           pt.PitDate AS wDate,
           pt.CheckOutDT AS wEndTime
  
    FROM dbo.PitTran pt
	left JOIN ctePitTranSummary ptsy 
	ON ptsy.RowID=pt.RowID
	left JOIN PitTranSMS pts	ON pts.PitTranRID = pt.RowID  AND pts.RecStatus='A'
	left JOIN PitTranSeat ptst	ON ptst.PitTranRID = pt.RowID AND   ptst.RecStatus = 'A'
	LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ( ptc.PitTranRID=pt.RowID AND ptc.IsCust='Y' ) 
	left JOIN dbo.Customer c ON c.RowID=ptc.ReferRID AND ptc.CustType = 'CUST'
    WHERE 1 = 0 AND pt.RecStatus <> 'D'
	--),
	--	cteCapitalRemark AS (
	--		SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML))		
		)
	  SELECT RowID	,
			wRollTranNo	,
			wRealStartTime	,
			wRealEndTime	,
			wStatus	,
			wRollingAmt	,
			wCompNo	,
			wBatchNo	,
			wOperateType	,
			wUpdBy	,
			wCurrCode	,
			wPlayType	,
			CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE '' END AS  wCapitalRemark	,
			CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE '' END AS wLeaveRemark,
			wRelateCustWLTranRID	,
			wPotentialSMS	,
			wIsShareGame	,
			wIsGambleTableUp	,
			wGambleTableUpAmt	,
			wAgentType	,
			wLikeRemark	,
			wCustRemark	,
			wShowSMSRemark	,
			wSMSRemark	,
			wCageCodeIn	,
			wCustomerRid	,
			wDate	,
			wEndTime			 
	  INTO #sTmpCustWinLossTran
	  FROM cteData cd
	  CROSS APPLY dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT cd.RowID FOR XML PATH('XML')) AS XML)) AS cteRemark
	  --LEFT JOIN cteCapitalRemark cteRemark ON cd.RowID=cteRemark.PitTranRID;

	  
	

    SELECT TOP 1
           @sLastWinLossTranRid = pt.RowID,
           @sCompCName = ISNULL(mc.wCName, ''),
           @sIsCageFirst = ert.wIsCageFirst
    FROM dbo.PitTran AS pt
    INNER JOIN RollsMary.dbo.eRollTran AS ert
        ON ert.wTranNo = pt.RollTranNo
    LEFT JOIN RollsMary.dbo.mCompany AS mc
        ON mc.wCompNo = pt.CompNo
    WHERE pt.AgentCodeIn = @pAgentCodeIn
	AND pt.RecStatus <>'D'
    ORDER BY ISNULL(pt.CheckInDT, pt.CheckOutDT) DESC;

    BEGIN

        SELECT @sAgentCodeIn = et.wAgentCodeIn,
               @sTripRid = et.RowID,
               @sTripStartDateTime = et.wStartDateTime,
               @sTripEndDateTime = et.wEndDateTime,
               @sTripPlayType = et.wType
        FROM RollsMary.dbo.eTripDtl AS etd
        INNER JOIN RollsMary.dbo.eTrip AS et
            ON et.RowID = etd.wTripRid
        LEFT JOIN dbo.PitTran AS pt
            ON pt.RowID = @sLastWinLossTranRid
        WHERE (
                  (
                      etd.wTableName = 'PitTran'
                      AND etd.wTableRid = @sLastWinLossTranRid
                  )
               /*   OR
                  (
                      ISNULL(ecwlt.wRelateCustWLTranRID, 0) = etd.wTableRid
                      AND etd.wTableRid <> 0
                  )  */
              )
              AND et.wType IN ( 'BOOKING', 'WALKIN' )
              AND etd.wStatus <> 'T'
			  AND pt.RecStatus <> 'D'
			  ;

			  
        -- No Booking Trip
  ;WITH 
  -- ctePitTranCapitalAmt AS 
  --   (
		--SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		--FROM  dbo.PitTranCapital  ptc 
		--WHERE ptc.RecType='Capital'
		--GROUP BY ptc.PitTranRID
  --   ),
	 --ctePitTranLevelAmt AS 
	 --(
		--SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		--FROM  dbo.PitTranCapital  ptc 
		--WHERE ptc.RecType='Leave'
		--GROUP BY ptc.PitTranRID
  --   ),
	 --ctePitTranWinLoss AS (
		--SELECT ptc.PitTranRID,
		--	   ISNULL(SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0)), 0) - ISNULL(SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0)), 0) AS WinLoss
		--FROM dbo.PitTran              AS pt
		--INNER JOIN dbo.PitTranCapital AS ptc
		--	ON ptc.PitTranRID = pt.RowID
		--WHERE ptc.RecStatus = 'A' AND pt.AgentCodeIn = @pAgentCodeIn
		--GROUP BY ptc.PitTranRID
	 --),
		ctePitTranSummary AS
	(
	    SELECT pt.RowID, /*wl.WinLoss AS WinLoss,*/ ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		--LEFT JOIN ctePitTranWinLoss AS wl ON wl.PitTranRID = pt.RowID
		--LEFT JOIN  ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		--LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.AgentCodeIn = @pAgentCodeIn
		AND pt.RecStatus <>'D'
	),    cteData AS
        (
            SELECT pt.RowID,
				   pt.RollTranNo AS wRollTranNo,
				   pt.CheckInDT AS wRealStartTime,
				   pt.CheckOutDT AS wRealEndTime,
				   pt.RecStatus AS wStatus,
				   ptsy.Rolling AS wRollingAmt,
				   pt.CompNo AS wCompNo,
				   '' AS wBatchNo,
				   pt.OperateType AS wOperateType,
				   pt.UpdBy AS wUpdBy,
				   pt.CurrCode AS wCurrCode,
				   pt.PlayType AS wPlayType,
				   '' AS wCapitalRemark,
				   '' AS wLeaveRemark,
				   '' AS wRelateCustWLTranRID,
				   pts.PotentialSMS AS wPotentialSMS,
				   '' AS wIsShareGame,
				   ptst.IsTableUp AS wIsGambleTableUp,
				   ptst.TableUpAmt AS wGambleTableUpAmt,
				   pt.AgentType AS wAgentType,
				   '' AS wLikeRemark,
				   c.CustRemark AS wCustRemark,
				   '' AS wShowSMSRemark,
				   pt.SMSRemark AS wSMSRemark,
				   pt.CageCodeIn AS wCageCodeIn,
				   ptc.ReferRID AS wCustomerRid,
				   pt.PitDate AS wDate,
				   pt.CheckOutDT AS wEndTime
            FROM dbo.PitTran AS pt WITH (NOLOCK)
			left JOIN ctePitTranSummary ptsy 
			ON ptsy.RowID=pt.RowID 
		    left JOIN PitTranSMS pts	ON pts.PitTranRID = pt.RowID AND pts.RecStatus='A'
			left JOIN PitTranSeat ptst	ON ptst.PitTranRID = pt.RowID AND ptst.RecStatus = 'A'
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ( ptc.PitTranRID=pt.RowID AND ptc.IsCust='Y' ) 
			left JOIN dbo.Customer c ON c.RowID=ptc.ReferRID AND ptc.CustType = 'CUST'
            WHERE ISNULL(@sTripRid, 0) = 0
                  AND pt.RowID = @sLastWinLossTranRid  
				  AND pt.RecStatus <> 'D'
  --      ),
		--cteCapitalRemark AS (
		--	SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML))		
		)
        INSERT INTO #sTmpCustWinLossTran
        SELECT  RowID	,
				wRollTranNo	,
				wRealStartTime	,
				wRealEndTime	,
				wStatus	,
				wRollingAmt	,
				wCompNo	,
				wBatchNo	,
				wOperateType	,
				wUpdBy	,
				wCurrCode	,
				wPlayType	,
				CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE '' END AS  wCapitalRemark	,
				CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE '' END AS wLeaveRemark,
				wRelateCustWLTranRID	,
				wPotentialSMS	,
				wIsShareGame	,
				wIsGambleTableUp	,
				wGambleTableUpAmt	,
				wAgentType	,
				wLikeRemark	,
				wCustRemark	,
				wShowSMSRemark	,
				wSMSRemark	,
				wCageCodeIn	,
				wCustomerRid	,
				wDate	,
				wEndTime			
        FROM cteData AS d
		CROSS APPLY dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT d.RowID FOR XML PATH('XML')) AS XML)) AS cteRemark
		--LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=d.RowID
        WHERE ISNULL(@sTripRid, 0) = 0;




        SELECT @sAgentCodeIn = ISNULL(ert.wAgentCodeIn, @sAgentCodeIn),
               @sTripPlayType = ''
        FROM #sTmpCustWinLossTran AS d
        INNER JOIN RollsMary.dbo.eRollTran AS ert
            ON ert.wTranNo = d.wRollTranNo
        WHERE ISNULL(@sTripRid, 0) = 0;

        --SELECT * FROM #sTmpCustWinLossTran AS stcwlt;

        -- Get All CustWinLossTran with same DATE and same Location
        -- OP#22253, SunPeople 新玩家TRIP訊息 WALKIN Logic 優化, 2018-10-02
        BEGIN

            DECLARE @sToCheckDateTime DATETIME2 = dbo.fnUTC8Now(),
                    @sPreCheckDateTime DATETIME2 = '1900-01-01';

	;WITH 
	-- ctePitTranCapitalAmt AS 
 --    (
	--	SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
	--	FROM  dbo.PitTranCapital  ptc 
	--	WHERE ptc.RecType='Capital'
	--	GROUP BY ptc.PitTranRID
 --    ),
	-- ctePitTranLevelAmt AS 
	-- (
	--	SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
	--	FROM  dbo.PitTranCapital  ptc 
	--	WHERE ptc.RecType='Leave'
	--	GROUP BY ptc.PitTranRID
 --    ),
	--ctePitTranWinLoss AS (
	--	SELECT ptc.PitTranRID,
	--		   ISNULL(SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0)), 0) - ISNULL(SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0)), 0) AS WinLoss
	--	FROM dbo.PitTran              AS pt
	--	INNER JOIN dbo.PitTranCapital AS ptc
	--		ON ptc.PitTranRID = pt.RowID
	--	WHERE ptc.RecStatus = 'A' AND pt.AgentCodeIn = @pAgentCodeIn
	--	GROUP BY ptc.PitTranRID
	-- ),
		ctePitTranSummary AS
	(
	    SELECT pt.RowID, /*wl.WinLoss AS WinLoss,*/ ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		--LEFT JOIN ctePitTranWinLoss AS wl ON wl.PitTranRID = pt.RowID
		--LEFT JOIN  ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		--LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.AgentCodeIn = @pAgentCodeIn
		AND pt.RecStatus <>'D' 
	), cteData AS (
            SELECT pt.RowID,
				   pt.RollTranNo AS wRollTranNo,
				   pt.CheckInDT AS wRealStartTime,
				   pt.CheckOutDT AS wRealEndTime,
				   pt.RecStatus AS wStatus,
				   ptsy.Rolling AS wRollingAmt,
				   pt.CompNo AS wCompNo,
				   '' AS wBatchNo,
				   pt.OperateType AS wOperateType,
				   pt.UpdBy AS wUpdBy,
				   pt.CurrCode AS wCurrCode,
				   pt.PlayType AS wPlayType,
				   '' AS wCapitalRemark,
				   '' AS wLeaveRemark,
				   '' AS wRelateCustWLTranRID,
				   pts.PotentialSMS AS wPotentialSMS,
				   '' AS wIsShareGame,
				   ptst.IsTableUp AS wIsGambleTableUp,
				   ptst.TableUpAmt AS wGambleTableUpAmt,
				   pt.AgentType AS wAgentType,
				   '' AS wLikeRemark,
				   c.CustRemark AS wCustRemark,
				   '' AS wShowSMSRemark,
				   pt.SMSRemark AS wSMSRemark,
				   pt.CageCodeIn AS wCageCodeIn,
				   ptc.ReferRID AS wCustomerRid,
				   pt.PitDate AS wDate,
				   pt.CheckOutDT AS wEndTime,
				   pt.AgentCodeIn AS wAgentCodeIn          
            FROM dbo.PitTran AS pt WITH (NOLOCK)
			left JOIN ctePitTranSummary ptsy 	ON ptsy.RowID=pt.RowID 
		    left JOIN PitTranSMS pts	ON pts.PitTranRID = pt.RowID
			left JOIN PitTranSeat ptst	ON ptst.PitTranRID = pt.RowID
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ( ptc.PitTranRID=pt.RowID AND ptc.IsCust='Y' ) 
			left JOIN dbo.Customer c ON c.RowID=ptc.ReferRID AND ptc.CustType = 'CUST'
            WHERE pt.AgentCodeIn = @sAgentCodeIn AND pts.RecStatus='A' AND ptst.RecStatus = 'A'
			AND pt.RecStatus <>'D'
		 --)	,cteCapitalRemark AS (
			--SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT cteData.RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
			)  			
			  SELECT DISTINCT
					 RowID	,
					 wRollTranNo	,
				 	 wRealStartTime	,
					 wRealEndTime	,
					 wStatus	,
					 wRollingAmt	,
					 wCompNo	,
					 wBatchNo	,
					 wOperateType	,
					 wUpdBy	,
					 wCurrCode	,
					 wPlayType	,
					 CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cd.wCapitalRemark END AS 	 wCapitalRemark	,
				     CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cd.wLeaveRemark END AS 	 wLeaveRemark,
					 wRelateCustWLTranRID	,
					 wPotentialSMS	,
					 wIsShareGame	,
					 wIsGambleTableUp	,
					 wGambleTableUpAmt	,
					 wAgentType	,
					 wLikeRemark	,
					 wCustRemark	,
					 wShowSMSRemark	,
					 wSMSRemark	,
					 wCageCodeIn	,
					 wCustomerRid	,
					 wDate	,
					 wEndTime	,
					 wAgentCodeIn	
			  INTO  #tmpAgentCustWinLoss
			  FROM cteData cd
			  CROSS APPLY dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT cd.RowID FOR XML PATH('XML')) AS XML)) AS cteRemark
			  --LEFT JOIN cteCapitalRemark cteRemark ON  cd.RowID=cteRemark.PitTranRID
			  





            WHILE (@sPreCheckDateTime <> @sToCheckDateTime)
            BEGIN
                SET @sPreCheckDateTime = @sToCheckDateTime;

                SELECT @sToCheckDateTime = IIF(MIN(stcwlt.wRealStartTime) < @sToCheckDateTime, MIN(stcwlt.wRealStartTime), @sToCheckDateTime)
                FROM #sTmpCustWinLossTran AS stcwlt;

                INSERT INTO #sTmpCustWinLossTran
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
                FROM #tmpAgentCustWinLoss AS relcust WITH (NOLOCK)
                WHERE (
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
                      AND relcust.wAgentCodeIn = @sAgentCodeIn;

            END;
        END;

        --SELECT * FROM #sTmpCustWinLossTran AS stcwlt;

        SELECT @sTripStartDateTime = ISNULL(MIN(ISNULL(d.wRealStartTime, @sNow)), @sTripStartDateTime),
               @sTripEndDateTime = ISNULL(MAX(ISNULL(d.wRealEndTime, @sNow)), @sTripEndDateTime)
        FROM #sTmpCustWinLossTran AS d
        WHERE ISNULL(@sTripRid, 0) = 0;

        -- Get CustWinLossTran
        WITH cteData AS
        (
             SELECT pt.RowID,
                   pt.RollTranNo AS wRollTranNo,
                   pt.CheckInDT AS wRealStartTime,
                   pt.CheckOutDT AS wRealEndTime,
                   pt.RecStatus AS wStatus,
                   ptr.Rolling AS wRollingAmt,
                   pt.CompNo AS wCompNo,
                   '' AS wBatchNo,
                   pt.OperateType AS wOperateType,
                   pt.UpdBy AS wUpdBy,
                   pt.CurrCode AS wCurrCode,
                   pt.PlayType AS wPlayType,
                   ''AS wCapitalRemark,
                   '' AS wLeaveRemark,
                   0 AS wRelateCustWLTranRID,
                   ptsms.PotentialSMS AS wPotentialSMS,
                   '' AS wIsShareGame,
                    pts.IsTableUp AS wIsGambleTableUp,
					pts.TableUpAmt AS wGambleTableUpAmt,
					pt.AgentType AS wAgentType,
					'' AS wLikeRemark,
                   c.CustRemark AS wCustRemark,
				   '' AS wShowSMSRemark,
				   pt.SMSRemark AS wSMSRemark,
				   pt.CageCodeIn AS wCageCodeIn,
				   ptc.ReferRID AS wCustomerRid,
				   pt.PitDate AS wDate,
				   pt.CheckOutDT AS wEndTime               
            FROM dbo.PitTran AS pt WITH (NOLOCK)
            INNER JOIN RollsMary.dbo.eTripDtl AS etd
                ON etd.wTableName = 'PitTran'
                   AND etd.wTableRid = pt.RowID
		    LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ( ptc.PitTranRID=pt.RowID AND ptc.IsCust='Y' ) 
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN dbo.PitTranSMS ptsms ON ptsms.PitTranRID=pt.RowID AND ptsms.RecStatus='A'
			LEFT JOIN dbo.PitTranSeat AS pts ON pts.PitTranRID = pt.RowID AND   pts.RecStatus = 'A'
			LEFT JOIN dbo.Customer c ON c.RowID=ptc.ReferRID AND ptc.CustType = 'CUST'
            --INNER JOIN #sTmpTrip AS stt ON stt.RowID = etd.wTripRid
            WHERE etd.wStatus = 'A'
                  AND etd.wTripRid = @sTripRid
				  AND pt.RecStatus <>'D'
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
            FROM #sTmpCustWinLossTran AS stcwlt
            WHERE ISNULL(@sTripRid, 0) = 0
        --SELECT cwt.*
        --FROM dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
        --INNER JOIN #sTmpCustWinLossTran AS stcwlt ON stcwlt.RowID = cwt.RowID
        --WHERE ISNULL(@sTripRid, 0) = 0
   --     ),cteCapitalRemark AS (
			--SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
		),
             cteTmpResult AS
        (
            SELECT ROW_NUMBER() OVER (PARTITION BY (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END)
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
                   CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cwt.wCapitalRemark END AS 	 wCapitalRemark	,
				   CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cwt.wLeaveRemark END AS 	 wLeaveRemark,
                   (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID,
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
			CROSS APPLY dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT cwt.RowID FOR XML PATH('XML')) AS XML)) AS cteRemark
			--LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=cwt.RowID
        )
        SELECT ctr.*
        INTO #sCustWinLossTran
        FROM cteTmpResult AS ctr
        INNER JOIN RollsMary.dbo.eRollTran AS ert
            ON ert.wTranNo = ctr.wRollTranNo
        WHERE ctr.RN = 1
              AND ISNULL(ert.wTelbSessionID, '') = '';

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
            INNER JOIN RollsMary.arch.vwRollTran AS vwrt WITH (NOLOCK)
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
            INNER JOIN RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
                ON scwlt.wRollTranNo = ert.wTranNo
        ),
             cteRollTranDtl AS
        (
            SELECT art.wTranNo,
                   ertd.wRolling
            FROM cteAllRollTran AS art
            INNER JOIN RollsMary.dbo.eRollTranDtl AS ertd
                ON art.wTranNo = ertd.wTranNo
            WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
            UNION ALL
            SELECT art.wTranNo,
                   vwrd.wRolling
            FROM cteAllRollTran AS art
            INNER JOIN RollsMary.arch.vwRollTranDtl AS vwrd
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
        SELECT @sRolling = SUM(   CASE
                                      WHEN @sRolling <> 0 THEN @sRolling
                                      ELSE crtd.wRolling * ISNULL(ccp.wFxRate, 1) * sacl.wFxRate
                                  END
                              )
        FROM cteRelatedRollTran AS r WITH (NOLOCK)
        INNER JOIN #sAllCurrList AS sacl
            ON sacl.wCurrCode = r.wCurrCode
        LEFT JOIN cteRollTranDtl AS crtd
            ON crtd.wTranNo = r.wTranNo
        LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod AS ccp
            ON r.wCurrCode = ccp.wToCurrCode
               AND r.wChipCode = ccp.wChipCode
               AND ccp.wCageCodeIn = r.wCageCodeIn;

        -- 要加埋轉更前的上下數
        ;

		;WITH 
		 ctePitTranCapitalAmt AS 
         (
			 SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
			 FROM  dbo.PitTranCapital  ptc 
			 WHERE ptc.RecType='Capital'
			 AND ptc.RecStatus ='A'
			 GROUP BY ptc.PitTranRID
         ),
	    ctePitTranLevelAmt AS 
	    (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='Leave'
			AND ptc.RecStatus = 'A'
			GROUP BY ptc.PitTranRID
        ),
		ctePitTranWinLoss AS (
		SELECT ptc.PitTranRID,
			   ISNULL(SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0)), 0) - ISNULL(SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0)), 0) AS WinLoss
		FROM dbo.PitTran              AS pt
		INNER JOIN dbo.PitTranCapital AS ptc
			ON ptc.PitTranRID = pt.RowID
		WHERE ptc.RecStatus = 'A' AND pt.AgentCodeIn = @pAgentCodeIn
		AND pt.RecStatus <>'D'
		GROUP BY ptc.PitTranRID
	 ),
		ctePitTranSummary AS
		(
			SELECT pt.RowID, wl.WinLoss AS WinLoss, ptr.Rolling
			FROM dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN ctePitTranWinLoss AS wl ON wl.PitTranRID = pt.RowID
			--LEFT JOIN  ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
			--LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
			WHERE pt.AgentCodeIn = @pAgentCodeIn
			AND pt.RecStatus <>'D'
		), cteAllCustWinLossTran AS
        (
            SELECT pt.RowID,
                   pt.RollTranNo AS wRollTranNo,
                   '' AS wRelateCustWLTranRID,
                   ptsy.WinLoss AS wWinLoss,
                   pt.CurrCode AS wCurrCode
            FROM dbo.PitTran AS pt WITH (NOLOCK)
			left JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
			WHERE pt.RecStatus <>'D'
         /*   UNION ALL
            SELECT vcwlt.RowID,
                   vcwlt.wRollTranNo,
                   vcwlt.wRelateCustWLTranRID,
                   vcwlt.wWinLoss,
                   vcwlt.wCurrCode
            FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK) */
        ),
             cteAllRelatedTran AS
        (
            SELECT cwt.*,
                   sacl.wFxRate
            FROM cteAllCustWinLossTran AS cwt WITH (NOLOCK)
            INNER JOIN #sAllCurrList AS sacl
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
            FROM RollsMary.dbo.eCustWinLossRemark AS ecwlr
            INNER JOIN cteAllRelatedTran AS rt
                ON rt.RowID = ecwlr.wCustWinLossTranRID
            WHERE ecwlr.wRemarkType = 'CAPITAL'
                  AND ecwlr.wIsAddCapital = 'Y'
                  --AND ISNULL(ecwlr.wDate, '') = ''
                  AND ecwlr.wInputType = ''
                  AND
                  (
                      rt.RowID = @sLastWinLossTranRid
                      OR rt.wRelateCustWLTranRID = @sLastWinLossTranRid
                  ) -- 只計本場獨立本金
        )
        SELECT @sWinLoss = wl.wWinLoss,
               @sCapital = ISNULL(c.wCapital * 10000.0, 0)
        FROM cteWinLoss AS wl,
             cteCapital AS c;

        WITH cteData AS
        (
            SELECT eg.RowID,
                   eg.wAmount,
                   eg.wUpdDt,
                   sacl.wFxRate
            FROM CRM.dbo.eGift AS eg
            LEFT JOIN #sAllCurrList AS sacl
                ON sacl.wCurrCode = eg.wCurrCode
            WHERE eg.wCrtDt
                  BETWEEN @sTripStartDateTime AND @sTripEndDateTime
                  AND eg.wReqAgentCodeIn = @sAgentCodeIn
        ),
             cteGiftAmount AS
        (
            SELECT ISNULL(SUM(d.wAmount * d.wFxRate), 0) AS wGiftAmount
            FROM cteData AS d
        )
        SELECT @sGiftAmount = a.wGiftAmount
        FROM cteGiftAmount AS a;

        SELECT @sHotelLst = STUFF(
               (
                   SELECT DISTINCT
                          N'、' + h.wName
                   FROM CRM.dbo.eBookingRoom AS br
                   INNER JOIN CRM.dbo.eBooking AS eb
                       ON eb.RowID = br.wBookingRid
                          AND br.wStatus = 'A'
                   INNER JOIN CRM.dbo.eHotelCheckIn AS hci
                       ON hci.wRoomBookingRid = br.RowID
                          AND hci.wStatus = 'A'
                   INNER JOIN CRM.dbo.mHotel AS h
                       ON h.RowID = hci.wHotelRid
                   LEFT JOIN CRM.dbo.ePassengerDetails AS pd
                       ON pd.wRoomBookingRid = br.RowID
                          AND pd.wStatus = 'A'
                   LEFT JOIN CRM.dbo.mPerson AS p
                       ON p.RowID = pd.wPersonRid
                   LEFT JOIN
                   (SELECT 1 AS wMap UNION SELECT 2 AS wMap) AS map
                       ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
                   WHERE br.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
                         AND br.wEndtDate != '0001-01-01'
                         AND eb.wReqAgentCodeIn = @pAgentCodeIn
                         AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END)
                         BETWEEN @sTripStartDateTime AND @sTripEndDateTime
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    );
    END;

    -------------------------------------------------------------------------------------------------------------------------------------------

    WITH cteCurrCodeLst AS
    (
        SELECT fgcla.wCurrCode,
               fgcla.wCName,
               fgcla.wEName,
               fgcla.wFxRate,
               fgcla.wFxRateDivide,
               fgcla.wFxRate_Mth,
               fgcla.wFxRateDivide_Mth,
               fgcla.wToCurrCode,
               fgcla.wCurrCodeAvailable
        FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
    ),
         cteEasyBetSessionID AS
    (
        SELECT ett.wSessionID
        FROM RollsMary.dbo.eTelebetTran AS ett
        WHERE ett.wAgentCodeIn = @pAgentCodeIn
    ),
         cteAllRollTran AS
    (
        SELECT vrt.RowID,
               vrt.wAgentCodeIn,
               vrt.wTranNo,
               vrt.wRollingKey,
               vrt.wCurrCode,
               vrt.wStatus
        FROM RollsMary.arch.vwRollTran AS vrt WITH (NOLOCK)
        LEFT JOIN cteEasyBetSessionID AS cebs
            ON cebs.wSessionID = vrt.wTelbSessionID
        WHERE vrt.wAgentCodeIn = @pAgentCodeIn
              AND cebs.wSessionID IS NULL
        UNION ALL
        SELECT rt.RowID,
               rt.wAgentCodeIn,
               rt.wTranNo,
               rt.wRollingKey,
               rt.wCurrCode,
               rt.wStatus
        FROM RollsMary.dbo.eRollTran AS rt WITH (NOLOCK)
        LEFT JOIN cteEasyBetSessionID AS cebs
            ON cebs.wSessionID = rt.wTelbSessionID
        WHERE rt.wAgentCodeIn = @pAgentCodeIn
              AND cebs.wSessionID IS NULL
    ),
         cteCapital AS
    (
        SELECT ert.wAgentCodeIn,
               ISNULL(SUM(ert.wRollingKey * cteCurrCodeLst.wFxRate), 0) AS wCapital,
               COUNT(1) AS wTotalRollCnt
        FROM cteAllRollTran AS ert
        INNER JOIN cteCurrCodeLst
            ON cteCurrCodeLst.wCurrCode = ert.wCurrCode
        WHERE ert.wAgentCodeIn = @pAgentCodeIn
              AND ert.wStatus = 'C'
        GROUP BY ert.wAgentCodeIn
    ),
         cteAgentInOutPeriod AS
    (
        SELECT maiop.wAgentCodeIn,
               ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
               ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
               ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
               ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
        FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
        WHERE maiop.wAgentCodeIn = @pAgentCodeIn
              AND maiop.wType = 'A'
        GROUP BY maiop.wAgentCodeIn
    )
    SELECT @sActivePeriodInDays = CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END,
           @sAvgCheckinStayInDays = CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END,
           @sAvgCheckinAmountHKD = CASE WHEN iop.wInCount <> 0 THEN cl.wCapital / cl.wTotalRollCnt ELSE 0 END,
           @sCheckinCnt = ISNULL(iop.wInCount, 0)
    FROM RollsMary.dbo.mAgent AS ma
    LEFT JOIN cteCapital AS cl
        ON cl.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAgentInOutPeriod AS iop
        ON iop.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    INSERT INTO #sPeriodInOutLabel
    EXEC apiGet.SUNCRM_GetAgentCheckIn_tags @pAgentCodeIn = @pAgentCodeIn;

    SELECT @sLabel = spiol.wTitle,
           @sLabelTextColor = spiol.wTextColor,
           @sLabelBGColor = spiol.wBGColor
    FROM #sPeriodInOutLabel AS spiol;

    -------------------------------------------------------------------------------------------------------------------------------------------

    -- 累計入場次數
    SELECT @sRollCount = COUNT(DISTINCT ert.wTranNo)
           --@sThisMthRolling = SUM(ert.wRolling * ert.wFxRate)
    FROM RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
    WHERE ert.wAgentCodeIn = @pAgentCodeIn;
          --AND ert.wPeriodCodeIn LIKE '%' + @sYearMth + '%'; 因為要計累計入場次數，所以拎走

    -- 戶口距上次入場天數
    WITH cteAllRollTran AS
    (
        SELECT ert.wTranNo
        FROM RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
        WHERE ert.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vrt.wTranNo
        FROM RollsMary.arch.vwRollTran AS vrt WITH (NOLOCK)
        WHERE vrt.wAgentCodeIn = @pAgentCodeIn
    ),
         cteAllCustWinLossTran AS
    (
        SELECT pt.RowID,
               pt.CheckInDT AS wRealStartTime,
               pt.RollTranNo AS wRollTranNo,
               '' AS wRelateCustWLTranRID
        FROM dbo.PitTran AS pt WITH (NOLOCK)
        INNER JOIN cteAllRollTran AS r
            ON r.wTranNo = pt.RollTranNo
		WHERE pt.RecStatus <>'D'
        UNION ALL
        SELECT vcwlt.RowID,
               vcwlt.wRealStartTime,
               vcwlt.wRollTranNo,
               vcwlt.wRelateCustWLTranRID
        FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
        INNER JOIN cteAllRollTran AS r
            ON r.wTranNo = vcwlt.wRollTranNo
    )
    SELECT TOP 1
           @sDaysAfterLastCheckIn = DATEDIFF(DAY, ecwlt.wRealStartTime, @sNow),
           @sDaysAfterLastCheckInComp = mc.wCName,
           @sDaysAfterLastCheckInDate = ecwlt.wRealStartTime
    FROM RollsMary.dbo.eRollTran AS rt WITH (NOLOCK)
    INNER JOIN cteAllCustWinLossTran AS ecwlt WITH (NOLOCK)
        ON ecwlt.wRollTranNo = rt.wTranNo
    INNER JOIN RollsMary.dbo.mCompany AS mc
        ON rt.wCompNo = mc.wCompNo
    WHERE rt.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ecwlt.wRealStartTime DESC;

    -- 歷史最高本金
    WITH cteRolltranDtl AS
    (
        SELECT ertd.wRolling,
               ertd.wFxRateChip,
               ertd.wCurrCode,
               ertd.wSetType,
               ertd.wTranNo
        FROM RollsMary.dbo.eRollTranDtl AS ertd
        WHERE ertd.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vrtd.wRolling,
               vrtd.wFxRateChip,
               vrtd.wCurrCode,
               vrtd.wSetType,
               vrtd.wTranNo
        FROM RollsMary.arch.vwRollTranDtl AS vrtd
        WHERE vrtd.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT TOP 1
           @sMaxRollingKey = SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip)
    FROM cteRolltranDtl AS sartbaci
    LEFT JOIN #sAllCurrList AS sacl
        ON sacl.wCurrCode = sartbaci.wCurrCode
    WHERE sartbaci.wSetType = 'KEY'
    GROUP BY sartbaci.wTranNo
    ORDER BY SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip) DESC;

    -- 總轉碼, 上下數
    --WITH cteRollingData AS
    --(
    --    SELECT ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
    --           ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wWinLoss * tcr.wFxRate), 0) AS wWinLossHKD
    --    FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
    --    INNER JOIN #sAllCurrList AS tcr
    --        ON tcr.wCurrCode = otds.wSettleCurrCode
    --    WHERE otds.wStatusOperate NOT IN ( '4', '9' )
    --          AND otds.wAgentCodeIn = @pAgentCodeIn
    --    GROUP BY otds.wAgentCodeIn
    --    UNION ALL
    --    SELECT ISNULL(SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
    --           ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
    --    FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
    --    WHERE mabrd.wAgentCodeIn = @pAgentCodeIn
    --    GROUP BY mabrd.wAgentCodeIn
    --)
	;WITH cteOperateData AS(
		SELECT
			SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wRollingHKD,  --Update20180125 加上匯率
			SUM(ISNULL(curr.wFxRate,(rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)) AS wWinLossHKD --Update20180125 加上匯率
		FROM
			RollsMary.opt.eOPTranDtlSection rd 
		INNER JOIN RollsMary.dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = rd.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= (msp.wYear + msp.wMonth) AND (((msp.wYear + msp.wMonth) <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		LEFT JOIN #tmpCurrRate curr ON rd.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth)       --Update20180125 加上匯率
		WHERE rd.wStatusPlace = '2'
			AND rd.wStatusOperate = '11'
			AND mal.wLvlAgentCodeIn = @sAgentCodeIn
			AND (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @pAgentCodeIn))
	),cteAllRollingAndWinLoss AS(
		SELECT
			SUM(ISNULL(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1) + mabrm.wForeignTranHKD, 0)) AS wRollingHKD,  --20180125 Rolling 加上RollingInstant部分 (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1)
			SUM(ISNULL(mabrm.wWinLossAPlayHKD + mabrm.wWinLossBPlayHKD + mabrm.wWinLossForeignHKD, 0)) AS wWinLossHKD --Update20180125  上下數加上海外
		FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm 
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = mabrm.wAgentCodeIn AND 
										  (mal.wEffectYearMth <= mabrm.wYearMth AND ((mabrm.wYearMth <= mal.wExpireYearMth) OR mal.wExpireYearMth = ''))
		WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
			 (@sAgentType = 'AGENT' OR (@sAgentType = 'GAMBLERS' AND mal.wAgentCodeIn = @pAgentCodeIn))
		UNION
		SELECT
			od.wRollingHKD,
			od.wWinLossHKD
		FROM cteOperateData od
	),cteRollingAndWinLoss AS(
		SELECT ISNULL(SUM(araw.wRollingHKD),0) AS wRollingHKD, ISNULL(SUM(araw.wWinLossHKD),0) AS wWinLossHKD
		FROM cteAllRollingAndWinLoss araw
	)
    SELECT @sTotalRolling = SUM(rd.wRollingHKD),
           @sTotalWinLoss = SUM(rd.wWinLossHKD)
    FROM cteRollingAndWinLoss AS rd;

    -- Return
	INSERT INTO #sRtn
    SELECT @sRollCount AS wRollCount,
           @sTotalWinLoss AS wTotalWinLoss,
           @sTotalRolling AS wTotalRolling,
           ISNULL(@sMaxRollingKey, 0) AS wMaxRollingKey,
           @sDaysAfterLastCheckIn AS wDaysAfterLastCheckIn,
           @sDaysAfterLastCheckInDate AS wDaysAfterLastCheckInDate,
           CAST(IIF(@sTotalRolling <> 0, @sTotalWinLoss / @sTotalRolling, 0) * -1 * 100 AS NUMERIC(18, 4)) AS wTotalWinLossRolling,
           @sActivePeriodInDays AS wActivePeriodInDays,
           @sAvgCheckinStayInDays AS wAvgCheckinStayInDays,
           @sAvgCheckinAmountHKD AS wAvgCheckinAmountHKD,
           @sCheckinCnt AS wCheckinCnt,
           @sLabel AS wLabel,
           @sLabelTextColor AS wLabelTextColor,
           @sLabelBGColor AS wLabelBGColor,
           @sTripStartDateTime AS wTripStartDateTime,
           @sTripEndDateTime AS wTripEndDateTime,
           IIF(ISNULL(@sTripPlayType, '') = '', 'WALKIN', @sTripPlayType) AS wTripPlayType,
           ISNULL(@sCompCName, '') AS wCompCName,
           ISNULL(@sIsCageFirst, 'N') AS wIsCageFirst,
           ISNULL(@sRolling,0) AS wTripRolling,
           ISNULL(@sWinLoss,0) AS wTripWinLoss,
           ISNULL(@sCapital,0) AS wTripCapital,
           CAST(IIF(ISNULL(@sRolling,0) <> 0, (ISNULL(@sWinLoss,0) / ISNULL(@sRolling,0)) * 100 * -1, 0) AS NUMERIC(18, 4)) AS wTripWinLossRollingRatio,
           ISNULL(@sGiftAmount,0) AS wGiftAmount,
		   ISNULL(@sHotelLst, '') AS wHotelLst;

	SELECT * FROM #sRtn AS sr;


    IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;

    IF OBJECT_ID('tempdb..#sPeriodInOutLabel') IS NOT NULL
        DROP TABLE #sPeriodInOutLabel;

    IF OBJECT_ID('tempdb..#sTmpCustWinLossTran') IS NOT NULL
        DROP TABLE #sTmpCustWinLossTran;

    IF OBJECT_ID('tempdb..#tmpAgentCustWinLoss') IS NOT NULL
        DROP TABLE #tmpAgentCustWinLoss;

    IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
        DROP TABLE #sCustWinLossTran;

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	
	IF OBJECT_ID('tempdb..#sAllYearMonth') IS NOT NULL
		DROP TABLE #sAllYearMonth

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END;
GO
