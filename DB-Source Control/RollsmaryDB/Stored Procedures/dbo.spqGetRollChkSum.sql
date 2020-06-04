SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	查數易 - 代理各公司轉碼總數
*/
CREATE PROCEDURE [dbo].[spqGetRollChkSum]
(
	/* 
		exec spqGetRollChkSum '1000010016', '2013', '02'	-- A
		exec spqGetRollChkSum '1000010180', '2013', '02','macau'	-- AA1		
	*/
	@pAgentCodeIn varchar(14),	
	@pYear varchar(4),
	@pMonth varchar(2),
	@pLocation AS NVARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	declare @taResult table (
		wCompNo int,
		wCompName nvarchar(30),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wCashRollS NUMERIC(22,4),
		wCashRollC NUMERIC(22,4),
		wIOURoll NUMERIC(22,4),
		wCIOURoll NUMERIC(22,4),
		wTotRollAmt NUMERIC(22,4),
		wCageCName NVARCHAR(30) );

	-- SHR_MODE ----------------------------------------------------------------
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
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	;With RollSum as (
		Select rd.wCompNo, rd.wdate, rt.wAgentCodeIn,rt.wChipCode,rd.wCurrCode,rd.wCageCodeIn,
			Sum(rr.wRollRatio) as wTotRollAmt,
			Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll
		From eRollTranDtl rd 
			inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
			inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
		where --rt.wCardCode not in ('R','RY')
			--rt.wCurrCode != 'CNY'
			 rd.wYear = @pYear And rd.wMonth = @pMonth
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
		Group by rd.wCompNo, rd.wDate, rt.wAgentCodeIn, rt.wCardCode,rt.wChipCode,rd.wCurrCode,rd.wCageCodeIn)
	Insert into @taResult (wCompNo, wCompName,wChipCode,wCurrCode, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wTotRollAmt, wCageCName)
		select comp.wCompNo, comp.wCName + ' (碼:' + rs.wChipCode +')' as wCompName, wChipCode,rs.wCurrCode,
				isnull(sum(wCashRollS),0) as wCashRollS, 
				isnull(sum(wCashRollC),0) as wCashRollC, 
				isnull(sum(wIOURoll),0) as wIOURoll, 
				isnull(sum(wCIOURoll),0) as wCIOURoll, 
				isnull(sum(wTotRollAmt),0) as wTotRollAmt,
				mcg.wCName
			from mCompany comp 
				left join RollSum rs on rs.wCompNo = comp.wCompNo 
				left join dbo.mCage mcg ON mcg.wCageCodeIn = rs.wCageCodeIn
			where comp.wStatus <> 'T' and rs.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
			Group by comp.wCompNo, comp.wCName,wChipCode,rs.wCurrCode,mcg.wCName;
	----------------------------------------------------------------------------
	--;With RollSum as (
	--	Select rd.wCompNo, rt.wAgentCodeIn,wChipCode,rd.wCurrCode,
	--		Sum(rr.wRollRatio) as wTotRollAmt,
	--		Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
	--		Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
	--		Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
	--		Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll
	--	From eRollTranDtl rd 
	--		inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
	--		inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
	--	where --rt.wCardCode in ('R','RY')
	--			rt.wCurrCode != 'CNY'
	--			And rd.wYear = @pYear And rd.wMonth = @pMonth
	--			AND ISNULL(rt.wShowType,'') in ('','BX')
	--	Group by rd.wCompNo, rt.wAgentCodeIn, rt.wCardCode,wChipCode,rd.wCurrCode)
	--Insert into @taResult (wCompNo, wCompName,wChipCode,wCurrCode, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wTotRollAmt)
	--	select comp.wCompNo, comp.wCName + ' RY' as wCompName, wChipCode,rs.wCurrCode,
	--			isnull(sum(wCashRollS),0) as wCashRollS, 
	--			isnull(sum(wCashRollC),0) as wCashRollC, 
	--			isnull(sum(wIOURoll),0) as wIOURoll, 
	--			isnull(sum(wCIOURoll),0) as wCIOURoll, 
	--			isnull(sum(wTotRollAmt),0) as wTotRollAmt
	--		from mCompany comp 
	--			inner join RollSum rs on rs.wCompNo = comp.wCompNo 
	--		where comp.wStatus <> 'T' and rs.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
	--		Group by comp.wCompNo, comp.wCName,wChipCode,rs.wCurrCode;	
	----------------------------------------------------------------------------
	select 
    	wAgentCode, wAgentCName, s.wCompNo, wCompName,wChipCode,s.wCurrCode, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wTotRollAmt, s.wCageCName 
	from 
    	@taResult s
    LEFT JOIN
    	mCompany c ON s.wCompNo = c.wCompNo
	CROSS JOIN
    	(Select wAgentCode, isnull(wCName, '') as wAgentCName from mAgent Where wAgentCodeIn = @pAgentCodeIn) m
	WHERE 
		@pLocation = '' OR c.wLocation = @pLocation
	order by c.wSortSeq

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END






GO
