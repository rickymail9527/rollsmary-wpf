SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [vipRpt].[GetVIPInOutTime_VIP](
	@pAgendCodeIn AS varchar(14) = NULL,
	@pYearMth AS VARCHAR(6) = NULL,
	@pFromInDateTime AS datetime2(7) = NULL,
	@pToInDateTime AS datetime2(7) = NULL,
	@pFromOutDateTime AS datetime2(7) = NULL,
	@pToOutDateTime AS datetime2(7) = NULL,
	@pCompNo AS INT = 0,
	@pShowType AS VARCHAR(3) = NULL
)
AS
    DECLARE
	   @sCurYearMth VARCHAR(6);
/*
	exec [spq].[GetVIPInOutTime_VIP]
	exec [spq].[GetVIPInOutTime_VIP] 1600029891
	exec [spq].[GetVIPInOutTime_VIP] 1600029891,'201210'
	exec [spq].[GetVIPInOutTime_VIP] 1600029891,'201210',null,'2013-04-19 10:00:40.5830000'
	exec [spq].[GetVIPInOutTime_VIP] 1600029891,'201210',null,'2013-04-19 10:00:40.5830000','2013-04-19 11:00:40.5830000',null,21,'A'
*/
    SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(95);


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
		  ert.wRefNoOperate,
		  ert.wRefNoBPlay
	   FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   WHERE 
			(@pAgendCodeIn IS NULL OR ert.wAgentCodeIn = @pAgendCodeIn) AND
			((@pFromInDateTime IS NULL OR @pToInDateTime IS NULL) OR ert.wInDateTime BETWEEN @pFromInDateTime AND @pToInDateTime) AND
			((@pFromOutDateTime IS NULL OR @pToOutDateTime IS NULL) OR ert.wOutDateTime BETWEEN @pFromOutDateTime AND @pToOutDateTime) AND
			(@pCompNo = 0 OR ert.wCompNo = @pCompNo) --AND
			--(@pShowType IS NULL OR ert.wShowType = @pShowType)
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
		  vrt.wRefNoOperate,
		  vrt.wRefNoBPlay
	   FROM arch.vwRollTran AS vrt
	   WHERE 
			(@pAgendCodeIn IS NULL OR vrt.wAgentCodeIn = @pAgendCodeIn) AND
			((@pFromInDateTime IS NULL OR @pToInDateTime IS NULL) OR vrt.wInDateTime BETWEEN @pFromInDateTime AND @pToInDateTime) AND
			((@pFromOutDateTime IS NULL OR @pToOutDateTime IS NULL) OR vrt.wOutDateTime BETWEEN @pFromOutDateTime AND @pToOutDateTime) AND
			(@pCompNo IS NULL OR vrt.wCompNo = @pCompNo) --AND
			--(@pShowType IS NULL OR vrt.wShowType = @pShowType)
    ),
	cteRollData AS(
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
	   atr.wRefNoBPlay,
	   atr.wTelbSessionID
    FROM cteAllRollTran AS atr
    INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = atr.wPeriodCodeIn 
	WHERE 
		 (@pYearMth IS NULL OR msp.wYear + msp.wMonth = @pYearMth) 
		-- AND (@pShowType IS NULL OR atr.wShowType = @pShowType)
    ),
	cteAgentIdentity AS
    (
	   SELECT DISTINCT mai.wAgentCodeIn FROM dbo.mAgentIdentity AS mai WHERE mai.wType = 'DENY_CONTACT' AND mai.wValue = 'Y'
    ),
	cteRefBPlay AS 
	(
		SELECT rd.wRefNoBPlay, rd.wAgentCodeIn, bta.wRatio
		FROM cteRollData rd 
		INNER JOIN eBPlayTran bt 
		ON bt.wRefNo = rd.wRefNoBPlay
		INNER JOIN eBPlayTranAgent bta
		ON bta.wBPlayTranRID = bt.RowID AND bta.wAgentCodeIn = rd.wAgentCodeIn
	),
	 cteTmpResult AS
	(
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
	   IIF(ai.wAgentCodeIn IS NOT NULL, 'Y', 'N') AS wIsDenyContact,
	   srd.wRefNoBPlay,
	   rb.wRatio
    
    FROM cteRollData AS srd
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
    LEFT JOIN cteAgentIdentity AS ai ON ai.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteRefBPlay AS rb ON rb.wAgentCodeIn = ma.wAgentCodeIn 
							AND rb.wRefNoBPlay = srd.wRefNoBPlay
	
	),
	cteYearMthLst AS (
    SELECT
	   msp.wYear,
	   msp.wMonth,
	   (IIF(msp.wYear + msp.wMonth = @sCurYearMth, '', msp.wYear + msp.wMonth)) AS wYearMth
    
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95
		),

    cteData AS
    (
	   SELECT
		  maf.wAgentCodeIn,
		  IIF(ym.wYearMth = '', @sCurYearMth, ym.wYearMth) AS wYearMth,
		  '[' + mt.wName + ']:' AS wTeamName,
		  '[' + mu.wCName + ']' AS wUsrCName,
		  '[' + mu.wName + ']' AS wUsrEName,
		   mafd.wIsMainInCharge
	   FROM cteYearMthLst AS ym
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
    ),
	cteTeamAndMember AS (
   

    SELECT DISTINCT
	   d.wAgentCodeIn,
	   d.wYearMth,
	   STUFF((   SELECT DISTINCT
				  ', ' + d2.wTeamName + (   SELECT 
										  '' + st.wUsrCName
									   FROM cteData AS st
									   WHERE st.wAgentCodeIn = d.wAgentCodeIn
										    AND st.wTeamName = d2.wTeamName
										    AND st.wYearMth = d2.wYearMth
									   Group by st.wUsrCName, wIsMainInCharge
									   ORDER BY wIsMainInCharge desc

									   FOR XML PATH('')
								    )
			   FROM cteData AS d2
			   WHERE d2.wAgentCodeIn = d.wAgentCodeIn
				    AND d2.wYearMth = d.wYearMth
			   FOR XML PATH('')
		    ), 1, 2, ''
		   ) AS wFollowBy,
	  STUFF((   SELECT DISTINCT
				  ', ' + d2.wTeamName + (   SELECT 
										  '' + st.wUsrEName
									   FROM cteData AS st
									   WHERE st.wAgentCodeIn = d.wAgentCodeIn
										    AND st.wTeamName = d2.wTeamName
										    AND st.wYearMth = d2.wYearMth
									  Group by st.wUsrEName, wIsMainInCharge
									  ORDER BY wIsMainInCharge desc
									   FOR XML PATH('')
								    )
			   FROM cteData AS d2
			   WHERE d2.wAgentCodeIn = d.wAgentCodeIn
				    AND d2.wYearMth = d.wYearMth
			   FOR XML PATH('')
		    ), 1, 2, ''
		   ) AS wFollowByEName
    FROM cteData AS d
	)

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
	   ISNULL(stam.wFollowByEName, '') AS wFollowByEName,
	   tr.wRefNoBPlay,
	   tr.wRatio
    FROM cteTmpResult AS tr
    LEFT JOIN cteTeamAndMember AS stam ON stam.wAgentCodeIn = tr.wAgentCodeIn
								 AND stam.wYearMth = tr.wYearMth
	WHERE
		(@pShowType IS NULL OR tr.wShowType = @pShowType)
GO
