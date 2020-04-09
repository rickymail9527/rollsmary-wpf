SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRM_GetAgentRemarkHis]
(	
	-- exec apiGet.CRM_GetAgentRemarkHis NULL,'AA9999'
	-- exec apiGet.CRM_GetAgentRemarkHis '1000010180',NULL

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
/*
	declare @sRtnLst as TABLE
	(
		RowID			BIGINT NOT NULL,		-- RowID
		wRemark			NVARCHAR(2000),			-- Remark
		wCurDateTime	DATETIME2(7) NOT NULL,	-- Create DateTime
		wUpdBy			BIGINT  NOT NULL,
		wUpdByCName		NVARCHAR(20),			-- 經手人
		wRemarkStatus	VARCHAR(1)				-- A/T, according to ExpireDate
	);
	select * from @sRtnLst
	return	
*/
	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn NVARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a 
		WHERE(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			AND wType = 'AGENT' AND wStatus = 'A'
	END
	--SELECT @sAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT
		ar.RowID, ar.wRemark, ar.wCurDateTime, ar.wUpdBy, u.wCName AS wUpdByCName, 
		CASE WHEN  CONVERT(DATE, ISNULL(ar.wExpireDateTime,DATEADD(DAY,1,dbo.fnUTC8Now()))) >= CONVERT(DATE,dbo.fnUTC8Now()) THEN 'A' ELSE 'T' END AS wRemarkStatus
	FROM
		mAgentRemarkHis ar
		LEFT JOIN
			mUsr u ON u.RowID = ar.wUpdBy
		WHERE ar.wAgentCodeIn = @sAgentCodeIn
		AND  CONVERT(DATE, ISNULL(ar.wExpireDateTime,DATEADD(DAY,1,dbo.fnUTC8Now()))) >= CONVERT(DATE,dbo.fnUTC8Now())
END
GO
GRANT EXECUTE ON  [apiGet].[CRM_GetAgentRemarkHis] TO [ITUserSU]
GO
