SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRelationMappingDtl]
(
	@pRefTable		VARCHAR(20),
	@pRefRid        BIGINT,
	@pMappingRefTable		VARCHAR(20),
	@pMappingRefRid        BIGINT
)
AS
BEGIN
	DECLARE
		@sRefTable		    VARCHAR(20) = @pRefTable,
	    @sRefRid            BIGINT = @pRefRid,
		@sMappingRefTable   VARCHAR(20) = @pMappingRefTable,
	    @sMappingRefRid     BIGINT = @pMappingRefRid
		;

   CREATE TABLE #RelationList(
        RowID                BIGINT,
	    RelationRid          BIGINT,
		Relation             VARCHAR(14),
	    RefTable             VARCHAR(50),
	    RefRid               BIGINT,
	    CName                NVARCHAR(50),
	    BirthDate            DATE,
		IDNo                 VARCHAR(50),
	    MatchContent         NVARCHAR(100),
		MatchContent_Display NVARCHAR(100),
		CustType             VARCHAR(20),
		AgentCodeIn          VARCHAR(14),
		AgentCodeIn_Display  NVARCHAR(30)
   );

    CREATE TABLE #Rtn(
        RowID                BIGINT,
	    RelationRid          BIGINT,
		Relation             VARCHAR(14),
	    RefTable             VARCHAR(50),
	    RefRid               BIGINT,
	    CName                NVARCHAR(50),
	    BirthDate            DATE,
		IDNo                 VARCHAR(50),
	    MatchContent         NVARCHAR(100),
		MatchContent_Display NVARCHAR(100),
		CustType             VARCHAR(20),
		AgentCodeIn          VARCHAR(14),
		AgentCodeIn_Display  NVARCHAR(30)
   );

   INSERT INTO #RelationList
   EXEC spq.GetRelationListByRefRid @pRefTable = @sRefTable, -- varchar(20)
                                    @pRefRid = @sRefRid,    -- bigint
                                    @pRelation = '', -- varchar(20)
                                    @pPageSize = 99999,  -- int
                                    @pPageNum = 1    -- int
   
   IF NOT EXISTS(SELECT 1 FROM #RelationList rl WHERE rl.RefTable = @sMappingRefTable AND rl.RefRid = @sMappingRefRid)
   BEGIN
       INSERT INTO #Rtn
	   SELECT
	   0 AS RowID,
	   0 AS RelationRid,
	   '' AS Relation,
	   @sMappingRefTable AS RefTable,
	   @sMappingRefRid AS RefRid,
	   ma.wCName AS CName,
	   ma.wBirthDate AS BirthDate,
	   ma.wIDNo AS IDNo,
	   '' AS MatchContent,
	   '' AS MatchContent_Display,
	   'AUTH' AS CustType,
	   ma.wAgentCodeIn AS AgentCodeIn,
	   ma.wAgentCode_Display AS AgentCodeIn_Display
	   FROM RollsMary.dbo.mAgent AS ma
	   WHERE @sMappingRefTable = 'mAgent' AND ma.RowID = @sMappingRefRid
	   AND ma.wType = 'AUTH'
	   AND ma.wStatus = 'A'
	   AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	   UNION ALL
	   SELECT
	   0 AS RowID,
	   0 AS RelationRid,
	   '' AS Relation,
	   @sMappingRefTable AS RefTable,
	   @sMappingRefRid AS RefRid,
	   c.CustName AS CName,
	   c.BirthDate AS BirthDate,
	   '' AS IDNo,
	   '' AS MatchContent,
	   '' AS MatchContent_Display,
	   'CUST' AS CustType,
	   ma.wAgentCodeIn AS AgentCodeIn,
	   ma.wAgentCode_Display AS AgentCodeIn_Display
	   FROM dbo.CustomerRelate AS cr 
	   INNER JOIN dbo.Customer AS c ON c.RowID = cr.CustomerRID
	   INNER JOIN RollsMary.dbo.mAgent AS ma ON cr.AgentCodeIn = ma.wAgentCodeIn
	   WHERE @sMappingRefTable = 'Customer' AND c.RowID = @sMappingRefRid
	   AND c.RecStatus = 'A'
	   AND ma.wStatus = 'A'
   END
   ELSE
   BEGIN
       INSERT INTO #Rtn
       SELECT 
			RowID,
			RelationRid,
			Relation,
			RefTable,
			RefRid,
			CName,
			BirthDate,
			IDNo,
			MatchContent,
			MatchContent_Display,
			CustType,
			AgentCodeIn,
			AgentCodeIn_Display
	 FROM #RelationList AS rl
	 WHERE rl.RefTable = @sMappingRefTable AND rl.RefRid = @sMappingRefRid
   end
       
	   SELECT 
	        RowID,
			RelationRid,
			Relation,
			RefTable,
			RefRid,
			CName,
			BirthDate,
			IDNo,
			MatchContent,
			MatchContent_Display,
			CustType,
			AgentCodeIn,
			AgentCodeIn_Display
	   FROM #Rtn

 
	   IF OBJECT_ID('tempdb..#RelationList') IS NOT NULL 
		DROP TABLE #RelationList
	   
	   IF OBJECT_ID('tempdb..Rtn') IS NOT NULL 
		DROP TABLE #Rtn


END
GO
