SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgent_ByFollow] 
	@pAgentCodeIn varchar(14) = '',
	@pSubsidiary  varchar(1) = 'N',		-- 下線 OR 指定AGENT
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @pSubsidiary = ISNULL(@pSubsidiary, 'N');

	WITH cteFilterAgent
	AS (
		SELECT wAgentCodeIn
		FROM dbo.mAgentLevel
		WHERE (wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND wExpireYearMth = ''
			AND ((@pSubsidiary = 'Y')
			OR (@pSubsidiary = 'N' AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')))
		GROUP BY wAgentCodeIn
		), cteData
	AS (
		SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode_Old, ma.wAgentCode_Display,
			ma.wAgentCode, ma.wAgentCodeIn, ma.wCName, ma.wNickName, ma.wSex, ma.wTel, 
			ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wAccountType, ma.wCreateDate, ma.wStatus, ma.wAgentType AS wType, ma.wUpdBy, ma.wUpdDt, 
            ma.wIsShareGrp, ma.wShareLevel, ma.wShareGrp--, cg.wCName AS wCageCName
		FROM dbo.mAgent ma
		INNER JOIN cteFilterAgent cfa ON ma.wAgentCodeIn = cfa.wAgentCodeIn
		--INNER JOIN mCage cg ON cg.wCageCodeIn = ma.wCageCodeIn
		WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'T'
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wAgentCode_Display DESC, wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END

GO
