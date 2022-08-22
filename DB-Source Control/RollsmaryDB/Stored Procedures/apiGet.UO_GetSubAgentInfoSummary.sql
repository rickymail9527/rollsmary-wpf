SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSubAgentInfoSummary]
(	
	/*
	Uo Apps 2015, 
	8.2.1   Get Sub Agent Latest (下線管理列表-簡介)
	*/
	/*
		exec apiGet.UO_GetSubAgentInfoSummary '1000010214','A'	
		exec apiGet.UO_GetSubAgentInfoSummary '1000010214','S'	
	*/
	@pAgentCodeIn	VARCHAR(14),		-- Sub Agent Code In
										    -- 類型 I: 借貸, P: 罰息, P: 罰息 , O: 營運, F: 海外, R: 轉碼, PS: 共通積分, PN: 永利積分, C:佣金
	@pIncludeUnder VARCHAR(5)='S'		-- Default = S, [轉碼/借貸/營運海外] 包括下線
										   --(S = 個人[自己],  A = 全部[自己+他的下線], D = 只是下線) 
)
AS
BEGIN
	SET NOCOUNT ON;
    
    -- FOR DBML
	
	/*
    SELECT
		wAgentCodeIn		= CAST('' AS VARCHAR(14)), 
    	wAgentCode			= CAST('' AS NVARCHAR(20)), 
        wAgentCName			= CAST('' AS NVARCHAR(50)),
		wCurrCode_TT		= CAST('TT_CURRENCY' AS VARCHAR(50)),
		wCurrCode			= CAST('' AS VARCHAR(3)),
		wIOU_Amount			= CAST(0 AS NUMERIC(18,4)),
		wPenaltyAmt			= CAST(0 AS NUMERIC(18,4)),	
		wPenaltyOperateAmt	= CAST(0 AS NUMERIC(18,4)),	
		wPenaltyForeignAmt	= CAST(0 AS NUMERIC(18,4)),	
		wOperateAmt			= CAST(0 AS NUMERIC(18,4)),
		wForeignAmt			= CAST(0 AS NUMERIC(18,4)),
		wRollingAmt			= CAST(0 AS NUMERIC(18,4)),
		wSharePointAmt		= CAST(0 AS NUMERIC(18,4)),
		wNonSharePointAmt	= CAST(0 AS NUMERIC(18,4)),
		wCommissionAmt		= CAST(0 AS NUMERIC(18,4))
	RETURN;
	--*/
	
	DECLARE @sCurrLst AS TABLE
	(	wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3)
	)
	CREATE TABLE #sRtnLst
	(
		wAgentCodeIn	VARCHAR(14) NOT NULL, 
    	wAgentCode		NVARCHAR(20) default(''), 
        wAgentCName		NVARCHAR(50) default(''),
		wType			VARCHAR(3),
        wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4),
	)
	CREATE TABLE #sLocalCommRtnList
		(	
			wSeqNo int,
			wCompNo int,
			wCompCName nvarchar(30),
			wAgentCode nvarchar(20),
    		wAgentCodeIn varchar(14),
			wAgentCName nvarchar(50),
			wLvlAgentCode nvarchar(20),
			wLvlAgentCodeIn varchar(14),
			wLvlAgentCName nvarchar(50),
			wRolling NUMERIC(22,4) default 0,
			wComm NUMERIC(18,4) default 0,
			wDrinkShare NUMERIC(18,4) default 0,
			wDrinkNonShare NUMERIC(18,4) default 0,
			wType varchar(1),
			wCurrCode varchar(3)
		);
	DECLARE @sAgentCode NVARCHAR(20),
			@sType		VARCHAR(10),
			@sAgentCodeIn VARCHAR(14)
	SET @sAgentCodeIn = @pAgentCodeIn
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	DECLARE 
    	@sYearMth	VARCHAR(6),
        @sYear		VARCHAR(4),
        @sMonth		VARCHAR(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')
	
	update c set c.wAgentCodeIn =@sAgentCodeIn 
	from @sCurrLst c

	

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014' 
		SET @sMonth = '10'
	END
	--######
	SET @sYearMth = @sYear + @sMonth;
    
	SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
	
	SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
	SELECT * INTO #subAgentCodeInMarker FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')

	
	
	if isnull(@pIncludeUnder,'') in ('','S') -- 只要Agent 自己
	begin
		delete from #subAgentCodeInRolling where wAgentCodeIn !=@sAgentCodeIn			
		delete from #subAgentCodeInMarker where wAgentCodeIn !=@sAgentCodeIn 
	end
	else if @pIncludeUnder='D'  -- 只是下線
	begin
		delete from #subAgentCodeInRolling where wAgentCodeIn =@sAgentCodeIn			
		delete from #subAgentCodeInMarker where wAgentCodeIn =@sAgentCodeIn 
	end
	else if @pIncludeUnder !='A'	-- Error Handle - Nothing Return
		goto RtnHandle

	-- Common
	delete from #subAgentCodeIn where wAgentCodeIn !=@sAgentCodeIn 

	--  IOU
    INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)
	SELECT 
        @sAgentCodeIn as wAgentCodeIn, 		
		'I' as wType,
		iou.wCurrCode,
		SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount 
    FROM 
        eIOUTran iou with (nolock) 
	INNER JOIN @sCurrLst c on c.wCurrCode =iou.wCurrCode 
    WHERE 
        RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
	AND
		iou.wAgentCodeIn in (select wAgentCodeIn from #subAgentCodeInMarker)
    GROUP BY
        iou.wCurrCode
      
	
	---------------------------------------------
	-- Penalty 罰息
	INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)
	SELECT 
		@sAgentCodeIn as wAgentCodeIn,		
		'P' as wType,
		ioup.wCurrCode,
		SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty	
	FROM
    	eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN @sCurrLst c on c.wCurrCode =ioup.wCurrCode 
	WHERE
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
	AND
    	ioup.wStatus = 'O'
	AND
    	ioup.wDisable_Current = 0
	AND
    	ioup.wDisable_Permanent = 0
	AND
    	wActionType = ''
	AND 
		wMType = 'IOU'
	AND
		ioup.wAgentCodeIn  in (select wAgentCodeIn from #subAgentCodeIn)
	GROUP BY
		ioup.wCurrCode
	
	---------------------------------------------
	-- Penalty 罰息 (營運)
	INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)
	SELECT 
		@sAgentCodeIn as wAgentCodeIn,		
		'PO' as wType,
		ioup.wCurrCode,
		SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty	
	FROM
    	eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN @sCurrLst c on c.wCurrCode =ioup.wCurrCode 
	WHERE
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
	AND
    	ioup.wStatus = 'O'
	AND
    	ioup.wDisable_Current = 0
	AND
    	ioup.wDisable_Permanent = 0
	AND
    	wActionType = ''
	AND 
		wMType = 'Y'
	AND
		ioup.wAgentCodeIn  in (select wAgentCodeIn from #subAgentCodeIn)
	GROUP BY
		ioup.wCurrCode
	
	----------------------------------------------------------------
	-- Penalty 罰息 (海外)
	INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)
	SELECT 
		@sAgentCodeIn as wAgentCodeIn,		
		'PF' as wType,
		ioup.wCurrCode,
		SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty	
	FROM
    	eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN @sCurrLst c on c.wCurrCode =ioup.wCurrCode 
	WHERE
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
	AND
    	ioup.wStatus = 'O'
	AND
    	ioup.wDisable_Current = 0
	AND
    	ioup.wDisable_Permanent = 0
	AND
    	wActionType = ''
	AND 
		wMType = 'F'
	AND
		ioup.wAgentCodeIn  in (select wAgentCodeIn from #subAgentCodeIn)
	GROUP BY
		ioup.wCurrCode
	---------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)	
	-- Y  營運
	SELECT 
            @sAgentCodeIn as wAgentCodeIn, 
			'O' as wType,
			iou.wCurrCode,
			SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount 
        FROM 
            eSpecialIOUTran iou with (nolock) 
		INNER JOIN @sCurrLst c on c.wCurrCode =iou.wCurrCode 
        WHERE 
            RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
		AND 
			iou.wType ='Y'
		AND
        	wCheckOutDateTime IS NOT NULL
		AND
			iou.wAgentCodeIn in (select wAgentCodeIn from #subAgentCodeInMarker)
        GROUP BY
            iou.wCurrCode
	union all
	-- F 海外IOU
	SELECT 
            @sAgentCodeIn as wAgentCodeIn, 
			'F' as wType,
			iou.wCurrCode,
			SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount 
        FROM 
            eSpecialIOUTran iou with (nolock) 
        INNER JOIN @sCurrLst c on c.wCurrCode =iou.wCurrCode 
		WHERE 
            RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
		AND 
			wType ='F'
		AND
        	wCheckOutDateTime IS NOT NULL
		AND
			iou.wAgentCodeIn in (select wAgentCodeIn from #subAgentCodeInMarker)
        GROUP BY
            iou.wCurrCode

	union all
	-- Rolling
	SELECT 
        @sAgentCodeIn as wAgentCodeIn,
		'R' as wType,
		rtd.wCurrCode,
		SUM(rtd.wRolling) AS wRolling 
    FROM 
        cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN
		cteAllRollTran rt WITH (nolock) ON rt.wTranNo = rtd.wTranNo
	INNER JOIN @sCurrLst c on c.wCurrCode =rtd.wCurrCode 
    WHERE 
        wYear = @sYear AND wMonth = @sMonth
		AND ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
		AND
			rtd.wAgentCodeIn  in (select wAgentCodeIn from #subAgentCodeInRolling)
    GROUP BY
        rtd.wCurrCode


	---------------------------------------------
	-- 共通/永利積分/佣金	
	--	 ('PS','PN','C') 
	
	declare @sLocationGrp varchar(15), @sCurrCode varchar(3)
	DECLARE cur1 CURSOR LOCAL FOR
		SELECT wCurrCode   
		FROM @sCurrLst 		
	OPEN cur1
	FETCH NEXT FROM cur1 INTO @sCurrCode
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
									    wLvlAgentCodeIn, wLvlAgentCName, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)				
				--EXEC dbo.spqGetAgentCommDrinkDtl 0, @sYearMth, @sAgentCodeIn, @sAgentCodeIn, '', '', '', @sCurrCode
				EXEC spq.GetAgentCommDrinkDtl 0, @sYearMth, @sAgentCodeIn, @sAgentCodeIn, '', '', '', @sCurrCode
			update s  set s.wCurrCode=@sCurrCode 
				from #sLocalCommRtnList s where isnull(wCurrCode,'') =''
		FETCH NEXT FROM cur1 INTO @sCurrCode
	END
	CLOSE cur1
	DEALLOCATE cur1	
	

	--delete from #sLocalCommRtnList where wAgentCodeIn=@sAgentCodeIn


 	INSERT INTO 
		#sRtnLst (wAgentCodeIn, wType, wCurrCode, wAmount)   
	--共通積分
	SELECT
    	@sAgentCodeIn,
		'PS' as wType,
		wCurrCode,
		SUM(wDrinkShare) as wAmount			
	FROM
    	#sLocalCommRtnList 
	group by wCurrCode 
	union all
	-- 永利積分
	SELECT
    	@sAgentCodeIn,
		'PN' as wType,
		wCurrCode,
		SUM(wDrinkNonShare) as wAmount			
	FROM
    	#sLocalCommRtnList 
	group by wCurrCode  
	union all
	-- Commission
	SELECT
    	@sAgentCodeIn,
		'C' as wType,
		wCurrCode,
		SUM(wComm) as wAmount			
	FROM
    	#sLocalCommRtnList 
	group by wCurrCode 

RtnHandle:	
	----- return

	SELECT 		
		c.wAgentCodeIn, 
    	max(a.wAgentCode) as wAgentCode, 
        max(a.wCName) AS wAgentCName,
		'TT_CURRENCY' as wCurrCode_TT,
		c.wCurrCode,
        sum((case when r.wType='I' then r.wAmount else 0 end)) as wIOU_Amount,
		sum((case when r.wType='P' then r.wAmount else 0 end)) as wPenaltyAmt,
		sum((case when r.wType='PO' then r.wAmount else 0 end)) as wPenaltyOperateAmt,
		sum((case when r.wType='PF' then r.wAmount else 0 end)) as wPenaltyForeignAmt,
		sum((case when r.wType='O' then r.wAmount else 0 end)) as wOperateAmt,
		sum((case when r.wType='F' then r.wAmount else 0 end)) as wForeignAmt,
		sum((case when r.wType='R' then r.wAmount else 0 end)) as wRollingAmt,
		sum((case when r.wType='PS' then r.wAmount else 0 end)) as wSharePointAmt,
		sum((case when r.wType='PN' then r.wAmount else 0 end)) as wNonSharePointAmt,
		sum((case when r.wType='C' then r.wAmount else 0 end)) as wCommissionAmt
	FROM @sCurrLst  c
		left join #sRtnLst r on c.wCurrCode =r.wCurrCode and c.wAgentCodeIn =r.wAgentCodeIn 
		INNER JOIN mAgent a with (nolock) ON c.wAgentCodeIn = a.wAgentCodeIn
	group BY c.wAgentCodeIn, c.wCurrCode 
	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL 
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL 
		DROP TABLE #sLocalCommRtnList
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL 
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#subAgentCodeIn')  IS NOT NULL 
		DROP TABLE #subAgentCodeIn
	IF OBJECT_ID('tempdb..#subAgentCodeInMarker')  IS NOT NULL 
		DROP TABLE #subAgentCodeInMarker
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetSubAgentInfoSummary] TO [ITUserSU]
GO
