SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSettlementCurrList]
(
	/*
		EXEC dbo.spqGetSettlementCurrList 'mac01','201502'
		EXEC dbo.spqGetSettlementCurrList 'aust01','201502'
		EXEC dbo.spqGetSettlementCurrList 'kor01','201502'
		EXEC dbo.spqGetSettlementCurrList 'philip02','201504'

		EXEC dbo.spqGetSettlementCurrList '','201506'
		EXEC dbo.spqGetSettlementCurrList 'ALL','201506'
		----
		EXEC dbo.spqGetSettlementCurrList 'mac01','201510','1000024347'
	*/
	@pLocationGrp 		varchar(15),
	@pSettlePeriod		VARCHAR(6),
	@pAgentCodeIn 		varchar(14)=''	
)
AS
BEGIN
	SET NOCOUNT ON
	Create table #sSettleCurrList 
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
		wTableType			VARCHAR(5),
		wCurr				VARCHAR(3),
		wFxRate				NUMERIC(12,6) default 0,
		wFxRateDivide		NUMERIC(12,6) default 0,
		wFxRateDaily		NUMERIC(12,6) default 0,
		wFxRateDivideDaily	NUMERIC(12,6) default 0,
		wToCurr				VARCHAR(3)
    );

	Create table #sSettleTempCurrList
    (	
		wCurrCode			VARCHAR(3),
    );

	Create table #sSettleGlobalPointLocationGrpList
    (	
		wLocationGrp varchar(15)
    );
	
	--DECLARE @sRtnLst TABLE
 --   (	
	--	wTableType			NVARCHAR(5),
	--	wCurr				NVARCHAR(10),
	--	wFxRate				NUMERIC(18,4) default 0,
	--	wFxRateDivide		NUMERIC(18,4) default 0,
	--	wFxRateDaily		NUMERIC(18,4) default 0,
	--	wFxRateDivideDaily	NUMERIC(18,4) default 0,
	--	wToCurr				NVARCHAR(10)
 --   );
	--SELECT * FROM @sRtnLst

	---------------------------------------------------------------------------
	IF (@pLocationGrp <> 'ALL')
	BEGIN
		DECLARE @sLocalCurrCode varchar(3), @sGlobalPointLocationGrp VARCHAR(100)
	
		-- Get LocationGrp Default Currency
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
		
		IF (@pLocationGrp = '') BEGIN
			SET @sLocalCurrCode ='HKD'
		END 
	
		-- Set Global Point LocationGrp List
		IF (@pLocationGrp = 'mac01') BEGIN	-- macau
			INSERT INTO #sSettleGlobalPointLocationGrpList
				SELECT 'philip01'
		END
		ELSE IF (@pLocationGrp = 'philip01') BEGIN	-- 卡卡灣
			INSERT INTO #sSettleGlobalPointLocationGrpList
				SELECT 'mac01'
		END
		ELSE BEGIN
			INSERT INTO #sSettleGlobalPointLocationGrpList
				SELECT 'mac01' 
				UNION ALL
				SELECT 'philip01'
		END
	
		declare @sLocationGrp2 varchar(30) =''
	
		set @sLocationGrp2=@pLocationGrp
		if @pLocationGrp='philip01' and isnull(@pAgentCodeIn,'')<>''
			set @sLocationGrp2 ='philip02'
		else if @pLocationGrp='philip02' and isnull(@pAgentCodeIn,'')<>''
			set @sLocationGrp2 ='philip01'

		-------------------------------------
		-- Rolling
		INSERT INTO #sSettleTempCurrList
		SELECT 
			er.wCurrCode 
		FROM 
			eRollTranDtl er
		INNER JOIN 
			mCompany mc on er.wCompNo = mc.wCompNo
		WHERE 
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp or mc.wLocationGrp = @sLocationGrp2 )
		--And
		--	er.wPeriodCodeIn LIKE '%' + @pSettlePeriod + '%'
		And
			er.wYear+er.wMonth=@pSettlePeriod
		And
			er.wCurrCode != @sLocalCurrCode
		And
			(@pAgentCodeIn = '' or er.wAgentCodeIn = @pAgentCodeIn)
		--And
		--	ISNULL(er.wTableType,'') = ''
		--AND 
		--	ISNULL(er.wShowType,'') in ('','BX')
		GROUP BY er.wCurrCode 
	
		-- Penalty
		INSERT INTO #sSettleTempCurrList
		SELECT 
			p.wCurrCode 
		From 
			eIouPenalty p
		INNER JOIN 
			mCompany mc on p.wCompNo = mc.wCompNo
		WHERE
			(@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)
		And		
			p.wCurrCode != @sLocalCurrCode
		And
			(@pAgentCodeIn = '' or p.wAgentCodeIn = @pAgentCodeIn)
		And 
			p.wCurrCode Not In (Select wCurrCode From #sSettleTempCurrList)
		And
			p.wStatus ='O'	
		Group by p.wCurrCode
	
		-- Point
		INSERT INTO #sSettleTempCurrList
		SELECT 
			b.wCurrCode 
		FROM 
			eBFTran b
		INNER JOIN 
			mCompany mc on b.wCompNo = mc.wCompNo
		Where 
			b.wCurrCode != @sLocalCurrCode
		And
			(@pAgentCodeIn = '' or b.wAgentCodeIn = @pAgentCodeIn)
		And 
			b.wCurrCode Not In (Select wCurrCode From #sSettleTempCurrList)
		And
			b.wItemGrp='DRINK' And b.wActionType ='' And b.wStatus='O' 
		And 
			b.wExpirePeriod >= @pSettlePeriod
		And 
			mc.wLocationGrp In (Select wLocationGrp From #sSettleGlobalPointLocationGrpList)
		Group by b.wCurrCode
		
	--select *,@sLocalCurrCode  from #sSettleTempCurrList;return;
		-------------------------------------
		DECLARE @sCount INT 
		SELECT @sCount =  COUNT(*) FROM #sSettleTempCurrList WHERE wCurrCode = 'HKD'
		-- If Local Table 有 HKD 就 拿番該貨幣 對 HKD的 FxRate
		IF (@sCount > 0 And @sLocalCurrCode != 'HKD') BEGIN
			INSERT INTO #sSettleCurrList
				Select * FROM dbo.fnGetCurrList('HKD', @sLocalCurrCode, @pSettlePeriod, '', '')
			-----
			IF (Select count(*) from #sSettleCurrList Where wCurr='HKD' And wToCurr=@sLocalCurrCode) = 0 BEGIN
				INSERT INTO #sSettleCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
					Select 'HKD', '', '', null, null, @sLocalCurrCode
			END
		END
		
	--select * from ##sSettleCurrList
		-------------------------------------
		SELECT @sCount =  COUNT(*) FROM #sSettleTempCurrList WHERE wCurrCode = 'CNY'
		-- If Local Talbe 有 RMB 就 拿番該貨幣 對 RMB 的 FxRate 及 RMB 對HKD FxRate
		IF (@sCount > 0 ) BEGIN
			IF (@sLocalCurrCode != 'CNY') BEGIN
				INSERT INTO #sSettleCurrList
					Select * FROM dbo.fnGetCurrList('CNY', @sLocalCurrCode, @pSettlePeriod, '', '')
			END
			-----
			IF (Select count(*) from #sSettleCurrList Where wCurr='CNY' And wToCurr=@sLocalCurrCode) = 0 BEGIN
				INSERT INTO #sSettleCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
					Select 'CNY', '', '', null, null, @sLocalCurrCode
			END
	
			-----		
			IF (Select count(*) from #sSettleCurrList Where wCurr='CNY' And wToCurr='HKD') = 0 BEGIN
				INSERT INTO #sSettleCurrList
					Select * FROM dbo.fnGetCurrList('CNY', 'HKD', @pSettlePeriod, '', '')
			END
			-----
			IF (Select count(*) from #sSettleCurrList Where wCurr='CNY' And wToCurr='HKD') = 0 BEGIN
				INSERT INTO #sSettleCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
					Select 'CNY', '', '', null, null, 'HKD'
			END
			--INSERT INTO #sSettleCurrList
			-- Select * FROM dbo.fnGetCurrList('RMB', 'HKD', @pSettlePeriod, '', '')
		END
	
		-------------------------------------
		IF (@pLocationGrp != 'mac01' And @sLocalCurrCode != 'HKD') BEGIN
			INSERT INTO #sSettleCurrList
				Select * FROM dbo.fnGetCurrList(@sLocalCurrCode, 'HKD', @pSettlePeriod, '', '')
			-----
			IF (Select count(*) from #sSettleCurrList Where wCurr=@sLocalCurrCode And wToCurr='HKD') = 0 BEGIN
				INSERT INTO #sSettleCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
					Select @sLocalCurrCode, '', '', null, null, 'HKD'
			END
		END
	
	--select * from #sSettleCurrList
		-------------------------------------
		-- update FxRate if find match condition (eg. if HKD to AUD not find, but AUD to HKD have value, then use it and reverse)
		Update c Set c.wFxRate = (CASE WHEN isnull(c1.wFxRate,0)=0 THEN  0 ELSE (1/c1.wFxRate) END), 
					 c.wFxRateDivide = (CASE WHEN isnull(c1.wFxRateDivide,0)=0 THEN  0 ELSE (1/c1.wFxRateDivide) END)
			From #sSettleCurrList c 
			inner join #sSettleCurrList c1 on c1.wCurr = c.wToCurr and c1.wToCurr = c.wCurr
			Where c.wFxRate is null And c.wFxRateDivide is null
		--
		Update c Set c.wFxRate = isnull(c.wFxRate,0),  c.wFxRateDivide = isnull(c.wFxRateDivide,0) From #sSettleCurrList c
	
	--select * from #sSettleCurrList
	END
	ELSE IF (@pLocationGrp = 'ALL')
	BEGIN
		INSERT INTO #sSettleCurrList
		Select * FROM dbo.fnGetCurrList('', '', @pSettlePeriod, '', '')

	DELETE sscl
	FROM #sSettleCurrList sscl
	WHERE sscl.wCurr = sscl.wToCurr
		OR sscl.wCurr IS NULL
		OR sscl.wToCurr IS NULL
 
	END	
	-------------------------------------
	INSERT INTO #sRtnLst (
		wTableType,
		wCurr,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily,
		wToCurr
	) 
	--SELECT 
	--	'',
	--	wCurr,
	--	1,
	--	wFxRateDivide,
	--	1,
	--	wFxRateDivide,
	--	wToCurr
	SELECT 
		'',
		wCurr,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN wFxRate ELSE  1 END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN 1 ELSE  wFxRateDivide END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN wFxRate ELSE  1 END,
		CASE WHEN (wCurr = 'AUD' AND wToCurr = 'HKD') OR (wCurr = 'KRW' AND wToCurr = 'HKD')  THEN 1 ELSE  wFxRateDivide END,
		wToCurr
	FROM	
		#sSettleCurrList
	--SELECT 
	--	'',
	--	wCurr,
	--	1,
	--	0.812356,
	--	1,
	--	0.812356,
	--	wToCurr
	--FROM	
	--	#sSettleCurrList
	-------------------------------------
	--Not Use 港幣枱
	--//
	--DELETE FROM #sSettleCurrList		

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
	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList  'HKD',@sLocalCurrCode, @pSettlePeriod, ''
	--END
	
	--IF (@pLocationGrp  != 'mac01') BEGIN
	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList @sLocalCurrCode,'HKD',  @pSettlePeriod, ''
	--END 

	--SELECT @sCount =  COUNT(*) FROM #HKDTalble WHERE wCurrCode = 'RMB'
	---- If HKD Talbe 有 RMB 就 拿番該貨幣 對 RMB 的 FxRate 及 RMB 對HKD FxRate
	--IF (@sCount > 0 ) BEGIN
	--	IF (@sLocalCurrCode != 'HKD') BEGIN
	--		INSERT INTO #sSettleCurrList
	--		exec spqGetCurrList 'RMB', @sLocalCurrCode, @pSettlePeriod, ''
	--	END 

	--	INSERT INTO #sSettleCurrList
	--	exec spqGetCurrList 'RMB', 'HKD', @pSettlePeriod, ''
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
	--	#sSettleCurrList
	--//
	SELECT * FROM #sRtnLst

	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

	IF OBJECT_ID('tempdb..#sSettleTempCurrList') IS NOT NULL
		DROP TABLE #sSettleTempCurrList
	
	IF OBJECT_ID('tempdb..#sSettleGlobalPointLocationGrpList') IS NOT NULL
		DROP TABLE #sSettleGlobalPointLocationGrpList	
END




GO
