SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentActiveRank]
(	
	/*
	Uo Apps 2015, 
	2.3   Get Agent Dashboard Top5 Active
	列出最多進場次數的五位下線
	*/

	-- exec apiGet.UO_GetAgentActiveRank '1000010180', '201405', 5
	-- exec apiGet.UO_GetAgentActiveRank '1000031235', '201405', 5

	@pAgentCodeIn	VARCHAR(14),			-- 戶口 (必填)
	@pYearMth		VARCHAR(6),				-- 週期 (必填)
	@pRecordNo		INT
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	declare @sRtnLst as TABLE
	(
	  wRank				INT,			--排名
	  wAgentCodeIn		VARCHAR(14),	--下線 CodeIn
		wAgentCode			NVARCHAR(20),	--下線
		wAgentCName			NVARCHAR(50),	--下線名稱
	  wCheckInCnt			INT				--進場次數
	);
	select * from @sRtnLst
	return
	--*/	

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	-- GET 下線
	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')
	------------------------------------------------------------------------------------
		
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wSetType, wPeriodCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wSetType, wPeriodCodeIn from dbo.eRollTranDtl WITH (nolock)
		), cteRoll AS (
    		SELECT 
				rt.wAgentCodeIn,
				SUM(CASE WHEN rtd.wSetType = 'KEY' THEN 1 ELSE 0 END) AS wCheckInCnt
    		FROM
        		mSettlePeriod s WITH (NOLOCK) 
			INNER JOIN
        		cteAllRollTranDtl rtd WITH (nolock)  ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			INNER JOIN
        		cteAllRollTran rt WITH (nolock) ON rt.wTranNo=rtd.wTranNo
			INNER JOIN
        		#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn			
			WHERE 
        		s.wYear + s.wMonth = @pYearMth
			AND
				rtd.wAgentCodeIn <> @pAgentCodeIn
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E') 
			GROUP BY
				rt.wAgentCodeIn
		)
		select * 
		from (
			SELECT --TOP(@pRecordNo)
				CAST((ROW_NUMBER() OVER (ORDER BY r.wCheckInCnt DESC)) AS INT) as wRank, r.wAgentCodeIn, m.wAgentCode, m.wCName AS wAgentCName,
				r.wCheckInCnt
			FROM
				cteRoll r
			INNER JOIN 
				mAgent m ON r.wAgentCodeIn = m.wAgentCodeIn) r
		where
			r.wRank <= @pRecordNo
		ORDER BY
			r.wRank


	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentActiveRank] TO [ITUserSU]
GO
