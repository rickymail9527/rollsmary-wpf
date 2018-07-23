SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDContactNotes] (
    /*	
		版面:MD戶口接觸報表  --(OP#15849,R#42804)

		declare @sCompNoXML xml
				set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="53"/></DataSet>')
		declare @sCageXML xml
				set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="5300000001"/></DataSet>')

		EXEC spq.GetRptMDContactNotes 
		@pCompNoXML = @sCompNoXML,
		@pCageXML = @sCageXML,
		@pFromDate = '20180301', -- datetime
		@pToDate = '20180314', -- datetime
		@pLineGrp = N'' -- nvarchar(10)
	*/
    @pCompNoXML AS XML,
    @pCageXML AS   XML,
    @pFromDate	    DATETIME2(7) = NULL,
    @pToDate	    DATETIME2(7) = NULL,
    @pLineGrp	    NVARCHAR(10)
)
AS
--DECLARE @pCompNoXML XML;
--SET @pCompNoXML = CONVERT(XML, N'<DataSet><Record wCompNo="10"/><Record wCompNo="53"/></DataSet>');
--DECLARE @pCageXML XML;
--SET @pCageXML = CONVERT(XML, N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="5300000001"/></DataSet>');

--DECLARE
--    @pFromDate DATETIME2(7) = NULL,
--    @pToDate	DATETIME2(7) = NULL,
--    @pLineGrp	NVARCHAR(10);

--SET @pFromDate = '2018-03-01'; -- datetime
--SET @pToDate = '2018-03-14'; -- datetime
--SET @pLineGrp = N''; -- nvarchar(10)
BEGIN
    SET NOCOUNT ON;

    /*for dbml*/
    --DECLARE @sRtn TABLE (
    --wAgentCodeIn		VARCHAR(14),
    --wAgentCode			NVARCHAR(20),
    --wAgentCode_Old		NVARCHAR(20),
    --wAgentCName			NVARCHAR(30),
    --wNickName			NVARCHAR(40),
    --wAgentTypeTitle		NVARCHAR(50),
    --wMarkerLevelTypeTitle NVARCHAR(50),
    --wInDateTime			DATETIME2(7),
    --wCapitalAmount		DECIMAL(22, 4),
    --wCompCName			NVARCHAR(30),
    --wLocationGrpName		NVARCHAR(50),
    --wHasOnSiteContactBy	VARCHAR(3),
    --wHasFollowBy		VARCHAR(3),
    --wOnSiteContactByCName NVARCHAR(30),
    --wMDTranFollowTitle	NVARCHAR(50),
    --wFollowByTeamName	NVARCHAR(40),
    --wFollowByCName		NVARCHAR(30)
    --);
    --SELECT * FROM @sRtn AS sr; RETURN;

    DECLARE
	   @sDocHandle INT,
	   @sNow		DATETIME2 = dbo.fnUTC8Now();

    CREATE TABLE #sCompList (
	   wCompNo INT,
	   wCName	 NVARCHAR(30)
    );

    CREATE TABLE #sCageList (wCageCodeIn VARCHAR(14));

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;

    INSERT INTO #sCompList (wCompNo) SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1)WITH (wCompNo INT);

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;

    INSERT INTO #sCageList (wCageCodeIn)
    SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1)WITH (wCageCodeIn VARCHAR(14));

    DELETE FROM #sCompList WHERE wCompNo = '';
    DELETE FROM #sCageList WHERE wCageCodeIn = '';

    --Handle No Cage Input
    IF NOT EXISTS (SELECT 1 FROM #sCageList WHERE wCageCodeIn != '')
    BEGIN
	   INSERT INTO #sCageList
	   SELECT DISTINCT ca.wCageCodeIn FROM dbo.mCage ca INNER JOIN #sCompList sc ON sc.wCompNo = ca.wCompNo;
    END;

    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate);

    DECLARE @sCurYearMth VARCHAR(6);

    SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(95); -- int

    CREATE TABLE #sMDAgentLst (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt		 DATETIME2(7)
    );

    INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

    ;WITH cteAllRollTran AS
    (
	   SELECT
		  r.RowID,
		  r.wTranNo,
		  r.wAgentCodeIn,
		  r.wCompNo,
		  r.wCageCodeIn,
		  r.wInDateTime,
		  r.wDate,
		  r.wPeriodCodeIn,
		  r.wRollingKey
	   FROM arch.vwRollTran AS r WITH (NOLOCK)
	   INNER JOIN #sCompList c ON c.wCompNo = r.wCompNo
	   INNER JOIN #sCageList cl ON cl.wCageCodeIn = r.wCageCodeIn
	   WHERE @sUseArch = 'Y'
		    AND (	  @pFromDate IS NULL
				  OR r.wInDateTime >= @pFromDate
			   )
		    AND (	  @pToDate IS NULL
				  OR r.wInDateTime <= @pToDate
			   )
	   UNION ALL
	   SELECT
		  r.RowID,
		  r.wTranNo,
		  r.wAgentCodeIn,
		  r.wCompNo,
		  r.wCageCodeIn,
		  r.wInDateTime,
		  r.wDate,
		  r.wPeriodCodeIn,
		  r.wRollingKey
	   FROM dbo.eRollTran AS r WITH (NOLOCK)
	   INNER JOIN #sCompList c ON c.wCompNo = r.wCompNo
	   INNER JOIN #sCageList cl ON cl.wCageCodeIn = r.wCageCodeIn
	   WHERE (   @pFromDate IS NULL
			   OR r.wInDateTime >= @pFromDate
		    )
		    AND (	  @pToDate IS NULL
				  OR r.wInDateTime <= @pToDate
			   )
    )
    SELECT r.* INTO #sAllRollTran FROM cteAllRollTran AS r;

    WITH cteAllMDContactNotes AS
    (
	   SELECT
		  vmcn.RowID,
		  vmcn.wRollTranNo,
		  vmcn.wOnSiteContactBy,
		  vmcn.wFollowBy
	   FROM arch.vwMDContactNotes AS vmcn WITH (NOLOCK)
	   WHERE @sUseArch = 'Y'
	   UNION ALL
	   SELECT
		  mdcn.RowID,
		  mdcn.wRollTranNo,
		  mdcn.wOnSiteContactBy,
		  mdcn.wFollowBy
	   FROM dbo.eMDContactNotes AS mdcn WITH (NOLOCK)
    ),
	    cteAllMDContactNotesDtl AS
    (
	   SELECT
		  RowID,
		  wMDContactNotesRid,
		  wCategory,
		  wValue,
		  wOption
	   FROM arch.vwMDContactNotesDtl WITH (NOLOCK)
	   WHERE @sUseArch = 'Y'
		    AND wCategory = 'MD_TRANFOLLOW'
		    AND wValue = 'Y'
	   UNION ALL
	   SELECT
		  RowID,
		  wMDContactNotesRid,
		  wCategory,
		  wValue,
		  wOption
	   FROM dbo.eMDContactNotesDtl WITH (NOLOCK)
	   WHERE wCategory = 'MD_TRANFOLLOW'
		    AND wValue = 'Y'
    )
    SELECT
	   cn.wRollTranNo,
	   cn.wOnSiteContactBy,
	   cn.wFollowBy,
	   cnd.wCategory,
	   cnd.wValue,
	   cnd.wOption
    INTO #sTmpAllMDContactNotes
    FROM #sAllRollTran AS sart
    INNER JOIN cteAllMDContactNotes AS cn ON cn.wRollTranNo = sart.wTranNo
    LEFT JOIN cteAllMDContactNotesDtl AS cnd ON cnd.wMDContactNotesRid = cn.RowID;

    WITH cteAgentFollow AS
    (
	   SELECT
		  sart.wTranNo AS wRollTranNo,
		  mf.wAgentCodeIn,
		  mt.wName AS wTeamName,
		  mfd.wUsrRid
	   --mu.wCName AS wUsrCName
	   FROM #sAllRollTran AS sart
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = sart.wPeriodCodeIn
	   INNER JOIN dbo.mAgentFollow mf ON mf.wAgentCodeIn = sart.wAgentCodeIn
								  AND mf.wStatus = 'A'
								  AND ((	 @sCurYearMth <= (msp.wYear + msp.wMonth)
										 AND mf.wYearMth = ''
									  )
									  OR (mf.wYearMth = (msp.wYear + msp.wMonth))
									 )
	   INNER JOIN dbo.mAgentFollowDtl mfd ON mf.wOrgRID = mfd.wAgentFollowRid
									 AND mfd.wStatus = 'A'
									 AND ((	@sCurYearMth <= (msp.wYear + msp.wMonth)
											AND mfd.wYearMth = ''
										 )
										 OR (mfd.wYearMth = (msp.wYear + msp.wMonth))
										)
	   INNER JOIN dbo.mTeam mt ON mt.wOrgRID = mf.wTeamRid
							AND mt.wStatus = 'A'
							AND ((   @sCurYearMth <= (msp.wYear + msp.wMonth)
								    AND mt.wYearMth = ''
								)
								OR (mt.wYearMth = (msp.wYear + msp.wMonth))
							    )
							AND mfd.RowID IS NOT NULL
	   INNER JOIN dbo.mDepartment AS md ON md.RowID = mf.wDeptRid
								    AND md.wCode = 'DEVELOP'
	   INNER JOIN dbo.mUsr AS mu ON mfd.wUsrRid = mu.RowID
    )
    SELECT * INTO #sAgentFollow FROM cteAgentFollow;

    --SELECT * FROM #sAgentFollow AS saf;

    WITH cteFilterAllRollTran AS
    (
	   SELECT
		  art.RowID,
		  art.wTranNo,
		  art.wAgentCodeIn,
		  art.wCompNo,
		  art.wCageCodeIn,
		  art.wInDateTime,
		  art.wDate,
		  (msp.wYear + msp.wMonth) AS wYearMth,
		  art.wRollingKey
	   FROM #sAllRollTran art
	   LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = art.wAgentCodeIn
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = art.wPeriodCodeIn
	   INNER JOIN #sCompList c ON c.wCompNo = art.wCompNo
	   INNER JOIN #sCageList cl ON cl.wCageCodeIn = art.wCageCodeIn
	   WHERE (   @pFromDate IS NULL
			   OR art.wInDateTime >= @pFromDate
		    )
		    AND (	  @pToDate IS NULL
				  OR art.wInDateTime <= @pToDate
			   )
		    AND (	  @pLineGrp = ''
				  OR a.wLineGrp = @pLineGrp
				  OR a.wViewGrp = @pLineGrp
			   )
    )	    
    SELECT
	   rt.wAgentCodeIn,
	   rt.wInDateTime,
	   ISNULL(rt.wRollingKey, 0) AS wCapitalAmount,
	   IIF(ISNULL(amcn.wOnSiteContactBy, 0) <> 0, 'YES', 'NO') AS wHasOnSiteContactBy,
	   IIF(ISNULL(amcn.wFollowBy, 0) <> 0, 'YES', 'NO') AS wHasFollowBy,
	   rt.wCompNo,
	   amcn.wFollowBy,
	   rt.wDate,
	   amcn.wOnSiteContactBy,
	   lutf.wTitle AS wOption,
	   rt.wTranNo AS wRollTranNo,
	   rt.wYearMth
    INTO #sMDContactNotes
    FROM cteFilterAllRollTran rt
    LEFT JOIN #sTmpAllMDContactNotes amcn ON amcn.wRollTranNo = rt.wTranNo
    --LEFT JOIN cteAllMDContactNotesDtl amcnd ON amcnd.wMDContactNotesRid = amcn.RowID
				--					  AND amcnd.wCategory = 'MD_TRANFOLLOW'
				--					  AND amcnd.wValue = 'Y'
    LEFT JOIN dbo.mLookUp lutf ON lutf.wType = 'MD_TRANFOLLOW'
						    AND lutf.wCode = amcn.wOption
						    AND lutf.wActive = 'Y';

    --SELECT * FROM #sMDContactNotes AS smcn;

    SELECT DISTINCT
	   --mdt.wRollTranNo,
	   mdt.wAgentCodeIn,
	   ma.wAgentCode,
	   ma.wAgentCode_Old,
	   ma.wCName AS wAgentCName,
	   ma.wNickName,
	   lu.wTitle AS wAgentTypeTitle,
	   mlu.wTitle AS wMarkerLevelTypeTitle,
	   mdt.wInDateTime,
	   mdt.wCapitalAmount,
	   mc.wCName AS wCompCName,
	   vc.wTitle AS wLocationGrpName,
	   mdt.wHasOnSiteContactBy,
	   mdt.wHasFollowBy,
	   mu.wCName AS wOnSiteContactByCName,
	   STUFF((SELECT ',' + smcn.wOption FROM #sMDContactNotes AS smcn WHERE smcn.wRollTranNo = mdt.wRollTranNo FOR XML PATH('')), 1, 1, '') AS wMDTranFollowTitle,
	   saf.wTeamName AS wFollowByTeamName,
	   muf.wCName AS wFollowByCName
    FROM #sMDContactNotes AS mdt
    INNER JOIN #sMDAgentLst AS smal ON smal.wAgentCodeIn = mdt.wAgentCodeIn
    LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mdt.wAgentCodeIn
    LEFT JOIN dbo.mAgentExt me ON me.wAgentCodeIn = mdt.wAgentCodeIn
    LEFT JOIN dbo.mCompany mc ON mc.wCompNo = mdt.wCompNo
    LEFT JOIN dbo.vwCountry vc ON vc.wLocationGrp = mc.wLocationGrp
    LEFT JOIN #sAgentFollow AS saf ON saf.wRollTranNo = mdt.wRollTranNo
    --AND mdt.wFollowBy = saf.wUsrRid
    LEFT JOIN dbo.mUsr mu ON mu.RowID = mdt.wOnSiteContactBy
    LEFT JOIN dbo.mUsr muf ON muf.RowID = saf.wUsrRid
    LEFT JOIN dbo.mLookUp lu ON lu.wType = 'AGENTTYPE'
						  AND lu.wCode = ma.wAgentType
						  AND lu.wActive = 'Y'
    LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'MarketLevelType'
						   AND mlu.wCode = me.wMarketLevelType
						   AND mlu.wActive = 'Y';
    /*	
		SELECT rt.wAgentCodeIn, ma.wAgentCode, ma.wCName AS wAgentCName, ma.wNickName,lu.wTitle AS wAgentTypeTitle, mlu.wTitle AS wMarkerLevelTypeTitle, rt.wInDateTime,
			   ISNULL(apnt.wAmount,0) AS wCapitalAmount, mc.wCName AS wCompCName, vc.wTitle AS wLocationGrpName,
			   IIF(ISNULL(amcn.wOnSiteContactBy,0) <> 0,'YES','NO') AS wHasOnSiteContactBy, IIF(ISNULL(amcn.wFollowBy,0) <> 0,'YES','NO') AS wHasFollowBy,
			   mu.wCName AS wOnSiteContactByCName, lutf.wTitle AS wMDTranFollowTitle, mt.wName AS wFollowByTeamName, muf.wCName AS wFollowByCName
		FROM cteFilterAllRollTran rt
		LEFT JOIN cteAllPlaceNotifyTran apnt ON apnt.wRollTranRID = rt.RowID
		LEFT JOIN cteAllMDContactNotes amcn ON amcn.wRollTranNo = rt.wTranNo
		LEFT JOIN cteAllMDContactNotesDtl amcnd ON amcnd.wMDContactNotesRid = amcn.RowID AND amcnd.wCategory = 'MD_TRANFOLLOW' AND amcnd.wValue = 'Y'
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt me ON me.wAgentCodeIn = rt.wAgentCodeIn 
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = rt.wCompNo
		LEFT JOIN dbo.vwCountry vc ON vc.wLocationGrp = mc.wLocationGrp
		LEFT JOIN dbo.mAgentFollowDtl mfd ON mfd.wUsrRid = amcn.wFollowBy AND mfd.wStatus = 'A' AND ((FORMAT(rt.wDate,'yyyyMM') >= FORMAT(@sNow, 'yyyyMM') AND mfd.wYearMth = '') OR (FORMAT(rt.wDate,'yyyyMM') < FORMAT(@sNow, 'yyyyMM') AND mfd.wYearMth = FORMAT(rt.wDate,'yyyyMM')))
		LEFT JOIN dbo.mAgentFollow mf ON mf.wOrgRID = mfd.wAgentFollowRid AND ma.wStatus = 'A' AND ((FORMAT(rt.wDate,'yyyyMM') >= FORMAT(@sNow, 'yyyyMM') AND mf.wYearMth = '') OR (FORMAT(rt.wDate,'yyyyMM') < FORMAT(@sNow, 'yyyyMM') AND mf.wYearMth = FORMAT(rt.wDate,'yyyyMM')))
		LEFT JOIN dbo.mTeam mt ON mt.RowID = mf.wTeamRid
		LEFT JOIN dbo.mUsr mu ON mu.RowID = amcn.wOnSiteContactBy
		LEFT JOIN dbo.mUsr muf ON muf.RowID = amcn.wFollowBy
		LEFT JOIN dbo.mLookUp lu ON lu.wType = 'AGENTTYPE' AND lu.wCode = ma.wAgentType AND lu.wActive = 'Y'
		LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'MarketLevelType' AND mlu.wCode = me.wMarketLevelType AND mlu.wActive = 'Y'
		LEFT JOIN dbo.mLookUp lutf ON lutf.wType = 'MD_TRANFOLLOW' AND lutf.wCode = amcnd.wOption AND lutf.wActive = 'Y'
		*/
    IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
	   DROP TABLE #sCompList;
    IF OBJECT_ID('tempdb..#sMDContactNotes') IS NOT NULL
	   DROP TABLE #sMDContactNotes;
    IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
	   DROP TABLE #sAllRollTran;
    IF OBJECT_ID('tempdb..#sAgentFollow') IS NOT NULL
	   DROP TABLE #sAgentFollow;
    IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst;
    IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
	   DROP TABLE #sCompList;
    IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
	   DROP TABLE #sCageList;
    IF OBJECT_ID('tempdb..#sTmpAllMDContactNotes') IS NOT NULL
	   DROP TABLE #sTmpAllMDContactNotes;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;





GO
