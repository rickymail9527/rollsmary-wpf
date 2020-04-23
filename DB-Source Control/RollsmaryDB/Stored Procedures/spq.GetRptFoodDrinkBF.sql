SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptFoodDrinkBF]
(
	/*	
	食津累數報表
		exec spqGetFoodDrinkBF 0, '', '2014', '04', '', 'N', 'N', '', 'mac01'
		exec spqGetFoodDrinkBF 0, '', '2014', '04', '', 'N', 'N', '', 'aust01'
		//
		exec spqGetFoodDrinkBF 0, '1000010180', '2014', '05', '', 'Y', 'N', '', 'mac01'
		exec spq.GetRptFoodDrinkBF 0, '1000010180', '2015', '04', '', 'N', 'N', '', ''
		exec spqGetFoodDrinkBF 10, '1000010016', '2013', '02', '', 'N', 'N', '', 'mac01'
		exec spqGetFoodDrinkBF 0, '', '2012', '12', '', 'N', 'N', 'F', 'mac01'
		// ZU (viewGrp)
		exec [spq].[GetRptFoodDrinkBF] 0, '', '', '2015', '10', '', 'Y', 'N', '', 'mac01' 
	*/
	@pCompNo int = 0,
	@pCageCodeIn varchar(14),
	@pAgentCodeIn varchar(14),
	@pYear varchar(4), 
	@pMonth varchar(2),
	@pExpirePeriod varchar(6),
	@pShowSettle varchar(1),		-- Y/N
	@pShowCurrent varchar(1),		-- Y/N
	@pLineGrp nvarchar(10),
	@pLocationGrp varchar(15)='',
	@pIsSHRMode varchar(1) = 'N', -- Only Enable SHR mode IN report
	@pIncludeInactiveAccount VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON
/*	
	Declare @sResult TABLE
	(
		wAgentCode varchar(14), 
		wAgentName nvarchar(20), 
		wCompName nvarchar(30), 
		wCageCName nvarchar(30), 
		wInAmtShare NUMERIC(18,4) default 0, 
		wInAmt_wynn NUMERIC(18,4) default 0, 
		wInAmtNonShare NUMERIC(18,4) default 0, 
		wTotSetAmtShare NUMERIC(18,4) default 0, 
		wTotSetAmt_wynn NUMERIC(18,4) default 0,
		wTotSetAmtNonShare NUMERIC(18,4) default 0,
		wBalShare NUMERIC(18,4) default 0, 
		wBal_wynn NUMERIC(18,4) default 0, 
		wBalNonShare NUMERIC(18,4) default 0, 
		wYearMth varchar(6), 
		wExpirePeriod varchar(6), 
		wRemark nvarchar(150), 
		wAgentCode_Display nvarchar(30), 
		wCurrCode varchar(3), 
		wLocationGrp varchar(15)
	) 

	Select * from @sResult  --*/

	DECLARE @sBFList TABLE
    (	
        wAgentCodeIn varchar(14),
        wAgentCode nvarchar(20),        
        wAgentName nvarchar(30),
        wCompName nvarchar(30),
		wCageCName nvarchar(30),
        wInAmtShare NUMERIC(18,4) default 0,
		wInAmt_wynn NUMERIC(18,4) default 0,
        wInAmtNonShare NUMERIC(18,4) default 0,
        wTotSetAmtShare NUMERIC(18,4) default 0,
		wTotSetAmt_wynn NUMERIC(18,4) default 0,
        wTotSetAmtNonShare NUMERIC(18,4) default 0,
        wBalShare NUMERIC(18,4) default 0,
		wBal_wynn NUMERIC(18,4) default 0,
        wBalNonShare NUMERIC(18,4) default 0,
        wYearMth varchar(6),
        wExpirePeriod varchar(6),
        wRemark nvarchar(150),
        wDrinkGrp int,
        wSortPeriod varchar(6),
        wBFRID bigint,
        wSettleRID bigint,
		wAgentCode_Display nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wLocationGrp varchar(15)
    );	
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	--------------------------------------------------------------------------------------
	DECLARE @sEndDate datetime;
	--SELECT @sEndDate=wEndDate FROM mSettlePeriod WHERE wCompNo =10 AND wYear + wMonth = @pYear+@pMonth ;	
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	DECLARE @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @pYear + @pMonth, '') WHERE wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END

 --SELECT * FROM @sLineGrpLst	
