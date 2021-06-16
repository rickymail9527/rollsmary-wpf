SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentMarkerRank]
(	
	/*
	Uo Apps 2015, 
	2.5   Get Agent Dashboard Top5 Marker
	列出最多借貸的五位下線
	*/

	-- exec apiGet.UO_GetAgentMarkerRank '1000010180', '201405', 5
	-- exec apiGet.UO_GetAgentMarkerRank '1000031235', '201405', 5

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
	  wIOU				NUMERIC(18,4)	--借貸金額 (outstanding, 全部轉成HKD)
	);
	select * from @sRtnLst
	return	
--*/
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sFromDate DATE, @sToDate DATE, 
			@sDefaultMainCompNo INT
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, 'mac01')
	SELECT @sFromDate = wStartDate, @sToDate = wEndDate FROM mSettlePeriod where wYear = LEFT(@pYearMth, 4) AND wMonth = RIGHT(@pYearMth, 2)

	-- GET 下線
	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	SELECT * INTO #subAgentCodeInIOU FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
	/*SELECT * INTO #subAgentCodeInIOU 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @pAgentCodeIn 
	and 
    	((wExpireYearMth >= @pYearMth and wEffectYearMth <= @pYearMth ) or isNull(wExpireYearMth,'') = '')
	*/
	------------------------------------------------------------------------------------
		;With cteIOU AS (
			SELECT wAgentCodeIn, SUM(wIOU) AS wIOU
			FROM
			(
			-- iou
    		SELECT 
				e.wAgentCodeIn,
        		(ISNULL(wAmount,0) - ISNULL(wTotSetAmt,0)) * ISNULL(e.wFxRate,0)AS wIOU		--轉成HKD
			FROM
        		eIOUTran e WITH (NOLOCK)
			INNER JOIN
        		#subAgentCodeInIOU al ON e.wAgentCodeIn = al.wAgentCodeIn
			WHERE
				e.wAgentCodein != @pAgentCodeIn
			AND 
				e.wDate BETWEEN @sFromDate AND @sToDate 
			AND
        		wTranType IN ('SO','IO','CIO')
			AND
        		e.wStatus = 'O'
			UNION ALL
			-- siou
    		SELECT 
				e.wAgentCodeIn,
        		(ISNULL(wAmount,0) - ISNULL(wTotSetAmt,0)) * ISNULL(e.wFxRate,0) AS wIOU		--轉成HKD
			FROM
        		eSpecialIOUTran e WITH (NOLOCK)
			INNER JOIN
        		#subAgentCodeInIOU al ON e.wAgentCodeIn = al.wAgentCodeIn
			WHERE
				e.wAgentCodein != @pAgentCodeIn 
			AND 
				e.wDate BETWEEN @sFromDate AND @sToDate 
			AND
        		wTranType IN ('SO','IO','CIO')
			AND
        		e.wStatus = 'O'
			) rn
			GROUP BY wAgentCodeIn
		)
		select *
		from (
			SELECT 
				CAST((ROW_NUMBER() OVER (ORDER BY i.wIOU DESC)) AS INT) as wRank, i.wAgentCodeIn, m.wAgentCode, m.wCName AS wAgentCName,
				i.wIOU
			FROM
				cteIOU i
			INNER JOIN 
				mAgent m ON i.wAgentCodeIn = m.wAgentCodeIn) r
		where
			r.wRank <= @pRecordNo
		ORDER BY
			r.wRank


	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentMarkerRank] TO [ITUserSU]
GO
