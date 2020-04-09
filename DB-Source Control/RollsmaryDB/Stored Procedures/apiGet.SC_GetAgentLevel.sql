SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SC_GetAgentLevel]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	戶口架構
	*/

	-- exec apiGet.SC_GetAgentLevel '', 'AA9707'
	-- exec apiGet.SC_GetAgentLevel '1000010180', ''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn		VARCHAR(14),	-- AgentCodeIn
		wAgentCode			NVARCHAR(20),	-- AgentCode
		wAgentCName			NVARCHAR(50),	-- Agent中文名稱
		wAgentLevel			INT,			-- AgentLevel
		wAccountType		VARCHAR(10),	-- 級別, 1 - 7 see below
		wAccountTypeName	NVARCHAR(5),	-- 1:太陽客戶, 2:金太陽, 3:卓越, 4:非凡, 5:奇蹟, 6:傳奇, 7:至尊
		wIsShare			CHAR(1),		-- 股東 Y/N
		wIsHighDeposit		CHAR(1),		-- 大額 Y/N
		wIsMthInterest		CHAR(1)			-- 月息 Y/N
	);
	select * from @sRtnLst
	return	
	--*/
	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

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

	;With cteStore AS
	(
		SELECT TOP 1 * FROM eChipTran WHERE wAgentCodeIn = @sAgentCodeIn AND wType = 'B' ORDER By wCurDateTime
	)
	SELECT 
		wAgentCodeIn = a.wAgentCodeIn
		,wAgentCode = a.wAgentCode
		,wAgentCName = a.wCName
		,wAgentLevel = al.wAgentLevel
		,wAccountType = a.wAccountType
		,wAccountTypeName = luAccountType.wTitle
		-- 股東:股本>0
		,wIsShare = CASE WHEN cr.wCapitalAmt > 0 OR cr.wForeignCapitalAmt > 0 THEN 'Y' ELSE 'N' END
		-- 大額: 集團結存 + 月息 >=  1000萬
		,wIsHighDeposit  = CASE WHEN ISNULL(cc.wGrpTotAmt_Cash, 0) + ISNULL(cr.wCapitalAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END
		-- 月息: 月息>0
		,wMthInterest = CASE WHEN ISNULL(cr.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
	FROM mAgentLevel al
	LEFT JOIN mAgent a
		ON a.wAgentCodeIn = al.wLvlAgentCodeIn AND ISNULL(al.wExpireYearMth , '') = ''
	LEFT JOIN eCreditTran cr
		ON cr.wAgentCodeIn = a.wAgentCodeIn
			AND cr.wStatus = 'O' AND cr.wCurrCode = 'HKD'
	LEFT JOIN cteStore cc
		ON cc.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mLookUp luAccountType
		ON a.wAccountType = luAccountType.wCode
			AND luAccountType.wType = 'AGENT_ACCT_TYPE'
			AND luAccountType.wActive = 'Y'
	WHERE 
		al.wAgentCodeIn  = @sAgentCodeIn
		AND a.wType = 'AGENT'
		AND a.wStatus = 'A'
		--AND cr.wCurrCode = 'HKD'
END

GO
GRANT EXECUTE ON  [apiGet].[SC_GetAgentLevel] TO [ITUserSU]
GO