/********************/
	------- SHR_MODE ---------------------------------------------------------------------
	--DECLARE @sTmpLevelList TABLE
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	 
		INSERT INTO #sTmpLevelList
			--SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 AS wLevel
			--FROM dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y') vs 
			--	LEFT JOIN mAgent ag ON ag.wAgentCodeIn=vs.wAgentCodeIn
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
	END
	ELSE
	BEGIN
		--INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn AS wAgentCodeIn, @pAgentCodeIn AS wLvlAgentCodeIn, 0 AS wShareLevel, 0 AS wLevel
		INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn
	END
	--SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N', '', '1000011718', 0, 'Y')

	--SELECT * FROM #sTmpLevelList

    ;WITH cteAllBFTran AS
    (
	   SELECT 
		   wAgentCodeIn, 
		   wInAmt, 
		   wExpirePeriod, 
		   wCurrCode, 
		   wCompNo, 
		   wCageCodeIn, 
		   wPeriodCodeIn, 
		   wPeriodCodeIn_Process, 
		   RowID, 
		   wItemGrp, 
		   wActionType, 
		   wLastSettleDate, 
		   wStatus, 
		   wRemark,
		   (CASE
				WHEN wPointType not in ('WYNN_POINT','WYNN_NONSHARE_POINT') THEN 1
				ELSE 0
			END) AS wSharePoint,
		   (CASE
				WHEN wPointType='WYNN_POINT' THEN 1
				ELSE 0
			END) AS wSharePoint_Wynn,
		   (CASE
				WHEN wPointType='WYNN_NONSHARE_POINT' THEN 1
				ELSE 0
			END) AS wNonSharePoint_Wynn
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT 
		   wAgentCodeIn, 
		   wInAmt, 
		   wExpirePeriod, 
		   wCurrCode, 
		   wCompNo, 
		   wCageCodeIn, 
		   wPeriodCodeIn, 
		   wPeriodCodeIn_Process, 
		   RowID, 
		   wItemGrp, 
		   wActionType, 
		   wLastSettleDate, 
		   wStatus, 
		   wRemark
		   ,0 AS wSharePoint
		   ,0 AS wSharePoint_Wynn
		   ,0 AS wNonSharePoint_Wynn
	   FROM arch.vwBFTran AS vbt
    )
    SELECT *
    INTO #sAllBFTran
    FROM cteAllBFTran AS abt
    WHERE @pAgentCodeIn = ''
		OR abt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList);

	--------------------------------------------------------------------------------------
	IF (@pShowSettle = 'N')
	BEGIN
		IF (@pShowCurrent = 'Y')
		BEGIN
			WITH cteCompany AS (
				SELECT 
						c.wCompNo, 
						c.wCName, 
						cg.wCageCodeIn, 
						cg.wCName AS wCageCName,
						c.wDrinkGrp, 
						c.wLocationGrp
				FROM dbo.mCompany c
				INNER JOIN dbo.mCage cg
				ON cg.wCompNo = c.wCompNo
				WHERE @pCompNo = 0 OR c.wCompNo = @pCompNo
				AND @pCageCodeIn = '' OR cg.wCageCodeIn = @pCageCodeIn
				),
			cteAllBFTranSettle AS
			(
				SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
				UNION ALL
				SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
			)
			INSERT INTO @sBFList				
				SELECT 
					ag.wAgentCodeIn, 
					ag.wAgentCode, 
					ag.wCName AS wAgentName, 
					'' AS wCompName,
					'' AS wCageCName, --m.wCName AS wCompName, 
					SUM(ISNULL(e.wInAmt,0) * e.wSharePoint) AS wInAmtShare, 
					SUM(ISNULL(e.wInAmt,0) * e.wSharePoint_Wynn) AS wInAmt_wynn,
					SUM(ISNULL(e.wInAmt,0) * e.wNonSharePoint_Wynn) AS wInAmtNonShare,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint) AS wTotSetAmtShare,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint_Wynn) AS wTotSetAmt_wynn,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wNonSharePoint_Wynn) AS wTotSetAmtNonShare,
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint) AS wBalShare, 
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint_Wynn) AS wBal_wynn, 
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wNonSharePoint_Wynn) AS wBalNonShare,
					p.wYear+p.wMonth AS wYearMth, 
					e.wExpirePeriod, 
					'' AS wRemark, 
					m.wDrinkGrp, 
					e.wExpirePeriod AS wSortPeriod, 
					0, 
					0,
					ag.wAgentCode_Display, 
					e.wCurrCode, 
					m.wLocationGrp 
				FROM #sAllBFTran e 
				INNER JOIN cteCompany m ON m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn
				INNER JOIN dbo.mSettlePeriod p ON e.wPeriodCodeIn = p.wPeriodCodeIn
				INNER JOIN dbo.mSettlePeriod p1 ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				INNER JOIN dbo.mSettlePeriod pg ON pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
					AND pg.wYear=@pYear AND pg.wMonth=@pMonth
				INNER JOIN dbo.mAgent ag ON e.wAgentCodeIn = ag.wAgentCodeIn 
				LEFT JOIN
					(SELECT bs.wBFRID, SUM(bs.wAmount) AS wTotSetAmt 
						FROM cteAllBFTranSettle bs 
							INNER JOIN #sAllBFTran m ON bs.wSettleRID = m.RowID 
							INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = m.wPeriodCodeIn 
							INNER JOIN dbo.mAgent ag ON m.wAgentCodeIn = ag.wAgentCodeIn
						WHERE (p.wYear < @pYear OR (p.wYear = @pYear AND p.wMonth <=@pMonth))
							--AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn)
							AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						GROUP BY bs.wBFRID 
					) AS s ON s.wBFRID = e.RowID 
				LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (ag.wLineGrp, ag.wViewGrp)
				WHERE e.wActionType ='' AND wItemGrp = 'DRINK' AND (m.wLocationGrp = @pLocationGrp or @pLocationGrp ='')
					--AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn)
					AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					AND (p1.wYear = @pYear AND p1.wMonth =@pMonth)
					AND (e.wStatus = 'O' OR e.wLastSettleDate IS NULL OR e.wLastSettleDate > pg.wEndDate)
					AND (e.wExpirePeriod ='' OR e.wExpirePeriod >= @pYear+@pMonth)
					AND (ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0))<>0
					AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
					AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus ='I'))
				GROUP BY ag.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName, p.wYear, p.wMonth, e.wExpirePeriod,
						 m.wDrinkGrp, e.wCurrCode, m.wLocationGrp 
		END
		ELSE
		BEGIN
			WITH cteCompany AS (
				SELECT c.wCompNo, c.wCName, cg.wCageCodeIn, cg.wCName AS wCageCName,
					(CASE WHEN c.wDrinkGrp = 0 THEN 1 ELSE 0 END) AS wShareValue,
					(CASE WHEN c.wDrinkGrp = 1 THEN 1 ELSE 0 END) AS wNonShareValue,
					c.wDrinkGrp, c.wLocationGrp
				FROM dbo.mCompany c
				INNER JOIN dbo.mCage cg
				ON cg.wCompNo = c.wCompNo
				WHERE @pCompNo = 0 OR c.wCompNo = @pCompNo
				AND cg.wCageCodeIn = @pCageCodeIn
				),
			 cteAllBFTranSettle AS
			(
				SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
				UNION ALL
				SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
			)
			INSERT INTO @sBFList				
				SELECT 
					ag.wAgentCodeIn, 
					ag.wAgentCode, 
					ag.wCName AS wAgentName, 
					'' AS wCompName, 
					'' AS wCageCName, --m.wCName AS wCompName,
					SUM(ISNULL(e.wInAmt,0) * e.wSharePoint) AS wInAmtShare, 
					SUM(ISNULL(e.wInAmt,0) * e.wSharePoint_Wynn) AS wInAmt_wynn,
					SUM(ISNULL(e.wInAmt,0) * e.wNonSharePoint_Wynn) AS wInAmtNonShare,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint) AS wTotSetAmtShare,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint_Wynn) AS wTotSetAmt_wynn,
					SUM(ISNULL(s.wTotSetAmt,0) * e.wNonSharePoint_Wynn) AS wTotSetAmtNonShare,
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint) AS wBalShare, 
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint_Wynn) AS wBal_wynn, 
					SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wNonSharePoint_Wynn) AS wBalNonShare,
					p.wYear+p.wMonth AS wYearMth, 
					e.wExpirePeriod, 
					'' AS wRemark, 
					m.wDrinkGrp, 
					e.wExpirePeriod AS wSortPeriod, 
					0, 
					0,
					ag.wAgentCode_Display, 
					e.wCurrCode, 
					m.wLocationGrp
				FROM #sAllBFTran e 
				INNER JOIN cteCompany m ON m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn
				INNER JOIN dbo.mSettlePeriod p ON e.wPeriodCodeIn = p.wPeriodCodeIn
				INNER JOIN dbo.mSettlePeriod p1 ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				INNER JOIN dbo.mSettlePeriod pg ON pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
					AND pg.wYear=@pYear AND pg.wMonth=@pMonth
				INNER JOIN dbo.mAgent ag ON e.wAgentCodeIn = ag.wAgentCodeIn 
				LEFT JOIN
					(SELECT bs.wBFRID, SUM(bs.wAmount) AS wTotSetAmt 
						FROM cteAllBFTranSettle bs 
							INNER JOIN #sAllBFTran m ON bs.wSettleRID = m.RowID 
							INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = m.wPeriodCodeIn 
							INNER JOIN dbo.mAgent ag ON m.wAgentCodeIn = ag.wAgentCodeIn
						WHERE (p.wYear < @pYear OR (p.wYear = @pYear AND p.wMonth <=@pMonth))
							--AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn)
							AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						GROUP BY bs.wBFRID 
					) AS s ON s.wBFRID = e.RowID 
				LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (ag.wLineGrp, ag.wViewGrp)
				WHERE e.wActionType ='' AND wItemGrp = 'DRINK' AND (m.wLocationGrp = @pLocationGrp or @pLocationGrp ='')
					--AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn)
					AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					AND (p1.wYear < @pYear OR (p1.wYear = @pYear AND p1.wMonth <=@pMonth)) -------------------------------- @pShowCurrent = N
					AND (e.wStatus = 'O' OR e.wLastSettleDate IS NULL OR e.wLastSettleDate > pg.wEndDate)
					AND (e.wExpirePeriod ='' OR e.wExpirePeriod >= @pYear+@pMonth)  -- ExpirePeriod = '' never Expire
					AND (ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0))<>0
					AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
					AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus ='I'))
				GROUP BY ag.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName, p.wYear, p.wMonth, e.wExpirePeriod,
						 m.wDrinkGrp, e.wCurrCode, m.wLocationGrp 
		END
	END
	ELSE
	BEGIN
		-- BF Drink 
		WITH cteCompany AS (
			SELECT c.wCompNo, c.wCName, cg.wCageCodeIn, cg.wCName AS wCageCName, 
				(CASE WHEN c.wDrinkGrp = 0 THEN 1 ELSE 0 END) AS wShareValue,
				(CASE WHEN c.wDrinkGrp = 1 THEN 1 ELSE 0 END) AS wNonShareValue,
				c.wDrinkGrp, c.wLocationGrp
			FROM dbo.mCompany c
			inner join dbo.mCage cg
			ON cg.wCompNo = c.wCompNo
			WHERE @pCompNo = 0 OR c.wCompNo = @pCompNo
			AND @pCageCodeIn = '' OR cg.wCageCodeIn = @pCageCodeIn
			),
	     cteAllBFTranSettle AS
			(
				SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
				UNION ALL
				SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
			)
		INSERT INTO @sBFList				
			SELECT 
				ag.wAgentCodeIn, 
				ag.wAgentCode, 
				ag.wCName AS wAgentName, 
				'' AS wCompName, 
				'' AS wCageCName, --m.wCName AS wCompName,
				SUM(ISNULL(e.wInAmt,0) * e.wSharePoint) AS wInAmtShare, 
				SUM(ISNULL(e.wInAmt,0) * e.wSharePoint_Wynn) AS wInAmt_wynn,
				SUM(ISNULL(e.wInAmt,0) * e.wNonSharePoint_Wynn) AS wInAmtNonShare,
				SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint) AS wTotSetAmtShare,
				SUM(ISNULL(s.wTotSetAmt,0) * e.wSharePoint_Wynn) AS wTotSetAmt_wynn,
				SUM(ISNULL(s.wTotSetAmt,0) * e.wNonSharePoint_Wynn) AS wTotSetAmtNonShare,
				SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint) AS wBalShare, 
				SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wSharePoint_Wynn) AS wBal_wynn, 
				SUM((ISNULL(e.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * e.wNonSharePoint_Wynn) AS wBalNonShare,
				p.wYear+p.wMonth AS wYearMth, 
				e.wExpirePeriod, 
				'' AS wRemark, 
				m.wDrinkGrp, 
				e.wExpirePeriod AS wSortPeriod, 
				0, 
				0,
				ag.wAgentCode_Display, 
				e.wCurrCode, 
				m.wLocationGrp 
			FROM #sAllBFTran e 
			INNER JOIN cteCompany m ON m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn
			INNER JOIN dbo.mSettlePeriod p ON e.wPeriodCodeIn = p.wPeriodCodeIn
			INNER JOIN dbo.mSettlePeriod p1 ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
			INNER JOIN dbo.mSettlePeriod pg ON pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
				AND pg.wYear=@pYear AND pg.wMonth=@pMonth
			INNER JOIN dbo.mAgent ag ON e.wAgentCodeIn = ag.wAgentCodeIn 
			LEFT JOIN
				(SELECT bs.wBFRID, SUM(bs.wAmount) AS wTotSetAmt 
					FROM cteAllBFTranSettle bs 
						INNER JOIN #sAllBFTran m ON bs.wSettleRID = m.RowID 
						INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = m.wPeriodCodeIn 
						INNER JOIN dbo.mAgent ag ON m.wAgentCodeIn = ag.wAgentCodeIn
					WHERE (p.wYear < @pYear OR (p.wYear = @pYear AND p.wMonth <@pMonth))
						--AND (@pAgentCodeIn = '' OR ag.wAgentCode = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn)
						AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					GROUP BY bs.wBFRID 
				) AS s ON s.wBFRID = e.RowID 
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (ag.wLineGrp, ag.wViewGrp)
			WHERE e.wActionType ='' AND wItemGrp = 'DRINK' AND (m.wLocationGrp = @pLocationGrp or @pLocationGrp ='')
				--AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn)
				AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				AND (p1.wYear < @pYear OR (p1.wYear = @pYear AND p1.wMonth <=@pMonth))
				AND (e.wStatus = 'O' OR e.wLastSettleDate IS NULL OR e.wLastSettleDate >= pg.wStartDate)
				AND (e.wExpirePeriod ='' OR e.wExpirePeriod >= @pYear+@pMonth)
				AND ISNULL(e.wInAmt,0) <> 0
				AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
				AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus ='I'))
			GROUP BY ag.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName, p.wYear, p.wMonth, e.wExpirePeriod,
					 m.wDrinkGrp, e.wCurrCode, m.wLocationGrp;
		-- Get Settle
		WITH cteCompany AS (
			SELECT c.wCompNo, c.wCName, cg.wCageCodeIn, cg.wCName AS wCageCName,
				(CASE WHEN c.wDrinkGrp = 0 THEN 1 ELSE 0 END) AS wShareValue,
				(CASE WHEN c.wDrinkGrp = 1 THEN 1 ELSE 0 END) AS wNonShareValue,
				c.wDrinkGrp, c.wLocationGrp
			FROM dbo.mCompany c
			INNER JOIN dbo.mCage cg
			ON cg.wCompNo = c.wCompNo
			WHERE @pCompNo = 0 OR c.wCompNo = @pCompNo
			AND cg.wCageCodeIn = @pCageCodeIn AND @pCageCodeIn =''
			),
			cteAllBFTran AS (
				SELECT ebt.RowID, ebt.wPeriodCodeIn, ebt.wExpirePeriod FROM dbo.eBFTran AS ebt
				UNION ALL
				SELECT vbt.RowID, vbt.wPeriodCodeIn, vbt.wExpirePeriod FROM arch.vwBFTran AS vbt
			),
			cteAllBFTranSettle AS
			(
				SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
				UNION ALL
				SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
			)
		INSERT INTO @sBFList
			SELECT  
					ag.wAgentCodeIn, 
					ag.wAgentCode, 
					ag.wCName AS wAgentName, 
					'' AS wCompName, 
					'' AS wCageCName,
					0 AS wInAmtShare, 
					0 AS wInAmt_wynn,
					0 AS wInAmtNonShare, 
					(ISNULL(bs.wAmount,0) * m.wShareValue) AS wTotSetAmtShare, 
					(ISNULL(bs.wAmount,0) * wSharePoint_Wynn ) AS wTotSetAmt_wynn,
					(ISNULL(bs.wAmount,0) * m.wNonShareValue) AS wTotSetAmtNonShare, 
					(ISNULL(bs.wAmount,0) * m.wShareValue * -1) AS wBalShare, 
					(ISNULL(bs.wAmount,0) * wSharePoint_Wynn ) AS wBal_wynn,
					(ISNULL(bs.wAmount,0) * m.wNonShareValue * -1) AS wBalNonShare, 
					p.wYear+p.wMonth AS wYearMth, 
					'', e.wRemark, 
					m.wDrinkGrp, 
					bf.wExpirePeriod AS wSortPeriod, 
					bs.wBFRID, 
					bs.wSettleRID, 
					ag.wAgentCode_Display, 
					e.wCurrCode, 
					m.wLocationGrp 
			FROM #sAllBFTran e 
				INNER JOIN cteAllBFTranSettle bs ON bs.wSettleRID = e.RowID
				INNER JOIN cteAllBFTran bf ON bf.RowID = bs.wBFRID
				INNER JOIN cteCompany m ON m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn
				INNER JOIN dbo.mSettlePeriod p ON e.wPeriodCodeIn = p.wPeriodCodeIn 
				INNER JOIN dbo.mSettlePeriod p1 ON e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				INNER JOIN dbo.mAgent ag ON e.wAgentCodeIn = ag.wAgentCodeIn
				LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (ag.wLineGrp, ag.wViewGrp)			
			WHERE e.wActionType!='' AND e.wItemGrp = 'DRINK' AND (m.wLocationGrp = @pLocationGrp or @pLocationGrp ='') 	
				  --AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn = @pAgentCodeIn OR ag.wAgentCode_Old = @pAgentCodeIn) 
				  AND (@pAgentCodeIn = '' OR ag.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				  --AND p1.wYear = @pYear AND p1.wMonth =@pMonth
				  AND (p1.wYear < @pYear OR (p1.wYear = @pYear AND p1.wMonth <=@pMonth))
				  AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
				  AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus ='I'));
		-- BF Drink Tran
			--WITH Company2 AS (
			--	SELECT wCompNo, wCName, 
			--		(CASE WHEN wDrinkGrp = 0 THEN 1 ELSE 0 END) AS wShareValue,
			--		(CASE WHEN wDrinkGrp = 1 THEN 1 ELSE 0 END) AS wNonShareValue,
			--		wDrinkGrp
			--	FROM mCompany 
			--	WHERE @pCompNo = 0 OR wCompNo = @pCompNo)
			--INSERT INTO @sBFList	
			--	SELECT ag.wAgentCodeIn, ag.wAgentCode, ag.wCName AS wAgentName, '' AS wCompName,
			--		SUM(ISNULL(e1.wInAmt,0) * wShareValue) AS wInAmtShare, 
			--		SUM(ISNULL(e1.wInAmt,0) * m.wNonShareValue) AS wInAmtNonShare,
			--		SUM(ISNULL(s.wTotSetAmt,0) * m.wShareValue) AS wTotSetAmtShare,
			--		SUM(ISNULL(s.wTotSetAmt,0) * m.wNonShareValue) AS wTotSetAmtNonShare,
			--		SUM((ISNULL(e1.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * wShareValue) AS wBalShare, 
			--		SUM((ISNULL(e1.wInAmt,0)- ISNULL(s.wTotSetAmt,0)) * wNonShareValue) AS wBalNonShare,
			--		p.wYear+p.wMonth AS wYearMth, e1.wExpirePeriod, '' AS wRemark, m.wDrinkGrp, 
			--		e1.wExpirePeriod AS wSortPeriod, 0, 0
			--	FROM (SELECT distinct wBFRID FROM @sBFList) e
			--	INNER JOIN eBFTran e1 ON e1.RowID = e.wBFRID 
			--	INNER JOIN mAgent ag ON ag.wAgentCodeIn = e1.wAgentCodeIn
			--	INNER JOIN Company2 m ON m.wCompNo = e1.wCompNo
			--	INNER JOIN mSettlePeriod p ON e1.wPeriodCodeIn = p.wPeriodCodeIn			
			--	LEFT JOIN
			--		(SELECT bs.wBFRID, SUM(bs.wAmount) AS wTotSetAmt 
			--		 FROM (SELECT distinct wBFRID FROM @sBFList) AS b 
			--			INNER JOIN eBFTranSettle bs ON bs.wBFRID = b.wBFRID
			--			INNER JOIN eBFTran m ON m.RowID = bs.wSettleRID
			--			INNER JOIN mSettlePeriod p ON p.wPeriodCodeIn = m.wPeriodCodeIn 					
			--		WHERE (wYear < @pYear OR (wYear = @pYear AND wMonth <@pMonth))
			--		GROUP BY bs.wBFRID 
			--		) AS s ON s.wBFRID = e.wBFRID 	
			--	GROUP BY ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, p.wYear, p.wMonth, e1.wExpirePeriod,
			--			 m.wDrinkGrp								  
	END
	-----------------------------------------------------------------------------------------
	SELECT 
			wAgentCode, 
			wAgentName, 
			wCompName, 
			wCageCName, 
			wInAmtShare, 
			wInAmt_wynn,
			wInAmtNonShare, 
			wTotSetAmtShare, 
			wTotSetAmt_wynn,
			wTotSetAmtNonShare,
	  	    wBalShare, 
			wBal_wynn,
		    wBalNonShare, 
		    wYearMth, 
		    wExpirePeriod, 
		    wRemark, 
		    wAgentCode_Display, 
		    wCurrCode, 
		    wLocationGrp 
		FROM @sBFList
		WHERE (@pExpirePeriod = '' OR wExpirePeriod = @pExpirePeriod)
		ORDER BY wLocationGrp, wAgentCode_Display, wDrinkGrp, wSortPeriod, wSettleRID

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
     IF OBJECT_ID('tempdb..#sAllBFTran') IS NOT NULL
		DROP TABLE #sAllBFTran

END
GO
