SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	

/*
	轉碼細數列表
*/
CREATE PROCEDURE [test].[spqGetRollingListDtl]
(
	@pAgentCodeIn	    as varchar(18) = '',
	@pShowSubLevel		as nvarchar(1),  -- Y = 下線 / N = 單一
    @pCompNo			AS NVARCHAR(200) = '',
    @pShiftDate			AS DATETIME = NULL,
	@pShift	            AS nvarchar(1) ,
	@pFDate				as datetime = null,
	@pTDate				as datetime,
	@pIncludeOthLineGrp AS nvarchar(1),			-- Include Other Line Group Counter (Y/N)
	@pYearMth     AS    NVARCHAR(10),
	@pLineGrp NVARCHAR(10),
	@pGroupByCardCode	AS nvarchar(1)			-- Whether group by card code (Y) or not (N)

	--exec test.spqGetRollingListDtl '', 'N', '90', '2014/03/05','1', null, null, 'N', '', '', 'N'
)
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  
		
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );
    
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn	NVARCHAR(20)
	) 

	Declare @sYear nvarchar(4), @sMonth nvarchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

    ---------------------------------------------------------------------
    --Declare @sAgentCount int, @sEndDateTime as datetime
    IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
	--
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null;
    ---------------------------------------------------------------------

	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wLevel int
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE 
    @sYearMth		VARCHAR(6),
	@sDefaltMainCompNo int
			
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)	
    Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaltMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate         
			
	if (@pAgentCodeIn!='') BEGIN
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn, '0','Y') vs 
			where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel ='Y' And wLvlAgentCodeIn = @pAgentCodeIn))

	END
	ELSE BEGIN
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','', '','0','Y') vs 
			where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn ) Or
			(@pShowSubLevel ='Y'))
	END

    ----------------------------------------------------------------------------
	--Test
	select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then rr.wRollInput else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then rr.wRollInput else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then rr.wRollInput else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then rr.wRollInput else 0 end)/10000 as wCIOUAmt
			from eRollTranDtlRatio rr 
			group by wReferRID



	IF @pGroupByCardCode = N'Y'
	BEGIN		
		with RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then rr.wRollInput else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then rr.wRollInput else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then rr.wRollInput else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then rr.wRollInput else 0 end)/10000 as wCIOUAmt
			from eRollTranDtlRatio rr 
			group by wReferRID )
		select c.wCName as wCompName, ag.wAgentCode, ag.wAgentCode_Display, rt.wCardCode, ag.wCName as wAgentName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, rd.wRolling/10000 as wRolling, rs.wCashAmt, rs.wCapitalAmt, rs.wIOUAmt, rs.wCIOUAmt, usr.wCName as wUpdateUser
		from eRollTran rt  inner join eRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
			inner join mCompany c  on c.wCompNo = rt.wCompNo
			left join mUsr usr  on usr.RowID = rd.wUpdBy  
			inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
		where
			ag.wType = 'agent'
		AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate is null or (rd.wDate = @pShiftDate and rd.wShift = @pShift))
		AND rd.wYear = (case when @sYear = '' then rd.wYear else @sYear end)
		AND rd.wMonth = (case when @sMonth = '' then rd.wMonth else @sMonth end)
		AND	 (@pYearMth <> '' OR (@pFDate is null or (rd.wRollDateTime between @pFDate and @pTDate)))
		AND	((@pLineGrp = '' AND not exists 
			(select * from #TmpExcludeAgentLst t 
				where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp)

		ORDER BY rd.wRollDateTime desc, ag.wAgentCode 
	END
	ELSE BEGIN
		with RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then rr.wRollInput else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then rr.wRollInput else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then rr.wRollInput else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then rr.wRollInput else 0 end)/10000 as wCIOUAmt
			from eRollTranDtlRatio rr 
			group by wReferRID )
		select c.wCName as wCompName, ag.wAgentCode, ag.wAgentCode_Display, N'Y' as wCardCode, ag.wCName as wAgentName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, SUM(rd.wRolling)/10000 as wRolling, SUM(rs.wCashAmt) AS wCashAmt, SUM(rs.wCapitalAmt) AS wCapitalAmt, SUM(rs.wIOUAmt) AS wIOUAmt, SUM(rs.wCIOUAmt) AS wCIOUAmt, usr.wCName as wUpdateUser
		from eRollTran rt  inner join eRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
			inner join mCompany c  on c.wCompNo = rt.wCompNo
			left join mUsr usr  on usr.RowID = rd.wUpdBy  
			inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
		where
			ag.wType = 'agent'
		AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate is null or (rd.wDate = @pShiftDate and rd.wShift = @pShift))
		AND rd.wYear = (case when @sYear = '' then rd.wYear else @sYear end)
		AND rd.wMonth = (case when @sMonth = '' then rd.wMonth else @sMonth end)
		AND	 (@pYearMth <> '' OR (@pFDate is null or (rd.wRollDateTime between @pFDate and @pTDate)))
		AND	((@pLineGrp = '' AND not exists 
			(select * from #TmpExcludeAgentLst t 
				where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp)
		GROUP BY c.wCName, ag.wAgentCode_Display, ag.wAgentCode, ag.wCName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, 
			--rd.wRolling, rs.wCashAmt, rs.wCapitalAmt, rs.wIOUAmt, rs.wCIOUAmt,
			usr.wCName
		ORDER BY rd.wRollDateTime desc, ag.wAgentCode 
	END

	drop table #TmpExcludeAgentLst 

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	
END

GO
