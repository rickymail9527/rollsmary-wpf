SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentRelation] 
	@pAgentCodeIn VARCHAR(14)
	, @pOtherAgent CHAR(1) = 'N'	-- N = 相關戶口 | Y = 其他戶口

	/*
	EXEC [spq].[GetAgentRelation] '1000010180', 'N'	
	*/
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	WITH cteAllAgentRelation AS (
	   SELECT RowID, wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, wUpdDt, wStatus 
	   FROM dbo.eAgentRelation AS ear
	   UNION ALL
	   SELECT RowID, wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wRelateAgentCodeIn, wRelation, wUpdBy, wUpdDt, wStatus 
	   FROM arch.vwAgentRelation AS vwar
	)
	SELECT ar.RowID,
		  ar.wCurDateTime,
		  ar.wCompNo,
		  ar.wCageCodeIn,
		  ar.wAgentCodeIn,
		  ar.wRelateAgentCodeIn,
		  ISNULL(mlu.wTitle, '') AS wRelation,
		  ar.wUpdBy,
		  ar.wUpdDt,
		  ar.wStatus,
	ag.wAgentCode,
	ag.wAgentCode_Display,
	ag.wCName,
	ag.wNickName,
	md.wCName AS wMDBossCName,
	md.wNickName AS wMDBossNickName
	FROM cteAllAgentRelation ar
	INNER JOIN dbo.mAgent ag ON
	ar.wRelateAgentCodeIn = ag.wAgentCodeIn 
	LEFT JOIN dbo.magent md ON
	ar.wAgentCodeIn = md.wUpLvlAgentCodeIn AND md.wAuthIdentity = 'MDBOSS' AND md.wType = 'AUTH' AND md.wStatus = 'A'
	LEFT JOIN dbo.mLookUp AS mlu ON ar.wRelation = mlu.wCode AND mlu.wType = 'AGENT_RELATE'
	WHERE
		ar.wAgentCodeIn = @pAgentCodeIn
	AND
		ar.wStatus = 'A'  
	AND 
		ag.wStatus != 'T'
	AND
		((@pOtherAgent = 'N' AND ar.wRelation = 'AGENT')
		OR
		(@pOtherAgent = 'Y' AND ar.wRelation != 'AGENT'))   


END
GO
