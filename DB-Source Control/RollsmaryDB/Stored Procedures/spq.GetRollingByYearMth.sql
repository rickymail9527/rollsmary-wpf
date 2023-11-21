SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [spq].[GetRollingByYearMth]
(
	/*
		查數易 ->轉碼概況  Popup詳情
	*/
	@pAgentCodeIn		VARCHAR(14),
	@pCompNo			INT,
	@pLocationGrp		VARCHAR(15),
	@pYearMth			VARCHAR(6),
	@pChipCode			VARCHAR(10),
	@pCurrCode			VARCHAR(3),
	@pShowType VARCHAR(3) = '',
	@pShowSubLevel	VARCHAR(1)	= 'N',	-- 單一:N,  包下線: Y
	@pIncludeProgramRolling AS VARCHAR(1) = 'N', --OP#41370, 轉碼概況加入Filter : 加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	@pWithHiddenPlay VARCHAR(1) = 'M' --OP#44927,加入保密玩
	/*
	   2020-01-09_18:17:03 OP#36300 發現某個戶口包下線轉碼概況有Value, 但查不到, 所以更改為加上包下線 
		EXEC [spq].[GetRollingByYearMth] '1000010180',0,'mac01','201510', 'HKD', 'CNY','A','N'  --不包下線
		EXEC [spq].[GetRollingByYearMth] '1000010180',0,'mac01','201510', 'HKD', 'CNY','A','Y'  --包下線
	
	*/
)
AS
BEGIN
	SET NOCOUNT ON

	 --edmx
    /*  
	DECLARE @sRtnList TABLE
    (	wCompNo int,
		wYear  varchar(4),
		wMonth varchar(2),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wChipCode varchar(10),
		wRollDateTime datetime2(7),
		wCompCName NVARCHAR(30),
		wRolling NUMERIC(22,4) default 0,
		wCageDailyBal NUMERIC(22,4) default 0,
		wCageDailyBalByAll NUMERIC(22,4) default 0,
		wMthBalByAll NUMERIC(22,4) default 0,
		wDailyBalByCardCode NUMERIC(22,4) default 0, 
		wMthBalByCardCode NUMERIC(22,4) default 0, 
		wRemark nvarchar(100), 
		wSetType varchar(5), 
		wSetTypeDesc nvarchar(10),
		wUpdBy bigint,
		wUpdDt datetime2(7), 
		wUpdCName nvarchar(30),
		wCashRollS NUMERIC(22,4),
		wCashRollC NUMERIC(22,4),
		wIOURoll NUMERIC(22,4),
		wCIOURoll NUMERIC(22,4),
		wMIOURoll NUMERIC(22,4),
		wSettleCurrCode VARCHAR(3),
		wPlaceUpdBy bigint,
		wPlaceUpdCName nvarchar(30),
		wIsHiddenPlay varchar(1)
    )
	 SELECT * from @sRtnList RETURN; --*/


	DECLARE @sYear	VARCHAR(4),
			@sMonth	VARCHAR(2)

	SET @sYear = LEFT(@pYearMth, 4)
	SET	@sMonth = RIGHT(@pYearMth, 2)
	SET @pShowSubLevel = ISNULL(@pShowSubLevel,'N')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))	
	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

									SET @sTable = 'eTeamMembers';

	CREATE TABLE #sRollTranDtlTmp 
	(	
		RowID BIGINT,
		wCompNo int,
		wYear  varchar(4),
		wMonth varchar(2),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wChipCode varchar(10),
		wRollDateTime datetime2(7),
		wCompCName NVARCHAR(30),
		wRolling NUMERIC(22,4) default 0,
		wCageDailyBal NUMERIC(22,4) default 0,
		wCageDailyBalByAll NUMERIC(22,4) default 0,
		wMthBalByAll NUMERIC(22,4) default 0,
		wDailyBalByCardCode NUMERIC(22,4) default 0, 
		wMthBalByCardCode NUMERIC(22,4) default 0, 
		wRemark nvarchar(100), 
		wSetType varchar(5), 
		wSetTypeDesc nvarchar(10),
		wUpdBy bigint,
		wUpdDt datetime2(7), 
		wUpdCName nvarchar(30),
		wCashRollS NUMERIC(22,4),
		wCashRollC NUMERIC(22,4),
		wIOURoll NUMERIC(22,4),
		wCIOURoll NUMERIC(22,4),
		wMIOURoll NUMERIC(22,4),
		wDate datetime2(7),
		wSettleCurrCode VARCHAR(3),
		wPlaceUpdBy bigint,
		wPlaceUpdCName nvarchar(30),
		wIsHiddenPlay VARCHAR(1)
    );

	CREATE TABLE #sCageDailyBalByAll 
	(
		RowID BIGINT,
		wCageDailyBalByAll NUMERIC(22,4) default 0
	)

	CREATE TABLE #sMthBalByAll 
	(
		RowID BIGINT,
		wMthBalByAll NUMERIC(22,4) default 0
	)

	 --2020-01-09_18:17:03 OP#36300 發現某個戶口包下線轉碼概況有Value, 但查不到, 所以更改為加上包下線 
	CREATE TABLE #sAgentCodeInList (
		wAgentCodeIn	VARCHAR(14),
		wEffectYearMth	VARCHAR(6),
		wExpireYearMth	VARCHAR(6)
	)

	IF	ISNULL(@pShowSubLevel,'N') = 'Y' BEGIN		
		INSERT INTO #sAgentCodeInList
				( wAgentCodeIn,wEffectYearMth,wExpireYearMth)
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM dbo.mAgentLevel mal
		WHERE  
			mal.wLvlAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth

	END
	ELSE BEGIN
		INSERT INTO #sAgentCodeInList
		        ( wAgentCodeIn,wEffectYearMth,wExpireYearMth )
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM dbo.mAgentLevel AS mal
		WHERE  mal.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth
	END

	
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode, wIsHiddenPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#41370, 轉碼概況加入Filter : 加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode, wIsHiddenPlay from dbo.eRollTran WITH (nolock)
		WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#41370, 轉碼概況加入Filter : 加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt,wPlaceUpdBy
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt,wPlaceUpdBy 
		from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	), cteRollSum as (
		Select 
        	wRollTranDtlRowID = rd.RowID,
            rt.wChipCode,
			rt.wIsHiddenPlay,--OP#44927, 保密玩
			Sum((CASE WHEN rr.wRollTypeCode = ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode = ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode = ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode = ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode = ('MI') THEN rr.wRollRatio ELSE 0 END)) as wMIOURoll
		From 
        	cteAllRollTranDtl rd (NOLOCK)
		inner Join 
        	cteAllRollTranDtlRatio rr (NOLOCK) on rd.RowID = rr.wReferRid
		inner Join 
        	cteAllRollTran rt (NOLOCK) on rt.wTranNo = rd.wTranNo
		left join dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
		INNER JOIN #sAgentCodeInList AS mal ON mal.wAgentCodeIn = rd.wAgentCodeIn ----2020-01-09_18:17:03 OP#36300 發現某個戶口包下線轉碼概況有Value, 但查不到, 所以更改為加上包下線 
			 AND (mal.wEffectYearMth <= (rd.wYear+rd.wMonth) AND 
						(((rd.wYear+rd.wMonth) <= mal.wExpireYearMth)  OR mal.wExpireYearMth = ''))
		--WHERE
        	--rd.wAgentCodeIn = @pAgentCodeIn
        AND
			rd.wYear = @sYear And rd.wMonth = @sMonth
		AND (ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') OR @pShowType IN ('B', 'BG', 'BE'))
		AND (ISNULL(rt.wShowType, '') IN ('B','BG', 'BE') OR @pShowType = 'A') 
		AND 
        	(@pCurrCode = '' OR rd.wCurrCode = @pCurrCode)
        AND
        	(@pCompNo = 0 OR rd.wCompNo = @pCompNo)
		AND 
			rt.wChipCode = @pChipCode 
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		Group by rd.RowID, rt.wChipCode, rt.wIsHiddenPlay
    )
	INSERT INTO #sRollTranDtlTmp
			( RowID, wCompNo, wYear, wMonth, wAgentCodeIn, wCurrCode, wChipCode, wRollDateTime, wCompCName, wRolling,
				wCageDailyBal, wCageDailyBalByAll, wMthBalByAll, wDailyBalByCardCode, wMthBalByCardCode, wRemark, wSetType,
				wSetTypeDesc, wUpdBy, wUpdDt, wUpdCName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wDate, wSettleCurrCode,wPlaceUpdBy,wPlaceUpdCName, wIsHiddenPlay )		
	select	d.RowID, d.wCompNo, d.wYear, d.wMonth, d.wAgentCodeIn,  d.wCurrCode, 
			h.wChipCode,  d.wRollDateTime,mc.wCName as wCompCName,d.wRolling, d.wCageDailyBal, 
			0 as wCageDailyBalByAll,
			0 as wMthBalByAll,
			d.wDailyBal as wDailyBalByCardCode, wMthBal as wMthBalByCardCode, d.wRemark, d.wSetType, 
			cast((case when d.wSetType='KEY' then N'加彩' else '' end) as nvarchar(10))as wSetTypeDesc,
			d.wUpdBy, d.wUpdDt, u.wCName as wUpdCName
			,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,h.wDate, h.wSettleCurrCode , d.wPlaceUpdBy,ur.wCName as wPlaceUpdCName, 
			h.wIsHiddenPlay --OP#44927, 保密玩
	from cteAllRollTran h with (nolock) 
	left join cteAllRollTranDtl d with (nolock) on d.wTranNo =h.wTranNo
	left join mUsr u with (nolock) on u.RowID=d.wUpdBy
	left join mUsr ur with (nolock) on ur.RowID=d.wPlaceUpdBy
	left join dbo.mCompany mc ON mc.wCompNo = d.wCompNo
	LEFT JOIN cteRollSum  crs ON d.RowID = wRollTranDtlRowID AND crs.wChipCode = h.wChipCode AND crs.wIsHiddenPlay = h.wIsHiddenPlay
	INNER JOIN #sAgentCodeInList AS mal ON mal.wAgentCodeIn = h.wAgentCodeIn ----2020-01-09_18:17:03 OP#36300 發現某個戶口包下線轉碼概況有Value, 但查不到, 所以更改為加上包下線 
			 AND (mal.wEffectYearMth <= (d.wYear+d.wMonth) AND 
						(((d.wYear+d.wMonth) <= mal.wExpireYearMth)  OR mal.wExpireYearMth = ''))
	where (h.wCompNo = @pCompNo OR @pCompNo = 0)
		and d.wYear = @sYear 
		and d.wMonth = @sMonth 
		--and h.wAgentCodeIn = @pAgentCodeIn 
		and h.wChipCode = @pChipCode 
		and h.wCurrCode = @pCurrCode 
		and (ISNULL(h.wShowType, '') IN ('', 'BX', 'E') OR @pShowType IN ('B', 'BG', 'BE') )
		AND (ISNULL(h.wShowType, '') IN ('B','BG', 'BE') OR @pShowType = 'A') 
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 
		AND (@pWithHiddenPlay = 'Y' OR h.wIsHiddenPlay = 'N')--OP#44927, 保密玩


	INSERT INTO #sCageDailyBalByAll
			( RowID, wCageDailyBalByAll )
	SELECT 
		b.RowID, 
		wCageDailyBalByAll = SUM(ISNULL(dtl.wRolling, 0))
	FROM #sRollTranDtlTmp b
	LEFT JOIN #sRollTranDtlTmp dtl
		ON dtl.wRollDateTime <=b.wRollDateTime 
		AND dtl.wDate =b.wDate		
		AND dtl.wIsHiddenPlay = b.wIsHiddenPlay
	GROUP BY
		b.RowID
		
	
	INSERT INTO #sMthBalByAll
	SELECT 
		b.RowID, 			
		wMthBalByAll = SUM(ISNULL(dtl.wRolling, 0))
	FROM #sRollTranDtlTmp b
	LEFT JOIN #sRollTranDtlTmp dtl
		ON dtl.wRollDateTime <=b.wRollDateTime AND dtl.wIsHiddenPlay = b.wIsHiddenPlay	
	GROUP BY
		b.RowID
	
	
	select b.wCompNo, b.wYear, b.wMonth, b.wAgentCodeIn,  b.wCurrCode, 
			b.wChipCode,  b.wRollDateTime,b.wCompCName,
			b.wRolling, b.wCageDailyBal, 
			ccdb.wCageDailyBalByAll AS wCageDailyBalByAll,
			cmb.wMthBalByAll AS wMthBalByAll,			 
			b.wDailyBalByCardCode, b.wMthBalByCardCode, b.wRemark, 
			b.wSetType, b.wSetTypeDesc,
			b.wUpdBy, b.wUpdDt, b.wUpdCName
			, b.wCashRollC, b.wCashRollS,b.wIOURoll, b.wCIOURoll,b.wMIOURoll, b.wSettleCurrCode ,b.wPlaceUpdBy,b.wPlaceUpdCName,
			b.wIsHiddenPlay --OP#44927, 保密玩
			 
	from #sRollTranDtlTmp b 
	INNER JOIN #sCageDailyBalByAll ccdb
		ON ccdb.RowID = b.RowID
	INNER JOIN #sMthBalByAll cmb
		ON cmb.RowID = b.RowID
	order by wCompNo,wRollDateTime desc 
	


	IF OBJECT_ID('tempdb..#sRollTranDtlTmp') IS NOT NULL
		DROP TABLE #sRollTranDtlTmp

	IF OBJECT_ID('tempdb..#sCageDailyBalByAll') IS NOT NULL
		DROP TABLE #sCageDailyBalByAll

	IF OBJECT_ID('tempdb..#sMthBalByAll') IS NOT NULL
		DROP TABLE #sMthBalByAll
	IF OBJECT_ID('tempdb..#sAgentCodeInList') IS NOT NULL
		DROP TABLE #sAgentCodeInList;
END
GO
