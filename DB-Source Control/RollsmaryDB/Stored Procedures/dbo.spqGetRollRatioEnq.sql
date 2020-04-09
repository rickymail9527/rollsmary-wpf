SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollRatioEnq]
(
	/*
		轉碼細報表
		exec dbo.spqGetRollRatioEnq '2100037198', 21, null, null, '201405', 'ZU', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010180', 30, null, null, '201206', '', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010016', 10, null, null, '201301', '', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010181', 31, null, null, '201410', '', 'Y'
	*/
	@pAgentCodeIn AS 	varchar(14),	
    @pCompNo	  AS	int ,    
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth	  AS	varchar(6),
	@pLineGrp	  AS	nvarchar(10),
	@pGroupByCardCode	AS varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pChipType			AS VARCHAR(1) = '',
	@pChipCode	  AS	varchar(10) = '',
	@pCurrCode	  AS	varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = ''
)
AS
--DECLARE 	@pAgentCodeIn AS 	varchar(14),	
--    @pCompNo	  AS	int  = 10,    
--    @pFromDate	  AS	DATETIME = '2019-05-01',
--	@pToDate	  AS	DATETIME = '2019-05-05',
--	@pYearMth	  AS	varchar(6) = '201905',
--	@pLineGrp	  AS	nvarchar(10) = '',
--	@pGroupByCardCode	AS varchar(1) = 'N',			-- Whether group by card code (Y) or not (N)
--	@pShowTour			AS varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
--	@pChipType			AS VARCHAR(1) = '',
--	@pChipCode	  AS	varchar(10) = '',
--	@pCurrCode	  AS	varchar(3) = '',
--	@pPlayType	  AS	VARCHAR(10) = '',
--	@pCustType	  AS	VARCHAR(1) = ''
BEGIN
	SET NOCOUNT ON

	--DECLARE @sRtnLst TABLE
 --   (
	--	wAgentCode nvarchar(20),
	--	wAgentCode_Display nvarchar(30),
	--	wCName nvarchar(30),
	--	wAgentCodeIn varchar(14),
	--	wCardCode nvarchar(5) default N'',
	--	wDate datetime2(7),
	--	wCurrCode varchar(3),
	--	wDateRatio datetime2(7),
	--	wCashRollS NUMERIC(22,4) default 0,
	--	wCashRollC NUMERIC(22,4) default 0,
	--	wIOURoll NUMERIC(22,4) default 0,
	--	wCIOURoll NUMERIC(22,4) default 0,
	--	wSumRoll NUMERIC(22,4) default 0,
	--	wSetType nvarchar(5),
	--	wRemark NVARCHAR(100),
	--	wUpdUserName nvarchar(30),
	--	wLineGrp nvarchar(10),
	--	wViewGrp nvarchar(10)
 --   );
	--SELECT * from @sRtnLst; return

	DECLARE @sCompList TABLE(wCompNo Int)
	Declare @sRollUnit NUMERIC(22,4) = 10000
	
    Declare @sRollTranDtl table
    (
		RowId bigint IDENTITY(1,1) NOT NULL,
		RollTranDtlRowID BIGINT,
		wAgentCodeIn varchar(14),
		wCardCode NVARCHAR(5),
		wDate datetime,
		wDateRatio datetime,
		wRollType varchar(5),
		wRollAmt NUMERIC(22,4),
		wSetType VARCHAR(5),
		wUpdBy bigint,
		wRemark NVARCHAR(100),
		wCompNo INT,
		wCurrCode varchar(3)
	)

	Declare @sRollSummary table
    (
		RowId bigint IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wCardCode NVARCHAR(5),
		wDate datetime,
		wDateRatio datetime,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wSetType VARCHAR(5),
		wUpdBy bigint,
		wRemark NVARCHAR(100),
		wCurrCode varchar(3)
	)

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);
    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    ---------------------------------------------------------------------
	declare @sDefaultMainCompNo int	
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
    Declare @sYearMth varchar(6)
	if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	end
	else begin
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo And @pToDate between wStartDate And wEndDate
	end
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')
	END
	ELSE BEGIN
		Insert into #sTmpLevelList Select @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

    
	if @pYearMth <> '' begin    
		Insert into @sRollTranDtl(RollTranDtlRowID, wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCurrCode)
			Select rd.RowID, rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, CASE WHEN rr.wRollTypeCode = 'MI' THEN 'S' ELSE rr.wRollTypeCode END, 
			SUM(rr.wRollRatio * ISNULL(rd.wFxRateChip,1)), rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo,
				--wFxRate = CASE WHEN @pCompNo <> 0 THEN 1 ELSE rd.wFxRate END,
				rt.wCurrCode
			From eRollTranDtl rd 
				--inner Join mSettlePeriod p on p.wCompNo = rd.wCompNo And rd.wDate between p.wStartDate and p.wEndDate
				inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
			Where (@pCompNo = 0 Or rt.wCompNo = @pCompNo)
				and rd.wYear = @sYear 
				And rd.wMonth = @sMonth 
				And rt.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BE')))
				AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' or @pCustType = rt.wCustType)
			Group by rd.RowID, rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rt.wCurrCode
	end
	else begin
		Insert into @sRollTranDtl(RollTranDtlRowID, wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCurrCode)
			Select rd.RowID, rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, CASE WHEN rr.wRollTypeCode = 'MI' THEN 'S' ELSE rr.wRollTypeCode END,
			sum(rr.wRollRatio * ISNULL(rd.wFxRateChip,1)), rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo,
				--wFxRate = CASE WHEN @pCompNo = 0 THEN 1 ELSE rd.wFxRate END,
				rd.wCurrCode
			From eRollTranDtl rd 
				inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
			Where (@pCompNo = 0 Or rt.wCompNo = @pCompNo)
				and (@pFromDate is null or rd.wDate >= @pFromDate) 
				And	(@pToDate is null or rd.wDate <= @pToDate) 
				And rt.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BE')))
				AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' or @pCustType = rt.wCustType)
			Group by rd.RowID, rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCurrCode
	end

	--SELECT * FROM @sRollTranDtl; return;
	UPDATE srtd SET srtd.wRemark = srtd.wRemark + '#' + STUFF((SELECT ',' +  wIOURefNo
                FROM dbo.eRollTranDtlIOU AS ertdi WHERE ertdi.wReferRID = srtd.RollTranDtlRowID
                FOR XML PATH('')), 1, 1, '')
	FROM @sRollTranDtl AS srtd

	Insert into @sRollSummary(wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wCurrCode)
	SELECT wAgentCodein, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, [S],[C],[I],[CI], wCurrCode 
	FROM (SELECT wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wRollType, wRollAmt, wCurrCode FROM @sRollTranDtl) AS p
			PIVOT(SUM(wRollAmt) FOR wRollType IN ([S],[C],[I],[CI])) AS pt

	--SELECT * FROM @sRollSummary; return

	IF @pGroupByCardCode = N'Y'
	BEGIN
		select m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wCardCode, s.wDate, s.wDateRatio, 
				(s.wCashRollS/@sRollUnit) as wCashRollS, (s.wCashRollC/@sRollUnit) as wCashRollC, 
				(s.wIOURoll/@sRollUnit) as wIOURoll, (s.wCIOURoll/@sRollUnit) as  wCIOURoll,
				((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll)/@sRollUnit) as wSumRoll,
				s.wSetType, s.wRemark, u.wCName as wUpdUserName, m.wLineGrp, m.wViewGrp,s.wCurrCode
		from @sRollSummary as s
			inner join mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
			LEFT join mUsr u on s.wUpdBy = u.RowID
	END
	ELSE
	BEGIN
		select m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, N'' as wCardCode, s.wDate, s.wDateRatio, 
				(SUM(s.wCashRollS)/@sRollUnit ) as wCashRollS, (SUM(s.wCashRollC)/@sRollUnit) as wCashRollC, 
				(SUM(s.wIOURoll)/@sRollUnit ) as wIOURoll, (SUM(s.wCIOURoll)/@sRollUnit) as  wCIOURoll,
				((SUM(s.wCashRollS) + SUM(s.wCashRollC) + SUM(s.wIOURoll) + SUM(s.wCIOURoll))/@sRollUnit) as wSumRoll,
				s.wSetType, s.wRemark, u.wCName as wUpdUserName, m.wLineGrp, m.wViewGrp,s.wCurrCode
		from @sRollSummary as s
			inner join mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
			LEFT join mUsr u on s.wUpdBy = u.RowID
		GROUP BY m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wDate, s.wDateRatio, 
				s.wSetType, s.wRemark, u.wCName, m.wLineGrp, m.wViewGrp, s.wCurrCode

	END

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END






GO
