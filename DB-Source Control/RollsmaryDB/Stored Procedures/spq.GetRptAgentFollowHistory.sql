SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentFollowHistory] 
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6) --null = ALL
AS
BEGIN
    /*
	select * from mAgent where wAgentCodeIn = '1000010180'
	exec [spq].[GetRptAgentFollowHistory]  '1000010180',''
	exec [spq].[GetRptAgentFollowHistory]  '1000010180',null
	exec [spq].[GetRptAgentFollowHistory]  '1000010180','201806'
	exec [spq].[GetRptAgentFollowHistory]  '5000031405',''
	exec [spq].[GetRptAgentFollowHistory]  '5000031405',null

*/
    DECLARE
	   @sStarCounter INT,
	   @wType		  NVARCHAR(10),
	   @sCurYearMth  VARCHAR(6) = dbo.fnGetNowPeriodYearMonth(95);

    SET NOCOUNT ON;
    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT @sStarCounter = COUNT(*)
    FROM mAgentIdentity mai
    WHERE mai.wType = 'STAR'
		AND mai.wValue = 'Y'
		AND mai.wAgentCodeIn = @pAgentCodeIn;

    --SELECT FORMAT(GETDATE(),'yyyy') + FORMAT(GETDATE(),'MM')

    -- YearMth 不能只 select Month
    IF LEN(@pYearMth) < 4
	   SET @pYearMth = '999999';

    IF (@pYearMth >= @sCurYearMth)
	   SET @pYearMth = '';

    SELECT TOP 1 @wType = mlu.wTitle FROM fnGetAgentIdentity(@pAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = wAgentIdentity AND mlu.wType = 'AGENTIDENTITY';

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

    /*
    	SET @wType = CASE
    					  WHEN @wType = 'SHARE' THEN N'股東'
    					  WHEN @wType = 'SEC_SHARE' THEN N'二線股東'
    					  WHEN @wType = 'GAMBLERS' THEN N'玩家'
    					  WHEN @wType = 'AGENT' THEN N'代理'
    					  WHEN @wType = 'CREDIT_GAMBLERS' THEN N'批額玩家'
    					  WHEN @wType = 'CREDIT_AGENT' THEN N'二線玩家'
    					  WHEN @wType = 'SEC_AGENT' THEN N'二線代理'
    					  WHEN @wType = 'SEC_CREDIT_GAMBLERS' THEN N'二線批額玩家'
    					  WHEN @wType = 'SEC_CREDIT_AGENT' THEN N'二線批額代理'
    					  WHEN @wType = 'SEC_GAMBLERS' THEN N'二線玩家'
    				  END;
    */


    SELECT
	   m.wAgentCodeIn AS wAgentID,
	   m.wAgentCode_Display AS wAgentCode,
	   m.wCName AS wAgentName,
	   MAX(IIF(mAF.wYearMth = '', @sCurYearMth, mAF.wYearMth)) AS wYearMth,
	   @wType AS wType,
	   (CASE WHEN @sStarCounter > 0 THEN N'無' ELSE N'有' END) AS wStar,
	   t.wName AS wAgentTeamName,
	   u.wUsrId AS wAgentFollowUsrId,
	   u.wCName AS wAgentFollowCName,
	   MAX(mAFDTL.wUpdDt) AS wAgentFollowUpdDt,
	   mAFDTL.wCurDateTime AS wAgentFollowCurDt
    FROM dbo.mAgentFollow mAF
    INNER JOIN mAgentFollowDtl mAFDTL ON mAF.wOrgRID = mAFDTL.wAgentFollowRid
								 AND mAF.wYearMth = mAFDTL.wYearMth /*AND maf.wStatus = 'A' AND mAFDTL.wStatus = 'A'*/
    LEFT JOIN dbo.mTeam t ON mAF.wTeamRid = t.RowId /*AND t.wStatus = 'A'*/
    LEFT JOIN dbo.mAgent m ON mAF.wAgentCodeIn = m.wAgentCodeIn
						AND m.wStatus = 'A'
    LEFT JOIN dbo.mUsr u ON mAFDTL.wUsrRid = u.RowID
					   AND u.wStatus = 'ACTIVE'
    INNER JOIN dbo.mDepartment d ON mAF.wDeptRid = d.RowID
							 AND d.wActive = 'A'
							 AND d.wCode = 'DEVELOP'
    WHERE (   ISNULL(@pAgentCodeIn, '') = ''
		    OR mAF.wAgentCodeIn = @pAgentCodeIn
		)
		AND (   @pYearMth IS NULL
			   OR (	mAF.wYearMth LIKE '%' + @pYearMth + '%'
					AND @pYearMth <> ''
				 )
			   OR (mAF.wYearMth = @pYearMth)
			   OR (	@pYearMth = FORMAT(GETDATE(), 'yyyy')
					AND mAF.wYearMth = ''
			)
		    )
	GROUP BY
		m.wAgentCodeIn,
		m.wAgentCode_Display,
		m.wCName,
		t.wName,
		u.wUsrId,
		u.wCName,
		mAFDTL.wCurDateTime,
		mAFDTL.wStatus
    ORDER BY 
		mAFDTL.wCurDateTime DESC, 
		mAFDTL.wStatus;

END;



GO
