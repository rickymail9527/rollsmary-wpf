SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	查數易 - 代理各公司轉碼總數
*/
CREATE PROCEDURE [spq].[GetRollChkSum]
(
	/* 
		exec spqGetRollChkSum '1000010016', '2013', '02'	-- A
		exec spq.GetRollChkSum '1000010180', '2015', '10'	-- AA1		
	*/
	@pAgentCodeIn varchar(14),	
	@pYear varchar(4),
	@pMonth varchar(2)
)
AS
BEGIN
	SET NOCOUNT ON;
	declare @taResult table (
		wCompNo int,
		wCompName nvarchar(30),
		wCashRollS NUMERIC(22,4),
		wCashRollC NUMERIC(22,4),
		wIOURoll NUMERIC(22,4),
		wCIOURoll NUMERIC(22,4),
		wMIOURoll NUMERIC(22,4),
		wTotRollAmt NUMERIC(22,4) );

	--dbml
	--select 
 --   	wAgentCode, wAgentCName, s.wCompNo, wCompName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,s.wMIOURoll, wTotRollAmt 
	--from 
 --   	@taResult s
 --   LEFT JOIN
 --   	mCompany c ON s.wCompNo = c.wCompNo
	--CROSS JOIN
 --   	(Select wAgentCode, isnull(wCName, '') as wAgentCName from mAgent Where wAgentCodeIn = @pAgentCodeIn) m
	--order by c.wSortSeq
	--return

	-- SHR_MODE ----------------------------------------------------------------
	--DECLARE @sTmpLevelList TABLE
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14)
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			Select wAgentCodeIn	
			From dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'Y','',@pAgentCodeIn, '0','Y')
	END
	ELSE BEGIN
		Insert into #sTmpLevelList Select @pAgentCodeIn	
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

		DECLARE @sTable VARCHAR(50),
		@sDateTime VARCHAR(20),
		@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)




	----------------------------------------------------------------------------
	;With cteAllRollTran AS (
		Select RowID, wTranNo, wShowType, wAgentCodeIn, wCardCode
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wAgentCodeIn, wCardCode
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS (
		Select RowID, wTranNo, wCompNo, wDate, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wDate, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	),
	RollSum as (
		Select rd.wCompNo, rd.wdate, rt.wAgentCodeIn,
			Sum(rr.wRollRatio) as wTotRollAmt,
			Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
			SUM((CASE WHEN rr.wRollTypeCode IN ('MI') THEN rr.wRollRatio ELSE 0 END)) AS wMIOURoll
		From cteAllRollTranDtl rd 
			inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
			inner Join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
		where rt.wCardCode not in ('R','RY')
			And rd.wYear = @pYear And rd.wMonth = @pMonth
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
		Group by rd.wCompNo, rd.wDate, rt.wAgentCodeIn, rt.wCardCode)
	Insert into @taResult (wCompNo, wCompName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wTotRollAmt)
		select comp.wCompNo, comp.wCName as wCompName, 
				isnull(sum(wCashRollS),0) as wCashRollS, 
				isnull(sum(wCashRollC),0) as wCashRollC, 
				isnull(sum(wIOURoll),0) as wIOURoll, 
				isnull(sum(wCIOURoll),0) as wCIOURoll, 
				ISNULL(SUM(wMIOURoll),0) as wMIOURoll,
				isnull(sum(wTotRollAmt),0) as wTotRollAmt
			from mCompany comp 
				left join RollSum rs on rs.wCompNo = comp.wCompNo 
			where comp.wStatus <> 'T' and rs.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
			Group by comp.wCompNo, comp.wCName;
	----------------------------------------------------------------------------
	;With cteAllRollTran AS (
		Select RowID, wTranNo, wShowType, wAgentCodeIn, wCardCode
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wAgentCodeIn, wCardCode
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS (
		Select RowID, wTranNo, wCompNo, wDate, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wDate, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	),
	RollSum as (
		Select rd.wCompNo, rt.wAgentCodeIn,
			Sum(rr.wRollRatio) as wTotRollAmt,
			Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
			SUM((CASE WHEN rr.WRollTypeCode IN ('MI') THEN rr.wRollRatio ELSE 0 END)) AS wMIOURoll
		From cteAllRollTranDtl rd 
			inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
			inner Join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
		where rt.wCardCode in ('R','RY')
				And rd.wYear = @pYear And rd.wMonth = @pMonth
				AND ISNULL(rt.wShowType,'') in ('','BX','E')
		Group by rd.wCompNo, rt.wAgentCodeIn, rt.wCardCode)
	Insert into @taResult (wCompNo, wCompName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wTotRollAmt)
		select comp.wCompNo, comp.wCName + ' RY' as wCompName, 
				isnull(sum(wCashRollS),0) as wCashRollS, 
				isnull(sum(wCashRollC),0) as wCashRollC, 
				isnull(sum(wIOURoll),0) as wIOURoll, 
				isnull(sum(wCIOURoll),0) as wCIOURoll, 
				ISNULL(SUM(wMIOURoll),0) AS wMIOURoll,
				isnull(sum(wTotRollAmt),0) as wTotRollAmt
			from mCompany comp 
				inner join RollSum rs on rs.wCompNo = comp.wCompNo 
			where comp.wStatus <> 'T' and rs.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
			Group by comp.wCompNo, comp.wCName;	
	----------------------------------------------------------------------------
	select 
    	wAgentCode, wAgentCName, s.wCompNo, wCompName, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,s.wMIOURoll, wTotRollAmt 
	from 
    	@taResult s
    LEFT JOIN
    	mCompany c ON s.wCompNo = c.wCompNo
	CROSS JOIN
    	(Select wAgentCode, isnull(wCName, '') as wAgentCName from mAgent Where wAgentCodeIn = @pAgentCodeIn) m
	order by c.wSortSeq


	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END
GO
