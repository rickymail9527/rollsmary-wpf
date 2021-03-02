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
		@pToDate = '20180914', -- datetime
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
 --  DECLARE @sRtn TABLE (
 --  [wAgentCodeIn] varchar(14), 
	--[wAgentCode] nvarchar(20), 
	--[wAgentCode_Old] nvarchar(20), 
	--[wAgentCName] nvarchar(50), 
	--[wNickName] nvarchar(40), 
	--[wAgentTypeTitle] nvarchar(50), 
	--[wMarkerLevelTypeTitle] nvarchar(50), 
	--[wAccountTypeName] nvarchar(50),
	--[wInDateTime] datetime2(7), 
	--[wOutDateTime] datetime2(7), 
	--[wDuration] int, 
	--[wCapitalAmount] decimal(22,4), 
	--[wCompCName] nvarchar(30), 
	--[wLocationGrpName] nvarchar(50),
	--[wHasOnSiteContactBy] varchar(3), 
	--[wHasFollowBy] varchar(3), 
	--[wOnSiteContactByCName] nvarchar(30), 
	--[wContactNoteCompCName] nvarchar(30), 
	--[wMDTranFollowTitle] nvarchar(max), 
	--[wFollowByTeamName] nvarchar(40), 
	--[wFollowByCName] nvarchar(30),
	--wOnSiteContactDt datetime2(7), 
	--wFollowDt datetime2(7),
	--wSeqNo   INT,
	--wOnSiteContactInputType VARCHAR(20),
	--wFollowInputType VARCHAR(20),
	--wContactRemark NVARCHAR(200),
	--wOnSiteRemark NVARCHAR(200),
	--wIsValidGPS char(1),
	--wAbsentRemark NVARCHAR(3800)
	--   );
	--   SELECT * FROM @sRtn AS sr; RETURN;
 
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

    --DECLARE @sUseArch VARCHAR(1);
    --SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate);

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    DECLARE @sCurYearMth VARCHAR(6);

    SET @sCurYearMth = dbo.fnGetNowPeriodYearMonth(95); -- int

    CREATE TABLE #sMDAgentLst (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt		 DATETIME2(7)
    );

    INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) 
	EXEC spq.GetMDAgentLst @pAgentCodeIn = '',           -- varchar(14)
						   @pIncludeInactiveAccount = 'Y';

    ;WITH cteAllRollTran AS
    (
	   SELECT
		  r.RowID,
		  r.wTranNo,
		  r.wAgentCodeIn,
		  r.wCompNo,
		  r.wCageCodeIn,
		  r.wInDateTime,
		  r.wOutDateTime,
		  r.wDate,
		  r.wPeriodCodeIn,
		  SUM(ISNULL(vrtd.wRolling,0) * ISNULL(vrtd.wFxRate,0) * ISNULL(vrtd.wFxRateChip,0)) AS wRollingKey
	   FROM arch.vwRollTran AS r WITH (NOLOCK)
	   INNER JOIN arch.vwRollTranDtl vrtd WITH (NOLOCK) ON r.wTranNo = vrtd.wTranNo AND vrtd.wSetType = 'KEY' AND ISNULL(vrtd.wSettleInstantTranNo,'') = ''
	   INNER JOIN #sCompList c ON c.wCompNo = r.wCompNo
	   INNER JOIN #sCageList cl ON cl.wCageCodeIn = r.wCageCodeIn
	   WHERE @sUseArchRollTran = 'Y'
		    AND (	  @pFromDate IS NULL
				  OR r.wInDateTime >= @pFromDate
			   )
		    AND (	  @pToDate IS NULL
				  OR r.wInDateTime <= @pToDate
			   )
			AND r.wTelbSessionID IS NULL AND ISNULL(r.wShowType,'') NOT IN ('E','BE')
			GROUP BY r.RowID,r.wTranNo,r.wAgentCodeIn,r.wCompNo,r.wCageCodeIn,r.wInDateTime,r.wOutDateTime,r.wDate,r.wPeriodCodeIn,vrtd.wSettleInstantTranNo, vrtd.wSetType, r.wInDateTime
	   UNION ALL
	   SELECT
		  r.RowID,
		  r.wTranNo,
		  r.wAgentCodeIn,
		  r.wCompNo,
		  r.wCageCodeIn,
		  r.wInDateTime,
		  r.wOutDateTime,
		  r.wDate,
		  r.wPeriodCodeIn,
		  SUM(ISNULL(rtd.wRolling,0) * ISNULL(rtd.wFxRate,1) * ISNULL(rtd.wFxRateChip,1)) AS wRollingKey
	   FROM dbo.eRollTran AS r WITH (NOLOCK)
	   LEFT JOIN dbo.eRollTranDtl rtd WITH (NOLOCK) ON r.wTranNo = rtd.wTranNo AND rtd.wSetType = 'KEY' AND ISNULL(rtd.wSettleInstantTranNo,'') = ''
	   INNER JOIN #sCompList c ON c.wCompNo = r.wCompNo
	   INNER JOIN #sCageList cl ON cl.wCageCodeIn = r.wCageCodeIn
	   WHERE (   @pFromDate IS NULL
			   OR r.wInDateTime >= @pFromDate
		    )
		    AND (	  @pToDate IS NULL
				  OR r.wInDateTime <= @pToDate
			   )
			AND r.wTelbSessionID IS NULL AND ISNULL(r.wShowType,'') NOT IN ('E','BE')
		GROUP BY r.RowID,r.wTranNo,r.wAgentCodeIn,r.wCompNo,r.wCageCodeIn,r.wInDateTime,r.wOutDateTime,r.wDate,r.wPeriodCodeIn,rtd.wSettleInstantTranNo, rtd.wSetType, r.wInDateTime
    )
    SELECT r.* INTO #sAllRollTran FROM cteAllRollTran AS r;

    WITH cteAllMDContactNotes AS
    (
	   SELECT
		  vmcn.RowID,
		  vmcn.wCompNo,
		  vmcn.wRollTranNo,
		  vmcn.wOnSiteContactBy,
		  vmcn.wFollowBy,
		  vmcn.wOnSiteContactDt,
		  vmcn.wFollowDt,
          vmcn.wSeqNo,
		  vmcn.wOnSiteContactInputType,
	      vmcn.wFollowInputType,
	      vmcn.wContactRemark,
	      vmcn.wOnSiteRemark,
	      vmcn.wIsValidGPS,
		  CAST(0 AS BIGINT) AS wMDContactNotesRid
	   FROM arch.vwMDContactNotesHist AS vmcn WITH (NOLOCK)
	   WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   SELECT
		  mdcn.RowID,
		  mdcn.wCompNo,
		  mdcn.wRollTranNo,
		  mdcn.wOnSiteContactBy,
		  mdcn.wFollowBy,
		  mdcn.wOnSiteContactDt,
		  mdcn.wFollowDt,
		  mdcn.wSeqNo,
		  mdcn.wOnSiteContactInputType,
	      mdcn.wFollowInputType,
	      mdcn.wContactRemark,
	      mdcn.wOnSiteRemark,
	      mdcn.wIsValidGPS,
		  mdcn.wMDContactNotesRid
	   FROM dbo.eMDContactNotesHist AS mdcn WITH (NOLOCK)
    ),
	    cteAllMDContactNotesDtl AS
    (
	   SELECT
		  RowID,
		  wMDContactNotesHistRid,
		  wCategory,
		  wValue,
		  wOption
	   FROM arch.vwMDContactNotesDtlHist WITH (NOLOCK)
	   WHERE @sUseArchRollTran = 'Y'
		    AND wCategory = 'MD_TRANFOLLOW'
		    AND wValue = 'Y'
	   UNION ALL
	   SELECT
		  RowID,
		  wMDContactNotesHistRid,
		  wCategory,
		  wValue,
		  wOption
	   FROM dbo.eMDContactNotesDtlHist WITH (NOLOCK)
	   WHERE wCategory = 'MD_TRANFOLLOW'
		    AND wValue = 'Y'
    )
    SELECT
	   cn.wRollTranNo,
	   cn.wOnSiteContactBy,
	   cn.wFollowBy,
	   cn.wCompNo,
	   cnd.wCategory,
	   cnd.wValue,
	   cnd.wOption,
	   cn.wOnSiteContactDt,
	   cn.wFollowDt,
	   cn.wSeqNo,
	   cn.wOnSiteContactInputType,
	   cn.wFollowInputType,
	   cn.wContactRemark,
	   cn.wOnSiteRemark,
	   cn.wIsValidGPS,
	   case WHEN ISNULL(emdcn.wAbsentRemark,'') <> '' then wAbsentRemark ELSE '' END wAbsentRemark
    INTO #sTmpAllMDContactNotes
    FROM #sAllRollTran AS sart
    INNER JOIN cteAllMDContactNotes AS cn ON cn.wRollTranNo = sart.wTranNo
	LEFT JOIN RollsMary.dbo.eMDContactNotes emdcn ON emdcn.RowID=cn.wMDContactNotesRid
    LEFT JOIN cteAllMDContactNotesDtl AS cnd ON cnd.wMDContactNotesHistRid = cn.RowID;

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
		  art.wOutDateTime,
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
	   rt.wOutDateTime,
	   ISNULL(rt.wRollingKey, 0) AS wCapitalAmount,
	   IIF(ISNULL(amcn.wOnSiteContactBy, 0) <> 0, 'YES', 'NO') AS wHasOnSiteContactBy,
	   IIF(ISNULL(amcn.wFollowBy, 0) <> 0, 'YES', 'NO') AS wHasFollowBy,
	   rt.wCompNo,
	   amcn.wFollowBy,
	   rt.wDate,
	   amcn.wOnSiteContactBy,
	   lutf.wTitle AS wOption,
	   rt.wTranNo AS wRollTranNo,
	   rt.wYearMth,
	   amcn.wCompNo AS wMDContactNoteCompNo,
	   amcn.wOnSiteContactDt,
	   amcn.wFollowDt,
	   amcn.wSeqNo,
	   amcn.wOnSiteContactInputType,
	   amcn.wFollowInputType,
	   amcn.wContactRemark,
	   amcn.wOnSiteRemark,
	   amcn.wIsValidGPS,
	   amcn.wAbsentRemark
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
	   --lu.wTitle AS wAgentTypeTitle,
	   (SELECT TOP 1 mlu2.wTitle FROM dbo.fnGetAgentIdentity(mdt.wAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY') AS wAgentTypeTitle,
	   --mlu.wTitle AS wMarkerLevelTypeTitle,
	   mdt.wInDateTime,
	   mdt.wOutDateTime,
	   DATEDIFF(MINUTE,mdt.wInDateTime,mdt.wOutDateTime) AS wDuration,
	   mdt.wCapitalAmount/10000 AS wCapitalAmount,
	   mc.wCName AS wCompCName,
	   vc.wTitle AS wLocationGrpName,
	   mdt.wHasOnSiteContactBy,
	   mdt.wHasFollowBy,
	   mu.wCName AS wOnSiteContactByCName,
	   mc_cn.wCName AS wContactNoteCompCName,
	   STUFF((SELECT ',' + smcn.wOption FROM #sMDContactNotes AS smcn WHERE smcn.wRollTranNo = mdt.wRollTranNo AND smcn.wSeqNo = mdt.wSeqNo FOR XML PATH('')), 1, 1, '') AS wMDTranFollowTitle,
	   saf.wTeamName AS wFollowByTeamName,
	   muf.wCName AS wFollowByCName,
	   mdt.wOnSiteContactDt,
	   mdt.wFollowDt,
	   mdt.wSeqNo,
	   mdt.wOnSiteContactInputType,
	   mdt.wFollowInputType,
	   mdt.wContactRemark,
	   mdt.wOnSiteRemark,
	   mdt.wIsValidGPS,
	   CASE WHEN p2.wTitle IS NULL THEN ''
		    WHEN  charindex('-',p2.wTitle) = 0 AND p2.wTitle IS NOT NULL THEN p2.wTitle ELSE CONCAT((IIF(LEFT(ma.wAccountType,1)='A',N'尊盈卡', 
			(IIF(LEFT(ma.wAccountType,1)='G',N'尊悅卡',(IIF(LEFT(ma.wAccountType,1)='N',N'尊華會卡',(IIF(LEFT(ma.wAccountType,1)='S',N'尊皇卡','')))))))),'_',right(p2.wTitle, len(p2.wTitle)-charindex('-',p2.wTitle))) end as wAccountTypeName,
	   mdt.wAbsentRemark
    FROM #sMDContactNotes AS mdt
    INNER JOIN #sMDAgentLst AS smal ON smal.wAgentCodeIn = mdt.wAgentCodeIn
    LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mdt.wAgentCodeIn
    LEFT JOIN dbo.mAgentExt me ON me.wAgentCodeIn = mdt.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = mdt.wAgentCodeIn AND mi.wType = 'STAR'
    LEFT JOIN dbo.mCompany mc ON mc.wCompNo = mdt.wCompNo
	LEFT JOIN dbo.mCompany mc_cn ON mdt.wMDContactNoteCompNo = mc_cn.wCompNo
    LEFT JOIN dbo.vwCountry vc ON vc.wLocationGrp = mc.wLocationGrp
    LEFT JOIN #sAgentFollow AS saf ON saf.wRollTranNo = mdt.wRollTranNo
    --AND mdt.wFollowBy = saf.wUsrRid
    LEFT JOIN dbo.mUsr mu ON mu.RowID = mdt.wOnSiteContactBy
    LEFT JOIN dbo.mUsr muf ON muf.RowID = saf.wUsrRid
    --LEFT JOIN dbo.mLookUp lu ON lu.wType = 'AGENTTYPE'
				--		  AND lu.wCode = ma.wAgentType
				--		  AND lu.wActive = 'Y'
    --LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'MarketLevelType'
						   --AND mlu.wCode = (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) 
						   --AND mlu.wActive = 'Y'
	LEFT JOIN mlookup p2 ON ma.wAccountType = p2.wCode AND p2.wType = 'AGENT_ACCT_TYPE' AND p2.wActive = 'Y'					   
	;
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
