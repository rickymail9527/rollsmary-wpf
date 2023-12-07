SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetMDAgentTypeApproveList]
(
	@pRecStatus		VARCHAR(15)
)
AS
BEGIN
	DECLARE
		@sRecStatus		 VARCHAR(15) = @pRecStatus;
	  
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
			TeamCName            NVARCHAR(40),
			AccountTypeName      NVARCHAR(50)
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
	--mata.UpdBy,
	--mata.CrtBy,
	--mata.ApprovedBy,
	ISNULL(mu3.wCName,'') AS UpdCName,
	ISNULL(mu4.wCName,'') AS ApprovedCName,
    --ISNULL(caf.wTeamRid,0) AS TeamRID,
	ISNULL(caf.wName,'') AS TeamCName,
	ISNULL(mlu.wTitle,'') AS AccountTypeName
	FROM dbo.MDAgentTypeApprove AS mata 
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mata.AgentCodeIn
	LEFT JOIN cteAgentFollow AS caf ON mata.AgentCodeIn = caf.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr AS mu3 ON mu3.RowID = mata.UpdBy
	LEFT JOIN RollsMary.dbo.mUsr AS mu4 ON mu4.RowID = mata.ApprovedBy
	LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON ma.wAccountType = mlu.wCode AND mlu.wActive = 'Y'
	WHERE
     (@sRecStatus = '' OR (@sRecStatus=mata.RecStatus))
	),
	cteResultCount AS (
	  SELECT Count(DISTINCT(cteResult.RowID)) AS TotalCount
	  FROM cteResult
	)
	 SELECT rtn.*,(SELECT TotalCount FROM cteResultCount) AS TotalCount  FROM 
	 cteResult rtn
	 ORDER BY rtn.UpdDT DESC

END
GO
