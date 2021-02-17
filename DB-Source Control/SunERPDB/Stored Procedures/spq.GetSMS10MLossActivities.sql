SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossActivities]
(
    @pRowIDs AS VARCHAR(MAX),
	@pAgentCodeIn AS VARCHAR(14),
	@pStartDateTime DATETIME2,
	@pEndDateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sRtnTable TABLE(
		Section VARCHAR(100),
		SubSection VARCHAR(100),
		SubSectionCode VARCHAR(100),
		TranDT DATETIME2,
		UpdDT DATETIME2,
		LeftTitle NVARCHAR(4000),
		RightTitle NVARCHAR(4000),
		RowID BIGINT,
		ContentCat VARCHAR(30),
		Content NVARCHAR(MAX)
	)
	--SELECT * FROM @sRtnTable; RETURN
	DECLARE @selectedRowIDs TABLE(
		RowID BIGINT
	)

	IF ISNULL(@pRowIDs, '') <> ''
	BEGIN
		INSERT INTO
			@selectedRowIDs
		SELECT CAST(item AS BIGINT) FROM dbo.fnSplit(@pRowIDs,'|') WHERE item <> ''
	END
	DECLARE 
		@sStartDate DATE,
		@sEndDate DATE
	IF(@pStartDateTime IS NULL)
		SET @sStartDate = NULL
	ELSE
		SET @sStartDate = CAST(@pStartDateTime AS DATE)
	IF(@pEndDateTime IS NULL)
		SET @sEndDate = NULL
	ELSE
		SET @sEndDate = CAST(@pEndDateTime AS DATE)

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
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	DECLARE @sMDContactNotesSerCounterOptions TABLE (
		wCategory VARCHAR(30),
		wMDContactNotesRid BIGINT,
		wTitle NVARCHAR(50)
	)
	;WITH cteAllMDContactNotesDtl AS (
		SELECT 
			mcnd.wMDContactNotesRid, mcnd.wCategory, mcnd.wOption 
		FROM 
			RollsMary.dbo.eMDContactNotesDtl AS mcnd WITH (NOLOCK)
		WHERE
			mcnd.wCategory IN ('MD_VISFATOR','MD_TRANFOLLOW', 'MD_SERCOUNTER', 'MD_SWITCHEDCOMM')
		AND
			mcnd.wValue = 'Y'
		AND
			EXISTS (
				SELECT
					1
				FROM
					RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
				WHERE 
					EXISTS
						(SELECT 
							1 
						FROM 
							dbo.PitTran pt WITH (NOLOCK) 
						WHERE 
							pt.RollTranNo = emcn.wRollTranNo 
						AND 
							EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID)
						)
				AND
					emcn.RowID = mcnd.wMDContactNotesRid
			)
		UNION ALL
		SELECT 
		   mcnd.wMDContactNotesRid, mcnd.wCategory, mcnd.wOption
		   FROM 
		   RollsMary.arch.vwMDContactNotesDtl AS mcnd WITH (NOLOCK)
		WHERE
			mcnd.wCategory IN ('MD_VISFATOR','MD_TRANFOLLOW', 'MD_SERCOUNTER', 'MD_SWITCHEDCOMM')
		AND
			mcnd.wValue = 'Y'
		AND
			EXISTS (
				SELECT
					1
				FROM
					RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
				WHERE 
					EXISTS
						(SELECT 
							1 
						FROM 
							dbo.PitTran pt WITH (NOLOCK) 
						WHERE 
							pt.RollTranNo = emcn.wRollTranNo 
						AND 
							EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID)
						)
				AND
					emcn.RowID = mcnd.wMDContactNotesRid
			)
	)
	INSERT INTO
		@sMDContactNotesSerCounterOptions
	SELECT
		cnd.wCategory,
		cnd.wMDContactNotesRid,
		ISNULL(mlu.wTitle, cnd.wOption)
	FROM
		cteAllMDContactNotesDtl cnd WITH (NOLOCK)
	LEFT JOIN
		RollsMary.dbo.mLookUp mlu WITH (NOLOCK)
	ON
		mlu.wType IN ('MD_VISFATOR','MD_TRANFOLLOW', 'MD_SERCOUNTER', 'MD_SWITCHEDCOMM') 
	AND
		mlu.wType = cnd.wCategory
	AND 
		cnd.wOption = mlu.wCode  
	AND 
		mlu.wActive ='Y'
	ORDER BY
		mlu.wType, mlu.wSeqNo

	SELECT
		'CONTACT' AS Section,
		ISNULL(d.wDeptCode_Display, 'DEVELOP') AS SubSection,
		'DEVELOP' SubSectionCode,
		emcn.wOnSiteContactDt AS TranDT,
		emcn.wUpdDt AS UpdDT,
		'ONSITE' AS LeftTitle,
		CONCAT('[', u.wCName, '](user://', u.wUsrId,')') AS RightTitle,
		emcn.RowID,
		cnd.wCategory AS ContentCat,
		string_agg(CONCAT(N'•', cnd.wTitle), '\r\n') AS Content
	FROM 
		RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
	LEFT JOIN
		@sMDContactNotesSerCounterOptions cnd
	ON
		emcn.RowID = cnd.wMDContactNotesRid
	AND
		cnd.wCategory IN ('MD_VISFATOR','MD_TRANFOLLOW')
	LEFT JOIN
		RollsMary.dbo.mUsr u WITH (NOLOCK)
	ON
		u.RowID = emcn.wOnSiteContactBy
	LEFT JOIN
		(
		SELECT
			TOP 1
				d.wDeptCode_Display
		FROM
			RollsMary.dbo.mDepartment d WITH(NOLOCK)
		WHERE
			d.wCode = 'DEVELOP'
		AND
			d.wUserLineGrp = ''
		AND
			d.wActive = 'A'
		) d
	ON
		1=1
	WHERE
		emcn.wOnSiteContactBy > 0
	AND
		emcn.wOnSiteContactDt IS NOT NULL
	AND
		EXISTS
			(SELECT 
				1 
			FROM 
				dbo.PitTran pt WITH (NOLOCK) 
			WHERE 
				pt.RollTranNo = emcn.wRollTranNo 
			AND 
				EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID)
			)
	GROUP BY
		d.wDeptCode_Display,
		emcn.RowID,
		emcn.wOnSiteContactDt,
		emcn.wUpdDt,
		u.wCName,
		u.wUsrId,
		cnd.wCategory

	UNION ALL

	SELECT
		'CONTACT' AS Section,
		ISNULL(d.wDeptCode_Display, 'DEVELOP') AS SubSection,
		'DEVELOP' SubSectionCode,
		emcn.wFollowDt AS TranDT,
		emcn.wUpdDt AS UpdDT,
		'FOLLOW' AS LeftTitle,
		CONCAT('[', u.wCName, '](user://', u.wUsrId,')') AS RightTitle,
		emcn.RowID,
		cnd.wCategory AS ContentCat,
		string_agg(CONCAT(N'•', cnd.wTitle), '\r\n') AS Content
	FROM 
		RollsMary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
	LEFT JOIN
		@sMDContactNotesSerCounterOptions cnd
	ON
		emcn.RowID = cnd.wMDContactNotesRid
	AND
		cnd.wCategory IN ('MD_SERCOUNTER', 'MD_SWITCHEDCOMM')
	LEFT JOIN
		RollsMary.dbo.mUsr u WITH (NOLOCK)
	ON
		u.RowID = emcn.wFollowBy
	LEFT JOIN
		(
		SELECT
			TOP 1
				d.wDeptCode_Display
		FROM
			RollsMary.dbo.mDepartment d WITH(NOLOCK)
		WHERE
			d.wCode = 'DEVELOP'
		AND
			d.wUserLineGrp = ''
		AND
			d.wActive = 'A'
		) d
	ON
		1=1
	WHERE
		emcn.wFollowBy > 0
	AND
		emcn.wFollowDt IS NOT NULL
	AND
		EXISTS
			(SELECT 
				1 
			FROM 
				dbo.PitTran pt WITH (NOLOCK) 
			WHERE 
				pt.RollTranNo = emcn.wRollTranNo 
			AND 
				EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID)
		)
	GROUP BY
		d.wDeptCode_Display,
		emcn.RowID,
		emcn.wFollowDt,
		emcn.wUpdDt,
		u.wCName,
		u.wUsrId,
		cnd.wCategory

	UNION ALL

	SELECT
		'CONTACT' AS Section,
		ISNULL(d.wDeptCode_Display, 'FRONT') AS SubSection,
		'FRONT' SubSectionCode,
		pc.CrtTimestamp AS TranDT,
		pc.UpdDt AS UpdDT,
		NULL AS LeftTitle,
		--pc.CustName AS RightTitle,
		IIF(pt.AgentType = 'GAMBLERS', ma.wCName, IIF(ptc.CustType = 'TELBCUST', mc.wTelbCustomerID, ISNULL(c.CustName, ptc.CustName))) AS RightTitle,
		pc.RowID,
		NULL AS ContentCat,
		ISNULL(lui.Title, pcd.ItemCode) AS Content
	FROM 
		dbo.PitTran pt WITH (NOLOCK)
	INNER JOIN
		dbo.PitContact pc WITH (NOLOCK)
	ON
		pc.PitTranRID = pt.RowID
	INNER JOIN 
		dbo.PitContactDtl AS pcd WITH (NOLOCK)
	ON 
		pc.RowID = pcd.PitContactRID 
	AND 
		pcd.ContactValue = 'Y'
	AND 
		pcd.RecType = 'PIT_CONTACT_TYPE'
	LEFT JOIN 
		dbo.LookUpItem AS lui WITH (NOLOCK) ON lui.RecType = 'PIT_CONTACT_TYPE' AND lui.RecCode = pcd.ItemCode AND lui.RecStatus = 'A'		
    LEFT JOIN dbo.PitTranCust         AS ptc WITH (NOLOCK)
        ON (
                ptc.CustType IN ( 'CUST', 'WALKIN' )
                AND ptc.PitTranRID = pt.RowID
                AND pt.AgentType <> 'GAMBLERS'
            )
            OR
            (
                ptc.PitTranRID = pt.RowID
                AND pt.AgentType = 'GAMBLERS'
            )
            OR
            (
                ptc.CustType IN ( 'TELBCUST' )
                AND ptc.PitTranRID = pt.RowID
                AND pt.AgentType = 'AGENT'
            )
    LEFT JOIN dbo.Customer            AS c WITH (NOLOCK)
        ON c.RowID = ptc.ReferRID
    LEFT JOIN Rollsmary.dbo.mAgent    AS ma
        ON ma.RowID = ptc.ReferRID
    LEFT JOIN Rollsmary.dbo.mCustomer AS mc WITH (NOLOCK)
        ON mc.RowID = ptc.ReferRID
	LEFT JOIN
			(
			SELECT
				TOP 1
					d.wDeptCode_Display
			FROM
				RollsMary.dbo.mDepartment d WITH(NOLOCK)
			WHERE
				d.wCode = 'FRONT'
			AND
				d.wUserLineGrp = ''
			AND
				d.wActive = 'A'
			) d
		ON
			1=1
	WHERE
		EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID)

	UNION ALL

	SELECT
		'CONTACT' AS Section,
		ISNULL(d.wDeptCode_Display, 'HOUSEKEEPER') AS SubSection,
		'HOUSEKEEPER' SubSectionCode,
		vip.wRecordDatetime AS TranDT,
		vip.wUpdDt AS UpdDT,
		NULL AS LeftTitle,
		CONCAT('[', ISNULL(ISNULL(a.wCName, a.wEName), a.wAgentCode_Display), '](rollsmary://', vip.wAgentCodeIn,')') AS RightTitle,
		vip.RowID,
		NULL AS ContentCat,
		CONCAT(ISNULL(ml2.wTitle, vip.wServiceCategory), '|', ISNULL(ml3.wTitle, vip.wServiceSubCategory)) AS Content
	FROM 
		RollsMary.dbo.eVIPService AS vip WITH (NOLOCK)
	LEFT JOIN RollsMary.dbo.mLookUp ml2 WITH (NOLOCK)
	ON ml2.wCode = vip.wServiceCategory AND ml2.wType ='Serv_Catgy'
	LEFT JOIN RollsMary.dbo.mLookUp ml3 WITH (NOLOCK)
	ON ml3.wCode = vip.wServiceSubCategory AND ml3.wType ='Serv_SubCatgy'
	LEFT JOIN
		RollsMary.dbo.mAgent a WITH (NOLOCK)
	ON
		a.wAgentCodeIn = vip.wAgentCodeIn
	LEFT JOIN
		(
		SELECT
			TOP 1
				d.wDeptCode_Display
		FROM
			RollsMary.dbo.mDepartment d WITH(NOLOCK)
		WHERE
			d.wCode = 'HOUSEKEEPER'
		AND
			d.wUserLineGrp = ''
		AND
			d.wActive = 'A'
		) d
	ON
		1=1
	WHERE
		EXISTS
			(SELECT 
				1 
			FROM 
				dbo.PitTran pt WITH (NOLOCK) 
			WHERE 
				pt.RollTranNo = vip.wRollTranNo 
			AND 
				EXISTS (SELECT 1 FROM @selectedRowIDs req WHERE req.RowID = pt.RowID))
	OR
		(vip.wAgentCodeIn = @pAgentCodeIn 
		AND (@pStartDateTime IS NULL OR vip.wRecordDatetime >= @pStartDateTime) AND (@pEndDateTime IS NULL OR vip.wRecordDatetime <= @pEndDateTime)
		)

	UNION ALL

	SELECT
		'ENTERTAIN' AS Section,
		ISNULL(ctResult.wDeptCode_Display, ctResult.wDeptCd) AS SubSection,
		ctResult.wDeptCd AS SubSectionCode,
		ctResult.wDateFrom AS TranDT,
		ctResult.wUpdDt AS UpdDT,
		ctResult.CategoryList AS LeftTitle,
		string_agg(CONCAT('[', ISNULL(ISNULL(ctpAllAgents.wCName, ctpAllAgents.wEName), ctpAllAgents.wAgentCode_Display), '](rollsmary://', ctpAllAgents.wAgentCodeIn,')'), '，') AS RightTitle,
		ctResult.RowID,
		NULL AS ContentCat,
		ctResult.wContactTypeName AS Content
	FROM
		(
			SELECT
				ct.RowID,
				ct.wDeptCd,
				ct.wDeptCode_Display,
				ct.wDateFrom,
				ct.wUpdDt,
				ct.wContactTypeName,
				string_agg(ISNULL(lu.wTitle, value), ',') AS CategoryList
			FROM
			(
				SELECT
					ct.RowID,
					ct.wDateFrom,
					ct.wUpdDt,
					ct.wContactTypeName,
					ct.wCategoryCd,
					ct.wDeptCd,
					d.wDeptCode_Display
				FROM 
					CRM.dbo.eContactTranParticipant AS ctp WITH (NOLOCK)
				INNER JOIN
					CRM.dbo.eContactTran AS ct WITH (NOLOCK)
				ON
					ct.RowID = ctp.wContactTranRid 	AND ct.wStatus = 'A'  AND ct.wCategoryCd <> '09'
				LEFT JOIN
					(SELECT
						DISTINCT
							d.wCode,
							d.wDeptCode_Display
					FROM
						RollsMary.dbo.mDepartment d WITH (NOLOCK)
					WHERE
						d.wUserLineGrp = ''
					AND
						d.wActive = 'A') d
				ON
					ct.wDeptCd = d.wCode 
				WHERE
					ctp.wAgentCodeIn = @pAgentCodeIn AND ctp.wStatus = 'A'
				AND
					(@pStartDateTime IS NULL OR ct.wDateFrom >= @pStartDateTime) AND (@pEndDateTime IS NULL OR ct.wDateFrom <= @pEndDateTime)

			) ct
			CROSS APPLY STRING_SPLIT(ct.wCategoryCd, ',')
			LEFT JOIN
				CRM.dbo.mLookUp lu 
			ON
				lu.wType = 'CONTACT_CATEGORY' AND lu.wCode <> '09' AND lu.wLangCd = 'zh-tw' AND value = lu.wCode
			WHERE
				value <> ''
			GROUP BY
				ct.RowID,
				ct.wDeptCd,
				ct.wDeptCode_Display,
				ct.wDateFrom,
				ct.wUpdDt,
				ct.wContactTypeName
		) ctResult
	LEFT JOIN
		CRM.dbo.eContactTranParticipant AS ctpAllParticipants WITH (NOLOCK)
	ON
		ctpAllParticipants.wContactTranRid = ctResult.RowID AND ctpAllParticipants.wStatus = 'A'
	LEFT JOIN
		RollsMary.dbo.mAgent ctpAllAgents WITH (NOLOCK)
	ON
		ctpAllAgents.wAgentCodeIn = ctpAllParticipants.wAgentCodeIn			
	GROUP BY
		ctResult.RowID,
		ctResult.wDeptCd,
		ctResult.wDeptCode_Display,
		ctResult.wDateFrom,
		ctResult.wUpdDt,
		ctResult.wContactTypeName,
		ctResult.CategoryList

	UNION ALL

	SELECT
		'GIFT' AS Section,
		ISNULL(d.wDeptCode_Display, g.wReqDeptCd)  AS SubSection,
		g.wReqDeptCd AS SubSectionCode,
		g.wDate AS TranDT,
		g.wUpdDt AS UpdDT,
		ISNULL(lu.wTitle, g.wSubType) AS LeftTitle,
		CAST((g.wAmount * currList.wFxRate) AS NVARCHAR(23)) AS RightTitle,
		g.RowID,
		NULL AS ContentCat,
		'HKD' AS Content
	FROM 
		CRM.dbo.eGift AS g WITH (NOLOCK)
	INNER JOIN 
			#sAllCurrList currList 
		ON 
			g.wCurrCode = currList.wCurrCode
	LEFT JOIN
		CRM.dbo.mLookUp lu 
	ON
		lu.wType = 'GIFT_SUB_TYPE' AND lu.wCode <> '09' AND lu.wLangCd = 'zh-tw' AND g.wSubType = lu.wCode
	LEFT JOIN
		(
			SELECT
				DISTINCT d.wCode, d.wDeptCode_Display
			FROM
				RollsMary.dbo.mDepartment d WITH(NOLOCK)
			WHERE
				d.wUserLineGrp = ''
			AND
				d.wActive = 'A'
		) d
	ON
		d.wCode = g.wReqDeptCd
	WHERE
		g.wReqAgentCodeIn = @pAgentCodeIn AND g.wStatus = 'A'
	AND
		((@sStartDate IS NULL OR g.wDate >= @sStartDate) AND (@sEndDate IS NULL OR g.wDate <= @sEndDate))
	
	UNION ALL

	SELECT
		'COMPADVICE' AS Section,
		'COMPLAINT' AS SubSection,
		NULL AS SubSectionCode,
		c.wTranDt AS TranDT,
		c.wUpdDt AS UpdDT,
		c.wRefNo AS LeftTitle,
		CASE c.wComplaintStatus 
			WHEN 'UNTREATED' THEN CONCAT('[', ISNULL(lu.Title, c.wComplaintStatus), '](css://text?sp_text_color=#e6291c)') 
			WHEN 'PROGRESS' THEN CONCAT('[', ISNULL(lu.Title, c.wComplaintStatus), '](css://text?sp_text_color=#FDBD39)') 
			ELSE CONCAT('[', ISNULL(lu.Title, c.wComplaintStatus), '](css://text?sp_text_color=#7BB890)') END AS RightTitle,
		c.RowID,
		NULL AS ContentCat,
		c.wContent AS Content
	FROM 
		CRM.dbo.eComplaint AS c WITH (NOLOCK)
	LEFT JOIN
		SUNERP.dbo.LookUpItem lu WITH (NOLOCK)
	ON
		lu.RecType = 'AGENT_ACTIVITY_COMPLAIN_STATUS' 
	AND 
		lu.RecCode = CASE c.wComplaintStatus WHEN 'UNTREATED' THEN 'PLANNING' WHEN 'PROGRESS' THEN 'INPROGRESS' ELSE 'CLOSED' END
	WHERE
		c.wAgentCodeIn = @pAgentCodeIn AND c.wStatus = 'A'
	AND
		c.wComplaintStatus <> 'CANCEL'
	AND
		(c.wComplaintStatus IN ('PLANNING', 'PROGRESS') OR ((@pStartDateTime IS NULL OR c.wTranDt >= @pStartDateTime) AND (@pEndDateTime IS NULL OR c.wTranDt <= @pEndDateTime)))

	UNION ALL

	SELECT
		'COMPADVICE' AS Section,
		CASE c.wType WHEN '01' THEN 'OPINION' WHEN '02' THEN 'REQ' ELSE '' END AS SubSection,
		NULL AS SubSectionCode,
		c.wDate AS TranDT,
		c.wUpdDt AS UpdDT,
		c.wRefNo AS LeftTitle,
		CASE c.wAdviceStatus 
			WHEN 'OPEN' THEN CONCAT('[', ISNULL(lu.Title, c.wAdviceStatus), '](css://text?sp_text_color=#e6291c)') 
			WHEN 'INPROGRESS' THEN CONCAT('[', ISNULL(lu.Title, c.wAdviceStatus), '](css://text?sp_text_color=#FDBD39)') 
			ELSE CONCAT('[', ISNULL(lu.Title, c.wAdviceStatus), '](css://text?sp_text_color=#7BB890)') END AS RightTitle,
		c.RowID,
		NULL AS ContentCat,
		c.wAim AS Content
	FROM 
		CRM.dbo.eAdvice AS c WITH (NOLOCK)
	LEFT JOIN
		SUNERP.dbo.LookUpItem lu WITH (NOLOCK)
	ON
		lu.RecType = 'AGENT_ACTIVITY_COMPLAIN_STATUS' 
	AND 
		lu.RecCode = CASE c.wAdviceStatus WHEN 'OPEN' THEN 'PLANNING' WHEN 'INPROGRESS' THEN 'INPROGRESS' ELSE 'CLOSED' END
	WHERE
		c.wAgentCodeIn = @pAgentCodeIn AND c.wStatus = 'A'
	AND
		c.wAdviceStatus <> 'CANCEL'
	AND
		(c.wAdviceStatus IN ('OPEN', 'INPROGRESS') OR ((@sStartDate IS NULL OR c.wDate >= @sStartDate) AND (@sEndDate IS NULL OR c.wDate <= @sEndDate)))
	ORDER BY
		TranDT DESC, UpdDT DESC, Section, SubSection, LeftTitle

	IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
END;























GO
