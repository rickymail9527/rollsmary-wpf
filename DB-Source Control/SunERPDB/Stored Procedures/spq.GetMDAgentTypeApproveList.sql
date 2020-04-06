SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentTypeApproveList]
(
	@pRecStatus		VARCHAR(15),
	@pAgentCodeIn   VARCHAR(14),
	@pApprovedBy  NVARCHAR(100),
	@pUpdBy       NVARCHAR(100),
	@pStartDate     DATE,
	@pEndDate       DATE, 
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

)
AS
BEGIN
	DECLARE
		@sRecStatus		 VARCHAR(15) = @pRecStatus,
	    @sAgentCodeIn    NVARCHAR(50) = @pAgentCodeIn,
	    @sApprovedBy   NVARCHAR(30) = @pApprovedBy,
	    @sUpdBy        NVARCHAR(30) = @pUpdBy,
	    @sStartDate      DATE = @pStartDate,
	    @sEndDate        DATE = @pEndDate, 
	    @sPageSize		 INT = @pPageSize,
	    @sPageNum		 INT = @pPageNum;

	  
	/*
		DECLARE @sResult TABLE (
			RowID                BIGINT, 
			AgentCodeIn          VARCHAR(14),
			AgentCode_Display    NVARCHAR(30),
			AgentCName           NVARCHAR(50),
			RefNo                VARCHAR(30),
			AgentType            VARCHAR(15),
			RecStatus            VARCHAR(15),
			Remark               VARCHAR(MAX),
            CrtTimestamp         DATETIME2(7),
			UpdDT                DATETIME2(7),
			UpdBy                BIGINT,
			CrtBy                BIGINT,
			ApprovedBy           BIGINT,
			UpdCName             NVARCHAR(30),
			ApprovedCName        NVARCHAR(30),
			TeamRID              BIGINT,
			TeamCName            NVARCHAR(40)
		)
	--*/

  	 ;With cteAgentFollow AS (
     SELECT MAX(mt.RowID) AS wTeamRid,MAX(mt.wName) AS wName,maf.wAgentCodeIn
	 FROM RollsMary.dbo.mAgentFollow AS maf
	 INNER JOIN RollsMary.dbo.mAgentFollowDtl AS mafd ON maf.wOrgRID = mafd.wAgentFollowRid AND maf.wYearMth = mafd.wYearMth  
	 INNER JOIN RollsMary.dbo.mTeam AS mt ON maf.wTeamRid = mt.RowID
	 INNER JOIN RollsMary.dbo.mDepartment AS md 
	 ON  mt.wDeptRid = md.RowID
	 WHERE maf.wStatus = 'A' 
	 AND mafd.wStatus = 'A' 
	 AND mafd.wIsMainInCharge = 'Y'
	 AND maf.wYearMth = ''
	 AND md.wActive = 'A'
	 AND md.wCode = 'DEVELOP'
	 GROUP BY maf.wAgentCodeIn
    ),
  cteResult AS (
	SELECT 
    mata.RowID,
	mata.AgentCodeIn,
	ma.wAgentCode_Display AS AgentCode_Display,
	ma.wCName AS AgentCName,
	mata.RefNo,
	mata.AgentType,
	mata.RecStatus,
	mata.Remark,
	mata.CrtTimestamp,
	mata.UpdDT,
	mata.UpdBy,
	mata.CrtBy,
	mata.ApprovedBy,
	ISNULL(mu3.wCName,'') AS UpdCName,
	ISNULL(mu4.wCName,'') AS ApprovedCName,
    ISNULL(caf.wTeamRid,0) AS TeamRID,
	ISNULL(caf.wName,'') AS TeamCName
		
	FROM dbo.MDAgentTypeApprove AS mata 
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mata.AgentCodeIn
	LEFT JOIN cteAgentFollow AS caf ON mata.AgentCodeIn = caf.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr AS mu3 ON mu3.RowID = mata.UpdBy
	LEFT JOIN RollsMary.dbo.mUsr AS mu4 ON mu4.RowID = mata.ApprovedBy
	WHERE
     (@sRecStatus = '' OR (@sRecStatus=mata.RecStatus))
	AND (@sAgentCodeIn = '' OR (@sAgentCodeIn=mata.AgentCodeIn))
	AND (ISNULL(@sApprovedBy,'') = '' OR (@sApprovedBy<>'' AND (@sApprovedBy = mu4.wCName OR @sApprovedBy = mu4.wName)))
	AND (ISNULL(@sUpdBy,'')='' OR (@sUpdBy<>'' AND (@sUpdBy = mu3.wCName OR @sUpdBy = mu3.wName)))
    AND ((mata.UpdDT >= @sStartDate AND mata.UpdDT <= @sEndDate) or
	   (mata.UpdDT >= @sStartDate AND ISNULL(@sEndDate,'')='') or
	   (ISNULL(@sStartDate,'')='' AND mata.UpdDT <= @sEndDate) OR
       (ISNULL(@sStartDate,'') = '' AND ISNULL(@sEndDate,'')=''))
	  
	),
	cteResultCount AS (
	  SELECT Count(DISTINCT(cteResult.RowID)) AS TotalCount
	  FROM cteResult
	)

	 SELECT rtn.*,(SELECT TotalCount FROM cteResultCount) AS TotalCount  FROM 
	 cteResult rtn
	 ORDER BY rtn.UpdDT DESC
          OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY

END
GO
