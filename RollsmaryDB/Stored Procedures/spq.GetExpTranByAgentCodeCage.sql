SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTranByAgentCodeCage]
(
	@pAgentCode NVARCHAR(20),
	@pCompNo		INT,
	@pCageCodeIn VARCHAR(14),
	@pYearMth	VARCHAR(6)
)
AS
BEGIN

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

     ;WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn, eet.wAmount, eet.wCurDateTime, eet.wAgentCodeIn, eet.wExpTargetCode, eet.wExpCode, eet.wExpSubCode1 
		  FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn, vet.wAmount, vet.wCurDateTime, vet.wAgentCodeIn, vet.wExpTargetCode, vet.wExpCode, vet.wExpSubCode1 
		  FROM arch.vwExpTran AS vet WITH (NOLOCK) WHERE @sUseArcheExpTran = 'Y'
	)
	SELECT  e.RowID,e.wCompNo, e.wCageCodeIn, c.wCName AS wCompCName, cg.wCName AS wCageCName,
			a.wAgentCode,a.wCName AS wAgentCName, e.wPeriodCodeIn, e.wAmount, 
			em2.wCName AS wExpCName, ISNULL(em1.wCName, N'') 
            + (CASE WHEN isnull(em1.wCName, '') <> '' AND isnull(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
            THEN em2.wCName ELSE '' END) + (CASE WHEN isnull(em2.wCName, '') <> '' AND isnull(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
            + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc, e.wCurDateTime
	FROM    cteAllExpTran AS e LEFT OUTER JOIN
            dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
			dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
            dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
            dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
			dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
            dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
            dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM'
	WHERE (@pCompNo = 0 OR @pCompNo = e.wCompNo)
	AND (ISNULL(@pCageCodeIn,'') = '' OR @pCageCodeIn = e.wCageCodeIn)
	AND (a.wAgentCode = @pAgentCode OR a.wAgentCode_Old = @pAgentCode)
	AND  sp.wYear + sp.wMonth = @pYearMth
	ORDER BY e.wCurDateTime
END
GO
