SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMaxRollingKey] (
    @pFromDT AS	 DATE,
    @pToDT AS		 DATE,
    @pAgentCodeIn AS VARCHAR(14),
    @pLineGrp AS	 NVARCHAR(10),
    @pIsMDOnly AS	 VARCHAR(1)	 = 'N',
    @pCapitalAmt AS	 NUMERIC(18, 4) = 0,
    @pRollSource AS	 VARCHAR(50)	 = 'C,CI,I,MI,S' -- C,CI,I,MI,S
)
AS
/*
DECLARE @pFromDT AS	 DATE = '2018-03-01 08:59:08',
    @pToDT AS		 DATE = '2018-03-13 08:59:08',
    @pAgentCodeIn AS VARCHAR(14) = '',
    @pLineGrp AS	 NVARCHAR(10) = N'',
    @pIsMDOnly AS	 VARCHAR(1)	 = 'N',
    @pCapitalAmt AS	 NUMERIC(18, 4) = 0,
    @pRollSource AS	 VARCHAR(50)	 = 'C,CI,I,MI,S' -- C,CI,I,MI,S
	exec [spq].[GetRptMaxRollingKey] @pFromDT,@pToDT,@pAgentCodeIn,@pLineGrp,@pIsMDOnly,@pCapitalAmt,@pRollSource
*/
BEGIN
    SET NOCOUNT ON;

    /*For DBML*/

    --DECLARE @sRtn TABLE (
    --wTranNo		VARCHAR(14),
    --wAgentCodeIn	VARCHAR(14),
    --wAgentCode_Old	NVARCHAR(20),
    --wAgentCName		NVARCHAR(50),
    --wAgentType		NVARCHAR(50),
    --wAccountType	NVARCHAR(50),
    --wMarketLevelType NVARCHAR(50),
    --wRollingKey		DECIMAL(18, 4),
    --wCompCName		NVARCHAR(30),
    --wLocation		NVARCHAR(50),
    --wInDateTime		DATETIME2(7),
    --wFollowByCName	NVARCHAR(30)
    --);
    --SELECT * FROM @sRtn AS sr;
    --RETURN;


    DECLARE
	   @sCurYearMth VARCHAR(6),
	   @sUseArch	 VARCHAR(1) = 'N';

    --SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(95);
    --SET @sUseArch = dbo.fnGetUseArch(@pFromDT);

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDT;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    PRINT @sCurYearMth;

    SELECT fs.item AS wRollTypeCode INTO #sRollSource FROM dbo.fnSplit(@pRollSource, ',') AS fs;

    SELECT * INTO #sMDAgentLst FROM dbo.fnGetMDAgentLst() AS fgmal WHERE ISNULL(@pIsMDOnly, 'N') = 'Y';

    -- PRINT dbo.fnUTC8Now();

    WITH cteRollDtlRatio AS
    (
	   SELECT
		  ertdr.wReferRID,
		  ISNULL(SUM(ertdr.wRollRatio), 0) AS wRollRatioSum
	   FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   INNER JOIN #sRollSource AS srs ON srs.wRollTypeCode = ertdr.wRollTypeCode
	   GROUP BY ertdr.wReferRID
	   UNION ALL
	   SELECT
		  vrtdr.wReferRID,
		  ISNULL(SUM(vrtdr.wRollRatio), 0) AS wRollRatioSum
	   FROM arch.vwRollTranDtlRatio AS vrtdr
	   INNER JOIN #sRollSource AS srs ON srs.wRollTypeCode = vrtdr.wRollTypeCode
	   WHERE @sUseArchRollTran = 'Y'
	   GROUP BY vrtdr.wReferRID
    ),
	    cteAllRollTranDtl AS
    (
	   SELECT
		  ma.wAgentCodeIn,
		  ma.wAgentCode_Old,
		  ma.wCName AS wAgentCName,
		  ma.wAgentType,
		  ma.wAccountType,
		  (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) as wMarketLevelType,
		  ertd.wTranNo,
		  SUM(rdr.wRollRatioSum * ISNULL(mcp.wFxRate, 1)) AS wRollingKey,
		  ertd.wYear,
		  ertd.wMonth
	   FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	   INNER JOIN cteRollDtlRatio AS rdr ON rdr.wReferRID = ertd.RowID
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	   LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	   LEFT JOIN #sMDAgentLst AS smal ON smal.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN dbo.mCurrencyPeriod AS mcp ON mcp.wType = 'MONTH'
									   AND mcp.wYearMth = (ertd.wYear + ertd.wMonth)
									   AND mcp.wToCurrCode = 'HKD'
									   AND mcp.wCurrCode = ertd.wCurrCode
	   WHERE ertd.wSetType = 'KEY'
		    AND (	  ISNULL(@pFromDT, '') = ''
				  OR ertd.wDate >= @pFromDT
			   )
		    AND (	  ISNULL(@pToDT, '') = ''
				  OR ertd.wDate <= @pToDT
			   )
		    AND ((   ISNULL(smal.wAgentCodeIn, '') <> ''
				   AND ISNULL(@pIsMDOnly, 'N') = 'Y'
			    )
			    OR ISNULL(@pIsMDOnly, 'N') = 'N'
			   )
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR ma.wAgentCodeIn = @pAgentCodeIn
			   )
		    AND (	  ISNULL(@pLineGrp, '') = ''
				  OR (   ma.wLineGrp = @pLineGrp
					    OR ma.wViewGrp = @pLineGrp
			    )
			   )
	   GROUP BY ma.wAgentCodeIn,
			  ma.wAgentCode_Old,
			  ma.wCName,
			  ma.wAgentType,
			  ma.wAccountType,
			  (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) ,
			  ertd.wTranNo,
			  ertd.wYear,
			  ertd.wMonth
	   HAVING SUM(rdr.wRollRatioSum * ISNULL(mcp.wFxRate, 1)) >= ISNULL(@pCapitalAmt, 0)
	   UNION ALL
	   SELECT
		  ma.wAgentCodeIn,
		  ma.wAgentCode_Old,
		  ma.wCName AS wAgentCName,
		  ma.wAgentType,
		  ma.wAccountType,
		  (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END),
		  ertd.wTranNo,
		  SUM(rdr.wRollRatioSum * ISNULL(mcp.wFxRate, 1)) AS wRollingKey,
		  ertd.wYear,
		  ertd.wMonth
	   FROM arch.vwRollTranDtl AS ertd
	   INNER JOIN cteRollDtlRatio AS rdr ON rdr.wReferRID = ertd.RowID
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	   LEFT JOIN dbo.mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	   LEFT JOIN #sMDAgentLst AS smal ON smal.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN dbo.mCurrencyPeriod AS mcp ON mcp.wType = 'MONTH'
									   AND mcp.wYearMth = (ertd.wYear + ertd.wMonth)
									   AND mcp.wToCurrCode = 'HKD'
									   AND mcp.wCurrCode = ertd.wCurrCode
	   WHERE @sUseArchRollTran = 'Y'
		    AND ertd.wSetType = 'KEY'
		    AND (	  ISNULL(@pFromDT, '') = ''
				  OR ertd.wDate >= @pFromDT
			   )
		    AND (	  ISNULL(@pToDT, '') = ''
				  OR ertd.wDate <= @pToDT
			   )
		    AND ((   ISNULL(smal.wAgentCodeIn, '') <> ''
				   AND ISNULL(@pIsMDOnly, 'N') = 'Y'
			    )
			    OR ISNULL(@pIsMDOnly, 'N') = 'N'
			   )
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR ma.wAgentCodeIn = @pAgentCodeIn
			   )
		    AND (	  ISNULL(@pLineGrp, '') = ''
				  OR (   ma.wLineGrp = @pLineGrp
					    OR ma.wViewGrp = @pLineGrp
			    )
			   )
	   GROUP BY ma.wAgentCodeIn,
			  ma.wAgentCode_Old,
			  ma.wCName,
			  ma.wAgentType,
			  ma.wAccountType,
			  (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END),
			  ertd.wTranNo,
			  ertd.wYear,
			  ertd.wMonth
	   HAVING SUM(rdr.wRollRatioSum * ISNULL(mcp.wFxRate, 1)) >= ISNULL(@pCapitalAmt, 0)
    )
    SELECT
	   artd.wAgentCodeIn,
	   artd.wAgentCode_Old,
	   artd.wAgentCName,
	   artd.wAgentType,
	   artd.wAccountType,
	   artd.wMarketLevelType,
	   artd.wTranNo,
	   CAST(artd.wRollingKey AS NUMERIC(18, 4)) AS wRollingKey,
	   artd.wYear,
	   artd.wMonth
    INTO #sRollData
    FROM cteAllRollTranDtl AS artd;

    -- PRINT dbo.fnUTC8Now();

    WITH cteAlRollTran AS
    (
	   SELECT ert.wTranNo, ert.wCompNo, ert.wInDateTime FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   UNION ALL
	   SELECT vrt.wTranNo, vrt.wCompNo, vrt.wInDateTime FROM arch.vwRollTran AS vrt WHERE @sUseArchRollTran = 'Y'
    )
    SELECT
	   rt.wTranNo,
	   tr.wAgentCodeIn,
	   tr.wAgentCode_Old,
	   tr.wAgentCName,
	   mlu2.wTitle AS wAgentType,
	   mlu.wTitle AS wAccountType,
	   mar.wTitle AS wMarketLevelType,
	   tr.wRollingKey,
	   mc.wCName AS wCompCName,
	   cty.wTitle AS wLocation,
	   rt.wInDateTime,
	   tr.wYear,
	   tr.wMonth
    INTO #sTmpResult
    FROM #sRollData AS tr
    INNER JOIN cteAlRollTran AS rt ON rt.wTranNo = tr.wTranNo
    LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = rt.wCompNo
    LEFT JOIN dbo.mLookUp AS cty ON cty.wType = 'COUNTRY'
							 AND cty.wCode = mc.wLocation
    LEFT JOIN dbo.mLookUp AS mlu ON mlu.wType = 'AGENT_ACCT_TYPE'
							 AND mlu.wCode = tr.wAccountType
    LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wType = 'AGENTTYPE'
							  AND mlu2.wCode = tr.wAgentType
    LEFT JOIN dbo.mLookUp AS mar ON mar.wType = 'MarketLevelType'
							 AND mar.wCode = tr.wMarketLevelType;

    -- Get Agent Follow
    -- PRINT dbo.fnUTC8Now();

    SELECT
	   msp.wYear,
	   msp.wMonth,
	   (IIF(msp.wYear + msp.wMonth >= @sCurYearMth, '', msp.wYear + msp.wMonth)) AS wYearMth
    INTO #sYearMthLst
    FROM dbo.mSettlePeriod AS msp
    WHERE ((	ISNULL(@pFromDT, '') = ''
			OR (msp.wEndDate >= @pFromDT)
		 )
		 AND (   ISNULL(@pToDT, '') = ''
			    OR (msp.wStartDate <= @pToDT)
		 )
		)
		AND msp.wCompNo = 95;

    --SELECT * FROM #sYearMthLst AS syml;

    WITH cteMDFollow AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY maf.wAgentCodeIn, ym.wYear + ym.wMonth ORDER BY mafd.wUsrRid) AS RN,
		  maf.wAgentCodeIn,
		  mafd.wUsrRid,
		  ym.wYear + ym.wMonth AS wYearMth
	   FROM #sYearMthLst AS ym
	   INNER JOIN dbo.mAgentFollow AS maf ON maf.wStatus = 'A'
									 AND maf.wYearMth = ym.wYearMth
	   --AND (	maf.wYearMth = ym.wYear + ym.wMonth
	   --OR (	  maf.wYearMth = @sCurYearMth
	   --	  AND maf.wYearMth = ''
	   -- )
	   --)
	   INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.wOrgRID
										AND mafd.wStatus = 'A'
										AND mafd.wYearMth = ym.wYearMth
	   INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
								    AND md.wCode = 'DEVELOP'
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = mafd.wUsrRid
    --AND (   mafd.wYearMth = ym.wYear + ym.wMonth
    --    OR (	 mafd.wYearMth = @sCurYearMth
    --		 AND mafd.wYearMth = ''
    -- )
    --)
    )
    SELECT
	   md.wAgentCodeIn,
	   md.wUsrRid,
	   IIF(md.wYearMth = '', @sCurYearMth, md.wYearMth) AS wYearMth
    INTO #sAgentFollowLst
    FROM cteMDFollow AS md
    WHERE md.RN = 1;

    --SELECT * FROM #sAgentFollowLst AS safl;

    -- PRINT dbo.fnUTC8Now();

    SELECT
	   tr.wTranNo,
	   tr.wAgentCodeIn,
	   tr.wAgentCode_Old,
	   tr.wAgentCName,
	   --tr.wAgentType,
	   (SELECT mlu2.wTitle FROM dbo.fnGetAgentIdentity(tr.wAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY') AS wAgentType,
	   tr.wAccountType,
	   tr.wMarketLevelType,
	   tr.wRollingKey,
	   tr.wCompCName,
	   tr.wLocation,
	   tr.wInDateTime,
	   --tr.wYear + tr.wMonth AS wYearMth,
	   ISNULL(mu.wCName, '') AS wFollowByCName
    FROM #sTmpResult AS tr
    LEFT JOIN #sAgentFollowLst AS mf ON mf.wAgentCodeIn = tr.wAgentCodeIn
								AND mf.wYearMth = tr.wYear + tr.wMonth
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mf.wUsrRid;


    IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst;
    IF OBJECT_ID('tempdb..#sRollSource') IS NOT NULL
	   DROP TABLE #sRollSource;
    IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
	   DROP TABLE #sTmpResult;
    IF OBJECT_ID('tempdb..#sRollData') IS NOT NULL
	   DROP TABLE #sRollData;
    IF OBJECT_ID('tempdb..#sYearMthLst') IS NOT NULL
	   DROP TABLE #sYearMthLst;
    IF OBJECT_ID('tempdb..#sAgentFollowLst') IS NOT NULL
	   DROP TABLE #sAgentFollowLst;
END;



GO
