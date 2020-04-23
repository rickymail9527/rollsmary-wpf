SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentFollowHistory] 
	@pAgentCodeIn VARCHAR(14),
	@pPageNum INT = 1,
    @pPageSize INT = 999 
AS
BEGIN
/*
	exec [spq].[GetAgentFollowHistory]  '1000010180'
	exec [spq].[GetAgentFollowHistory]  '1000010180',1,99
*/
	DECLARE @sStarCounter INT,
			@wType NVARCHAR(10),
			@wTodayYearMth varchar(6)

    SET NOCOUNT ON;
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SELECT @sStarCounter = COUNT(*) FROM mAgentIdentity mai WHERE mai.wType = 'STAR' AND mai.wValue = 'Y' AND mai.wAgentCodeIn = @pAgentCodeIn;

	SELECT TOP 1 @wType = wAgentType FROM fnGetAgentIdentity(@pAgentCodeIn);
	
	SET @wTodayYearMth = dbo.fnGetNowPeriodYearMonth(95);

	/*
			SHARE					= 股東
			SEC_SHARE				= 二線股東
			GAMBLERS				= 玩家
			AGENT					= 代理
			CREDIT_GAMBLERS			= 批額玩家
			CREDIT_AGENT			= 批額代理
			SEC_GAMBLERS			= 二線玩家
			SEC_AGENT				= 二線代理
			SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
			SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額
		*/

	SET @wType = 
	CASE 
		WHEN @wType = 'SHARE' THEN N'股東'
		WHEN @wType = 'SEC_SHARE' THEN N'二線股東'
		WHEN @wType = 'GAMBLERS' THEN N'玩家'
		WHEN @wType = 'AGENT' THEN N'代理'
		WHEN @wType = 'CREDIT_GAMBLERS' THEN N'批額玩家'
		WHEN @wType = 'CREDIT_AGENT' THEN N'二線玩家'
		WHEN @wType = 'SEC_AGENT' THEN N'二線代理'
		WHEN @wType = 'SEC_CREDIT_GAMBLERS' THEN N'二線批額玩家'
		WHEN @wType = 'SEC_CREDIT_AGENT' THEN N'二線批額代理'
	END;



	WITH cteData AS
    (
	SELECT  
		m.wAgentCode_Display AS wAgentCode, 
		m.wCName AS wAgentName, 
		@wType AS wType,
		(CASE WHEN @sStarCounter > 0 THEN N'無' ELSE N'有' END) AS wStar, 
		t.wName AS wAgentTeamName, 
		u.wUsrId AS wAgentFollowUsrId, 
		u.wCName AS wAgentFollowCName, 
		MAX(mAFDTL.wUpdDt) AS wAgentFollowUpdDt,
		mAFDTL.wCurDateTime AS wAgentFollowCurDt,
		MAX(CASE WHEN (ISNULL(maf.wYearMth,'') = '') THEN @wTodayYearMth ELSE maf.wYearMth END)  AS wAgentFollowYearMth,
		mAFDTL.wStatus
	FROM 
		dbo.mAgentFollow mAF 
		INNER JOIN mAgentFollowDtl mAFDTL ON maf.wOrgRID = mAFDTL.wAgentFollowRid AND maf.wYearMth = mAFDTL.wYearMth AND mAFDTL.wYearMth = '' /*AND maf.wStatus = 'A' AND mAFDTL.wStatus = 'A'*/
		LEFT JOIN dbo.mTeam t ON  maf.wTeamRid = t.RowID /*AND t.wStatus = 'A'*/
		LEFT JOIN dbo.mAgent m ON maf.wAgentCodeIn = m.wAgentCodeIn AND m.wStatus = 'A'
		LEFT JOIN dbo.mUsr u ON mAFDTL.wUsrRid = u.RowID AND u.wStatus = 'ACTIVE'
		INNER JOIN dbo.mDepartment d ON mAF.wDeptRid = d.RowID AND d.wActive = 'A' AND d.wCode = 'DEVELOP'
	WHERE 
		(ISNULL(@pAgentCodeIn,'') = '' OR mAF.wAgentCodeIn = @pAgentCodeIn)
	GROUP BY 
		m.wAgentCode_Display,
		m.wCName,
		t.wName,
		u.wUsrId,
		u.wCName,
		mAFDTL.wCurDateTime,
		mAFDTL.wStatus
	),
	    cteCount AS
    (
	   SELECT wRecordCount = COUNT(*)FROM cteData
    )
	 SELECT 
	   d.wAgentCode,
	   d.wAgentName,
	   d.wType,
	   d.wStar,
	   d.wAgentTeamName,
	   d.wAgentFollowUsrId,
	   d.wAgentFollowCName,
	   d.wAgentFollowUpdDt,
	   d.wAgentFollowCurDt,
	   d.wAgentFollowYearMth,
	   c.wRecordCount
    FROM cteData d,
	    cteCount c
	ORDER BY
		d.wAgentFollowUpdDt DESC,--OP#22460  Report: MD戶口接觸綜合記錄duplicated問題, 是因為頁面的排序問題, 顯示到了第二頁. 其實頁面是有的, 不是duplicated的問題,所以加上了更改日期為排序 
		d.wAgentFollowCurDt DESC, d.wStatus
   OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS FETCH NEXT @pPageSize ROWS ONLY
	OPTION  ( RECOMPILE );
END;


GO
