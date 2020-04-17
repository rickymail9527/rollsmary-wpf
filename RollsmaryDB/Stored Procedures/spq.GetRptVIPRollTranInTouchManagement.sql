SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [spq].[GetRptVIPRollTranInTouch] 
	exec [spq].[GetRptVIPRollTranInTouch] 0,'','2018-09-10 09:54:36',''
	exec [spq].[GetRptVIPRollTranInTouch] 0,'','2018-09-10 09:54:36',''
	exec [spq].[GetRptVIPRollTranInTouch] 0,'','2018-09-19 09:54:36',''
	select top 50 * from eRollTran
	
*/
CREATE PROCEDURE [spq].[GetRptVIPRollTranInTouchManagement]
(
	@pFromDate DATETIME2 = null,
	@pEndDate DATETIME2 = null,
	@pTeamRID BIGINT = null,
    @pLocation NVARCHAR(20) = null,
	@pCompNo INT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTodayDT AS DATETIME2 = GETDATE(),
			@sMonthStart AS DATETIME2,
			@sMonthEnd AS DATETIME2,
			@sSettlePeriodCompNo AS INT,
			@sCounter AS int = 0;

	--SET @sSettlePeriodCompNo = CASE WHEN @pCompno = 0 THEN 95 ELSE @pCompno END;

	--SELECT @sCounter = COUNT(*) FROM dbo.mSettlePeriod WHERE wYear = DATEPART(yyyy, GETDATE()) AND wMonth = FORMAT(GETDATE(),'MM') AND (@sSettlePeriodCompNo = 0 OR wCompNo = @sSettlePeriodCompNo);

	--IF(@sCounter = 0 )
	--BEGIN
	--	SET @sSettlePeriodCompNo = 95;
	--END

	--SELECT @sMonthStart = wStartDateTime, @sMonthEnd = wEndDateTime 
	--FROM dbo.mSettlePeriod WHERE wYear = DATEPART(yyyy, GETDATE()) AND wMonth = DATEPART(mm,GETDATE()) AND (@pCompno = 0 OR wCompNo = @sSettlePeriodCompNo);


	;WITH cteInTouch AS
	(
		SELECT t.RowID ,
               t.wCompNo ,
               t.wLatitude ,
               t.wLongitude ,
               t.wPublicIP ,
               t.wRollTranNo ,
               t.wSeq ,
               t.wCurDateTime ,
               t.wRemark ,
               t.wStatus ,
               t.wUpdDt ,
               t.wUpdBy ,
               t.wRecordDatetime ,
               t.wIsAPI FROM eVIPRollTranInTouch t
	),
	cteInTouchAgentIdentity AS (
		SELECT t.RowID ,
               t.wTableRid ,
               t.wTableName ,
               t.wAuthIdentity,
			   mlu.wTitle AS wAuthIdentityCName
		FROM eVIPInTouchAgentIdentity t INNER JOIN dbo.mLookUp mlu ON t.wAuthIdentity = mlu.wCode AND mlu.wType = 'ACCT_AUTHTYPE'
		WHERE t.wTableRid IN (SELECT rowid FROM cteInTouch) AND t.wTableName = 'eVIPRollTranInTouch'
	),
	cteInTouchAgentIdentityToXML AS (
		SELECT t2.wTableRid,  wAgentIdentity = STUFF(
             (SELECT ',' + t1.wAuthIdentityCName
              FROM cteInTouchAgentIdentity t1
              WHERE t1.wTableRid = t2.wTableRid
              FOR XML PATH (''))
             , 1, 1, '') from cteInTouchAgentIdentity t2
		GROUP by wTableRid
	),
	cteInTouchServiceStaff AS (
		SELECT s.*,u.wName,u.wCName FROM eVIPServiceStaff s INNER JOIN dbo.mUsr u ON s.wUsrRID = u.RowID WHERE s.wTableRid IN (SELECT rowid FROM cteInTouch) AND s.wTableName = 'eVIPRollTranInTouch'
	),
	cteInTouchServiceStaffToXML AS (
		SELECT t2.wTableRid,  wStaffName = STUFF(
             (SELECT ',' + t1.wCName
              FROM cteInTouchServiceStaff t1
              WHERE t1.wTableRid = t2.wTableRid
              FOR XML PATH (''))
             , 1, 1, '') from cteInTouchServiceStaff t2
		GROUP by wTableRid
	),
	cteLocation AS (
		SELECT
			mc.wCompNo,
			mc.wLocation,
			mc.wLocationGrp,
			clu.wCode,
			clu.wTitle
		FROM dbo.mCompany AS mc
		LEFT JOIN dbo.mLookUp AS mlu ON mlu.wTitle = mc.wLocationGrp
								  AND mlu.wType = 'CRM_REGION_MAP'
		LEFT JOIN CRM.dbo.mLookUp AS clu ON clu.wCode = mlu.wCode
									 AND clu.wType = 'REGION'
									 AND clu.wLangCd = 'zh-tw'
		LEFT JOIN CRM.dbo.mLookUp AS eclu ON eclu.wCode = mlu.wCode
									  AND eclu.wType = 'REGION'
									  AND eclu.wLangCd = 'en-GB'
									  AND mc.wLocationGrp = 'aust01'
									  AND eclu.wTitle = mc.wCity
		WHERE mc.wStatus = 'A'
			 AND (eclu.wCode IS NOT NULL OR mc.wLocationGrp <> 'aust01')
	),
    cteAgentFollow AS (
		SELECT DISTINCT maf.RowID,
			maf.wCurDateTime,
			maf.wAgentCodeIn,
			ma.wAgentCode_Display,
			maf.wDeptRid,
			md.wCode AS wDepartmentCode,
			maf.wTeamRid,
			mt.wName AS wTeamName,
			maf.wStatus,
			maf.wUpdBy,
			mu.wCName AS wUpdByCName,
			maf.wUpdDt
		FROM dbo.mAgentFollow maf
		INNER JOIN mAgentFollowDtl mafd
		ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		LEFT JOIN dbo.mDepartment md
			ON md.RowID = maf.wDeptRid
		LEFT JOIN dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN dbo.mUsr mu
			ON maf.wUpdBy = mu.RowID
		WHERE 
			maf.wYearMth = ''
			AND md.wCode = 'HOUSEKEEPER'
	),
	cteRollTran AS (
		--SELECT * FROM dbo.eRollTran t WHERE wInDateTime BETWEEN @sMonthStart AND @sMonthEnd and t.wStatus = 'O' 
		SELECT * FROM dbo.eRollTran t WHERE t.wStatus = 'O' 
			UNION ALL
        SELECT * FROM dbo.eRollTran t WHERE CONVERT(DATE,wOutDateTime) = CONVERT(DATE,GETDATE()) and t.wStatus = 'C' 
	)
	SELECT
		t.RowID,
		t.wTranNo,
		l.wTitle AS wLocationCName,
		mc.wCName AS wCompCName,
		ag.wAgentCode_Display,
		ag.wCName AS wAgentCName,
		(SELECT wAgentType FROM fnGetAgentIdentity(ag.wAgentCodeIn)) AS wAgentIdentityType, --戶口身份
		mlu.wTitle AS wAgentIdentityTitle,
		(CASE t.wShowType 
			WHEN '' THEN 'A' 
			WHEN 'BX' THEN 'A' 
			WHEN 'E' THEN 'A' 
			WHEN 'B' THEN 'B' 
			WHEN 'BG' THEN 'B' 
			WHEN 'BE' THEN 'B' 
			ELSE
				(CASE WHEN opt.RowID IS NULL THEN N'' ELSE N'營運' end) 
			end
		 ) AS wProduct,  --Product
		t.wCurrCode, --貨幣
		t.wRollingKey, --本金
		t.wWinLoss, --殺數
		t.wInDateTime,
		ISNULL(intouch.wStatus,'N') AS wInTouchStatus,
		agentIdentity.wAgentIdentity AS wInTouchIdentity,
		intouch.wRemark AS wInTouchRemark,
		intouch.wCurDateTime AS wInTouchDT,
		servicestaff.wStaffName AS wInTouchStaff,
		af.wTeamName AS wTeamName
	FROM 
			cteRollTran t INNER JOIN dbo.mAgent ag ON t.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN cteAgentFollow af ON t.wAgentCodeIn = af.wAgentCodeIn
			INNER JOIN cteLocation l ON t.wCompNo = l.wCompNo
			LEFT JOIN eVIPRollTranInTouch intouch ON t.wTranNo = intouch.wRollTranNo
			LEFT JOIN [Rollsmary].[opt].[eOPTranDtlSection] opt ON t.wRefNoOperate = opt.wRefNo
			LEFT JOIN mLookUp mlu ON ag.wAccountType = mlu.wCode AND mlu.wType = 'AGENT_ACCT_TYPE'
			INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo 
			LEFT JOIN cteInTouchAgentIdentityToXML agentIdentity ON intouch.RowID = agentIdentity.wTableRid 
			LEFT JOIN cteInTouchServiceStaffToXML servicestaff ON intouch.RowID = servicestaff.wTableRid
			INNER JOIN dbo.mLookUp mlu_Location ON mlu_Location.wType = 'COUNTRY' AND mc.wLocation = mlu_Location.wCode
	WHERE 
		--t.wStatus = 'O' AND 
		(ISNULL(@pTeamRid,0) = 0 OR af.wTeamRid = @pTeamRid ) AND
		(ISNULL(@pLocation,'') = '' OR l.wLocation =@pLocation) AND
		(ISNULL(@pCompNo,'') = '' OR l.wCompNo =@pCompNo) AND
		(@pFromDate IS NULL OR CONVERT(DATE,t.wInDateTime) >= CONVERT(DATE,@pFromDate) ) AND
		(@pEndDate IS NULL OR CONVERT(DATE,t.wInDateTime) <= CONVERT(DATE,@pEndDate) ) 
	ORDER BY  t.wInDateTime

END
GO
