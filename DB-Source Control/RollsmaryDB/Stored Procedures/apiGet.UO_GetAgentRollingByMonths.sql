SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetAgentRollingByMonths]
(	
	/*
	Uo Apps 2015, 
	8.6   Get Sub Agent Rolling By Months 
	(下線管理 – 下線戶口資料 – 最近3個月轉碼)
	*/

	-- exec apiGet.UO_GetAgentRollingByMonths '1000010180', 3  
	-- exec apiGet.UO_GetAgentRollingByMonths '1000031235', 4

	@pAgentCodeIn	VARCHAR(14),			-- 戶口 (必填)
	@pShowMonths	INT = 3						-- 顯示月份數目
)
AS
BEGIN
	SET NOCOUNT ON

	--For DBML
	
	--SELECT
	--	wMonth	= CAST(0 AS INT),				--月份, 1=本月, 2=上個月...
	--	wCurrCode_TT = CAST('TT_CURRENCY' AS VARCHAR(50)),
	--	wCurrCode = CAST(''	AS VARCHAR(3)),		--貨幣碼
	--	wRoll = CAST(0 AS NUMERIC(22,4))		--轉碼數(全部轉成HKD)
	--return	
	

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	-- GET 下線
	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	-- From YearMth
	DECLARE @sYear CHAR(4), @sMonth CHAR(2),
			@sFromYearMth CHAR(6)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	-- testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014'
		SET @sMonth = '06'
	END

	SET @sFromYearMth = substring(convert(NVARCHAR, (dateadd(month, (@pShowMonths - 1)*-1, convert(DATE, @sYear+@sMonth + '01'))), 112), 1, 6)
	--SELECT @sFromYearMth; return
	------------------------------------------------------------------------------------
		;With cteRoll AS (
    		SELECT
				mabrm.wYearMth,
				mabrm.wCurrCode,
				CAST(SUM(mabrm.wRollingAPlay) AS NUMERIC(22,4)) AS wRoll
    		FROM
        		dbo.mAgentBalRollingMonth mabrm		
			INNER JOIN
    			dbo.fnGetLevelListWithFilter(NULL, @sYear+@sMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON mabrm.wAgentCodeIn = al.wAgentCodeIn		 
			GROUP BY
				(mabrm.wYearMth), mabrm.wCurrCode
   -- 		SELECT
			--	rtd.wYear + rtd.wMonth AS wYearMth, 
			--	rtd.wCurrCode,
			--	CAST(SUM(rtd.wRolling) AS NUMERIC(22,4)) AS wRoll
   -- 		FROM
   --     		mSettlePeriod s WITH (NOLOCK) 
			--INNER JOIN
   --     		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			--INNER JOIN
   --     		eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo		
			--INNER JOIN
   -- 			dbo.fnGetLevelListWithFilter(NULL, @sYear+@sMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON rtd.wAgentCodeIn = al.wAgentCodeIn
			--WHERE 
			----	rtd.wAgentCodeIn = @pAgentCodeIn
			----AND 
			--	ISNULL(rt.wShowType,'') in ('','BX','B','BG') 
			--GROUP BY
			--	(rtd.wYear + rtd.wMonth), rtd.wCurrCode	
		)
		SELECT 
			r.wYearMth,
			DATEDIFF(MONTH, convert(DATE, r.wYearMth + '01'), convert(DATE, @sYear+@sMonth + '01')) + 1 AS wMonth,
			'TT_CURRENCY' as wCurrCode_TT,
			r.wCurrCode,
			r.wRoll
		FROM
			cteRoll r
		WHERE
			r.wYearMth >= @sFromYearMth
		AND
			DATEDIFF(MONTH, convert(DATE, r.wYearMth + '01'), convert(DATE, @sYear+@sMonth + '01')) +1  > 0
		ORDER BY
			wMonth 

END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentRollingByMonths] TO [ITUserSU]
GO
