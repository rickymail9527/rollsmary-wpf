SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnGetMD_AgentDataAnalysis_V2_AgentList] (
    /*
	   SELECT * FROM [dbo].[fnGetMD_AgentDataAnalysis_V2_AgentList](10000000010060, '201510', '', 'LEADER', 10000000010039, 'N', '201510')
	   
	   --MEMBER =  UserID + MEMBER
	   --[SR.MANAGER2] / [SR.MANAGER1] / [MANAGER] / [LEADER]  =  UserID + LEADER
	   --MANAGMENT = NO UserID + LEADER
	 */
    @pUsrRid		BIGINT,			--User ID
    @pYearMth		VARCHAR(6),
    @pLineGrp		NVARCHAR(10),
    @pRole			VARCHAR(10),	--身份 MEMBER | LEADER
    @pIsCurrent		VARCHAR(1)
)
RETURNS @sAgentList TABLE (
    wUsrRiD			BIGINT,
    wRole			VARCHAR(10),
    wAgentCodeIn	VARCHAR(14),
    wTeamRID		BIGINT,
	wGroupID		NVARCHAR(100)
)
AS
BEGIN

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1);
				
		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		SELECT  @sUseArchTeamMembers = dbo.fnGetUseArchTable(@sTable, @sDateTime, @sUseArchTeamMembers);

     --所有組員
    ;
    DECLARE @sAllTeamMembers TABLE (
	   RowID		BIGINT,
	   wRole		VARCHAR(10),
	   wTeamRID		BIGINT,
	   wStatus		CHAR(1),
	   wYearMth		VARCHAR(6),
	   wUsrRID		BIGINT,
	   wGroupID		NVARCHAR(100)
    );

    --所有跟進的戶口
    ;
    DECLARE @sAgentFollow TABLE (
	   wAgentCodeIn VARCHAR(14),
	   wStatus	 CHAR(1),
	   wDtlStatus	 CHAR(1),
	   wUsrRid	 BIGINT,
	   wTeamRid     BIGINT,
	   wUpdDt		 DATETIME2,
	   wDtlUpdDt	 DATETIME2
    );
	
	--Get Team
	;
	DECLARE @sTeam TABLE(
		wTeamRID BIGINT,
		wGroupID NVARCHAR(100)
	)

	INSERT INTO @sTeam
	SELECT DISTINCT
	   wTeamRID,
	   mt.wGroupID
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
	INNER JOIN dbo.mTeam mt ON etm.wTeamRID = mt.wOrgRID AND etm.wYearMth = mt.wYearMth
    WHERE ((	@pIsCurrent = 'Y'
			AND etm.wYearMth = ''
		 )
		 OR (   @pIsCurrent = 'N'
			   AND etm.wYearMth = @pYearMth
		 )
		)
		AND etm.wStatus = 'A'
		AND (etm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid,0) = 0))
    UNION ALL
    SELECT DISTINCT
	   wTeamRID,
	   mt.wGroupID
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
	INNER JOIN dbo.mTeam mt ON vtm.wTeamRID = mt.wOrgRID AND vtm.wYearMth = mt.wYearMth
    WHERE @sUseArchTeamMembers = 'Y'
		AND @pIsCurrent = 'N'
		AND vtm.wYearMth = @pYearMth
		AND vtm.wStatus = 'A'
		AND (vtm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid,0) = 0))

	--SELECT * FROM @sTeam
	-----------------------------------------------------------------------------------

    --獲取所有組員
    ;
    INSERT INTO @sAllTeamMembers (	  RowID,
							  wRole,
							  wTeamRID,
							  wStatus,
							  wYearMth,
							  wUsrRID,
							  wGroupID
						   )
    SELECT
	   etm.RowID,
	   etm.wRole,
	   etm.wTeamRID,
	   etm.wStatus,
	   etm.wYearMth,
	   etm.wUsrRID,
	   t.wGroupID
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
	INNER JOIN @sTeam t
	ON etm.wTeamRID = t.wTeamRID
    WHERE ((	@pIsCurrent = 'Y'
			AND etm.wYearMth = ''
		 )
		 OR (   @pIsCurrent = 'N'
			   AND etm.wYearMth = @pYearMth
		 )
		)
		AND etm.wStatus = 'A'
		AND etm.wRole = 'MEMBER'
		AND (etm.wUsrRID = @pUsrRid OR @pRole = 'LEADER')
    UNION ALL
    SELECT
	   vtm.RowID,
	   vtm.wRole,
	   vtm.wTeamRID,
	   vtm.wStatus,
	   vtm.wYearMth,
	   vtm.wUsrRID,
	   t.wGroupID
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
	INNER JOIN @sTeam t
	ON vtm.wTeamRID = t.wTeamRID
    WHERE @sUseArchTeamMembers = 'Y'
		AND @pIsCurrent = 'N'
		AND vtm.wYearMth = @pYearMth
		AND vtm.wStatus = 'A'
		AND vtm.wRole = 'MEMBER'
		AND (vtm.wUsrRID = @pUsrRid OR @pRole = 'LEADER')
	
	--SELECT * FROM @sAllTeamMembers
	-----------------------------------------------------------------------------------

    --獲取所有跟進的戶口
    ;
    WITH cteAllAgentFollow AS
    (
	   SELECT
		  maf.wAgentCodeIn,
		  maf.wStatus,
		  maf.wOrgRID,
		  maf.wUpdDt,
		  maf.wTeamRid
	   FROM mAgentFollow AS maf WITH (NOLOCK)
	   INNER JOIN @sTeam t
	   ON maf.wTeamRid = t.wTeamRID
	   WHERE ((   @pIsCurrent = 'Y'
			    AND maf.wYearMth = ''
			)
			OR (	  @pIsCurrent = 'N'
				  AND maf.wYearMth = @pYearMth
			)
		    )
		    AND maf.wStatus = 'A'
    ),
	    cteAllAgentFollowDtl AS
    (
	   SELECT
		  mafd.wAgentFollowRid,
		  mafd.wUsrRid,
		  mafd.wStatus,
		  mafd.wUpdDt
	   FROM mAgentFollowDtl AS mafd WITH (NOLOCK)
	   WHERE ((   @pIsCurrent = 'Y'
			    AND mafd.wYearMth = ''
			)
			OR (	  @pIsCurrent = 'N'
				  AND mafd.wYearMth = @pYearMth
			)
		    )
		    AND mafd.wStatus = 'A'
    )
    INSERT INTO @sAgentFollow (   wAgentCodeIn,
						    wStatus,
						    wDtlStatus,
						    wUsrRid,
						    wTeamRid,
						    wUpdDt,
						    wDtlUpdDt
						)
    SELECT
	   maf.wAgentCodeIn,
	   maf.wStatus,
	   mafd.wStatus,
	   mafd.wUsrRid,
	   maf.wTeamRid,
	   maf.wUpdDt,
	   mafd.wUpdDt
    FROM cteAllAgentFollowDtl mafd
    INNER JOIN cteAllAgentFollow maf WITH (NOLOCK) ON maf.wOrgRID = mafd.wAgentFollowRid;


	--SELECT * FROM @sAgentFollow
	-----------------------------------------------------------------------------------

    --獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
    ;
    INSERT INTO @sAgentList (	  wUsrRiD,
						  wRole,
						  wAgentCodeIn,
						  wTeamRID,
						  wGroupID
					   )
    SELECT
	   etm.wUsrRID,
	   etm.wRole,
	   af.wAgentCodeIn,
	   etm.wTeamRID,
	   etm.wGroupID
    FROM @sAllTeamMembers etm
    INNER JOIN @sAgentFollow af ON (   af.wUsrRid = etm.wUsrRID
								AND af.wTeamRid = etm.wTeamRID
							    AND af.wStatus = 'A'
							    AND af.wDtlStatus = 'A'
							)
    INNER JOIN dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = af.wAgentCodeIn
    WHERE 
		  (   @pLineGrp = ''
			   OR ma.wLineGrp = @pLineGrp
			   OR ma.wViewGrp = @pLineGrp
		    )
    GROUP BY etm.wUsrRID,
		   etm.wRole,
		   af.wAgentCodeIn,
		   etm.wTeamRID,			
		   etm.wGroupID;

    RETURN;
END;

GO
