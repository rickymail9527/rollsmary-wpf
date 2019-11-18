SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentSpecialCreate]
	/* 
		OP#20576 會籍開戶條件，特批開戶報表

		exec [spq].[GetRptAgentSpecialCreate] '','2018-08-20','2018-08-30','N'
	*/
	@pAgentCodeIn   VARCHAR(14),
	@pFromDate	    DATETIME,
	@pToDate		DATETIME,
	@pIncludeInactiveAccount AS			VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUseArchRollTran				VARCHAR(1),
			@sTable							VARCHAR(50),
			@sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00',
			@sNow							DATETIME2(7) =  dbo.fnUTC8Now();

	SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
	FROM dbo.mSysTable mst WITH(NOLOCK)
	WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))
	SET @sTable = 'eRollTran'
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
										@pDateTime = @sNow, -- varchar(20)
										@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wInDateTime FROM dbo.eRollTran WITH (NOLOCK)
		UNION ALL
		Select RowID, wAgentCodeIn, wInDateTime FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	),cteAllLastInDateTime AS(
		SELECT art.wAgentCodeIn, MAX(art.wInDateTime) AS wLastInDateTime
		FROM cteAllRollTran  art
		WHERE (ISNULL(@pAgentCodeIn,'') = '' OR art.wAgentCodeIn = @pAgentCodeIn)
		GROUP BY art.wAgentCodeIn
	),cetFollow AS (
		SELECT mf.wAgentCodeIn, md.wCode, mu.RowID, mu.wCName, mt.wName AS wTeamName
		FROM dbo.mAgentFollow mf WITH (NOLOCK)
		INNER JOIN dbo.mAgentFollowDtl mfd WITH (NOLOCK) ON mfd.wAgentFollowRid = mf.RowID 
		INNER JOIN dbo.mUsr mu WITH (NOLOCK) ON mu.RowID = mfd.wUsrRid 
		INNER JOIN dbo.mDepartment md WITH (NOLOCK) ON md.RowID = mf.wDeptRid
		INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = mu.wCompNo
		LEFT JOIN dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = mf.wTeamRid
		WHERE (ISNULL(@pAgentCodeIn,'') = '' OR mf.wAgentCodeIn = @pAgentCodeIn) AND 
				mf.wStatus = 'A' AND 
				mfd.wStatus = 'A' AND 
				md.wActive = 'A' AND
				mfd.wIsMainInCharge = 'Y' AND 
				mfd.wYearMth = '' AND 
				mf.wYearMth = '' AND 
				(md.wCode = 'DEVELOP' OR (md.wCode = 'HOUSEKEEPER' AND mc.wLocation = 'macau'))
	)

	SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wAgentCode, ma.wCName AS wAgentCName, ma.wNickName, mamd.wCName AS wMDBoss_CName,
		   lu.wTitle AS wAgentTypeTitle, ma.wCreateDate, DATEDIFF(DAY,ma.wCreateDate,@sNow) AS wDiffCreateDateDayCnt, mc.wCName AS wCageCName, 
		   mlu.wTitle AS wLocationTitle, alidt.wLastInDateTime, DATEDIFF(DAY,alidt.wLastInDateTime,@sNow) AS wLastInDateTimeDayCnt, mae.wIsSpecialCreateQualified,
		   mu.wCName AS wProposer, --申請人
		   md.wCName AS wPropoDept, --申請部門
		   vipf.wCName AS wVIPFollowCName, -- VIP跟進同事澳門主助理
		   mdf.wTeamName AS wMDTeamName, --MD跟進組
		   mdf.wCName AS wMDFollowCName --MD跟進同事
	FROM dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent mamd WITH(NOLOCK) ON mamd.wType = 'AUTH' AND mamd.wAuthIdentity = 'MDBOSS' AND mamd.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND mamd.wStatus = 'A'
	LEFT JOIN cteAllLastInDateTime alidt ON alidt.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.wUsrId = mae.wFollowByUsrID
	LEFT JOIN dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
	LEFT JOIN cetFollow vipf ON vipf.wCode = 'HOUSEKEEPER' AND vipf.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cetFollow mdf ON mdf.wCode = 'DEVELOP' AND mdf.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
	LEFT JOIN dbo.mCage mcg WITH(NOLOCK) ON mcg.wCompNo = ma.wCompNo AND mcg.wCageCodeIn = ma.wCageCodeIn
	LEFT JOIN dbo.mLookUp lu WITH(NOLOCK) ON lu.wType = 'AGENTTYPE' AND lu.wActive = 'Y' AND lu.wCode = ma.wAgentType
	LEFT JOIN dbo.mLookUp mlu WITH(NOLOCK) ON mlu.wType = 'COUNTRY' AND mlu.wActive = 'Y' AND mlu.wCode = mc.wLocation
	WHERE ma.wStatus = 'A' AND
		  ma.wType = 'AGENT' AND
		  ma.wCreateDate >= @sAgentCreateCheckStartDateTime AND
		  (ISNULL(@pAgentCodeIn,'') = '' OR ma.wAgentCodeIn = @pAgentCodeIn) AND
		  (ISNULL(@pFromDate,'') = '' OR ma.wCreateDate >= @pFromDate ) AND
		  (ISNULL(@pToDate,'') = '' OR ma.wCreateDate <= @pToDate) AND
		  mamd.wAgentCodeIn IS NOT NULL and (mamd.wStatus='A' OR @pIncludeInactiveAccount='Y')
	ORDER BY mae.wIsSpecialCreateQualified DESC,ma.wCreateDate DESC
		 
END



GO
