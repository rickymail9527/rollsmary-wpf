SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetShareRollingRank]
(	
	/*
	Uo Apps 2015, 
	2.1   Get Share Dashboard Top10 Rolling
	列出最多轉碼的十大股東組
	*/

	-- exec [apiGet].[UO_GetShareRollingRank] '1000010180', '201404', 10 -- 是股東
	-- exec [apiGet].[UO_GetShareRollingRank] '1000010883', '201405', 10 -- 不是股東

	@pAgentCodeIn	VARCHAR(14),			-- 戶口 (必填)
	@pYearMth		VARCHAR(6),				-- 週期 (必填)
	@pRecordNo		INT
)
AS
BEGIN
	SET NOCOUNT ON


	----for dbml
	--declare @sRtnLst as TABLE
	--(
	--	wRank				int,
	--	wShareGrp_TT		VARCHAR(50),				-- wShareGrp Translate Type
	--	wShareGrp			NVARCHAR(10),
	--	wShareGrpName		NVARCHAR(20),
	--	wShareCName			NVARCHAR(30),
	--	wRoll				NUMERIC(22,4)
	--);
	--select * from @sRtnLst
	--return	


	DECLARE @sCapital NUMERIC(18,4) = 0

	CREATE TABLE #sUoShareGrpRollingRankResult
	(
    	wRank				int,						-- 排名
		wShareGrp			NVARCHAR(10),				-- 股東組Code
		wShareGrpName		NVARCHAR(20),				-- 股東組名稱
		wShareCName			NVARCHAR(30),				-- 股東名稱
        wRoll				NUMERIC(22,4)				-- 股東組總轉碼數, 全部化為HKD
	);

	------------------------------------------------------------------------------------
	-- check 是否股東
	SELECT @sCapital = (SELECT TOP 1 (wCapitalAmt + wForeignCapitalAmt) AS wCapital 
		FROM 
			eCreditTran 
		WHERE 
			wAgentCodeIn = @pAgentCodeIn 
		ORDER BY 
			wCurDateTime DESC)
	IF (@sCapital > 0) -- 如非股東, 則return 空白result (App內不會顯示)
	BEGIN
		;With cteRoll AS (
    		SELECT ma.wShareGrp,
				SUM(mabrm.wRollingAPlayHKD) AS wRoll
			FROM dbo.mAgentBalRollingMonth mabrm
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			WHERE mabrm.wYearMth = @pYearMth
			GROUP BY ma.wShareGrp

   -- 		SELECT
			--	m.wShareGrp,
			--	sum(rtd.wRolling * rtd.wFxRate) AS wRoll				-- use HKD
   -- 		FROM
   --     		mSettlePeriod s WITH (NOLOCK) 
			--INNER JOIN
   --     		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			--INNER JOIN
   --     		eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
			--INNER JOIN
			--	mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = rtd.wAgentCodeIn 
			--WHERE 
   --     		s.wYear + s.wMonth = @pYearMth
			--AND 
			--	ISNULL(rt.wShowType,'') in ('','BX') 
			--AND 
			--	m.wShareGrp <> ''										-- exclude no wShareGrp
			--GROUP BY
			--	m.wShareGrp
		)
		INSERT INTO 
			#sUoShareGrpRollingRankResult
		SELECT 
			CAST((ROW_NUMBER() OVER (ORDER BY r.wRoll DESC)) AS INT) as wRank, r.wShareGrp, s.wAgentCode AS wShareGrpName, s.wCName AS wShareCName, 
			r.wRoll
		FROM
			cteRoll r
		INNER JOIN 
			mAgent s ON r.wShareGrp = s.wShareGrp AND s.wIsShareGrp = 'Y'
	END


	SELECT 'TT_SHARE_GRP' as wShareGrp_TT,* FROM #sUoShareGrpRollingRankResult r where r.wRank <= @pRecordNo ORDER BY r.wRank

	IF OBJECT_ID('tempdb..#sUoShareGrpRollingRankResult') IS NOT NULL
		DROP TABLE #sUoShareGrpRollingRankResult

END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetShareRollingRank] TO [ITUserSU]
GO
