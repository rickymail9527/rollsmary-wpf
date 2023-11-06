SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRollRatioEnq]
(
	/*
		版面:報表-->轉碼報表-->轉碼細數表
		exec dbo.spqGetRollRatioEnq '2100037198', 21, null, null, '201405', 'ZU', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010180', 10, null, null, '201302', '', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010016', 10, null, null, '201301', '', 'Y'
		exec [spq].[GetRptRollRatioEnq] '1000010181', 10,'1000000001', null, null, '201410', 'Y','', 'Y','','','','','','',0,'','N'
	*/
	@pAgentCodeIn varchar(14),	
    @pCompNo	  AS	int ,    
	@pCageCodeIN  AS	varchar(14) = '',
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth varchar(6),
	@pIncludeOthLineGrp as VARCHAR(1),			-- Include Other Line Group Counter (Y/N) --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
	@pLineGrp nvarchar(10),
	@pGroupByCardCode	AS varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pChipType			AS VARCHAR(1) = '',
	@pChipCode	  AS	varchar(10) = '',
	@pCurrCode	  AS	varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = '',
	@pAmt         AS    NUMERIC(22,4),
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
	@pIncludeInactiveAccount AS			VARCHAR(1),
	@pIncludeProgramRolling AS VARCHAR(1) = 'N', --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	@pWithHiddenPlay AS VARCHAR(1)='N'		--OP#44929,保密玩
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtnLst TABLE
    (
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wCName nvarchar(50),
		wAgentCodeIn varchar(14),
		wCardCode nvarchar(5) default N'',
		wDate datetime2(7),
		wDateRatio datetime2(7),
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wMIOURoll NUMERIC(22,4) default 0,
		wSumRoll NUMERIC(22,4) default 0,
		wSetType nvarchar(5),
		wRemark NVARCHAR(100),
		wUpdUserName nvarchar(30),
		wUsrId nvarchar(15),
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
	    wCurrCode VARCHAR(3),
		wShowType VARCHAR(3)
   );
	SELECT * from @sRtnLst; return --*/

	DECLARE @sCompList TABLE(wCompNo Int, wCageCodeIn varchar(14))
	Declare @sRollUnit NUMERIC(22,4) = 10000
	
    Declare @sRollTranDtl table
    (
		RowId bigint IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wCardCode NVARCHAR(5),
		wDate datetime,
		wDateRatio datetime,
		wRollType varchar(2),
		wRollAmt NUMERIC(22,4),
		wSetType VARCHAR(5),
		wUpdBy bigint,
		wRemark NVARCHAR(100),
		wCompNo INT,
		wCageCodeIn varchar(14),
		wFxRate NUMERIC(22,4),
		wCurrCode varchar(3),
		wShowType VARCHAR(3)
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
		wMIOURoll NUMERIC(22,4) default 0,
		wSetType VARCHAR(5),
		wUpdBy bigint,
		wRemark NVARCHAR(100),
		wFxRate NUMERIC(22,4),
		wCurrCode varchar(3),
		wShowType VARCHAR(3)
	)

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);

	CREATE TABLE #sTelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

	Declare @taExcludeAgentLst table --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
	(
		wRowID int IDENTITY(1,1) NOT NULL primary key,
		rCompNo			INT,
		rAgentCodeIn varchar(14),
		unique (rCompNo, rAgentCodeIn)
	) 
	---------------------------------------------------------------------
	--2019-04-15 E城碼特別Handle BE 的B數偷食算A數
	INSERT INTO #sTelebetTranAPlayBEX(AdmissionID)
	SELECT tt.AdmissionID
	FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
	GROUP BY tt.AdmissionID;
    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    ---------------------------------------------------------------------
	declare @sDefaultMainCompNo int	, @sDefaultMainCageCodeIn varchar(14)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select top 1 @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
    Declare @sYearMth varchar(6)
	if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	end
	else begin
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo 
			And wCageCodeIn = @sDefaultMainCageCodeIn And @pToDate between wStartDate And wEndDate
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

	IF (@pIncludeOthLineGrp = 'N') BEGIN --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
		Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
			select rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
    
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArchRollTran = dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	if @pYearMth <> '' begin
		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType, wTelbSessionID,wIsHiddenPlay
			from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType, wTelbSessionID,wIsHiddenPlay
			from dbo.eRollTran WITH (nolock)
			WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			from dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
		)
		Insert into @sRollTranDtl(wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCageCodeIn, wFxRate,wCurrCode,wShowType)
			Select rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, sum(rr.wRollRatio), rd.wSetType, rd.wUpdBy,rd.wRemark, rd.wCompNo, rd.wCageCodeIn,
				wFxRate = CASE WHEN @pCurrCode <> '' THEN 1 ELSE rd.wFxRate END,rt.wCurrCode,
				IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
			From cteAllRollTranDtl rd 
				--inner Join mSettlePeriod p on p.wCompNo = rd.wCompNo And rd.wDate between p.wStartDate and p.wEndDate
				inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				inner Join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
				left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
				LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
			Where (@pCompNo = 0 Or rt.wCompNo = @pCompNo)
				and (@pCageCodeIN = '' Or rt.wCageCodeIn = @pCageCodeIN)
				and rd.wYear = @sYear 
				And rd.wMonth = @sMonth 
				And rt.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
							(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) AND
							(@pPlayType = '' or @pPlayType = rt.wPlayType) AND
							(@pChipCode = '' or @pChipCode = rt.wChipCode) AND
							(@pCurrCode = '' or @pCurrCode = rt.wCurrCode) AND
							(@pCustType = '' or @pCustType = rt.wCustType)
				AND ((@pLineGrp = '' AND NOT EXISTS(select * from @taExcludeAgentLst tmp where tmp.rCompNo = m.wCompNo and tmp.rAgentCodeIn = m.wAgentCodeIn)) OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --2017-05-05 報表menu 加上包括wLineGrp的處理
				AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44929,保密玩
			Group by rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn, rd.wFxRate,rt.wCurrCode,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,''))
	end
	else begin
		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType, wTelbSessionID,wIsHiddenPlay
			from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType, wTelbSessionID,wIsHiddenPlay
			from dbo.eRollTran WITH (nolock)
			WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			from dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
		)
		Insert into @sRollTranDtl(wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCageCodeIn, wFxRate,wCurrCode,wShowType)
			Select rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, sum(rr.wRollRatio), rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn,
				wFxRate = CASE WHEN @pCurrCode <> '' THEN 1 ELSE rd.wFxRate END,rt.wCurrCode,
				IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
			From cteAllRollTranDtl rd 
				inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				inner Join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
				left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
				LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
			Where (@pCompNo = 0 Or rt.wCompNo = @pCompNo)
				and (@pCageCodeIN = '' or rt.wCageCodeIn = @pCageCodeIN)
				and (@pFromDate is null or rd.wDate >= @pFromDate) 
				And	(@pToDate is null or rd.wDate <= @pToDate) 
				And rt.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				And (@pShowTour ='' or 
						(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
						(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
							(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) AND
							(@pPlayType = '' or @pPlayType = rt.wPlayType) AND
							(@pChipCode = '' or @pChipCode = rt.wChipCode) AND
							(@pCurrCode = '' or @pCurrCode = rt.wCurrCode) AND
							(@pCustType = '' or @pCustType = rt.wCustType)
				AND ((@pLineGrp = '' AND NOT EXISTS(select * from @taExcludeAgentLst tmp where tmp.rCompNo = m.wCompNo and tmp.rAgentCodeIn = m.wAgentCodeIn)) OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --2017-05-05 R#31220 報表menu 加上包括wLineGrp的處理
				AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44929,保密玩
			Group by rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn, rd.wFxRate,rt.wCurrCode,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,''))
	end

	--SELECT * FROM @sRollTranDtl; return;

	Insert into @sRollSummary(wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wFxRate,wCurrCode,wShowType)
	SELECT wAgentCodein, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, [S],[C],[I],[CI],[MI], wFxRate,wCurrCode,wShowType 
	FROM (SELECT wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wRollType, wRollAmt, wFxRate,wCurrCode,wShowType FROM @sRollTranDtl) AS p
			PIVOT(SUM(wRollAmt) FOR wRollType IN ([S],[C],[I],[CI],[MI])) AS pt

	--SELECT * FROM @sRollSummary; return

	IF @pGroupByCardCode = N'Y'
	BEGIN
		select m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wCardCode, s.wDate, s.wDateRatio, 
				(s.wCashRollS/@sRollUnit * s.wFxRate) as wCashRollS, (s.wCashRollC/@sRollUnit * s.wFxRate) as wCashRollC, 
				(s.wIOURoll/@sRollUnit * s.wFxRate) as wIOURoll, (s.wCIOURoll/@sRollUnit * s.wFxRate) as  wCIOURoll,
				(s.wMIOURoll/@sRollUnit * s.wFxRate) AS wMIOURoll,
				((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll+s.wMIOURoll)/@sRollUnit * s.wFxRate) as wSumRoll,
				s.wSetType, s.wRemark, u.wCName as wUpdUserName, u.wUsrId, m.wLineGrp, m.wViewGrp,s.wCurrCode,s.wShowType
		from @sRollSummary as s
			inner join mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
			LEFT join mUsr u on s.wUpdBy = u.RowID
		where ((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll+s.wMIOURoll)/@sRollUnit * s.wFxRate)>=@pAmt
	END
	ELSE
	BEGIN
		select m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, N'' as wCardCode, s.wDate, s.wDateRatio, 
				(SUM(ISNULL(s.wCashRollS,0))/@sRollUnit * s.wFxRate) as wCashRollS, (SUM(ISNULL(s.wCashRollC,0))/@sRollUnit * s.wFxRate) as wCashRollC, 
				(SUM(ISNULL(s.wIOURoll,0))/@sRollUnit * s.wFxRate) as wIOURoll, (SUM(ISNULL(s.wCIOURoll,0))/@sRollUnit * s.wFxRate) as  wCIOURoll,
				(SUM(ISNULL(s.wMIOURoll,0))/@sRollUnit * s.wFxRate) AS wMIOURoll,
				((SUM(ISNULL(s.wCashRollS,0)) + SUM(ISNULL(s.wCashRollC,0)) + SUM(ISNULL(s.wIOURoll,0)) + SUM(ISNULL(s.wCIOURoll,0))+ SUM(ISNULL(s.wMIOURoll,0)))/@sRollUnit * s.wFxRate) as wSumRoll,
				s.wSetType, s.wRemark, u.wCName as wUpdUserName, u.wUsrId, m.wLineGrp, m.wViewGrp,s.wCurrCode,s.wShowType
		from @sRollSummary as s
			inner join mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
			LEFT join mUsr u on s.wUpdBy = u.RowID
		where @pAmt IS NULL OR (((ISNULL(s.wCashRollS,0) + ISNULL(s.wCashRollC,0) + ISNULL(s.wIOURoll,0) + ISNULL(s.wCIOURoll,0) + ISNULL(s.wMIOURoll,0))/@sRollUnit * s.wFxRate) >= @pAmt)
		AND (m.wStatus='A' OR @pIncludeInactiveAccount='Y')
		GROUP BY m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wDate, s.wDateRatio, 
				s.wSetType, s.wRemark, u.wCName, u.wUsrId, m.wLineGrp, m.wViewGrp, s.wFxRate,s.wCurrCode,s.wShowType

	END
	/*
	select m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wCardCode, s.wDate, s.wDateRatio, 
				(s.wCashRollS/@sRollUnit * s.wFxRate) as wCashRollS, (s.wCashRollC/@sRollUnit * s.wFxRate) as wCashRollC, 
				(s.wIOURoll/@sRollUnit * s.wFxRate) as wIOURoll, (s.wCIOURoll/@sRollUnit * s.wFxRate) as  wCIOURoll,
				(s.wMIOURoll/@sRollUnit * s.wFxRate) as wMIOURoll, 
				((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll+s.wMIOURoll)/@sRollUnit * s.wFxRate) as wSumRoll,
				s.wSetType, s.wRemark, u.wCName as wUpdUserName, m.wLineGrp, m.wViewGrp
		from @sRollSummary as s
			inner join mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
			LEFT join mUsr u on s.wUpdBy = u.RowID
	*/
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX
END
GO
