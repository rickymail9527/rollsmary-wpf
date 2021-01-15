SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetAgentRollingRank]
(	
	/*
	Uo Apps 2015, 
	2.2   Get Agent Dashboard Top5 Rolling
	列出最多轉碼的五大下線
	*/

	-- exec apiGet.UO_GetAgentRollingRank '1000010180', '201405', 5  
	-- exec apiGet.UO_GetAgentRollingRank '1000031235', '201405', 0 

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
		wRank				int,				--排名
		wAgentCodeIn		VARCHAR(14),		--下線 CodeIn
		wAgentCode			NVARCHAR(20),		--下線
		wAgentCName			NVARCHAR(50),		--下線名稱
		wRoll				NUMERIC(22,4)		--轉碼數(全部轉成HKD)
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
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉返直get 睇睇情況
	--SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')

	SELECT * INTO #subAgentCodeInRolling
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @pAgentCodeIn
	and 
    	((wExpireYearMth >= @pYearMth and wEffectYearMth <= @pYearMth ) or isNull(wExpireYearMth,'') = '')
	------------------------------------------------------------------------------------
		;With cteRoll AS (
			SELECT mabrm.wAgentCodeIn ,
				SUM(mabrm.wRollingAPlayHKD) AS wRoll
			FROM dbo.mAgentBalRollingMonth mabrm
			INNER JOIN #subAgentCodeInRolling ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			WHERE mabrm.wYearMth = @pYearMth
			AND mabrm.wAgentCodeIn <> @pAgentCodeIn
			GROUP BY mabrm.wAgentCodeIn

   -- 		SELECT 
			--	rt.wAgentCodeIn,
			--	CAST(SUM(rtd.wRolling * rtd.wFxRate) AS NUMERIC(22,4)) AS wRoll							--轉成 HKD
   -- 		FROM
   --     		mSettlePeriod s WITH (NOLOCK) 
			--INNER JOIN
   --     		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			--INNER JOIN
   --     		eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
			--INNER JOIN
   --     		#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn			
			--WHERE 
   --     		s.wYear + s.wMonth = @pYearMth
			--AND
			--	rtd.wAgentCodeIn <> @pAgentCodeIn
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX') 
			--GROUP BY
			--	rt.wAgentCodeIn			 
		)
		select * 
		from (		
			SELECT 
			CAST((ROW_NUMBER() OVER (ORDER BY r.wRoll DESC)) AS INT) as wRank, r.wAgentCodeIn, m.wAgentCode, m.wCName AS wAgentCName,
			r.wRoll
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
GRANT EXECUTE ON  [apiGet].[UO_GetAgentRollingRank] TO [ITUserSU]
GO
