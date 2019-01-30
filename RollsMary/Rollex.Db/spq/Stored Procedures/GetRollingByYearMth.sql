 CREATE PROCEDURE [spq].[GetRollingByYearMth]
(
	/*
		EXEC dbo.spqGetRollingByYearMth 10,'2014','10', '1000010180', 'HKD', 'HKD'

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

	DECLARE @sYear	VARCHAR(4),
			@sMonth	VARCHAR(2)

	SET @sYear = SUBSTRING(@pYearMth,1,4);
	SET	@sMonth = SUBSTRING(@pYearMth,5,2);
	-- edmx
	
	--DECLARE @sRtnList TABLE
 --   (	wCompNo int,
	--	wYear  varchar(4),
	--	wMonth varchar(2),
	--	wAgentCodeIn varchar(14),
	--	wCurrCode varchar(3),
	--	wChipCode varchar(10),
	--	wRollDateTime datetime2(7),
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
	--	wCompCName	NVARCHAR(30),
	--	wCashRollS NUMERIC(22,4),
	--	wCashRollC NUMERIC(22,4),
	--	wIOURoll NUMERIC(22,4),
	--	wCIOURoll NUMERIC(22,4),
	--	wMIOURoll NUMERIC(22,4)      
 --   );
	--SELECT * from @sRtnList; return
	
	;With cteRollSum as (
		Select 
        	wRollTranDtlRowID = rd.RowID,
            rt.wChipCode,
			Sum((CASE WHEN rr.wRollTypeCode = ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode = ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode = ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode = ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode = ('MI') THEN rr.wRollRatio ELSE 0 END)) as wMIOURoll
		From 
        	eRollTranDtl rd (NOLOCK)
		inner Join 
        	eRollTranDtlRatio rr (NOLOCK) on rd.RowID = rr.wReferRid
		inner Join 
        	eRollTran rt (NOLOCK) on rt.wTranNo = rd.wTranNo
		left join dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
		WHERE
        	rd.wAgentCodeIn = @pAgentCodeIn
        AND
			rd.wYear = @sYear And rd.wMonth = @sMonth
		AND ((ISNULL(rt.wShowType, '') = '' or ISNULL(rt.wShowType, '') = 'BX') OR @pShowType = 'B') 
		AND (ISNULL(rt.wShowType, '') IN ('B','BG') OR @pShowType = 'A') 
		AND 
        	(@pCurrCode = '' OR rd.wCurrCode = @pCurrCode)
        AND
        	(@pCompNo = 0 OR rd.wCompNo = @pCompNo)
		AND 
			rt.wChipCode = @pChipCode 
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		Group by rd.RowID, rt.wChipCode
    )
	--SELECT * FROM cteRollSum
	
	--/*
	,
	cteRollTranDtl as
	(
	select	d.wCompNo,mc.wCName as wCompCName, d.wYear, d.wMonth, d.wAgentCodeIn,  d.wCurrCode, 
			h.wChipCode ,  d.wRollDateTime,d.wRolling, d.wCageDailyBal, 
			0 as wCageDailyBalByAll,
			0 as wMthBalByAll,
			d.wDailyBal as wDailyBalByCardCode, wMthBal as wMthBalByCardCode, wRemark, d.wSetType, 
			cast((case when d.wSetType='KEY' then N'加彩' else '' end) as nvarchar(10))as wSetTypeDesc,
			d.wUpdBy, d.wUpdDt, u.wCName as wUpdCName
			,wCashRollC,wCashRollS,wIOURoll,wCIOURoll,wMIOURoll,h.wDate			                        
	from eRollTran h with (nolock) 
	left join eRollTranDtl d with (nolock) on d.wTranNo =h.wTranNo
	left join mUsr u with (nolock) on u.RowID=d.wUpdBy
	left join dbo.mCompany mc ON mc.wCompNo = d.wCompNo
	LEFT JOIN cteRollSum  crs ON d.RowID = wRollTranDtlRowID AND crs.wChipCode = h.wChipCode
	where (h.wCompNo = @pCompNo OR @pCompNo = 0)
		and d.wYear = @sYear 
		and d.wMonth = @sMonth 
		and h.wAgentCodeIn = @pAgentCodeIn 
		and h.wChipCode = @pChipCode 
		and h.wCurrCode = @pCurrCode 
		and ((ISNULL(h.wShowType, '') = '' OR ISNULL(h.wShowType, '') = 'BX') OR @pShowType = 'B') 
		AND (ISNULL(h.wShowType, '') IN ('B','BG') OR @pShowType = 'A') 
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 
	),
	cteRollBal as 
	(
	  select b.wCompNo, b.wYear, b.wMonth, b.wAgentCodeIn,  b.wCurrCode, 
			 b.wChipCode,  b.wRollDateTime,b.wCompCName,
			 b.wRolling, b.wCageDailyBal, 
			 wCageDailyBalByAll=(Select sum(dtl.wRolling) from cteRollTranDtl dtl
									where dtl.wRollDateTime <=b.wRollDateTime AND dtl.wDate <=b.wDate),
			 wMthBalByAll=(Select sum(dtl.wRolling) from cteRollTranDtl dtl
									where dtl.wRollDateTime <=b.wRollDateTime),
			 --wCageDailyBalByAll = SUM(CASE WHEN b2.wDate = b.wDate AND b2.wRollDateTime <= b.wRollDateTime THEN b.wRolling ELSE 0 END),
			 --wMthBalByAll = SUM(CASE WHEN b2.wRollDateTime <= b.wRollDateTime THEN b.wRolling ELSE 0 END),
			 b.wDailyBalByCardCode, b.wMthBalByCardCode, b.wRemark, 
			 b.wSetType, b.wSetTypeDesc,
			 b.wUpdBy, b.wUpdDt, b.wUpdCName
			 , b.wCashRollC, b.wCashRollS,b.wIOURoll, b.wCIOURoll,b.wMIOURoll
			 --,0.00 as wCashRollC,0.00 as wCashRollS,0.00 as wIOURoll,0.00 as wCIOURoll
	  from cteRollTranDtl b 
	)
	Select 
		wCompNo, wYear, wMonth, wAgentCodeIn,  wCurrCode, 
		wChipCode,  wRollDateTime,wCompCName,
		wRolling, wCageDailyBal,
		wCageDailyBalByAll,
		wMthBalByAll,
		wDailyBalByCardCode, wMthBalByCardCode, wRemark, 
		wSetType, wSetTypeDesc,
		wUpdBy, wUpdDt, wUpdCName
		,wCashRollC,wCashRollS, wIOURoll, wCIOURoll,wMIOURoll
	from cteRollBal 
	order by wCompNo,wRollDateTime desc 
	--*/
END
