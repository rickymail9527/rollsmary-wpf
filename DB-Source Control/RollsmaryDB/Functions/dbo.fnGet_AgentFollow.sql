SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGet_AgentFollow] (
    /*
	   SELECT * FROM [dbo].[fnGetMD_AgentFollow](1000002691, '201704', '', 'LEADER', 'N', 0)
	   SELECT * FROM [dbo].[fnGetMD_AgentFollow]('1000002263', '201704', '', 'MEMEBER', 'N', '')

	   --MEMBER =  UserID + MEMBER
	   --[SR.MANAGER2] / [SR.MANAGER1] / [MANAGER] / [LEADER]  =  UserID + LEADER
	   --MANAGMENT = NO UserID + LEADER
	 */
    @pUsrRid		BIGINT,					--User ID
    @pYearMth		VARCHAR(6),
    @pLineGrp		NVARCHAR(10),
    @pRole			VARCHAR(10),			--身份 MEMBER | LEADER
    @pIsCurrent		VARCHAR(1),
	@pTeamList		VARCHAR(1000) = ''      --Filter Team
)
RETURNS @sAgentList TABLE (
    wTeamRID		BIGINT,
	wGroupID		NVARCHAR(100),
	wUsrRiD			BIGINT,
    wRole			VARCHAR(10),
	wLvlAgentCodeIn	VARCHAR(14),
    wAgentCodeIn	VARCHAR(14),
	wIsFollow		VARCHAR(1)		-- 'Y' = Follow Agent    
)
AS
BEGIN

	SET @pYearMth = CASE WHEN ISNULL(@pYearMth,'') = '' THEN FORMAT(GETDATE(),'yyyyMM') ELSE @pYearMth END 
	SET @pRole = ISNULL(@pRole,'');


	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1);
				
		SET @sTable = 'eTeamMembers';
		SET @sDateTime = @pYearMth + '01';
		SELECT @sUseArchTeamMembers = dbo.fnGetUseArchTable(@sTable,@sDateTime, @sUseArchTeamMembers )

	SET @pTeamList = CAST(IIF(ISNULL(@pTeamList, CAST(0 AS VARCHAR(1000))) = CAST(0 AS VARCHAR(1000)), '', @pTeamList) AS VARCHAR(1000));

     --所有組員
    ;
    DECLARE @sAllTeamMembers TABLE (
	   RowID		BIGINT,
	   wRole		VARCHAR(30),
	   wTeamRID		BIGINT,
	   wStatus		CHAR(1),
	   wYearMth		VARCHAR(6),
	   wUsrRID		BIGINT,
	   wGroupID		NVARCHAR(100)
    );

    --所有跟進的戶口
    ;
    DECLARE @sAgentFollow TABLE (	      
	   wTeamRid			BIGINT,
	   wGroupID			NVARCHAR(100),
	   wUsrRid			BIGINT,
	   wAgentCodeIn		VARCHAR(14)
    );
	
	--Get Team
	;
	DECLARE @sTeam TABLE(
		wTeamRID BIGINT,
		wGroupID NVARCHAR(100)
	)

	DECLARE  @sTeamFilter TABLE ( [RowId] INT, [item] nvarchar(4000) )

	-- Add Filter
	INSERT INTO @sTeamFilter
	SELECT RowId,item 
	FROM dbo.[fnSplit] (@pTeamList,',')

	INSERT INTO @sTeam
	SELECT DISTINCT
	   wTeamRID,
	   mt.wGroupID
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
	INNER JOIN dbo.mTeam mt ON etm.wTeamRID = mt.wOrgRID AND etm.wYearMth = mt.wYearMth
	INNER JOIN dbo.mDepartment AS md ON md.RowID = mt.wDeptRID
	INNER JOIN @sTeamFilter tf ON etm.wTeamRID = tf.item OR @pTeamList = ''
    WHERE ((	@pIsCurrent = 'Y'
			AND etm.wYearMth = ''
		 )
		 OR (   @pIsCurrent = 'N'
			   AND etm.wYearMth = @pYearMth
		 )
		)
		AND etm.wStatus = 'A'
		AND (etm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid,0) = 0))
		AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER')
    UNION ALL
    SELECT DISTINCT
	   wTeamRID,
	   mt.wGroupID
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
	INNER JOIN dbo.mTeam mt ON vtm.wTeamRID = mt.wOrgRID AND vtm.wYearMth = mt.wYearMth
	INNER JOIN dbo.mDepartment AS md ON md.RowID = mt.wDeptRID
	INNER JOIN @sTeamFilter tf ON vtm.wTeamRID = tf.item OR @pTeamList = ''
    WHERE @sUseArchTeamMembers = 'Y'
		AND @pIsCurrent = 'N'
		AND vtm.wYearMth = @pYearMth
		AND vtm.wStatus = 'A'
		AND (vtm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid,0) = 0))
		AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER')

	--SELECT * FROM @sTeam
	-----------------------------------------------------------------------------------

    --獲取所有組員
    ;
    INSERT INTO @sAllTeamMembers (	  
							  RowID,
							  wRole,
							  wTeamRID,
							  wStatus,
							  wYearMth,
							  wUsrRID,
							  wGroupID
						   )
    SELECT
	   etm.RowID,
	   CAST(etm.wRole AS VARCHAR(10)),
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
		--AND etm.wRole = 'MEMBER'
		AND (etm.wUsrRID = @pUsrRid OR @pRole != 'MEMBER')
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
		--AND vtm.wRole = 'MEMBER'
		AND (vtm.wUsrRID = @pUsrRid OR @pRole != 'MEMBER')
	
	--SELECT * FROM @sAllTeamMembers
	-----------------------------------------------------------------------------------

    --獲取所有跟進的戶口
    ;
    WITH cteAllAgentFollow AS
    (
	   SELECT
		  maf.wAgentCodeIn,
		  maf.wOrgRID,
		  maf.wTeamRid,
		  t.wGroupID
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
		  mafd.wUsrRid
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
						    wUsrRid,
						    wTeamRid,
							wGroupID
						)
    SELECT
	   maf.wAgentCodeIn,
	   mafd.wUsrRid,
	   maf.wTeamRid,
	   maf.wGroupID
    FROM cteAllAgentFollowDtl mafd
    INNER JOIN cteAllAgentFollow maf WITH (NOLOCK) ON maf.wOrgRID = mafd.wAgentFollowRid
	
	--SELECT * FROM @sAgentFollow
	-----------------------------------------------------------------------------------

	--跟進戶口的下線
    DECLARE @sTmpGrpLevelList  TABLE (
	   wAgentCodeIn		VARCHAR(14),
	   wLvlAgentCodeIn	VARCHAR(14),
	   wTeamRID BIGINT
    );

	--獲取戶口的所有下線
    INSERT INTO @sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wTeamRID
						    )
    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   tal.wTeamRID
    FROM dbo.mAgentLevel mal WITH (NOLOCK)
    INNER JOIN @sAgentFollow tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn 
		AND mal.wAgentCodeIn = CASE WHEN tal.wGroupID = 'PLAYER' THEN tal.wAgentCodeIn ELSE mal.wAgentCodeIn END
    INNER JOIN mAgent ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
    WHERE mal.wEffectYearMth <= @pYearMth
		AND (   mal.wExpireYearMth IS NULL
			   OR mal.wExpireYearMth = ''
			   OR mal.wExpireYearMth >= @pYearMth
		    )
	GROUP BY 
		mal.wAgentCodeIn,
	    mal.wLvlAgentCodeIn,
	    tal.wTeamRID

	--SELECT * FROM @sTmpGrpLevelList

	-----------------------------------------------------------------------------------

    
    INSERT INTO @sAgentList (	  
			wTeamRID		
			,wGroupID		
			,wUsrRiD			
			,wRole			
			,wLvlAgentCodeIn	
			,wAgentCodeIn	
			,wIsFollow		
			)
    SELECT		
	    etm.wTeamRID		
		,etm.wGroupID		
		,etm.wUsrRID			
		,etm.wRole			
		,gl.wLvlAgentCodeIn	
		,gl.wAgentCodeIn	
		,CASE WHEN gl.wAgentCodeIn = gl.wLvlAgentCodeIn THEN 'Y' ELSE 'N' END AS  wIsFollow	
    FROM @sAllTeamMembers etm
    INNER JOIN @sAgentFollow af ON (   af.wUsrRid = etm.wUsrRID
								AND af.wTeamRid = etm.wTeamRID
							)
	INNER JOIN @sTmpGrpLevelList gl ON af.wTeamRid = gl.wTeamRID AND af.wAgentCodeIn = gl.wLvlAgentCodeIn
    INNER JOIN dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = af.wAgentCodeIn
    WHERE 
		  (   @pLineGrp = ''
			   OR ma.wLineGrp = @pLineGrp
			   OR ma.wViewGrp = @pLineGrp
		    )



    RETURN;
END;









GO
