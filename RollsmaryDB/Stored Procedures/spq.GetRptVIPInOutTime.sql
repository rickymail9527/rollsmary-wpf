SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	VIP進出時間報表
*/
CREATE PROCEDURE [spq].[GetRptVIPInOutTime] (
    /*
		EXEC [spq].[GetRptVIPInOutTime] '2015-07-01','2015-10-30','',0
		Update 2018-03-23 OP#17491 Report : VIP 進出時間報表 加新欄位
	*/
    @pFromDT AS	 DATETIME2(7),
    @pToDT AS		 DATETIME2(7),
    @pAgentCodeIn AS VARCHAR(14),
    @pCompNo		 INT
)
AS
BEGIN
    SET NOCOUNT ON;

    /*For DBML*/
    --DECLARE @sRtn TABLE (
    --RowID			  BIGINT,
    --wAgentCodeIn	  VARCHAR(14),
    --wYearMth		  VARCHAR(6),
    --wInDateTime		  DATETIME2(7),
    --wOutDateTime	  DATETIME2(7),
    --wRollingKey		  DECIMAL(18, 4),
    --wCustWinLoss	  DECIMAL(18, 4),
    --wCurrCode		  VARCHAR(3),
    --wCompCName		  NVARCHAR(30),
    --wPlayType		  NVARCHAR(50),
    --wShowType		  NVARCHAR(3),
    --wAgentCode		  NVARCHAR(20),
    --wAgentCode_Old	  NVARCHAR(20),
    --wAgentCode_Display NVARCHAR(30),
    --wAgentCName		  NVARCHAR(92),
    --wAccountType	  NVARCHAR(50),
    --wIsCapital		  VARCHAR(1),
    --wAgentIdentity	  VARCHAR(20),
    --wMDBossCName	  NVARCHAR(72),
    --wIsDenyContact	  VARCHAR(1),
    --wFollowBy		  NVARCHAR(1000),
   -- wFollowByEName	  NVARCHAR(1000)
    --);
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE
	   @sCurYearMth VARCHAR(6);
	--@sUseArch	 VARCHAR(1) = 'N';

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDT;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


    CREATE TABLE #sRtn (
	   RowID			  BIGINT,
	   wAgentCodeIn	  VARCHAR(14),
	   wYearMth		  VARCHAR(6),
	   wInDateTime		  DATETIME2(7),
	   wOutDateTime	  DATETIME2(7),
	   wRollingKey		  DECIMAL(18, 4),
	   wCustWinLoss	  DECIMAL(18, 4),
	   wCurrCode		  VARCHAR(3),
	   wCompCName		  NVARCHAR(30),
	   wPlayType		  NVARCHAR(50),
	   wShowType		  NVARCHAR(3),
	   wAgentCode		  NVARCHAR(20),
	   wAgentCode_Old	  NVARCHAR(20),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCName		  NVARCHAR(92),
	   wAccountType	  NVARCHAR(50),
	   wIsCapital		  VARCHAR(1),
	   wAgentIdentity	  VARCHAR(20),
	   wMDBossCName	  NVARCHAR(72),
	   wIsDenyContact	  VARCHAR(1),
	   wFollowBy		  NVARCHAR(1000),
	   wFollowByEName	  NVARCHAR(1000)
    );

    SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(95);
    --SET @sUseArch = dbo.fnGetUseArch(@pFromDT);


    WITH cteAllRollTran AS
    (
	   SELECT
		  ert.RowID,
		  ert.wTranNo,
		  ert.wCompNo,
		  ert.wAgentCodeIn,
		  ert.wInDateTime,
		  ert.wOutDateTime,
		  ert.wRollingKey,
		  ert.wCustWinLoss,
		  ert.wCurrCode,
		  ert.wPeriodCodeIn,
		  ert.wTelbSessionID,
		  ert.wShowType,
		  ert.wRefNoOperate
	   FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  vrt.RowID,
		  vrt.wTranNo,
		  vrt.wCompNo,
		  vrt.wAgentCodeIn,
		  vrt.wInDateTime,
		  vrt.wOutDateTime,
		  vrt.wRollingKey,
		  vrt.wCustWinLoss,
		  vrt.wCurrCode,
		  vrt.wPeriodCodeIn,
		  vrt.wTelbSessionID,
		  vrt.wShowType,
		  vrt.wRefNoOperate
	   FROM arch.vwRollTran AS vrt
	   WHERE @sUseArchRollTran = 'Y'
    )
    SELECT
	   atr.RowID,
	   atr.wTranNo,
	   atr.wCompNo,
	   atr.wAgentCodeIn,
	   msp.wYear + msp.wMonth AS wYearMth,
	   atr.wInDateTime,
	   atr.wOutDateTime,
	   --ISNULL(atr.wRollingKey * ISNULL(mcp.wFxRate, 1), 0) AS wRollingKey,
	   --ISNULL(atr.wCustWinLoss * ISNULL(mcp.wFxRate, 1), 0) AS wCustWinLoss,
	   atr.wRollingKey,
	   atr.wCustWinLoss,
	   atr.wCurrCode,
	   IIF(ISNULL(atr.wTelbSessionID, 0) > 0, 'TEL', 'LIVE') AS wPlayType,
	   IIF(ISNULL(atr.wShowType, '') IN ('', 'BX', 'E'), 'A', IIF(atr.wShowType = 'BE', 'B', atr.wShowType)) AS wShowType,
	   atr.wRefNoOperate,
	   atr.wTelbSessionID
    INTO #sRollData
    FROM cteAllRollTran AS atr
    INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = atr.wPeriodCodeIn
    --LEFT JOIN dbo.mCurrencyPeriod AS mcp ON mcp.wType = 'MONTH'
    --								AND mcp.wYearMth = (msp.wYear + msp.wMonth)
    --								AND mcp.wToCurrCode = 'HKD'
    --								AND mcp.wCurrCode = atr.wCurrCode
    WHERE (   ISNULL(@pFromDT, '') = ''
		    OR atr.wInDateTime >= @pFromDT
		)
		AND (   ISNULL(@pToDT, '') = ''
			   OR atr.wInDateTime <= @pToDT
		    )
		AND (   ISNULL(@pAgentCodeIn, '') = ''
			   OR atr.wAgentCodeIn = @pAgentCodeIn
		    )
		AND (   ISNULL(@pCompNo, 0) = 0
			   OR atr.wCompNo = @pCompNo
		    );

    WITH cteAgentIdentity AS
    (
	   SELECT DISTINCT mai.wAgentCodeIn FROM dbo.mAgentIdentity AS mai WHERE mai.wType = 'DENY_CONTACT' AND mai.wValue = 'Y'
    )
    SELECT
	   srd.RowID,
	   srd.wAgentCodeIn,
	   srd.wYearMth,
	   srd.wInDateTime,
	   srd.wOutDateTime,
	   srd.wRollingKey,
	   srd.wCustWinLoss,
	   srd.wCurrCode,
	   mc.wCName AS wCompCName,
	   pt.wTitle AS wPlayType,
	   IIF(srd.wShowType <> 'BG', (srd.wShowType + IIF(srd.wPlayType = 'TEL', N'電', '') + IIF(ISNULL(srd.wRefNoOperate, '') <> '', N'營', '')), srd.wShowType) AS wShowType,
	   ma.wAgentCode,
	   ma.wAgentCode_Old,
	   ma.wAgentCode_Display,
	   ma.wCName + IIF(ISNULL(ma.wNickName, '') <> '', '(' + ma.wNickName + ')', '') AS wAgentCName,
	   mlu.wTitle AS wAccountType,
	   fgail.wIsCapital,
	   fgail.wAgentIdentity,
	   ISNULL(mdboss.wCName + IIF(ISNULL(mdboss.wNickName, '') <> '', '(' + mdboss.wNickName + ')', ''), '') AS wMDBossCName,
	   IIF(ai.wAgentCodeIn IS NOT NULL, 'Y', 'N') AS wIsDenyContact
    INTO #sTmpResult
    FROM #sRollData AS srd
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = srd.wAgentCodeIn
    LEFT JOIN dbo.fnGetAgentIdentityLst('') AS fgail ON fgail.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN dbo.mAgent AS mdboss ON ma.wAgentCodeIn = mdboss.wUpLvlAgentCodeIn
							   AND mdboss.wAuthIdentity = 'MDBOSS'
							   AND mdboss.wType = 'AUTH'
							   AND mdboss.wStatus = 'A'
    LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
    LEFT JOIN dbo.mLookUp AS mlu ON mlu.wType = 'AGENT_ACCT_TYPE'
							 AND mlu.wCode = ma.wAccountType
    LEFT JOIN dbo.mLookUp AS pt ON pt.wType = 'PLAYTYPE'
							AND pt.wCode = srd.wPlayType
    LEFT JOIN cteAgentIdentity AS ai ON ai.wAgentCodeIn = ma.wAgentCodeIn;

    SELECT
	   msp.wYear,
	   msp.wMonth,
	   (IIF(msp.wYear + msp.wMonth = @sCurYearMth, '', msp.wYear + msp.wMonth)) AS wYearMth
    INTO #sYearMthLst
    FROM dbo.mSettlePeriod AS msp
    WHERE ((	ISNULL(@pFromDT, '') = ''
			OR (msp.wEndDateTime >= @pFromDT)
		 )
		 AND (   ISNULL(@pToDT, '') = ''
			    OR (msp.wStartDateTime <= @pToDT)
		 )
		)
		AND msp.wCompNo = 95;

    WITH cteData AS
    (
	   SELECT
		  maf.wAgentCodeIn,
		  IIF(ym.wYearMth = '', @sCurYearMth, ym.wYearMth) AS wYearMth,
		  '[' + mt.wName + ']:' AS wTeamName,
		  '[' + mu.wCName + ']' AS wUsrCName,
		  '[' + mu.wName + ']' AS wUsrEName,
		   mafd.wIsMainInCharge
	   FROM #sYearMthLst AS ym
	   INNER JOIN dbo.mTeam AS mt ON mt.wYearMth = ym.wYearMth
	   INNER JOIN dbo.mAgentFollow AS maf ON maf.wTeamRid = mt.wOrgRID
									 AND maf.wYearMth = ym.wYearMth
	   INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.wOrgRID
										AND mafd.wYearMth = ym.wYearMth
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = mafd.wUsrRid
	   INNER JOIN dbo.mDepartment AS md ON md.RowID = mt.wDeptRID
	   WHERE mt.wStatus = 'A'
		    AND maf.wStatus = 'A'
		    AND mafd.wStatus = 'A'
		    AND md.wCode = 'HOUSEKEEPER'
    )
    SELECT * INTO #sFollowLst FROM cteData;

    --SELECT * FROM #sFollowLst AS sfl WHERE sfl.wAgentCodeIn = '1000010250';

    SELECT DISTINCT
	   d.wAgentCodeIn,
	   d.wYearMth,
	    STUFF((   SELECT DISTINCT
				  ', ' + d2.wTeamName + (   SELECT 
										  '' + st.wUsrCName
									   FROM #sFollowLst AS st
									   WHERE st.wAgentCodeIn = d.wAgentCodeIn
										    AND st.wTeamName = d2.wTeamName
										    AND st.wYearMth = d2.wYearMth
									   Group by st.wUsrCName, wIsMainInCharge
									   ORDER BY wIsMainInCharge desc

									   FOR XML PATH('')
								    )
			   FROM #sFollowLst AS d2
			   WHERE d2.wAgentCodeIn = d.wAgentCodeIn
				    AND d2.wYearMth = d.wYearMth
			   FOR XML PATH('')
		    ), 1, 2, ''
		   ) AS wFollowBy,
	  STUFF((   SELECT DISTINCT
				  ', ' + d2.wTeamName + (   SELECT 
										  '' + st.wUsrEName
									   FROM #sFollowLst AS st
									   WHERE st.wAgentCodeIn = d.wAgentCodeIn
										    AND st.wTeamName = d2.wTeamName
										    AND st.wYearMth = d2.wYearMth
									  Group by st.wUsrEName, wIsMainInCharge
									  ORDER BY wIsMainInCharge desc
									   FOR XML PATH('')
									  

								    )
			   FROM #sFollowLst AS d2
			   WHERE d2.wAgentCodeIn = d.wAgentCodeIn
				    AND d2.wYearMth = d.wYearMth
			   FOR XML PATH('')
		    ), 1, 2, ''
		   ) AS wFollowByEName
    INTO #sTeamAndMember
    FROM #sFollowLst AS d;

    INSERT INTO #sRtn
    SELECT
	   tr.RowID,
	   tr.wAgentCodeIn,
	   tr.wYearMth,
	   tr.wInDateTime,
	   tr.wOutDateTime,
	   tr.wRollingKey,
	   tr.wCustWinLoss,
	   tr.wCurrCode,
	   tr.wCompCName,
	   tr.wPlayType,
	   tr.wShowType,
	   tr.wAgentCode,
	   tr.wAgentCode_Old,
	   tr.wAgentCode_Display,
	   tr.wAgentCName,
	   tr.wAccountType,
	   tr.wIsCapital,
	   tr.wAgentIdentity,
	   tr.wMDBossCName,
	   tr.wIsDenyContact,
	   ISNULL(stam.wFollowBy, '') AS wFollowBy,
	   ISNULL(stam.wFollowByEName, '') AS wFollowByEName
    FROM #sTmpResult AS tr
    LEFT JOIN #sTeamAndMember AS stam ON stam.wAgentCodeIn = tr.wAgentCodeIn
								 AND stam.wYearMth = tr.wYearMth;

    SELECT * FROM #sRtn AS sr;


    IF OBJECT_ID('tempdb..#sFollowLst') IS NOT NULL
	   DROP TABLE #sFollowLst;
    IF OBJECT_ID('tempdb..#sYearMthLst') IS NOT NULL
	   DROP TABLE #sYearMthLst;
    IF OBJECT_ID('tempdb..#sRollData') IS NOT NULL
	   DROP TABLE #sRollData;
    IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
	   DROP TABLE #sTmpResult;
    IF OBJECT_ID('tempdb..#sTeamAndMember') IS NOT NULL
	   DROP TABLE #sTeamAndMember;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	   DROP TABLE #sRtn;

END;
GO
