SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSettleCurrLst]
(
	@pLocationGrp varchar(15),
	@pSettlePeriod		VARCHAR(6),
	@pAgentCodeIn varchar(14)=''
	--EXEC spqGetSettlementCurrList 'aust01','201404'
	--EXEC spqGetSettlementCurrList 'mac01','201510'
	--	EXEC spqGetSettlementCurrList 'mac01','201405','1000024347'
)
AS
BEGIN
	 SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pSettlePeriod, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pSettlePeriod, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	Create table #sCurrList 
    (	
		wCurr			VARCHAR(3),
		wCName			NVARCHAR(20),
		wEName			NVARCHAR(20),
		wFxRate			NUMERIC(12,6) default 0,
		wFxRateDivide	NUMERIC(12,6) default 0,
		wToCurr			VARCHAR(3)
    );

	Create table #sRtnLst 
    (	
		wTableType		VARCHAR(5),
		wCurr			VARCHAR(3),
		wFxRate			NUMERIC(12,6) default 0,
		wFxRateDivide	NUMERIC(12,6) default 0,
		wToCurr			VARCHAR(3)
    );
	
	--DECLARE @sRtnLst TABLE
 --   (	
	--	wTableType		NVARCHAR(5),
	--	wCurr			NVARCHAR(10),
	--	wFxRate			NUMERIC(18,4) default 0,
	--	wFxRateDivide	NUMERIC(18,4) default 0,
	--	wToCurr			NVARCHAR(10)
 --   );
	--SELECT * FROM @sRtnLst
	DECLARE @sLocalCurrCode varchar(3)
	SELECT 
		@sLocalCurrCode = wCurrCode 
	FROM 
		mCompany 
	WHERE 
		wLocationGrp = @pLocationGrp
	And
		wStatus = 'A'
	GROUP BY
		wCurrCode

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wCompNo, wPeriodCodeIn, wTableType, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wCompNo, wPeriodCodeIn, wTableType, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT 
		er.wCurrCode 
	INTO #LocalTalble
	FROM 
		cteAllRollTran er
	INNER JOIN 
		mCompany mc on er.wCompNo = mc.wCompNo
	WHERE 
		(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
	And
		er.wPeriodCodeIn LIKE '%' + @pSettlePeriod + '%'
	And
		er.wCurrCode != @sLocalCurrCode
	And
		(@pAgentCodeIn = '' or er.wAgentCodeIn = @pAgentCodeIn)
	And
		ISNULL(er.wTableType,'') = ''
	AND 
		ISNULL(er.wShowType,'') in ('','BX','E')
	GROUP BY er.wCurrCode 
	
	DECLARE @sCount INT 
	SELECT @sCount =  COUNT(*) FROM #LocalTalble WHERE wCurrCode = 'HKD'
	-- If Local Talbe 有 HKD 就 拿番該貨幣 對 HKD的 FxRate
	IF (@sCount > 0 ) BEGIN
		INSERT INTO #sCurrList
		exec spqGetCurrList 'HKD',@sLocalCurrCode,  @pSettlePeriod, ''
	END
	IF (@pLocationGrp  != 'mac01') BEGIN
		INSERT INTO #sCurrList
		exec spqGetCurrList @sLocalCurrCode,'HKD',  @pSettlePeriod, ''
	END 
	
	SELECT @sCount =  COUNT(*) FROM #LocalTalble WHERE wCurrCode = 'CNY'
	-- If Local Talbe 有 CNY 就 拿番該貨幣 對 CNY 的 FxRate 及 CNY 對HKD FxRate
	IF (@sCount > 0 ) BEGIN
		IF (@sLocalCurrCode != 'HKD') BEGIN
			INSERT INTO #sCurrList
			exec spqGetCurrList 'CNY', @sLocalCurrCode,  @pSettlePeriod, ''
		END 
		INSERT INTO #sCurrList
		exec spqGetCurrList 'CNY', 'HKD', @pSettlePeriod, ''
	END
	
	INSERT INTO #sRtnLst (
		wTableType,
		wCurr,
		wFxRate,
		wFxRateDivide,
		wToCurr
	) 
	SELECT 
		'',
		wCurr,
		1,
		wFxRateDivide,
		wToCurr
	FROM	
		#sCurrList
	--Not Use 港幣枱
	--//
	--DELETE FROM #sCurrList		

	--SELECT 
	--	er.wCurrCode 
	--INTO #HKDTalble
	--FROM 
	--	eRollTran er
	--INNER JOIN 
	--	mCompany mc on er.wCompNo = mc.wCompNo
	--WHERE 
	--	(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
	--And
	--	er.wPeriodCodeIn LIKE '%' + @pSettlePeriod + '%'
	--And
	--	er.wCurrCode != @sLocalCurrCode
	--And
	--	(@pAgentCodeIn = '' or er.wAgentCodeIn = @pAgentCodeIn)
	--And
	--	ISNULL(er.wTableType,'') = 'HKD'
	--GROUP BY er.wCurrCode 

	--SELECT @sCount =  COUNT(*) FROM #HKDTalble WHERE wCurrCode = 'HKD'
	---- If HKD Talbe 有 HKD 就 拿番該貨幣 對 HKD的 FxRate
	--IF (@sCount > 0 ) BEGIN
	--	INSERT INTO #sCurrList
	--	exec spqGetCurrList  'HKD',@sLocalCurrCode, @pSettlePeriod, ''
	--END
	
	--IF (@pLocationGrp  != 'mac01') BEGIN
	--	INSERT INTO #sCurrList
	--	exec spqGetCurrList @sLocalCurrCode,'HKD',  @pSettlePeriod, ''
	--END 

	--SELECT @sCount =  COUNT(*) FROM #HKDTalble WHERE wCurrCode = 'CNY'
	---- If HKD Talbe 有 CNY 就 拿番該貨幣 對 CNY 的 FxRate 及 CNY 對HKD FxRate
	--IF (@sCount > 0 ) BEGIN
	--	IF (@sLocalCurrCode != 'HKD') BEGIN
	--		INSERT INTO #sCurrList
	--		exec spqGetCurrList 'CNY', @sLocalCurrCode, @pSettlePeriod, ''
	--	END 

	--	INSERT INTO #sCurrList
	--	exec spqGetCurrList 'CNY', 'HKD', @pSettlePeriod, ''
	--END
	
	--INSERT INTO #sRtnLst (
	--	wTableType,
	--	wCurr,
	--	wFxRate,
	--	wFxRateDivide,
	--	wToCurr
	--) 
	--SELECT 
	--	'HKD',
	--	wCurr,
	--	1,
	--	wFxRateDivide,
	--	wToCurr
	--FROM	
	--	#sCurrList
	--//
	SELECT * FROM #sRtnLst

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END


GO
