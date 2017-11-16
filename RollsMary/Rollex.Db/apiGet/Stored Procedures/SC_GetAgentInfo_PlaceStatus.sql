CREATE PROCEDURE  [apiGet].[SC_GetAgentInfo_PlaceStatus]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	戶口概況 - 場面狀況
	*/

	-- exec apiGet.SC_GetAgentInfo_PlaceStatus '', 'AA9999'
	-- exec apiGet.SC_GetAgentInfo_PlaceStatus '1000010180', ''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn	VARCHAR(14),	-- AgentCodeIn
		wCompNo			INT,			-- 在場CompNo
		wCompCName		NVARCHAR(30)	-- 在場CompCName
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

	SELECT distinct @sAgentCodeIn As wAgentCodeIn, rt.wCompNo, c.wCName as wCompCName from eRollTran rt WITH (NOLOCK) 
	INNER JOIN mCompany c ON rt.wCompNo = c.wCompNo 
	where wAgentCodeIn = @sAgentCodeIn and rt.wStatus = 'O' and rt.wCompNo IN (SELECT wCompNo FROM mCompany)
	ORDER BY rt.wCompNo
END