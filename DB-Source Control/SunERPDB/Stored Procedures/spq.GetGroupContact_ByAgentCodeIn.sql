SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetGroupContact_ByAgentCodeIn] (
	/*
		exec [spq].[GetGroupContact_ByAgentCodeIn] @pAgentCodeIn = '2500039243', @pCompNo = 10
	*/
	@pAgentCodeIn		VARCHAR(14) = '',
	@pCompNo			INT = 0
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE 
		@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
		@sCompNo			INT = @pCompNo

	/*
		DECLARE @rtn TABLE ( 
			AgentCodeIn			VARCHAR(14),
			AgentCodeDisplay	NVARCHAR(100),
			AgentName			NVARCHAR(50),
			CompNo				INT,
			ContactType			VARCHAR(20),			
			ContactRemark		NVARCHAR(max),
			RollTranNo			VARCHAR(14),
			RecStatus			VARCHAR(1),
			UpdDT				DATETIME2(7)
		)	

		select * from @rtn
		RETURN;
	--*/

	CREATE TABLE #sAgentContactList (
		AgentCodeIn			VARCHAR(14),
		CompNo				INT,
		ContactType			VARCHAR(20),
		ContactRemark		NVARCHAR(MAX),
		RollTranNo			VARCHAR(14),
		RecStatus			VARCHAR(1),
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sSuspendList (
		RollTranNo			VARCHAR(14)
	)


	-- VIP
	;With cteVIPService AS(
		SELECT evs.RowID, evs.wCompNo, evs.wAgentCodeIn, evs.wRollTranNo, ISNULL(ert.wStatus, '') AS wStatus, evs.wInTouchType, evs.wServiceCategory, evs.wServiceSubCategory, evs.wUpdDt
		FROM Rollsmary.dbo.eVIPService evs
		LEFT JOIN Rollsmary.dbo.eRollTran ert
			ON evs.wRollTranNo = ert.wTranNo
		WHERE 
			evs.wAgentCodeIn = @sAgentCodeIn
			AND (evs.wCompNo = @sCompNo OR @sCompNo = 0)
			AND evs.wUpdDt >= DATEADD(DAY, -1, dbo.fnUTC8Now())
	), cteDtlRid AS (
		SELECT MAX(vd.RowID) AS RowID, 
		vd.wVIPServiceRid
		FROM cteVIPService vs
		INNER JOIN Rollsmary.dbo.eVIPServiceDtl vd
			ON vs.RowID = vd.wVIPServiceRid
		-- updated on 01/09/2020  (唔係呢度FILTER 住, 拎左最lastest既RECORD 先 , 如果WHERE 左 會拎左唔係最LATEST 既dtl)
		-- WHERE  
		-- vd.wStatus <> 'T'
		GROUP BY vd.wVIPServiceRid
	)
	-- 呢個TEMP TABLE 再FILTER 走T 左既Record
	,cteDtlRidFil AS (
		SELECT 
		cdr.RowID,
        cdr.wVIPServiceRid	
		FROM cteDtlRid cdr
		INNER JOIN Rollsmary.dbo.eVIPServiceDtl vd
			ON vd.RowID = cdr.RowID
		WHERE 
		vd.wStatus <> 'T'
	)
	INSERT INTO #sAgentContactList
	(
	    AgentCodeIn,
	    CompNo,
	    ContactType,	   
	    ContactRemark,
	    RollTranNo,
	    RecStatus,
	    UpdDT
	)
	SELECT 
		evs.wAgentCodeIn,
		evs.wCompNo,
		'VIP',
		N'接觸途徑: ' + ml.wTitle + CHAR(13)+CHAR(10)+
		N'服務類型1: ' + ml2.wTitle + CHAR(13)+CHAR(10)+
		N'服務類型2: ' + ml3.wTitle + CHAR(13)+CHAR(10)+
		N'詳情: ' + vd.wRemark, 
		evs.wRollTranNo,
		evs.wStatus,
		evs.wUpdDt
	FROM cteVIPService evs
	INNER JOIN cteDtlRidFil dr -- updated on 01/09/2020
		ON evs.RowID = dr.wVIPServiceRid 
	INNER JOIN Rollsmary.dbo.eVIPServiceDtl vd
		ON vd.RowID = dr.RowID
	LEFT JOIN Rollsmary.dbo.mLookUp ml
		ON ml.wCode = evs.wInTouchType 
		AND ml.wType = 'TOUCH_TYPE' 
		AND ml.wActive = 'Y'
	LEFT JOIN Rollsmary.dbo.mLookUp ml2
		ON ml2.wCode = evs.wServiceCategory 
		AND ml2.wType = 'Serv_Catgy' 
		AND ml2.wActive = 'Y'
	LEFT JOIN Rollsmary.dbo.mLookUp ml3
		ON ml3.wCode = evs.wServiceSubCategory 
		AND ml3.wType = 'Serv_SubCatgy' 
		AND ml3.wActive = 'Y'


	-- Pit
	INSERT INTO #sAgentContactList
	(
	    AgentCodeIn,
	    CompNo,
	    ContactType,
	    ContactRemark,
	    RollTranNo,
	    RecStatus,
	    UpdDT
	)
	SELECT 
		TOP(10)
		pt.AgentCodeIn,
		pc.CompNo,
		'PIT',
		pc.ContactDetail,
		pt.RollTranNo,
		Pt.RecStatus,
		pc.UpdDT
	FROM dbo.PitContact pc
	INNER JOIN dbo.PitTran pt
		ON pc.PitTranRID = pt.RowID
	WHERE 
		pc.RecStatus = 'A'
		AND (pc.CompNo = @sCompNo  OR @sCompNo = 0)
		AND pt.AgentCodeIn = @sAgentCodeIn
	ORDER BY 
		pc.UpdDT DESC

	INSERT INTO #sAgentContactList
	(
	    AgentCodeIn,
	    CompNo,
	    ContactType,
	    ContactRemark,
	    RollTranNo,
	    RecStatus,
	    UpdDT
	)	
	SELECT 
		TOP(3)
		ert.wAgentCodeIn,
		ert.wCompNo,
		'MD',
		--emcn.wOnSiteRemark + CASE WHEN emcn.wContactRemark <> '' THEN CHAR(13)+CHAR(10)+ CHAR(13)+CHAR(10) + emcn.wContactRemark ELSE '' END,  -- old
		-- OP#35991, 集團接觸MD內容修正
		CASE WHEN emcn.wOnSiteRemark <> '' THEN
			N'MD駐場接觸' + CHAR(13) + CHAR(10) +
			N'負責人:' + ISNULL(mu.wCName, '') + CHAR(13) + CHAR(10) +
			N'接觸簡報:' + emcn.wOnSiteRemark
		ELSE
			''
		END
		+ CASE WHEN emcn.wOnSiteRemark <> '' THEN CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) ELSE '' END +
		CASE WHEN emcn.wContactRemark <> '' OR emcn.wAbsentRemark <> '' THEN
			N'MD原跟進接觸' + CHAR(13) + CHAR(10) +
			N'負責人:' + ISNULL(mu2.wCName, '') + CHAR(13) + CHAR(10) +
			N'接觸簡報:' + emcn.wContactRemark +
			CASE WHEN emcn.wAbsentRemark <> '' THEN
				CHAR(13) + CHAR(10) + N'不在場接觸原因:' + emcn.wAbsentRemark
			ELSE
				''
			END
		ELSE
			''
		END,
		ert.wTranNo,
		ert.wStatus,
		emcn.wUpdDt
	FROM Rollsmary.dbo.eMDContactNotes emcn
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON emcn.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.mUsr mu -- 駐場接觸
		ON emcn.wOnSiteContactBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr mu2 -- MD原跟進接觸
		ON emcn.wFollowBy = mu2.RowID
	WHERE 
		ert.wAgentCodeIn = @sAgentCodeIn
		AND (ert.wCompNo = @sCompNo OR @sCompNo = 0)
	ORDER BY 
		emcn.wUpdDt DESC

	INSERT INTO #sSuspendList
	(
	    RollTranNo
	)
	SELECT 
		ert.wTranNo
	FROM Rollsmary.dbo.eRollingCentreDtl rcd
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.RowID = rcd.wRefNo
	WHERE 
		rcd.wType = 'R_SUSPEND'
		AND rcd.wStatus = 'O'
		AND (rcd.wCompNo = @sCompNo OR @sCompNo = 0)
		AND ert.wAgentCodeIn = @sAgentCodeIn


	UPDATE sacl SET sacl.RecStatus = 'S'
	FROM #sAgentContactList sacl
	INNER JOIN #sSuspendList sl
		ON sl.RollTranNo = sacl.RollTranNo

	SELECT 
		sacl.AgentCodeIn,
		ISNULL(ma.wAgentCode_Display,N'') AS AgentCodeDisplay,
		ISNULL(ma.wCName, N'') AS AgentName,
        sacl.CompNo,
        sacl.ContactType,
        sacl.ContactRemark,
        sacl.RollTranNo,
        sacl.RecStatus,
        sacl.UpdDT
	FROM #sAgentContactList sacl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = sacl.AgentCodeIn


	IF OBJECT_ID('tempdb..#sAgentContactList') IS NOT NULL
		DROP TABLE #sAgentContactList

	IF OBJECT_ID('tempdb..#sSuspendList') IS NOT NULL
		DROP TABLE #sSuspendList
END
GO
