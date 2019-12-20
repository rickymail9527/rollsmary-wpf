SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentDataAnalysis_V2_Contact] (
    /*
	   EXEC [spq].[GetMD_AgentDataAnalysis_V2_Contact] 10000000010060, 201510, '', 'LEADER', 0
    */
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
BEGIN
    SET NOCOUNT ON;

    ----返回的table
    --DECLARE  @sRtnTable AS TABLE (
    --  		wTabType VARCHAR(30),
    --  		wGroupType VARCHAR(30),
    --  		wGroupCode VARCHAR(50),
    --  		wGroupName NVARCHAR(20),
    --  		wSeqNo   INT,--用于排序 
    --  		wGroupAgentCnt INT,
    --  		wGroupOtherCnt INT,
    --  		wGroupAmtHKD NUMERIC(18,4),
    --  		wGroupOtherAmtHKD NUMERIC(18,4),
    --  		wGroupAgentList VARCHAR(MAX),
    --	wGroupOtherAgentList VARCHAR(MAX)
    --)
    --SELECT *  FROM @sRtnTable;
    --RETURN;
    --DECLARE @sUseArch VARCHAR(1);

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)	= 'Y',
	   @sTeamList			  VARCHAR(1000),
	   @sCnt				  INT,
	   @sDefaultMainCompNo	  INT		= 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	= '9500000001';

    SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = wCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1),
			@sUseArcheMDContactNotes VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@sCurMonthEndDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

    --返回的table
    CREATE TABLE #sRtnTable (
	   wTabType		    VARCHAR(30),
	   wGroupType		    VARCHAR(30),
	   wGroupCode		    VARCHAR(50),
	   wGroupName		    NVARCHAR(20),
	   wSeqNo			    INT, --用于排序 
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupAmtHKD	    NUMERIC(18, 4),
	   wGroupOtherAmtHKD    NUMERIC(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX)
    );

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   [wTeamRID]		 BIGINT,
	   [wGroupID]		 NVARCHAR(100),
	   [wUsrRiD]		 BIGINT,
	   [wRole]		 VARCHAR(30),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wIsFollow]		 VARCHAR(1)
    );

    -- 跟進戶口
    ;
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );
    --當前港幣的匯率
    ;
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --跟進戶口的下線
    ;
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    -- 跟進戶口(轉碼數)
    ;
    CREATE TABLE #sTmpAgentListAmt (
	   wAgentCodeIn		  VARCHAR(14),
	   wRollingHKD			  NUMERIC(18, 4), --轉碼數，包括下線
	   wCreditAmt			  NUMERIC(18, 4), --批額戶口
	   wCreditCapitalAmt	  NUMERIC(18, 4), --U可簽額
	   wCreditAmtYellow		  NUMERIC(18, 4), --營運
	   wCreditAmtForeign	  NUMERIC(18, 4), --海外
	   wRollingRatio		  NUMERIC(18, 4), --轉碼倍數
	   wLineGroup			  NVARCHAR(10),   --線組
	   wIsOverdue			  VARCHAR(1),	   --是否過期
	   wDayPassed			  INT,		   --過期天數
	   wIsPlaceIn			  VARCHAR(1),	   --Y表示已入場，N表示未入場
	   wIsCredit			  VARCHAR(1),	   --Y表示批額戶口，N表示不是批額戶口
	   wIsContact			  VARCHAR(1),	   --Y表示已經接觸,N表示沒接觸過
	   wCapitalAmt			  NUMERIC(18, 4),
	   wLastYearMthRollingHKD  NUMERIC(18, 4), --上個月轉碼數
	   wLast2YearMthRollingHKD NUMERIC(18, 4), --上兩個轉碼數
	   wLast3YearMthRollingHKD NUMERIC(18, 4), --上三個轉碼數
	   wContactCnt			  INT,
	   wValidCnt			  INT
    );

    INSERT INTO #sSettlePeriod (	wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
    SELECT
	   sp.wYear,
	   sp.wMonth,
	   sp.wStartDate,
	   sp.wEndDate,
	   sp.wStartDateTime,
	   sp.wEndDateTime
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND sp.wYear + sp.wMonth <= @sCurYearMth;

    --SELECT * FROM #sSettlePeriod AS ssp ORDER BY ssp.wYear + ssp.wMonth;
    --------------------------------------------------------------------------------------------------------------------------------------------
    --之前三個月
    ;
    CREATE TABLE #sTmpLastThreeYearMth (
	   RowNum		   INT,
	   wYearMth	   VARCHAR(6),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2,
	   wEndDateTime   DATETIME2
    );

    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --最近前三個月(包括當月)
    ;
    SET @sCnt = 0;
    WHILE @sCnt < 4
    BEGIN
	   INSERT INTO #sTmpLastThreeYearMth (	 RowNum,
									 wYearMth,
									 wStartDate,
									 wEndDate,
									 wStartDateTime,
									 wEndDateTime
								  )
	   SELECT
		  @sCnt,
		  wCurYearMth,
		  wCurMonthStartDate,
		  wCurMonthEndDate,
		  wCurMonthStartDateTime,
		  wCurMonthEndDateTime
	   FROM [dbo].[fnGetMD_MthPeriod](FORMAT(DATEADD(MONTH, -@sCnt, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM'));
	   SET @sCnt = @sCnt + 1;
    END;
    --------------------------------------------------------------------------------------------------------------------------------------------


    INSERT INTO #sTmpAgentFollow (	  wTeamRID,
							  wGroupID,
							  wUsrRiD,
							  wRole,
							  wLvlAgentCodeIn,
							  wAgentCodeIn,
							  wIsFollow
						   )
    SELECT
	   wTeamRID,
	   wGroupID,
	   wUsrRiD,
	   wRole,
	   wLvlAgentCodeIn,
	   wAgentCodeIn,
	   wIsFollow
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, @sTeamList);

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentFollowLst FROM #sTmpGrpLevelList AS stgll;

    INSERT INTO #sTmpAgentListAmt (   wAgentCodeIn,
							   wRollingHKD,
							   wCreditAmt,
							   wCreditCapitalAmt,
							   wCreditAmtYellow,
							   wCreditAmtForeign,
							   wRollingRatio,
							   wLineGroup,
							   wIsOverdue,
							   wDayPassed,
							   wIsPlaceIn,
							   wIsCredit,
							   wIsContact,
							   wCapitalAmt,
							   wContactCnt,
							   wValidCnt
						    )
    SELECT
	   sa.wAgentCodeIn,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   '',
	   '',
	   0,
	   '',
	   '',
	   '',
	   0,
	   0,
	   0
    FROM #sTmpAgentList sa
    GROUP BY sa.wAgentCodeIn;

    WITH cteContactTran AS
    (
	   SELECT
		  ectp.wAgentCodeIn,
		  COUNT(IIF(ect.wCategoryCd LIKE '%04%' OR ect.wCategoryCd LIKE '%05%', 1, NULL)) AS wDinnerCnt,
		  COUNT(IIF(ect.wCategoryCd LIKE '%01%' OR ect.wCategoryCd LIKE '%03%' OR ect.wCategoryCd LIKE '%06%' OR ect.wCategoryCd LIKE '%07%' OR ect.wCategoryCd LIKE '%08%', 1, NULL)) AS wDatingCnt,
		  COUNT(IIF(ect.wCategoryCd LIKE '%02%' OR ect.wCategoryCd LIKE '%09%' OR ect.wCategoryCd LIKE '%10%' OR ect.wCategoryCd LIKE '%11%' OR ect.wCategoryCd LIKE '%12%', 1, NULL)) AS wEntertainCnt
	   FROM CRM.dbo.eContactTran AS ect
	   INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
	   INNER JOIN #sTmpAgentList AS stal ON stal.wAgentCodeIn = ectp.wAgentCodeIn
	   WHERE ect.wStatus = 'A'
		    AND ect.wDateFrom
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDateTime
		    AND ect.wContactStatus = 'FINISHED'
	   GROUP BY ectp.wAgentCodeIn
    )
    SELECT DISTINCT ct.* INTO #sAllContactTran FROM cteContactTran AS ct 	   
    INNER JOIN #sTmpAgentList AS stal ON stal.wAgentCodeIn = ct.wAgentCodeIn;

    --接觸和借貸才需要判斷是否過期(wIsOverdue,wIsOverdue = ''表示沒借貸, 'Y'表示過期', 'N'表示沒過期) 和 和過期天數(wDayPassed)這個兩個字段 
    WITH ctemAgentIOU AS
    (
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sCurMonthEndDate
				   AND iou.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, iou.wCurDateTime, @sCurMonthEndDate) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN dbo.eIOUTran iou WITH (NOLOCK) ON tala.wAgentCodeIn = iou.wAgentCodeIn
										   AND iou.wTranType IN ('SO', 'IO', 'CIO','PO')
										   AND (	 iou.wLastSettleDate > @sCurMonthEndDate
												 OR iou.wStatus = 'O'
											  )
										   AND ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, aiou.wCreditDay - 1, ISNULL(aiou.wCheckOutDateTime, aiou.wCurDateTime)) < @sCurMonthEndDate
				   AND aiou.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, aiou.wCurDateTime, @sCurMonthEndDate) - ISNULL(aiou.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN arch.vwIOUTran aiou WITH (NOLOCK) ON @sUseArcheIOUTran = 'Y'
											 AND tala.wAgentCodeIn = aiou.wAgentCodeIn
											 AND aiou.wTranType IN ('SO', 'IO', 'CIO','PO')
											 AND (   aiou.wLastSettleDate > @sCurMonthEndDate
												    OR aiou.wStatus = 'O'
												)
											 AND ISNULL(aiou.wCheckOutDateTime, aiou.wCurDateTime) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, iousp.wCreditDay - 1, ISNULL(iousp.wCheckOutDateTime, iousp.wCurDateTime)) < @sCurMonthEndDate
				   AND iousp.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, ISNULL(iousp.wCheckOutDateTime, iousp.wCurDateTime), @sCurMonthEndDate) - ISNULL(iousp.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN dbo.eSpecialIOUTran iousp WITH (NOLOCK) ON tala.wAgentCodeIn = iousp.wAgentCodeIn
												  AND iousp.wTranType IN ('SO', 'IO', 'CIO')
												  AND (	iousp.wLastSettleDate > @sCurMonthEndDate
														OR iousp.wStatus = 'O'
													 )
												  AND ISNULL(iousp.wCheckOutDateTime, @sCurMonthEndDate) < @sCurMonthEndDate
	   UNION ALL
	   SELECT
		  tala.wAgentCodeIn,
		  (CASE
			   WHEN DATEADD(DAY, aiousp.wCreditDay - 1, ISNULL(aiousp.wCheckOutDateTime, aiousp.wCurDateTime)) < @sCurMonthEndDate
				   AND aiousp.wCheckOutDateTime IS NOT NULL THEN 'Y'
			   ELSE 'N'
		   END
		  ) AS wIsOverdue,
		  (DATEDIFF(DAY, ISNULL(aiousp.wCheckOutDateTime, aiousp.wCurDateTime), @sCurMonthEndDate) - ISNULL(aiousp.wCreditDay, 0) + 1) AS wDayPassed
	   FROM #sTmpAgentListAmt tala
	   INNER JOIN arch.vwSpecialIOUTran aiousp WITH (NOLOCK) ON tala.wAgentCodeIn = aiousp.wAgentCodeIn
													AND aiousp.wTranType IN ('SO', 'IO', 'CIO')
													AND (   aiousp.wLastSettleDate > @sCurMonthEndDate
														   OR aiousp.wStatus = 'O'
													    )
													AND ISNULL(aiousp.wCheckOutDateTime, @sCurMonthEndDate) < @sCurMonthEndDate
    ),
	    cteAgentIOUGroup AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY iou.wAgentCodeIn ORDER BY iou.wDayPassed DESC) RN,
		  iou.wAgentCodeIn,
		  iou.wIsOverdue,
		  iou.wDayPassed
	   FROM ctemAgentIOU iou
    )
    UPDATE tala
    SET
	   tala.wIsOverdue = ISNULL(ai.wIsOverdue, ''),
	   tala.wDayPassed = ISNULL(ai.wDayPassed, 0)
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteAgentIOUGroup ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
							  AND RN = 1;

    --判斷Agent是否入場
    WITH cteHaveRollTranAgent AS
    (
	   SELECT tgll.wLvlAgentCodeIn
	   FROM dbo.eRollTran rt WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tgll.wLvlAgentCodeIn
	   UNION ALL
	   SELECT tgll.wLvlAgentCodeIn
	   FROM arch.vwRollTran rt WITH (NOLOCK)
	   INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
	   WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   GROUP BY tgll.wLvlAgentCodeIn
    )
    UPDATE tala
    SET tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL, 'N', 'Y')
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn;

    BEGIN
	   --判斷Agent是否接觸過
	   --SELECT @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
		SET @sTable = 'eMDContactNotes';
		SET @sDateTime = @sCurMonthStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheMDContactNotes OUTPUT;

		SET @sTable = 'eIOUTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;
	   WITH cteAllRollTran AS
	   (
		  SELECT
			 tgll.wAgentCodeIn,
			 rt.wTranNo
		  FROM dbo.eRollTran rt WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
		  WHERE SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  UNION ALL
		  SELECT
			 tgll.wAgentCodeIn,
			 rt.wTranNo
		  FROM arch.vwRollTran rt WITH (NOLOCK)
		  INNER JOIN #sTmpAgentList tgll ON tgll.wAgentCodeIn = rt.wAgentCodeIn
		  WHERE @sUseArcheIOUTran = 'Y'
			   AND SUBSTRING(rt.wPeriodCodeIn, 4, 6) = @sCurYearMth
	   ),
		   cteMDContactCurrentMonth AS
	   (
		  SELECT emcn.wRollTranNo, emcn.wIsValid FROM dbo.eMDContactNotes AS emcn WHERE ISNULL(emcn.wFollowBy, 0) <> 0
		  UNION ALL
		  SELECT
			 vmcn.wRollTranNo,
			 vmcn.wIsValid
		  FROM arch.vwMDContactNotes AS vmcn
		  WHERE @sUseArcheMDContactNotes = 'Y'
			   AND ISNULL(vmcn.wFollowBy, 0) <> 0
	   ),
		   cteData AS
	   (
		  SELECT
			 rt.wAgentCodeIn,
			 COUNT(1) AS wContactCnt,
			 COUNT(IIF(mc.wIsValid = 'Y', 1, NULL)) AS wValidCnt
		  FROM cteAllRollTran AS rt
		  INNER JOIN cteMDContactCurrentMonth AS mc ON mc.wRollTranNo = rt.wTranNo
		  GROUP BY rt.wAgentCodeIn
	   )
	   UPDATE stala
	   SET
		  stala.wContactCnt = d.wContactCnt,
		  stala.wValidCnt = d.wValidCnt
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN cteData AS d ON d.wAgentCodeIn = stala.wAgentCodeIn;
    END;

    --判斷Agent是否接觸過

    --SELECT  @sUseArch = dbo.fnGetUseArch(@sCurMonthStartDateTime);
    --WITH    cteAgentContactCurrentMonth
    --          AS ( SELECT   ac.wAgentCodeIn
    --               FROM     dbo.eAgentContact ac
    --                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
    --               WHERE    ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
    --                                            AND     @sCurMonthEndDateTime
    --                        AND ac.wStatus = 'A'
    --               GROUP BY ac.wAgentCodeIn
    --               UNION ALL
    --               SELECT   ac.wAgentCodeIn
    --               FROM     arch.vwAgentContact ac
    --                        INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
    --               WHERE    @sUseArch = 'Y'
    --                        AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
    --                                                AND   @sCurMonthEndDateTime
    --                        AND ac.wStatus = 'A'
    --               GROUP BY ac.wAgentCodeIn
    --             )
    --    UPDATE  tala
    --    SET     tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL, 'N', 'Y')
    --    FROM    #sTmpAgentListAmt tala
    --            LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn;

    WITH cteData AS
    (
	   SELECT
		  ssp.wYear,
		  ssp.wMonth,
		  tl.wAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sUniAgentFollowLst AS tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON SUBSTRING(otds.wPeriodCodeIn, 4, 6) = (ssp.wYear + ssp.wMonth)
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
	   GROUP BY tl.wAgentCodeIn,
			  ssp.wYear,
			  ssp.wMonth
	   UNION ALL
	   SELECT
		  ssp.wYear,
		  ssp.wMonth,
		  tl.wAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sUniAgentFollowLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON mabrd.wYearMth = (ssp.wYear + ssp.wMonth)
	   --mabrd.wYearMth >= @sLast12YearMth
	   --                         AND mabrd.wYearMth <= @sCurYearMth
	   GROUP BY tl.wAgentCodeIn,
			  ssp.wYear,
			  ssp.wMonth
    ),
	    cteRollingSum AS
    (
	   SELECT
		  ad.wAgentCodeIn,
		  ad.wYear,
		  ad.wMonth,
		  ISNULL(SUM(ad.wRollingHKD), 0) AS wRollingHKD
	   FROM cteData AS ad
	   GROUP BY ad.wAgentCodeIn,
			  ad.wYear,
			  ad.wMonth
    ),
	    cteAgentData AS
    (
	   SELECT DISTINCT
		  stgll.wLvlAgentCodeIn,
		  stgll.wAgentCodeIn,
		  cd.wYear,
		  cd.wMonth,
		  ISNULL(cd.wRollingHKD, 0) AS wRollingHKD
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   LEFT JOIN cteRollingSum AS cd ON cd.wAgentCodeIn = stgll.wAgentCodeIn
    ),
	    cteLvlAgentRollingSum AS
    (
	   SELECT
		  ad.wLvlAgentCodeIn AS wAgentCodeIn,
		  ad.wYear,
		  ad.wMonth,
		  ISNULL(SUM(ad.wRollingHKD), 0) AS wRollingHKD
	   FROM cteAgentData AS ad
	   GROUP BY ad.wLvlAgentCodeIn,
			  ad.wYear,
			  ad.wMonth
    ),
	    cteRollingYearMthRank AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY rs.wAgentCodeIn ORDER BY rs.wRollingHKD DESC, rs.wYear + rs.wMonth) AS wRank,
		  rs.wAgentCodeIn,
		  rs.wYear,
		  rs.wMonth,
		  rs.wRollingHKD
	   FROM cteLvlAgentRollingSum AS rs
    ),
	    cteCurrMaxYearMthRoll AS
    (
	   SELECT
		  rr.wAgentCodeIn,
		  rr.wYear,
		  rr.wMonth
	   FROM cteRollingYearMthRank AS rr
	   WHERE rr.wRank = 1
		    AND rr.wYear + rr.wMonth = @sCurYearMth
    )
    SELECT * INTO #sAgentMaxRollYearMth FROM cteCurrMaxYearMthRoll;

    --WITH    cteLastThreeYearMth
    --              AS ( --最近三個月, CurMth-3,CurMth-2,CurMth-1
    --                   SELECT   MAX(IIF(RowNum = 3, tlty.wStartDate, '')) AS wLast3YearMthStartDate,
    --		  MAX(IIF(RowNum = 3, tlty.wEndDate, '')) AS wLast3YearMthEndDate,
    --		  MAX(IIF(RowNum = 2, tlty.wStartDate, '')) AS wLast2YearMthStartDate,
    --		  MAX(IIF(RowNum = 2, tlty.wEndDate, '')) AS wLast2YearMthEndDate,
    --		  MAX(IIF(RowNum = 1, tlty.wStartDate, '')) AS wLastYearMthStartDate,
    --		  MAX(IIF(RowNum = 1, tlty.wEndDate, '')) AS wLastYearMthEndDate,
    --		  MAX(IIF(RowNum = 3, tlty.wStartDateTime, '')) AS wLast3YearMthStartDateTime,
    --		  MAX(IIF(RowNum = 3, tlty.wEndDateTime, '')) AS wLast3YearMthEndDateTime,
    --		  MAX(IIF(RowNum = 2, tlty.wStartDateTime, '')) AS wLast2YearMthStartDateTime,
    --		  MAX(IIF(RowNum = 2, tlty.wEndDateTime, '')) AS wLast2YearMthEndDateTime,
    --		  MAX(IIF(RowNum = 1, tlty.wStartDateTime, '')) AS wLastYearMthStartDateTime,
    --		  MAX(IIF(RowNum = 1, tlty.wEndDateTime, '')) AS wLastYearMthEndDateTime
    --                   FROM     #sTmpLastThreeYearMth tlty
    --                   WHERE    tlty.RowNum BETWEEN 1 AND 3
    --                 ),
    --            cteData
    --              AS ( SELECT   tl.wLvlAgentCodeIn ,
    --                            ISNULL(SUM(IIF(otds.wDate BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate, otds.wMutiplyPercentage
    --                                       / 100 * otds.wRolling * tcr.wFxRate, 0)),
    --                                   0) AS wRollingHKD ,
    --                            ISNULL(SUM(IIF(otds.wDate BETWEEN cltym.wLastYearMthStartDate AND cltym.wLastYearMthEndDate, otds.wMutiplyPercentage
    --                                       / 100 * otds.wRolling * tcr.wFxRate, 0)),
    --                                   0) AS wLastYearMthRollingHKD ,
    --                            ISNULL(SUM(IIF(otds.wDate BETWEEN cltym.wLast2YearMthStartDate AND cltym.wLast2YearMthEndDate, otds.wMutiplyPercentage
    --                                       / 100 * otds.wRolling * tcr.wFxRate, 0)),
    --                                   0) AS wLast2YearMthRollingHKD ,
    --                            ISNULL(SUM(IIF(otds.wDate BETWEEN cltym.wLast3YearMthStartDate AND cltym.wLast3YearMthEndDate, otds.wMutiplyPercentage
    --                                       / 100 * otds.wRolling * tcr.wFxRate, 0)),
    --                                   0) AS wLast3YearMthRollingHKD
    --                   FROM     opt.eOPTranDtlSection otds WITH ( NOLOCK )
    --                            INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
    --                            INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
    --                            INNER JOIN cteLastThreeYearMth cltym ON 1 = 1
    --                   WHERE    otds.wStatusOperate NOT IN ( '4', '9' )
    --		  AND otds.wDate BETWEEN cltym.wLast3YearMthStartDate AND @sCurMonthEndDate
    --                            --AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) >= @sLast12YearMth
    --                            --AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) <= @sCurYearMth
    --                   GROUP BY tl.wLvlAgentCodeIn
    --                   UNION ALL
    --                   SELECT   tl.wLvlAgentCodeIn ,
    --                            ISNULL(SUM(IIF(mabrd.wDate BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate, mabrd.wRollingAPlayHKD
    --                                       + mabrd.wRollingBPlayHKD
    --                                       + mabrd.wForeignTranHKD, 0)), 0) AS wRollingHKD ,
    --                            ISNULL(SUM(IIF(mabrd.wDate BETWEEN cltym.wLastYearMthStartDate AND cltym.wLastYearMthEndDate, mabrd.wRollingAPlayHKD
    --                                       + mabrd.wRollingBPlayHKD
    --                                       + mabrd.wForeignTranHKD, 0)), 0) AS wLastYearMthRollingHKD ,
    --                            ISNULL(SUM(IIF(wDate BETWEEN cltym.wLast2YearMthStartDate AND cltym.wLast2YearMthEndDate, mabrd.wRollingAPlayHKD
    --                                       + mabrd.wRollingBPlayHKD
    --                                       + mabrd.wForeignTranHKD, 0)), 0) AS wLast2YearMthRollingHKD ,
    --                            ISNULL(SUM(IIF(mabrd.wDate BETWEEN cltym.wLast3YearMthStartDate AND cltym.wLast3YearMthEndDate, mabrd.wRollingAPlayHKD
    --                                       + mabrd.wRollingBPlayHKD
    --                                       + mabrd.wForeignTranHKD, 0)), 0) AS wLast3YearMthRollingHKD
    --                   FROM     dbo.mAgentBalRollingDay mabrd WITH ( NOLOCK )
    --                            INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
    --                            INNER JOIN cteLastThreeYearMth cltym ON 1 = 1
    --                   WHERE    mabrd.wDate BETWEEN cltym.wLast3YearMthStartDate AND @sCurMonthEndDate
    --   --mabrd.wYearMth >= @sLast12YearMth
    --   --                         AND mabrd.wYearMth <= @sCurYearMth
    --                   GROUP BY tl.wLvlAgentCodeIn
    --                 ),
    --            cteAgentData
    --              AS ( SELECT   cd.wLvlAgentCodeIn ,
    --                            ISNULL(SUM(cd.wRollingHKD), 0) AS wRollingHKD ,
    --                            ISNULL(SUM(cd.wLastYearMthRollingHKD), 0) AS wLastYearMthRollingHKD ,
    --                            ISNULL(SUM(cd.wLast2YearMthRollingHKD), 0) AS wLast2YearMthRollingHKD ,
    --                            ISNULL(SUM(cd.wLast3YearMthRollingHKD), 0) AS wLast3YearMthRollingHKD
    --                   FROM     cteData cd
    --                   GROUP BY cd.wLvlAgentCodeIn
    --                 )
    --UPDATE  tala
    --        SET     tala.wRollingHKD = ISNULL(ad.wRollingHKD, 0) ,
    --                tala.wLastYearMthRollingHKD = ISNULL(ad.wLastYearMthRollingHKD,
    --                                                     0) ,
    --                tala.wLast2YearMthRollingHKD = ISNULL(ad.wLast2YearMthRollingHKD,
    --                                                      0) ,
    --                tala.wLast3YearMthRollingHKD = ISNULL(ad.wLast3YearMthRollingHKD,
    --                                                      0)
    --        FROM    #sTmpAgentListAmt tala
    --                LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn;

    /****************/
    /* Return value */
    /****************/


    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT 'Contact', 'ContactAgentCnt', 'ContactAgentCnt_NoPlaceIn_NoContact', N'未入場,沒接觸', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Contact', 'ContactAgentCnt', 'ContactAgentCnt_YesContact', N'已接觸', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Contact', 'ContactAgentCnt', 'ContactAgentCnt_OverdueThirty_NoContact', N'過期30天,沒接觸', 0, 0, 0, 0, '', ''
    UNION ALL
    SELECT 'Contact', 'ContactAgentCnt', 'ContactAgentCnt_YesPlaceIn_NoContact', N'已入場,沒接觸', 0, 0, 0, 0, '', '';

    --接觸-->本月戶口接觸
    WITH cteData AS
    (
	   SELECT
		  CASE
			  WHEN (	 ISNULL(tala.wContactCnt, 0) > 0
					 OR ISNULL(sact.wDinnerCnt, 0) > 0
					 OR ISNULL(sact.wDatingCnt, 0) > 0
					 OR ISNULL(sact.wEntertainCnt, 0) > 0
				  ) --tala.wIsContact = 'Y'
		  THEN	 'ContactAgentCnt_YesContact'
			  --WHEN tala.wIsPlaceIn = 'Y' AND tala.wIsContact = 'N'
			  --THEN 'ContactAgentCnt_YesPlaceIn_NoContact'
			  WHEN tala.wDayPassed > 30
				  AND tala.wIsPlaceIn = 'Y' THEN 'ContactAgentCnt_YesPlaceIn_NoContact30'
			  WHEN tala.wDayPassed > 30
				  AND ISNULL(tala.wIsPlaceIn, '') <> 'Y' THEN 'ContactAgentCnt_NoPlaceIn_NoContact30'
			  WHEN tala.wDayPassed > 30 THEN 'ContactAgentCnt_OverdueThirty_NoContact'
			  WHEN tala.wIsPlaceIn = 'Y' THEN 'ContactAgentCnt_YesPlaceIn_NoContact'
			  ELSE 'ContactAgentCnt_NoPlaceIn_NoContact'
		  END AS wGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wGroupCode,
		  COUNT(cd.wAgentCodeIn) AS wGroupAgentCnt,
		  STUFF((SELECT ',' + ccd.wAgentCodeIn FROM cteData ccd WHERE ccd.wGroupCode = cd.wGroupCode FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
	   FROM cteData cd
	   GROUP BY cd.wGroupCode
    ),
	    cteFinalResult AS
    (
	   SELECT
		  rt.wGroupCode,
		  SUM(cr.wGroupAgentCnt) AS wGroupAgentCnt,
		  STUFF((	  SELECT ',' + ccd.wGroupAgentList
				  FROM cteResult ccd
				  WHERE (	  rt.wGroupCode = ccd.wGroupCode
						  OR (   rt.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact'
							    AND ccd.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact30'
							)
						  OR (   rt.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact'
							    AND ccd.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact30'
							)
						  OR (   rt.wGroupCode = 'ContactAgentCnt_OverdueThirty_NoContact'
							    AND (	  ccd.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact30'
									  OR ccd.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact30'
							 )
					    )
					   )
				  FOR XML PATH('')
			   ), 1, 1, ''
			  ) AS wGroupAgentList
	   FROM #sRtnTable rt
	   INNER JOIN cteResult cr ON (   rt.wGroupCode = cr.wGroupCode
							    OR (	 rt.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact'
									 AND cr.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact30'
								  )
							    OR (	 rt.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact'
									 AND cr.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact30'
								  )
							    OR (	 rt.wGroupCode = 'ContactAgentCnt_OverdueThirty_NoContact'
									 AND (   cr.wGroupCode = 'ContactAgentCnt_NoPlaceIn_NoContact30'
										    OR cr.wGroupCode = 'ContactAgentCnt_YesPlaceIn_NoContact30'
								   )
							 )
							)
	   GROUP BY rt.wGroupCode
    )
    /*SELECT * FROM cteResult*/
    UPDATE rt
    SET
	   rt.wGroupAgentCnt = ISNULL(cr.wGroupAgentCnt, 0),
	   rt.wGroupAgentList = ISNULL(cr.wGroupAgentList, '')
    --ISNULL(rt.wGroupAgentList,'') + (CASE WHEN ISNULL(rt.wGroupAgentList,'') <> '' AND ISNULL(cr.wGroupAgentList,'') <> '' THEN ',' ELSE '' END) + cr.wGroupAgentList
    FROM #sRtnTable rt
    INNER JOIN cteFinalResult cr ON rt.wGroupCode = cr.wGroupCode

    --接觸-->本月接觸類型
    ;
    WITH cteAgentContact AS
    (
	   --SELECT DISTINCT
	   --CONCAT('ContactTypeAgentCnt_', ac.wContactMethod) AS wContactMethod,
	   --lu.wTitle,
	   --tal.wAgentCodeIn
	   --FROM dbo.eAgentContact ac WITH (NOLOCK)
	   --INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
	   --LEFT JOIN dbo.mLookUp lu ON lu.wCode = ac.wContactMethod
	   --			 AND lu.wType = 'AG_CON_METH'
	   --WHERE ac.wContactDateTime
	   --  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
	   --  AND ac.wStatus = 'A'

	   SELECT
		  'ContactTypeAgentCnt_ENTRY' AS wContactMethod,
		  N'有效入場接觸' AS wTitle,
		  stala.wAgentCodeIn
	   FROM #sTmpAgentListAmt AS stala
	   WHERE ISNULL(stala.wValidCnt, 0) > 0
	   UNION ALL
	   SELECT
		  'ContactTypeAgentCnt_DINNER' AS wContactMethod,
		  N'飯局' AS wTitle,
		  sact.wAgentCodeIn
	   FROM #sAllContactTran AS sact
	   WHERE ISNULL(sact.wDinnerCnt, 0) > 0
	   UNION ALL
	   SELECT
		  'ContactTypeAgentCnt_MEETING' AS wContactMethod,
		  N'約會' AS wTitle,
		  sact.wAgentCodeIn
	   FROM #sAllContactTran AS sact
	   WHERE ISNULL(sact.wDatingCnt, 0) > 0
	   UNION ALL
	   SELECT
		  'ContactTypeAgentCnt_ENTERTAIN' AS wContactMethod,
		  N'應酬' AS wTitle,
		  sact.wAgentCodeIn
	   FROM #sAllContactTran AS sact
	   WHERE ISNULL(sact.wEntertainCnt, 0) > 0
    ),
	    cteResult AS
    (
	   SELECT
		  cac.wContactMethod AS wGroupCode,
		  cac.wTitle AS wGroupName,
		  COUNT(cac.wAgentCodeIn) AS wGroupAgentCnt,
		  STUFF((SELECT ',' + ccac.wAgentCodeIn FROM cteAgentContact ccac WHERE ccac.wContactMethod = cac.wContactMethod FOR XML PATH('')), 1, 1, '') AS wGroupAgentList
	   FROM cteAgentContact cac
	   GROUP BY cac.wContactMethod,
			  cac.wTitle
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeAgentCnt',
	   cr.wGroupCode,
	   cr.wGroupName,
	   cr.wGroupAgentCnt,
	   0,
	   0,
	   0,
	   cr.wGroupAgentList,
	   ''
    FROM cteResult cr;

    --接觸-->累計約見/需求/投訴
    WITH cteAdvice AS
    (
	   SELECT
		  IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn
	   FROM CRM.dbo.eAdvice a WITH (NOLOCK)
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = a.wAgentCodeIn
	   WHERE a.wDate
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
		    AND a.wStatus = 'A'
    ),
	    cteResult AS
    (
	   SELECT
		  ISNULL(STUFF((SELECT DISTINCT ',' + cca.wAgentCodeIn FROM cteAdvice cca WHERE cca.wStatus = 'OPEN' FOR XML PATH('')), 1, 1, ''), '') AS wGroupAgentList,
		  ISNULL(SUM(IIF(ca.wStatus = 'OPEN', 1, 0)), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((SELECT DISTINCT ',' + cca.wAgentCodeIn FROM cteAdvice cca FOR XML PATH('')), 1, 1, ''), '') AS wGroupOtherAgentList,
		  ISNULL(COUNT(ca.wAgentCodeIn), 0) AS wGroupOtherCnt
	   FROM cteAdvice ca
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_Advice',
	   N'需求',
	   '1',
	   a.wGroupAgentCnt,
	   a.wGroupOtherCnt,
	   0,
	   0,
	   a.wGroupAgentList + (CASE WHEN ISNULL(a.wGroupOtherAgentList, '') <> '' AND ISNULL(a.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + a.wGroupOtherAgentList,
	   a.wGroupOtherAgentList
    FROM cteResult a;

    --投訴
    WITH cteComplaint AS
    (
	   SELECT
		  IIF(c.wComplaintStatus IN ('RESOLVED', 'CANCEL'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn
	   FROM CRM.dbo.eComplaint c WITH (NOLOCK)
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = c.wAgentCodeIn
	   WHERE c.wTranDt
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
		    AND c.wStatus = 'A'
    ),
	    cteResult AS
    (
	   SELECT
		  ISNULL(STUFF((SELECT DISTINCT ',' + ccc.wAgentCodeIn FROM cteComplaint ccc WHERE ccc.wStatus = 'OPEN' FOR XML PATH('')), 1, 1, ''), '') AS wGroupAgentList,
		  ISNULL(SUM(IIF(cc.wStatus = 'OPEN', 1, 0)), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((   SELECT DISTINCT
						   ',' + ccc.wAgentCodeIn
					    FROM cteComplaint ccc
					    --WHERE    ccc.wStatus = 'CLOSE'
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupOtherAgentList,
		  ISNULL(COUNT(1), 0) AS wGroupOtherCnt
	   FROM cteComplaint cc
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_Complaint',
	   N'投訴',
	   '2',
	   c.wGroupAgentCnt,
	   c.wGroupOtherCnt,
	   0,
	   0,
	   c.wGroupAgentList + (CASE WHEN ISNULL(c.wGroupOtherAgentList, '') <> '' AND ISNULL(c.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + c.wGroupOtherAgentList,
	   c.wGroupOtherAgentList
    FROM cteResult c;

    --約見
    WITH cteMeeting AS
    (
	   SELECT
		  ct.RowID,
		  IIF(ct.wContactStatus IN ('FINISHED', 'CANCELLED'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn
	   FROM CRM.dbo.eContactTran ct WITH (NOLOCK)
	   INNER JOIN CRM.dbo.eContactTranParticipant ctp WITH (NOLOCK) ON ctp.wContactTranRid = ct.RowID
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = ctp.wAgentCodeIn
	   WHERE ct.wDateFrom
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
		    AND ct.wStatus = 'A'
		    AND (	  ct.wCategoryCd LIKE '%01%'
				  OR ct.wCategoryCd LIKE '%03%'
				  OR ct.wCategoryCd LIKE '%06%'
				  OR ct.wCategoryCd LIKE '%07%'
				  OR ct.wCategoryCd LIKE '%08%'
			   )
	   GROUP BY ct.RowID,
			  IIF(ct.wContactStatus IN ('FINISHED', 'CANCELLED'),
				 'CLOSE',
				 'OPEN'),
			  tal.wAgentCodeIn
    ),
	    cteResult AS
    (
	   SELECT
		  ISNULL(STUFF((SELECT DISTINCT ',' + cm.wAgentCodeIn FROM cteMeeting cm WHERE cm.wStatus = 'OPEN' FOR XML PATH('')), 1, 1, ''), '') AS wGroupAgentList,
		  ISNULL(SUM(IIF(m.wStatus = 'OPEN', 1, 0)), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((   SELECT DISTINCT
						   ',' + cm.wAgentCodeIn
					    FROM cteMeeting cm
					    --WHERE    cm.wStatus = 'CLOSE'
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupOtherAgentList,
		  ISNULL(COUNT(m.wAgentCodeIn), 0) AS wGroupOtherCnt
	   FROM cteMeeting m
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_Participant',
	   N'約見',
	   '3',
	   cte.wGroupAgentCnt,
	   cte.wGroupOtherCnt,
	   0,
	   0,
	   cte.wGroupAgentList + (CASE WHEN ISNULL(cte.wGroupOtherAgentList, '') <> '' AND ISNULL(cte.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + cte.wGroupOtherAgentList,
	   cte.wGroupOtherAgentList
    FROM cteResult cte;

    --飯局
    WITH cteDinner AS
    (
	   SELECT
		  ct.RowID,
		  IIF(ct.wContactStatus IN ('FINISHED', 'CANCELLED'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn
	   FROM CRM.dbo.eContactTran ct WITH (NOLOCK)
	   INNER JOIN CRM.dbo.eContactTranParticipant ctp WITH (NOLOCK) ON ctp.wContactTranRid = ct.RowID
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = ctp.wAgentCodeIn
	   WHERE ct.wDateFrom
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
		    AND ct.wStatus = 'A'
		    AND (	  ct.wCategoryCd LIKE '%04%'
				  OR ct.wCategoryCd LIKE '%05%'
			   )
	   GROUP BY ct.RowID,
			  IIF(ct.wContactStatus IN ('FINISHED', 'CANCELLED'),
				 'CLOSE',
				 'OPEN'),
			  tal.wAgentCodeIn
    ),
	    cteResult AS
    (
	   SELECT
		  ISNULL(STUFF((SELECT DISTINCT ',' + cm.wAgentCodeIn FROM cteDinner cm WHERE cm.wStatus = 'OPEN' FOR XML PATH('')), 1, 1, ''), '') AS wGroupAgentList,
		  ISNULL(SUM(IIF(m.wStatus = 'OPEN', 1, 0)), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((   SELECT DISTINCT
						   ',' + cm.wAgentCodeIn
					    FROM cteDinner cm
					    --WHERE    cm.wStatus = 'CLOSE'
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupOtherAgentList,
		  ISNULL(COUNT(m.wAgentCodeIn), 0) AS wGroupOtherCnt
	   FROM cteDinner m
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_DinnerParty',
	   N'飯局',
	   '4',
	   cte.wGroupAgentCnt,
	   cte.wGroupOtherCnt,
	   0,
	   0,
	   cte.wGroupAgentList + (CASE WHEN ISNULL(cte.wGroupOtherAgentList, '') <> '' AND ISNULL(cte.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + cte.wGroupOtherAgentList,
	   cte.wGroupOtherAgentList
    FROM cteResult cte;;

    --過期M
    WITH cteResult AS
    (
	   SELECT
		  --ISNULL(SUM(IIF(tala.wIsContact = 'Y', 0, 1)), 0) AS wGroupAgentCnt,
		  ISNULL(SUM(IIF(tala.wContactCnt = 0, 0, 1)), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((   SELECT ',' + ctala.wAgentCodeIn
					    FROM #sTmpAgentListAmt ctala
					    WHERE ctala.wContactCnt = 0 --ctala.wIsContact != 'Y'
							AND ctala.wDayPassed > 30
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupAgentList,
		  ISNULL(COUNT(1), 0) AS wGroupOtherCnt,
		  ISNULL(STUFF((SELECT ',' + ctala.wAgentCodeIn FROM #sTmpAgentListAmt ctala WHERE ctala.wDayPassed > 30 FOR XML PATH('')), 1, 1, ''), '') AS wGroupOtherAgentList
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wDayPassed > 30
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_Overdue_Marker',
	   N'過期M',
	   '5',
	   cr.wGroupAgentCnt,
	   cr.wGroupOtherCnt,
	   0,
	   0,
	   cr.wGroupAgentList + (CASE WHEN ISNULL(cr.wGroupOtherAgentList, '') <> '' AND ISNULL(cr.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + cr.wGroupOtherAgentList,
	   cr.wGroupOtherAgentList
    FROM cteResult cr;

    --突破記錄
    WITH cteResult AS
    (
	   SELECT
		  ISNULL(COUNT(DISTINCT cbr.wAgentCodeIn), 0) AS wGroupAgentCnt,
		  ISNULL(STUFF((SELECT DISTINCT ',' + ctala.wAgentCodeIn FROM #sAgentMaxRollYearMth ctala FOR XML PATH('')), 1, 1, ''), '') AS wGroupAgentList,
		  ISNULL(COUNT(DISTINCT cbr.wAgentCodeIn), 0) AS wGroupOtherCnt,
		  ISNULL(STUFF((SELECT DISTINCT ',' + ctala.wAgentCodeIn FROM #sAgentMaxRollYearMth ctala FOR XML PATH('')), 1, 1, ''), '') AS wGroupOtherAgentList
	   FROM #sAgentMaxRollYearMth AS cbr
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'ContactTypeCnt',
	   'ContactTypeCnt_BreakRecord',
	   N'突破記錄',
	   '6',
	   cr.wGroupAgentCnt,
	   cr.wGroupOtherCnt,
	   0,
	   0,
	   cr.wGroupAgentList,
	   cr.wGroupOtherAgentList
    FROM cteResult cr;

    --接觸-->需求及投訴個案
    WITH cteData AS
    (
	   SELECT DISTINCT
		  sp.wYear,
		  sp.wMonth,
		  a.RowID AS wAdviceCnt,
		  tala.wAgentCodeIn AS wAdviceAgentCodeIn,
		  c.RowID AS wComplaint,
		  ntala.wAgentCodeIn AS wComplaintAgentCodeIn
	   FROM #sSettlePeriod sp
	   LEFT JOIN CRM.dbo.eAdvice a WITH (NOLOCK) ON a.wDate
										   BETWEEN sp.wStartDate AND sp.wEndDate
										   AND a.wStatus = 'A'
	   LEFT JOIN CRM.dbo.eComplaint c WITH (NOLOCK) ON c.wTranDt
											 BETWEEN sp.wStartDateTime AND sp.wEndDateTime
											 AND c.wStatus = 'A'
	   LEFT JOIN #sTmpAgentListAmt tala ON tala.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN #sTmpAgentListAmt ntala ON ntala.wAgentCodeIn = c.wAgentCodeIn
	   WHERE sp.wYear = LEFT(@sCurYearMth, 4)
    ),
	    cteResult AS
    (
	   SELECT
		  cd.wYear,
		  cd.wMonth,
		  COUNT(DISTINCT IIF(cd.wAdviceAgentCodeIn IS NOT NULL, wAdviceCnt, NULL)) AS wGroupAgentCnt,
		  ISNULL(STUFF((   SELECT DISTINCT
						   ',' + ccd.wAdviceAgentCodeIn
					    FROM cteData ccd
					    WHERE ccd.wYear = cd.wYear
							AND ccd.wMonth = cd.wMonth
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupAgentList,
		  COUNT(DISTINCT IIF(cd.wComplaintAgentCodeIn IS NOT NULL, wComplaint, NULL)) AS wGroupOtherCnt,
		  ISNULL(STUFF((   SELECT DISTINCT
						   ',' + ccd.wComplaintAgentCodeIn
					    FROM cteData ccd
					    WHERE ccd.wYear = cd.wYear
							AND ccd.wMonth = cd.wMonth
					    FOR XML PATH('')
					), 1, 1, ''
				    ), ''
			   ) AS wGroupOtherAgentList
	   FROM cteData cd
	   GROUP BY cd.wYear,
			  cd.wMonth
    )
    INSERT INTO #sRtnTable (	 wTabType,
						 wGroupType,
						 wGroupCode,
						 wGroupName,
						 wSeqNo,
						 wGroupAgentCnt,
						 wGroupOtherCnt,
						 wGroupAmtHKD,
						 wGroupOtherAmtHKD,
						 wGroupAgentList,
						 wGroupOtherAgentList
					  )
    SELECT
	   'Contact',
	   'AgentComplaintCnt',
	   CONCAT('AgentComplaintCnt_', cr.wMonth),
	   CONCAT(CAST(cr.wMonth AS INT), N'月'),
	   cr.wMonth,
	   cr.wGroupAgentCnt,
	   cr.wGroupOtherCnt,
	   0,
	   0,
	   cr.wGroupAgentList + (CASE WHEN ISNULL(cr.wGroupOtherAgentList, '') <> '' AND ISNULL(cr.wGroupAgentList, '') <> '' THEN ',' ELSE '' END) + cr.wGroupOtherAgentList,
	   cr.wGroupOtherAgentList
    FROM cteResult cr;
    --SELECT * FROM cteData

    SELECT
	   wTabType,
	   wGroupType,
	   wGroupCode,
	   wGroupName,
	   wSeqNo,
	   wGroupAgentCnt,
	   wGroupOtherCnt,
	   wGroupAmtHKD,
	   wGroupOtherAmtHKD,
	   wGroupAgentList,
	   wGroupOtherAgentList
    FROM #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
	   DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sTmpLastThreeYearMth') IS NOT NULL
	   DROP TABLE #sTmpLastThreeYearMth;
    IF OBJECT_ID('tempdb..#sUniAgentFollowLst') IS NOT NULL
	   DROP TABLE #sUniAgentFollowLst;
    IF OBJECT_ID('tempdb..#sAgentMaxRollYearMth') IS NOT NULL
	   DROP TABLE #sAgentMaxRollYearMth;
    IF OBJECT_ID('tempdb..#sAllContactTran') IS NOT NULL
	   DROP TABLE #sAllContactTran;
END;





GO
