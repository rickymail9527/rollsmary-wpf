SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [test].[spqGetSettlementCurrListAll]
(
	/*
		EXEC dbo.spqGetSettlementCurrListAll '','201411'
		EXEC dbo.spqGetSettlementCurrListAll 'philip02','201406'
		EXEC dbo.spqGetSettlementCurrListAll 'aust01','201406'
		EXEC dbo.spqGetSettlementCurrListAll 'mac01','201502'
		EXEC dbo.spqGetSettlementCurrListAll 'aust01','201502'
		EXEC dbo.spqGetSettlementCurrListAll 'kor01','201502'
		EXEC dbo.spqGetSettlementCurrListAll 'philip02','201504'
		----
		EXEC test.spqGetSettlementCurrListAll 'mac01','201405','1000024347'
	*/
	@pLocationGrp 		varchar(15),
	@pSettlePeriod		VARCHAR(6),
	@pAgentCodeIn 		varchar(14)=''	
)
AS
BEGIN
	SET NOCOUNT ON

	Create table #sRtnTable
    (	
		wTableType			NVARCHAR(5),
		wCurr				NVARCHAR(10),
		wFxRate				NUMERIC(18,4) default 0,
		wFxRateDivide		NUMERIC(18,4) default 0,
		wFxRateDaily		NUMERIC(18,4) default 0,
		wFxRateDivideDaily	NUMERIC(18,4) default 0,
		wToCurr				NVARCHAR(10)
    );
	--edmx
	/*
	DECLARE @sRtnLst TABLE
    (	
		wTableType			NVARCHAR(5),
		wCurr				NVARCHAR(10),
		wFxRate				NUMERIC(18,4) default 0,
		wFxRateDivide		NUMERIC(18,4) default 0,
		wFxRateDaily		NUMERIC(18,4) default 0,
		wFxRateDivideDaily	NUMERIC(18,4) default 0,
		wToCurr				NVARCHAR(10)
    );
	SELECT * FROM @sRtnLst
	return 
	*/
		declare @sLocationGrp varchar(15)
		DECLARE d_cursor CURSOR FOR
				SELECT wLocationGrp
					FROM mCompany with (nolock)
					where wStatus ='A' 
					and (@pLocationGrp ='' or @pLocationGrp = wLocationGrp)
					group by wLocationGrp 
			OPEN d_cursor;
			FETCH NEXT FROM d_cursor INTO @sLocationGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				insert into #sRtnTable (wTableType, wCurr, wFxRate, wFxRateDivide,	wFxRateDaily, wFxRateDivideDaily,wToCurr)
					EXEC test.spqGetSettlementCurrList @sLocationGrp, @pSettlePeriod, @pAgentCodeIn
				FETCH NEXT FROM d_cursor INTO @sLocationGrp
			END;
		CLOSE d_cursor;
		DEALLOCATE d_cursor;
	---------------------------------------------------------------------------
	-- Return
	Select 
		wTableType, wCurr, wFxRate, wFxRateDivide,	wFxRateDaily, wFxRateDivideDaily, wToCurr
	from #sRtnTable
	group by 
		wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr
	order by 
		wCurr 

	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
		DROP TABLE #sRtnTable

END




GO
