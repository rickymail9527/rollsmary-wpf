SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SC_GetAgentRollingByMonths]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	三個月轉碼
	*/

	-- exec apiGet.SC_GetAgentRollingByMonths '', 'AA1', 'ALL'
	-- exec apiGet.SC_GetAgentRollingByMonths '', 'AA1', 'C'

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20),		-- 戶口
	@pRollTypeCode	VARCHAR(5)			-- 轉碼類型 	C:現金, S:股本, I:IOU, CI:公司U, '':不分類型出一條數
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	declare @sRtnLst as TABLE
	(
		--wAgentCodeIn		VARCHAR(14) NOT NULL,	-- AgentCodeIn
		--wAgentCode			NVARCHAR(20) NOT NULL,	-- AgentCode
		--wAgentCName			NVARCHAR(50) NOT NULL,	-- Agent中文名稱
		wYear				VARCHAR(4) NOT NULL,	-- 年份
		wMonth				VARCHAR(2) NOT NULL,	-- 月份
		wCurrCode			VARCHAR(3) NOT NULL,	-- 貨幣
		--wRollTypeCode		VARCHAR(5) NOT NULL,	-- 轉碼類型 	C:股本, S:現金, I:IOU, CI:公司U
		wRolling			DECIMAL(22,4) NOT NULL,	-- 轉碼數 本戶
		wRolling_Dnlvl		DECIMAL(22,4) NOT NULL	-- 轉碼數 下線
	);
	select * from @sRtnLst
	return
	--*/

	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	DECLARE @sShowMonths INT = 3
    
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
	-- Get YearMth
	DECLARE @sYear CHAR(4), @sMonth CHAR(2),
			@sFromYearMth CHAR(6)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	-- testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014'
		SET @sMonth = '06'
	END
	
	SET @sFromYearMth = substring(convert(NVARCHAR, (dateadd(month, (@sShowMonths - 1)*-1, convert(DATE, @sYear+@sMonth + '01'))), 112), 1, 6)
	
	--DECLARE @sUseArch VARCHAR(1) = 'N'
	--SELECT @sUseArch =  dbo.fnGetUseArch(@sFromYearMth+'01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sFromYearMth+'01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--get 下線
	SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYear + @sMonth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

	--SELECT @sYear + @sMonth
	--SELECT * from #subAgentCodeInRolling; return
	--------------------------------------------------------------------------------------------------------------------------------
		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth, wPeriodCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth, wPeriodCodeIn from dbo.eRollTranDtl WITH (nolock)
		), cteRoll AS (
    		SELECT
				--rtd.wAgentCodeIn AS wAgentCodeIn,
				rtd.wYear AS wYear,
				rtd.wMonth AS wMonth, 
				rtd.wCurrCode,
				CAST(SUM(CASE WHEN rtd.wAgentCodeIn = @sAgentCodeIn THEN rtd.wRolling ELSE 0 END) AS NUMERIC(22,4)) AS wRolling,
				CAST(SUM(CASE WHEN rtd.wAgentCodeIn <> @sAgentCodeIn THEN rtd.wRolling ELSE 0 END) AS NUMERIC(22,4)) AS wRolling_DnLvl
    		FROM
        		mSettlePeriod s WITH (NOLOCK) 
			INNER JOIN
        		cteAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
			INNER JOIN
        		cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
			INNER JOIN 
				eRollTranDtlRatio rdr WITH (NOLOCK) ON rtd.RowID = rdr.wReferRID
			INNER JOIN
        		#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
			WHERE 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			AND
				(ISNULL(@pRollTypeCode, '') = '' 
				OR 
				rdr.wRollTypeCode = @pRollTypeCode)
			GROUP BY
				--rtd.wAgentCodeIn, 
				rtd.wYear, rtd.wMonth, rtd.wCurrCode			 
		)
		SELECT 
			--r.wAgentCodeIn,
			--a.wAgentCode,
			--a.wCName AS wAgentCName,
			r.wYear,
			r.wMonth,
			r.wCurrCode,
			r.wRolling,
			r.wRolling_DnLvl
		FROM
			cteRoll r
		--INNER JOIN
		--	mAgent a ON r.wAgentCodeIn = a.wAgentCodeIn
		WHERE
			r.wYear+ r.wMonth >= @sFromYearMth
		AND
			DATEDIFF(MONTH, convert(DATE, r.wYear+ r.wMonth + '01'), convert(DATE, @sYear+@sMonth + '01')) +1  > 0
		ORDER BY
			wYear + wMonth 
END

GO
GRANT EXECUTE ON  [apiGet].[SC_GetAgentRollingByMonths] TO [ITUserSU]
GO
