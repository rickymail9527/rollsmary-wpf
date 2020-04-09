SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSubAgentInfoByType]
(	
	/*
	Uo Apps 2015, 
	8.2   Get Sub Agent Latest (下線管理列表-依類型)
	*/
	/*
		exec apiGet.UO_GetSubAgentInfoByType '1000031235', 'HKD', 'I', '', ''
		exec apiGet.UO_GetSubAgentInfoByType '1000010180', 'HKD', 'I'
		exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'WL'
		
		-- Date: 2016-04-07 
		--  IF (I: 借貸,	O: 營運,	 F: 海外, 	R: 轉碼) 
				係LOGIN ACCT ge 下線 ge 下線..
			else 
				LOGIN ACCT ge 下線 (直屬下線[不包括自己,即指下一層ONLY])
		-----------------------------------------------------------------
		
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3) = '',	-- 不輸入顯示所有
    @pShowType		VARCHAR(5) = 'I',	-- 顯示類型 I: 借貸, P: 罰息,  PO: 罰息(營運), PF: 罰息(海外), O: 營運, F: 海外, R: 轉碼, WL: 上下數, PS: 共通積分, PN: 永利積分
	@pLocationGrp	VARCHAR(15) = '',
	@pSearchKey		NVARCHAR(100)=''			
)
AS
BEGIN
	SET NOCOUNT ON;
    Declare @sCutOffDate Datetime
	SET @pSearchKey = replace(isnull(@pSearchKey,''), ' ', '')
	SET @pCurrCode =isnull(@pCurrCode,'')

	Set @sCutOffDate = CONVERT(date, Getdate())

    -- FOR DBML
	
	/*
    SELECT
		wAgentCode_up	= CAST('' AS NVARCHAR(20)), 
        wAgentCodeIn_up	= CAST('' AS VARCHAR(14)), 
        wAgentCName_up	= CAST('' AS NVARCHAR(50)),
		wAgentLevel_up	= CAST(0 AS INT),	
		
		-- 直屬上線
		wUpLvlAgentCode   =CAST('' AS NVARCHAR(20)), 
		wUpLvlAgentCodeIn =CAST('' AS VARCHAR(14)), 
		wUpLvlAgentCName  =CAST('' AS NVARCHAR(50)),
		wUpLvlAgentLevel  =CAST(0 AS INT),

		wAgentCodeIn	= CAST('' AS VARCHAR(14)), 
    	wAgentCode		= CAST('' AS NVARCHAR(20)),
		wAgentLevel		= CAST(0 AS INT),
        wAgentCName		= CAST('' AS NVARCHAR(50)),
		wCurrCode_TT	= CAST('TT_CURRENCY' AS VARCHAR(50)),
		wCurrCode		= CAST('' AS VARCHAR(3)),
		wAmount			= CAST(0 AS NUMERIC(22, 4))
	RETURN;
	--*/
	
	CREATE TABLE #sRtnLst
	(
		wAgentCodeIn	VARCHAR(14) NOT NULL, 
    	wAgentCode		NVARCHAR(20), 
        wAgentCName		NVARCHAR(50),
        wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4),
	)

	DECLARE @sAgentCode NVARCHAR(20),
			@sType		VARCHAR(10),
			@sAgentCodeIn VARCHAR(14),
			@sMType		VARCHAR(5),
			@sAgentLevel INT,				
			@sAgentCName_up	NVARCHAR(50)
		

	IF @pShowType='P'		-- 罰息(IOU)
		SET @sMType='IOU'
	ELSE IF @pShowType='PO'	-- 罰息(營運)
		SET @sMType='Y'
	ELSE IF @pShowType='PF'	-- 罰息(海外)
		SET @sMType='F'
	ELSE 
		SET @sMType=''

	SET @sAgentCodeIn = @pAgentCodeIn
	 SELECT 
		@sAgentCode =  ma.wAgentCode, @sType = ma.wType, @sAgentLevel=ma.wAgentLevel, @sAgentCName_up=ma.wCName
	 FROM 
		dbo.mAgent ma  WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn

	 IF (@sType != 'AGENT') BEGIN
		SELECT 
			@sAgentCode =  ma.wAgentCode, @sType = ma.wType, @sAgentLevel=ma.wAgentLevel, @sAgentCName_up=ma.wCName			 
		FROM 
			dbo.mAgent ma  WITH (NOLOCK) 
		WHERE 
			ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth	VARCHAR(6),
        @sYear		VARCHAR(4),
        @sMonth		VARCHAR(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp  WITH (NOLOCK) WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014' 
		SET @sMonth = '10'
	END
	--######
	SET @sYearMth = @sYear + @sMonth;
    
	--------------------------------------------------------------------------------------------------------------------------------
	-- GET 下線
	IF (@pShowType = 'R' OR @pShowType = 'WL')
	BEGIN		
		SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
		if ( @pShowType !='R')
		begin 
			;with cteList as (
				Select 
					s.wAgentCodeIn,
					m.wAgentLevel
				from 
					#subAgentCodeInRolling s
				inner join 
					mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
			)
			delete from #subAgentCodeInRolling 
			where 
				wAgentCodeIn Not in (Select wAgentCodeIn from cteList where wAgentLevel= (@sAgentLevel + 1) )
		end	
	END
	ELSE
	BEGIN
		SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
		-- (I: 借貸,	O: 營運,	 F: 海外, P: 罰息) 
		if @pShowType not in ('I', 'O', 'F', 'P')
		begin
			;with cteList as (
				Select 
					s.wAgentCodeIn,
					m.wAgentLevel
				from 
					#subAgentCodeIn s
				inner join 
					mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
			)
			delete from #subAgentCodeIn
			where 
				wAgentCodeIn Not in (Select wAgentCodeIn from cteList where wAgentLevel= (@sAgentLevel + 1) )
			/*
			SELECT @sAgentLevel ,  s.wAgentCodeIn, m.wAgentLevel, m.wType, m.wStatus  from #subAgentCodeIn  s inner join 
					mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
					order by wAgentLevel 
			*/
		end
	END
	--------------------------------------------------------------------------------------------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'I'
	IF (@pShowType = 'I') -- IOU
	BEGIN
    	;WITH cteSorting AS (
	        SELECT 
            	iou.wAgentCodeIn, 
				wCurrCode,
				SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount 
            FROM 
            	eIOUTran iou  WITH (NOLOCK)
            INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			WHERE				
            	--RIGHT(wTranType, 1) = 'O' 
				wTranType IN ('SO','IO','CIO')
			--AND wStatus = 'O'
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			AND
				iou.wAgentCodeIn != @sAgentCodeIn
			AND Convert(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @sCutOffDate
			AND (
					(
						iou.wStatus = 'O'
						OR convert(DATE, iou.wLastSettleDate) > @sCutOffDate
						)			
				)
            GROUP BY
            	iou.wAgentCodeIn, wCurrCode
        )
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			iou.wCurrCode,
            wAmount = CAST(ISNULL(iou.wAmount, 0) AS NUMERIC(22,4))
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting iou ON iou.wAgentCodeIn = r.wAgentCodeIn

	END
	---------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'P'
	ELSE IF (@pShowType in ( 'P', 'PO', 'PF' )) -- P: 罰息,  PO: 罰息(營運), PF: 罰息(海外)
	BEGIN
		;With cteSorting AS
		(
			SELECT 
				ioup.wAgentCodeIn,
				ioup.wCurrCode,
				SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
			FROM
    			eIOUPenalty ioup WITH (NOLOCK)
			LEFT JOIN 
					mCompany mc on ioup.wCompNo = mc.wCompNo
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
				wMType = @sMType			--'IOU'
			AND
				ioup.wAgentCodeIn != @sAgentCodeIn
			GROUP BY
				ioup.wAgentCodeIn, ioup.wCurrCode
		)
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			ioup.wCurrCode,
            wAmount = CAST(ISNULL(ioup.wIOUPenalty, 0) AS NUMERIC(22,4))
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting ioup ON ioup.wAgentCodeIn = r.wAgentCodeIn
	END
	---------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'F'
	ELSE IF (@pShowType = 'O' OR @pShowType = 'F') -- 營運/海外IOU
	BEGIN
    	;WITH cteSorting AS (
	        SELECT 
            	iou.wAgentCodeIn, 
				wCurrCode,
				SUM(wAmount - ISNULL(wTotSetAmt, 0)) AS wAmount 
            FROM 
            	eSpecialIOUTran iou  WITH (NOLOCK)
            INNER JOIN
    			#subAgentCodeIn al ON iou.wAgentCodeIn = al.wAgentCodeIn
			WHERE 
				iou.wTranType IN ('SO','IO','CIO') 
            	--RIGHT(wTranType, 1) = 'O' 
			--AND wStatus = 'O'
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			AND 
				( (@pShowType = 'O' AND wType ='Y') OR (@pShowType = 'F' AND wType ='F') )
			--AND
        	--	wCheckOutDateTime IS NOT NULL
			AND Convert(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @sCutOffDate
			AND (
					(
						iou.wStatus = 'O'
						OR convert(DATE, iou.wLastSettleDate) > @sCutOffDate
						)			
				)
			AND
				iou.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	iou.wAgentCodeIn, wCurrCode
        )
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			iou.wCurrCode,
            wAmount = CAST(ISNULL(iou.wAmount, 0) AS NUMERIC(22,4))
        FROM 
        	#subAgentCodeIn r
        INNER JOIN
        	cteSorting iou ON iou.wAgentCodeIn = r.wAgentCodeIn
	END
	---------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'R'
	ELSE IF (@pShowType = 'R') -- 轉碼
	BEGIN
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
			Select RowID, wTranNo, wAgentCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wShowType from dbo.eRollTran
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wRolling, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wRolling, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteSorting AS (
	        SELECT 
            	rtd.wAgentCodeIn,
				rtd.wCurrCode,
				SUM(rtd.wRolling) AS wRolling 
            FROM 
            	cteAllRollTranDtl rtd  WITH (NOLOCK)
			INNER JOIN
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
            WHERE 
            	wYear = @sYear AND wMonth = @sMonth
				AND ISNULL(rt.wShowType,'') in ('','BX', 'B','BG', 'E', 'BE')
				AND
					(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
				AND
					rt.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	rtd.wAgentCodeIn, rtd.wCurrCode
        )
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRolling, 0)
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn

	END
	---------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'WL'
	/*
	ELSE IF (@pShowType = 'WL') -- 上下數
	BEGIN
		;With cteSorting as (
			SELECT 		
				cust.wAgentCodeIn As wAgentCodeIn,
				ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
				SUM(winloss.wWinloss) AS wWinLoss
			FROM 
				mCustomer AS cust
			INNER JOIN 
				eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
			INNER JOIN 
				eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
			INNER JOIN 
				eRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
			WHERE winloss.wStatus = 'C'
				AND 
					wRealEndTime IS NOT NULL
				AND 
					ISNULL(rt.wShowType,'') in ('','BX')
				AND 
					rd.wYear + rd.wMonth = @sYearMth
				AND
					rt.wAgentCodeIn != @sAgentCodeIn
				AND
					(@pCurrCode = '' OR winloss.wCurrCode = @pCurrCode)
			GROUP BY 
				cust.wAgentCodeIn, winloss.wCurrCode
		)
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			wl.wCurrCode,
            wAmount = ISNULL(wl.wWinLoss, 0)
        FROM 
        	#subAgentCodeInRolling r
        INNER JOIN
        	cteSorting wl ON wl.wAgentCodeIn = r.wAgentCodeIn
	END
	*/
	---------------------------------------------
	-- exec apiGet.UO_GetSubAgentInfoByType '1000010180', '', 'PS'
	ELSE IF (@pShowType IN ('PS','PN','C')) -- 共通/永利積分/佣金
	BEGIN
			CREATE TABLE #sLocalCommRtnList
		(	
			wSeqNo int,
			wCompNo int,
			wCompCName nvarchar(30),
			wAgentCode nvarchar(20),
    		wAgentCodeIn varchar(14),
			wAgentCName nvarchar(30),
			wLvlAgentCode nvarchar(20),
			wLvlAgentCodeIn varchar(14),
			wLvlAgentCName nvarchar(30),
			wRolling NUMERIC(22,4) default 0,
			wComm NUMERIC(18,4) default 0,
			wDrinkShare NUMERIC(18,4) default 0,
			wDrinkNonShare NUMERIC(18,4) default 0,
			wType varchar(1),
			wCurrCode varchar(3)
		);
	    DECLARE @sCurrLst AS TABLE
		(	
			wCurrCode VARCHAR(3)
		)	
		SELECT * INTO #subAgentCodeInRoll FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

		;with cteList as (
				Select 
					s.wAgentCodeIn,
					m.wAgentLevel
				from 
					#subAgentCodeInRoll s
				inner join 
					mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
			)
			delete from #subAgentCodeInRoll
			where 
				wAgentCodeIn Not in (Select wAgentCodeIn from cteList where wAgentLevel= (@sAgentLevel + 1) )

		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wRolling, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wRolling, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteSorting AS (
	        SELECT 
            	rtd.wAgentCodeIn,
				rtd.wCurrCode,
				SUM(rtd.wRolling) AS wRolling 
            FROM 
            	cteAllRollTranDtl rtd  WITH (NOLOCK)
			INNER JOIN
				cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
            WHERE 
            	wYear = @sYear AND wMonth = @sMonth
				AND ISNULL(rt.wShowType,'') in ('','BX','B','BG', 'E', 'BE')
				AND
					(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
				AND
					rt.wAgentCodeIn != @sAgentCodeIn
            GROUP BY
            	rtd.wAgentCodeIn, rtd.wCurrCode
        )
		INSERT INTO 
			#sRtnLst
    	SELECT 
        	r.wAgentCodeIn, '', '',
			rtd.wCurrCode,
            wAmount = ISNULL(rtd.wRolling, 0)
        FROM 
        	#subAgentCodeInRoll r
        INNER JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn
		

		INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')
		declare @sCurrCode varchar(3)
		declare @subAgentCodeIn varchar(14)

		DECLARE curAgent CURSOR LOCAL FOR
			SELECT  wAgentCodeIn   
			FROM #sRtnLst
			where wAmount<>0
			group by wAgentCodeIn			
		OPEN curAgent
		FETCH NEXT FROM curAgent INTO @subAgentCodeIn
		WHILE @@FETCH_STATUS = 0
		BEGIN	
			DECLARE cur1 CURSOR LOCAL FOR
				SELECT wCurrCode   
				FROM @sCurrLst 
				WHERE (wCurrCode =@pCurrCode or @pCurrCode ='')		
			OPEN cur1
			FETCH NEXT FROM cur1 INTO @sCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN	

				--INSERT INTO #sLocalCommRtnList 
				INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
											wLvlAgentCodeIn, wLvlAgentCName, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
				--EXEC dbo.spqGetAgentCommDrinkDtl 0, @sYearMth, @sAgentCodeIn, '', '', '', @pLocationGrp, @sCurrCode
				EXEC spq.GetAgentCommDrinkDtl 0, @sYearMth, @subAgentCodeIn, @subAgentCodeIn, '', '', @pLocationGrp, @sCurrCode
 
				update s  set s.wCurrCode=@sCurrCode,
							  s.wDrinkShare=isnull(s.wDrinkShare,0), 
							  s.wDrinkNonShare=isnull(s.wDrinkNonShare,0)
				from #sLocalCommRtnList s where isnull(wCurrCode,'') =''
			FETCH NEXT FROM cur1 INTO @sCurrCode
			END
			CLOSE cur1
			DEALLOCATE cur1	
		FETCH NEXT FROM curAgent INTO @subAgentCodeIn
		END
		CLOSE curAgent
		DEALLOCATE curAgent	
		
		-- remove Temp Agent List
		DELETE FROM #sRtnLst
	
		INSERT INTO 
			#sRtnLst   
		SELECT
    		wAgentCodeIn,
			wAgentCode,
			wAgentCName,
			r.wCurrCode,
			wAmount = CASE WHEN @pShowType = 'PS' THEN CAST(SUM(wDrinkShare) AS NUMERIC(22, 4))
						   WHEN @pShowType = 'PN' THEN CAST(SUM(wDrinkNonShare) AS NUMERIC(22, 4))
						   WHEN @pShowType = 'C'  THEN CAST(SUM(wComm) AS NUMERIC(22, 4))
					  ELSE CAST(0 AS NUMERIC(22,4)) END
			--wCompCName, 
			--wRolling = CAST(SUM(wRolling) AS NUMERIC(18, 4)),
			--wComm = CAST(SUM(wComm) AS NUMERIC(18, 4)),
			--wDrinkShare = CAST(SUM(wDrinkShare) AS NUMERIC(18, 4)),
			--wDrinkNonShare = CAST(SUM(wDrinkNonShare) AS NUMERIC(18, 4))
		FROM
    		#sLocalCommRtnList r
		INNER JOIN
			mCompany comp ON r.wCompNo = comp.wCompNo
		WHERE
			wAgentCodeIn != @pAgentCodeIn
		GROUP BY
    		wAgentCodeIn, wAgentCName, wAgentCode, r.wCurrCode
     
	END
	----- return
	SELECT 	
		@sAgentCode		as	wAgentCode_up, 
		@pAgentCodeIn	as	wAgentCodeIn_up, 
		@sAgentCName_up	as	wAgentCName_up,
		@sAgentLevel	as	wAgentLevel_up,
		up.wAgentCode	as	wUpLvlAgentCode, 
		up.wAgentCodeIn as	wUpLvlAgentCodeIn, 
		up.wCName		as	wUpLvlAgentCName,
		up.wAgentLevel	as	wUpLvlAgentLevel,
		a.wAgentLevel, 
		r.wAgentCodeIn, 
    	a.wAgentCode, 
        a.wCName AS wAgentCName,
		'TT_CURRENCY' as wCurrCode_TT,
		r.wCurrCode,
        r.wAmount
	FROM #sRtnLst r
		INNER JOIN mAgent a ON r.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN mAgent up on up.wAgentCodeIn= a.wUpLvlAgentCodeIn
	WHERE r.wAmount<>0
		and (@pSearchKey = '' Or replace(a.wAgentCode,' ','') = @pSearchKey Or replace(a.wAgentCode_Old,' ','') = @pSearchKey Or replace(a.wAgentCode_Src,' ','') = @pSearchKey Or
			 replace(a.wCName,' ','') like '%'+@pSearchKey+'%')
	ORDER BY wAmount DESC, wAgentCode
	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP table #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#subAgentCodeInRoll') IS NOT NULL 	
		DROP table #subAgentCodeInRoll
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL 			
		DROP TABLE #sLocalCommRtnList
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetSubAgentInfoByType] TO [ITUserSU]
GO
