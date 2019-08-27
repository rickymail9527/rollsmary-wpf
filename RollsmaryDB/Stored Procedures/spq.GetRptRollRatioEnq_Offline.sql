SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptRollRatioEnq_Offline]
(
	/*
		版面:報表-->轉碼報表-->轉碼細數表
		exec dbo.spqGetRollRatioEnq '2100037198', 21, null, null, '201405', 'ZU', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010180', 10, null, null, '201302', '', 'Y'
		exec dbo.spqGetRollRatioEnq '1000010016', 10, null, null, '201301', '', 'Y'
		exec [spq].[GetRptRollRatioEnq] '1000010181', 10,'1000000001', null, null, '201410', 'Y','', 'Y','','','','','','',0
	*/
	@pAgentCodeIn VARCHAR(14),	
    @pCompNo	  AS	INT ,    
	@pCageCodeIN  AS	VARCHAR(14) = '',
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth VARCHAR(6),
	@pIncludeOthLineGrp AS VARCHAR(1),			-- Include Other Line Group Counter (Y/N) --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
	@pLineGrp NVARCHAR(10),
	@pGroupByCardCode	AS VARCHAR(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS VARCHAR(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pChipType			AS VARCHAR(1) = '',
	@pChipCode	  AS	VARCHAR(10) = '',
	@pCurrCode	  AS	VARCHAR(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = '',
	@pAmt         AS    NUMERIC(22,4),
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtnLst TABLE
    (
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wCName nvarchar(30),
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
	  wCurrCode VARCHAR(3)
    );
	SELECT * from @sRtnLst; return
	*/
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
		wMIOURoll NUMERIC(22,4) default 0,
		wSetType VARCHAR(5),
		wUpdBy bigint,
		wRemark NVARCHAR(100),
		wFxRate NUMERIC(22,4),
		wCurrCode varchar(3)
	)

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);

	Declare @taExcludeAgentLst table --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
	(
		wRowID int IDENTITY(1,1) NOT NULL primary key,
		rCompNo			INT,
		rAgentCodeIn varchar(14),
		unique (rCompNo, rAgentCodeIn)
	) 
    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    ---------------------------------------------------------------------
	declare @sDefaultMainCompNo int	, @sDefaultMainCageCodeIn varchar(14)
	SET @sDefaultMainCompNo=RollsMary.dbo.fnGetMainCompNo(null, '')
	Select top 1 @sDefaultMainCageCodeIn = wCageCodeIn from RollsMary.dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
    Declare @sYearMth varchar(6)
	if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	END
	ELSE BEGIN
		IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND @pToDate BETWEEN wStartDate AND wEndDate) > 0)
			BEGIN
				SELECT @sYearMth=wYear+wMonth FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wCompNo=@sDefaultMainCompNo 
					AND wCageCodeIn = @sDefaultMainCageCodeIn AND @pToDate BETWEEN wStartDate AND wEndDate		    
			END
		ELSE
			BEGIN
				SELECT @sYearMth=wYear+wMonth FROM RollsMary.dbo.mSettlePeriod WHERE wCompNo=@sDefaultMainCompNo 
					AND wCageCodeIn = @sDefaultMainCageCodeIn AND @pToDate BETWEEN wStartDate AND wEndDate		    
			END
	END
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF RollsMary.dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList
			SELECT wAgentCodeIn FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')
	END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

	IF (@pIncludeOthLineGrp = 'N') BEGIN --2017-05-05 R#31220 報表menu 加上包括外柜數的處理
		Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
			select rAgentCodeIn, rCompNo FROM RollsMary.dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
    
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArchRollTran = RollsMary.dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	if @pYearMth <> '' begin
		;WITH cteAllWriteRollTran AS
		(
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType 
			FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType  
			FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
		), cteAllReadRollTran AS
		(
			SELECT vrt.RowID, vrt.wTranNo, vrt.wAgentCodeIn, vrt.wCompNo, vrt.wCageCodeIn, vrt.wCardCode, vrt.wCurrCode, vrt.wChipCode, vrt.wCustType, vrt.wPlayType, vrt.wShowType 
			FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
			WHERE wrt.wTranNo IS NULL
			AND @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCompNo, ert.wCageCodeIn, ert.wCardCode, ert.wCurrCode, ert.wChipCode, ert.wCustType, ert.wPlayType, ert.wShowType  
			FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
			WHERE wrt.wTranNo IS NULL
		), cteAllRollTran AS
		(
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType 
			FROM cteAllWriteRollTran
			UNION ALL
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType  
			FROM cteAllReadRollTran
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			FROM RollsMary_Offline.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			FROM RollsMary_Offline.dbo.eRollTranDtl WITH (NOLOCK)
		),
		cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
		)
		INSERT INTO @sRollTranDtl(wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCageCodeIn, wFxRate,wCurrCode)
			SELECT rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, SUM(rr.wRollRatio), rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn,
				wFxRate = CASE WHEN @pCurrCode <> '' THEN 1 ELSE rd.wFxRate END,rt.wCurrCode
			FROM cteAllRollTranDtl rd 
				--inner Join mSettlePeriod p on p.wCompNo = rd.wCompNo And rd.wDate between p.wStartDate and p.wEndDate
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
				LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = rt.wAgentCodeIn
			WHERE (@pCompNo = 0 OR rt.wCompNo = @pCompNo)
				AND (@pCageCodeIN = '' OR rt.wCageCodeIn = @pCageCodeIN)
				AND rd.wYear = @sYear 
				AND rd.wMonth = @sMonth 
				AND rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				AND (@pShowTour ='' OR 
					(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
					(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') IN ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') IN ('B','BG','BE'))) AND
							(@pPlayType = '' OR @pPlayType = rt.wPlayType) AND
							(@pChipCode = '' OR @pChipCode = rt.wChipCode) AND
							(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode) AND
							(@pCustType = '' OR @pCustType = rt.wCustType)
				AND ((@pLineGrp = '' AND NOT EXISTS(SELECT * FROM @taExcludeAgentLst tmp WHERE tmp.rCompNo = m.wCompNo AND tmp.rAgentCodeIn = m.wAgentCodeIn)) OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --2017-05-05 報表menu 加上包括wLineGrp的處理
			GROUP BY rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn, rd.wFxRate,rt.wCurrCode
	END
	ELSE BEGIN
		;WITH cteAllWriteRollTran AS
		(
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType 
			FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType  
			FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
		), cteAllReadRollTran AS
		(
			SELECT vrt.RowID, vrt.wTranNo, vrt.wAgentCodeIn, vrt.wCompNo, vrt.wCageCodeIn, vrt.wCardCode, vrt.wCurrCode, vrt.wChipCode, vrt.wCustType, vrt.wPlayType, vrt.wShowType  
			FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
			WHERE wrt.wTranNo IS NULL
			AND @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCompNo, ert.wCageCodeIn, ert.wCardCode, ert.wCurrCode, ert.wChipCode, ert.wCustType, ert.wPlayType, ert.wShowType  
			FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
			WHERE wrt.wTranNo IS NULL
		), cteAllRollTran AS
		(
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType 
			FROM cteAllWriteRollTran
			UNION ALL
			SELECT RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wCustType, wPlayType, wShowType  
			FROM cteAllReadRollTran
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
			UNION ALL
            SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark 
			FROM RollsMary_Offline.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wYear, wMonth, wDate, wFxRate, wSetType, wUpdBy, wRemark  
			FROM RollsMary_Offline.dbo.eRollTranDtl WITH (NOLOCK)
		),
		cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
			 UNION ALL
			 SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'             
		)
		INSERT INTO @sRollTranDtl(wAgentCodeIn, wCardCode, wDate, wDateRatio, wRollType, wRollAmt, wSetType, wUpdBy, wRemark, wCompNo, wCageCodeIn, wFxRate,wCurrCode)
			SELECT rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, SUM(rr.wRollRatio), rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn,
				wFxRate = CASE WHEN @pCurrCode <> '' THEN 1 ELSE rd.wFxRate END,rt.wCurrCode
			FROM cteAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
				LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = rt.wAgentCodeIn
			WHERE (@pCompNo = 0 OR rt.wCompNo = @pCompNo)
				AND (@pCageCodeIN = '' OR rt.wCageCodeIn = @pCageCodeIN)
				AND (@pFromDate IS NULL OR rd.wDate >= @pFromDate) 
				AND	(@pToDate IS NULL OR rd.wDate <= @pToDate) 
				AND rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList)
				--and ((rt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')) AND @sSHRInterfaceOn='Y')
				--or (rt.wAgentCodeIn =@pAgentCodeIn AND @sSHRInterfaceOn='N'))
				AND (@pShowTour ='' OR 
						(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
						(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
				AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') IN ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') IN ('B','BG','BE'))) AND
							(@pPlayType = '' OR @pPlayType = rt.wPlayType) AND
							(@pChipCode = '' OR @pChipCode = rt.wChipCode) AND
							(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode) AND
							(@pCustType = '' OR @pCustType = rt.wCustType)
				AND ((@pLineGrp = '' AND NOT EXISTS(SELECT * FROM @taExcludeAgentLst tmp WHERE tmp.rCompNo = m.wCompNo AND tmp.rAgentCodeIn = m.wAgentCodeIn)) OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --2017-05-05 R#31220 報表menu 加上包括wLineGrp的處理
			GROUP BY rt.wAgentCodeIn, rt.wCardCode, rd.wDate, rd.wRollDateTime, rr.wRollTypeCode, rd.wSetType, rd.wUpdBy, rd.wRemark, rd.wCompNo, rd.wCageCodeIn, rd.wFxRate,rt.wCurrCode
	END

	--SELECT * FROM @sRollTranDtl; return;

	INSERT INTO @sRollSummary(wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wFxRate,wCurrCode)
	SELECT wAgentCodein, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, [S],[C],[I],[CI],[MI], wFxRate,wCurrCode 
	FROM (SELECT wAgentCodeIn, wCardCode, wDate, wDateRatio, wSetType, wUpdBy, wRemark, wRollType, wRollAmt, wFxRate,wCurrCode FROM @sRollTranDtl) AS p
			PIVOT(SUM(wRollAmt) FOR wRollType IN ([S],[C],[I],[CI],[MI])) AS pt

	--SELECT * FROM @sRollSummary; return

	IF @pGroupByCardCode = N'Y'
	BEGIN
		SELECT m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wCardCode, s.wDate, s.wDateRatio, 
				(s.wCashRollS/@sRollUnit * s.wFxRate) AS wCashRollS, (s.wCashRollC/@sRollUnit * s.wFxRate) AS wCashRollC, 
				(s.wIOURoll/@sRollUnit * s.wFxRate) AS wIOURoll, (s.wCIOURoll/@sRollUnit * s.wFxRate) AS  wCIOURoll,
				(s.wMIOURoll/@sRollUnit * s.wFxRate) AS wMIOURoll,
				((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll+s.wMIOURoll)/@sRollUnit * s.wFxRate) AS wSumRoll,
				s.wSetType, s.wRemark, u.wCName AS wUpdUserName, u.wUsrId, m.wLineGrp, m.wViewGrp,s.wCurrCode
		FROM @sRollSummary AS s
			INNER JOIN RollsMary.dbo.mAgent m ON s.wAgentCodeIn = m.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mUsr u ON s.wUpdBy = u.RowID
		WHERE ((s.wCashRollS + s.wCashRollC + s.wIOURoll + s.wCIOURoll+s.wMIOURoll)/@sRollUnit * s.wFxRate)>=@pAmt
	END
	ELSE
	BEGIN
		SELECT m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, N'' AS wCardCode, s.wDate, s.wDateRatio, 
				(SUM(ISNULL(s.wCashRollS,0))/@sRollUnit * s.wFxRate) AS wCashRollS, (SUM(ISNULL(s.wCashRollC,0))/@sRollUnit * s.wFxRate) AS wCashRollC, 
				(SUM(ISNULL(s.wIOURoll,0))/@sRollUnit * s.wFxRate) AS wIOURoll, (SUM(ISNULL(s.wCIOURoll,0))/@sRollUnit * s.wFxRate) AS  wCIOURoll,
				(SUM(ISNULL(s.wMIOURoll,0))/@sRollUnit * s.wFxRate) AS wMIOURoll,
				((SUM(ISNULL(s.wCashRollS,0)) + SUM(ISNULL(s.wCashRollC,0)) + SUM(ISNULL(s.wIOURoll,0)) + SUM(ISNULL(s.wCIOURoll,0))+ SUM(ISNULL(s.wMIOURoll,0)))/@sRollUnit * s.wFxRate) AS wSumRoll,
				s.wSetType, s.wRemark, u.wCName AS wUpdUserName, u.wUsrId, m.wLineGrp, m.wViewGrp,s.wCurrCode
		FROM @sRollSummary AS s
			INNER JOIN RollsMary.dbo.mAgent m ON s.wAgentCodeIn = m.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mUsr u ON s.wUpdBy = u.RowID
		WHERE @pAmt IS NULL OR (((ISNULL(s.wCashRollS,0) + ISNULL(s.wCashRollC,0) + ISNULL(s.wIOURoll,0) + ISNULL(s.wCIOURoll,0) + ISNULL(s.wMIOURoll,0))/@sRollUnit * s.wFxRate) >= @pAmt)
		GROUP BY m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wAgentCodeIn, s.wDate, s.wDateRatio, 
				s.wSetType, s.wRemark, u.wCName, u.wUsrId, m.wLineGrp, m.wViewGrp, s.wFxRate,s.wCurrCode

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
END

GO
