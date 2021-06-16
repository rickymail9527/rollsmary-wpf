SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRelation]
/*
	Description:
	************
	This SP is used to get a list of related agents of an agent for insert/update

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetAgentRelation] '1000010180', 'N'	, 1, 20
	*/

	@pAgentCodeIn VARCHAR(14),
	@pOtherAgent CHAR(1) = 'N',	-- N = 相關戶口 | Y = 其他戶口
    @pPageNum INT,
	@pPageSize INT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sOtherAgent CHAR(1) = @pOtherAgent,
			@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
			@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	/*
	DECLARE @sResult TABLE
	(
		RowID			BIGINT, 
		CurDateTime	DATETIME2(7),
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		AgentCodeIn	VARCHAR(14),
		RelateAgentCodeIn	VARCHAR(14),
		Relation			VARCHAR(30),
		UpdBy				BIGINT,
		UpdDt				DATETIME2(7),
		RecStatus				CHAR(1),
		AgentCode_Display	nvarchar(30),
		CName				nvarchar(50)
	)
	*/

	;WITH cteAllAgentRelation AS (
	   SELECT RowID, wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, wUpdDt, wStatus 
	   FROM RollsMary.dbo.eAgentRelation ear
	   WHERE
		ear.wAgentCodeIn = @sAgentCodeIn
		AND
			ear.wStatus = 'A'  
		AND
			((@sOtherAgent = 'N' AND ear.wRelation IN ('AGENT', 'NORELATION'))
			OR
			(@sOtherAgent = 'Y' AND ear.wRelation NOT IN ('AGENT', 'NORELATION'))) 
	   UNION ALL
	   SELECT RowID, wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, wUpdDt, wStatus 
	   FROM RollsMary.arch.vwAgentRelation vwar
	   WHERE
	   vwar.wAgentCodeIn = @sAgentCodeIn
		AND
			vwar.wStatus = 'A'  
		AND
			((@sOtherAgent = 'N' AND vwar.wRelation IN ('AGENT', 'NORELATION'))
			OR
			(@sOtherAgent = 'Y' AND vwar.wRelation NOT IN ('AGENT', 'NORELATION')))   
		)
	, rtn AS ( SELECT
		DISTINCT
		ar.RowID,
		ar.wCurDateTime AS CurDateTime,
		ar.wCompNo AS CompNo,
		ar.wCageCodeIn AS CageCodeIn,
		ar.wAgentCodeIn AS AgentCodeIn,
		ar.wRelateAgentCodeIn AS RelateAgentCodeIn,
		ar.wRelation AS Relation,
		ar.wUpdBy AS UpdBy,
		ar.wUpdDt AS UpdDt,
		ar.wStatus AS RecStatus,
		ISNULL(ag.wAgentCode_Display, N'') AS AgentCode_Display,
		ISNULL(ag.wCName, N'') AS CName
	
		FROM cteAllAgentRelation ar
		INNER JOIN RollsMary.dbo.mAgent ag ON
		ar.wRelateAgentCodeIn = ag.wAgentCodeIn 
		WHERE
			ag.wStatus <> 'T'

	), rtnCnt AS (
		SELECT COUNT(*) AS RecordCount FROM rtn
	)
	SELECT
		
		rtn.RowID,
		rtn.CurDateTime,
		rtn.CompNo,
		rtn.CageCodeIn,
		rtn.AgentCodeIn,
		rtn.RelateAgentCodeIn,
		rtn.Relation,
		rtn.UpdBy,
		rtn.UpdDt,
		rtn.RecStatus,
		rtn.AgentCode_Display,
		rtn.CName,
		rtnCnt.RecordCount
		FROM rtn, rtnCnt
		ORDER BY rtn.CurDateTime DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY


END
GO
