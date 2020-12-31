SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossLastTripActivities]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pLastTripRid BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
	--DECLARE @sRtnTable TABLE(
	--	Section VARCHAR(100),
	--	SubSection VARCHAR(100),
	--	TranDT DATETIME2,
	--	MaxTranDT DATETIME2,
	--	LeftTitle NVARCHAR(4000),
	--	RightTitle NVARCHAR(4000),
	--	Content NVARCHAR(MAX)
	--)
	--SELECT * FROM @sRtnTable; RETURN
	DECLARE @sMinDateTime DATETIME2,
			@sMaxDateTime DATETIME2,
			@sAgentCodeIn VARCHAR(14)

	SELECT
		@sMinDateTime = t.wStartDateTime,
		@sMaxDateTime = t.wEndDateTime,
		@sAgentCodeIn = t.wAgentCodeIn
	FROM
		RollsMary.dbo.eTrip t WITH (NOLOCK)
	WHERE
		t.RowID = @pLastTripRid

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

	SELECT
		'GIFT' AS Section,
		NULL AS SubSection, --for same ordering with GetSMS10MLossActivities
		MIN(g.wDate) AS TranDT,
		MAX(g.wDate) AS MaxTranDT,
		CONCAT(ISNULL(lu.wTitle, g.wSubType), N'：',　ISNULL(d.wDeptCode_Display, g.wReqDeptCd), '(', COUNT(1), ')')  AS LeftTitle,
		CAST(SUM(g.wAmount * currList.wFxRate) AS NVARCHAR(23)) AS RightTitle,
		'HKD' AS Content
	FROM 
		CRM.dbo.eGift AS g WITH (NOLOCK)
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		g.wCurrCode = currList.wCurrCode
	LEFT JOIN
		CRM.dbo.mLookUp lu WITH (NOLOCK)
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
		g.wReqAgentCodeIn = @sAgentCodeIn AND g.wStatus = 'A'
	AND
		g.wDate BETWEEN @sMinDateTime AND @sMaxDateTime
	GROUP BY
		lu.wTitle,
		g.wSubType,
		d.wDeptCode_Display, 
		g.wReqDeptCd

	UNION ALL

	SELECT
		'ENTERTAIN' AS Section,
		ISNULL(ct.wDeptCode_Display, ct.wDeptCd) AS SubSection,
		ct.wDateFrom AS TranDT,
		NULL AS MaxTranDT,
		STRING_AGG(ISNULL(lu.wTitle, value), ',') AS LeftTitle,
		NULL AS RightTitle,
		ct.wReason AS Content
	FROM
	(
		SELECT
			ct.RowID,
			ct.wDateFrom,
			ct.wRefNo,
			ct.wReason,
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
			ctp.wAgentCodeIn = @sAgentCodeIn AND ctp.wStatus = 'A'
		AND
			ct.wDateFrom BETWEEN @sMinDateTime AND @sMaxDateTime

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
		ct.wDeptCode_Display, 
		ct.wDeptCd,
		ct.wRefNo,
		ct.wDateFrom,
		ct.wReason
	ORDER BY
		Section, TranDT, SubSection, LeftTitle
	IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
END;























GO
