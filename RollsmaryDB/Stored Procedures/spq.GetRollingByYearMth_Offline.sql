SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingByYearMth_Offline]
(
	/*
		EXEC [spq].[GetRollingByYearMth] '1000010180',0,'mac01','201510', 'HKD', 'CNY','A'
	*/
	@pAgentCodeIn		VARCHAR(14),
	@pCompNo			INT,
	@pLocationGrp		VARCHAR(15),
	@pYearMth			VARCHAR(6),
	@pChipCode			VARCHAR(10),
	@pCurrCode			VARCHAR(3),
	@pShowType VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	 --edmx
	--DECLARE @sRtnList TABLE
 --   (	wCompNo int,
	--	wYear  varchar(4),
	--	wMonth varchar(2),
	--	wAgentCodeIn varchar(14),
	--	wCurrCode varchar(3),
	--	wChipCode varchar(10),
	--	wRollDateTime datetime2(7),
	--	wCompCName NVARCHAR(30),
	--	wRolling NUMERIC(22,4) default 0,
	--	wCageDailyBal NUMERIC(22,4) default 0,
	--	wCageDailyBalByAll NUMERIC(22,4) default 0,
	--	wMthBalByAll NUMERIC(22,4) default 0,
	--	wDailyBalByCardCode NUMERIC(22,4) default 0, 
	--	wMthBalByCardCode NUMERIC(22,4) default 0, 
	--	wRemark nvarchar(100), 
	--	wSetType varchar(5), 
	--	wSetTypeDesc nvarchar(10),
	--	wUpdBy bigint,
	--	wUpdDt datetime2(7), 
	--	wUpdCName nvarchar(30),
	--	wCashRollS NUMERIC(22,4),
	--	wCashRollC NUMERIC(22,4),
	--	wIOURoll NUMERIC(22,4),
	--	wCIOURoll NUMERIC(22,4),
	--	wMIOURoll NUMERIC(22,4),
	--	wSettleCurrCode VARCHAR(3)      
 --   )
	--SELECT * from @sRtnList RETURN;

	DECLARE @sYear	VARCHAR(4),
			@sMonth	VARCHAR(2)

	SET @sYear = LEFT(@pYearMth, 4)
	SET	@sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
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
		wSettleCurrCode VARCHAR(3)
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

	
	;With cteAllWriteRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wShowType, vrt.wChipCode, vrt.wCurrCode, vrt.wCompNo, vrt.wDate, vrt.wSettleCurrCode from RollsMary.arch.vwRollTran vrt WITH (nolock) 
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo    
    WHERE wrt.wTranNo IS NULL
    AND @sUseArchRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wShowType, ert.wChipCode, ert.wCurrCode, ert.wCompNo, ert.wDate, ert.wSettleCurrCode from RollsMary.dbo.eRollTran ert WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo    
    WHERE wrt.wTranNo IS NULL      
	), cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode from cteAllWriteRollTran
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wChipCode, wCurrCode, wCompNo, wDate, wSettleCurrCode from cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt 
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
    UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wDailyBal, wYear, wMonth, wMthBal,  wCurrCode, wRollDateTime,
		wCageDailyBal, wRemark, wSetType, wUpdBy, wUpdDt 
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)    
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)    
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
    UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'    
	), cteRollSum as (
		Select 
        	wRollTranDtlRowID = rd.RowID,
            rt.wChipCode,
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
		left join RollsMary.dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
		WHERE
        	rd.wAgentCodeIn = @pAgentCodeIn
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
		Group by rd.RowID, rt.wChipCode
    )
	INSERT INTO #sRollTranDtlTmp
			( RowID, wCompNo, wYear, wMonth, wAgentCodeIn, wCurrCode, wChipCode, wRollDateTime, wCompCName, wRolling,
				wCageDailyBal, wCageDailyBalByAll, wMthBalByAll, wDailyBalByCardCode, wMthBalByCardCode, wRemark, wSetType,
				wSetTypeDesc, wUpdBy, wUpdDt, wUpdCName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wDate, wSettleCurrCode )		
	select	d.RowID, d.wCompNo, d.wYear, d.wMonth, d.wAgentCodeIn,  d.wCurrCode, 
			h.wChipCode,  d.wRollDateTime,mc.wCName as wCompCName,d.wRolling, d.wCageDailyBal, 
			0 as wCageDailyBalByAll,
			0 as wMthBalByAll,
			d.wDailyBal as wDailyBalByCardCode, wMthBal as wMthBalByCardCode, wRemark, d.wSetType, 
			cast((case when d.wSetType='KEY' then N'加彩' else '' end) as nvarchar(10))as wSetTypeDesc,
			d.wUpdBy, d.wUpdDt, u.wCName as wUpdCName
			,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,h.wDate, h.wSettleCurrCode			                        
	from cteAllRollTran h with (nolock) 
	left join cteAllRollTranDtl d with (nolock) on d.wTranNo =h.wTranNo
	left join RollsMary.dbo.mUsr u with (nolock) on u.RowID=d.wUpdBy
	left join RollsMary.dbo.mCompany mc ON mc.wCompNo = d.wCompNo
	LEFT JOIN cteRollSum  crs ON d.RowID = wRollTranDtlRowID AND crs.wChipCode = h.wChipCode
	where (h.wCompNo = @pCompNo OR @pCompNo = 0)
		and d.wYear = @sYear 
		and d.wMonth = @sMonth 
		and h.wAgentCodeIn = @pAgentCodeIn 
		and h.wChipCode = @pChipCode 
		and h.wCurrCode = @pCurrCode 
		and (ISNULL(h.wShowType, '') IN ('', 'BX', 'E') OR @pShowType IN ('B', 'BG', 'BE') )
		AND (ISNULL(h.wShowType, '') IN ('B','BG', 'BE') OR @pShowType = 'A') 
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 


	INSERT INTO #sCageDailyBalByAll
			( RowID, wCageDailyBalByAll )
	SELECT 
		b.RowID, 
		wCageDailyBalByAll = SUM(ISNULL(dtl.wRolling, 0))
	FROM #sRollTranDtlTmp b
	LEFT JOIN #sRollTranDtlTmp dtl
		ON dtl.wRollDateTime <=b.wRollDateTime 
		AND dtl.wDate <=b.wDate		
	GROUP BY
		b.RowID
		
	
	INSERT INTO #sMthBalByAll
	SELECT 
		b.RowID, 			
		wMthBalByAll = SUM(ISNULL(dtl.wRolling, 0))
	FROM #sRollTranDtlTmp b
	LEFT JOIN #sRollTranDtlTmp dtl
		ON dtl.wRollDateTime <=b.wRollDateTime 			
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
			, b.wCashRollC, b.wCashRollS,b.wIOURoll, b.wCIOURoll,b.wMIOURoll, b.wSettleCurrCode
			 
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
END
GO
