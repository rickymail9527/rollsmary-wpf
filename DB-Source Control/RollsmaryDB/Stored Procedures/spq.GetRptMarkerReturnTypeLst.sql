SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸歸還類別表
*/
CREATE PROCEDURE [spq].[GetRptMarkerReturnTypeLst]
(
	/*
	   2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
	   2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	   2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
	   2020-12-08 OP#41223, 貸款人顯示內容為歸還人而非貸款人, 需更正
		exec spq.GetRptMarkerReturnTypeLst '', 'N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95', '2015-09-14 00:00:00', '2015-11-15 00:00:00', '', '', 'N', '', '', 'Y', '2015-11-15 00:00:00',''

		 declare @sCompNoXML xml
			set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
			declare @sCageXML xml
			set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		EXEC spq.GetRptMarkerReturnTypeLst 
			@pAgentCodeIn = '', -- varchar(14)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pFDate = '2015-1-1 00:00:00', -- datetime
			@pTDate = '2016-11-15 00:00:00', -- datetime
			@pRefNo = '', -- varchar(15)
			@pReturnType = '', -- varchar(10)
			@pUseCurDateTimeFilter = 'N', -- varchar(1)
			@pLineGrp = N'', -- nvarchar(10)
			@pType = '', -- varchar(5)
			@pMarkerType = 'F', -- varchar(1)
			@pCutOffDate = '2015-10-11 00:00:00', -- datetime
			@pRollSource = '', -- varchar(10)
			@pLang = 'en-GB',
			@pIncludeNonSettle = 'Y',
			@pIncludeInactiveAccount = 'N'


--	*/
	@pAgentCodeIn				VARCHAR(14) = NULL,
	@pShowSubLevel				VARCHAR(1) = NULL,		-- Y = 下線 / N = 單一
    @pCompNoXML					XML,
    --@pCompNo					VARCHAR(200) = NULL,
	@pCageXML					XML,
	--@pCageCodeIn				VARCHAR(2000) = NULL,
	@pFDate						DATETIME = NULL,		-- 還款日期 (from)
	@pTDate						DATETIME = NULL,		-- 還款日期 (to)
	@pRefNo						VARCHAR(15) = NULL,
	@pReturnType				VARCHAR(10),			-- 歸還類 ('' = 全部, R= 存M還M, M= M還M, C= 現碼還M, W= 贏錢回舊M, S= 佣金回M )
	@pUseCurDateTimeFilter		VARCHAR(1) = 'Y',	-- use account date (Y - wDate, N - wCurDateTime)
	@pLineGrp					NVARCHAR(10),
	@pType						VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pMarkerType				VARCHAR(1) = 'N', --N Normal, F 海外, Y 營運 ,  O Normal(不包括營運和海外)
	@pCutOffDate				DATETIME = NULL,
	@pRollSource				VARCHAR(10),
	@pLang						VARCHAR(10),
	@pIncludeNonSettle          VARCHAR(1),  --Y 包括未結算
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN


	SET NOCOUNT ON
	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerReturnTypeList (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCode_Old nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wIOUDate datetime,
		wCheckOutDateTime datetime,
		wTranType varchar(5),
		wTranTypeName nvarchar(20),
		wIOUAmount NUMERIC(18,4),
		wIOUAmountHKD NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRtnAmtHKD NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRemittance_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wUsrId	nvarchar(14),
		wCurrCode varchar(3) NULL DEFAULT '',
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wRtnDays		int default(0),
		wRefTable		varchar(1),
		wRID			bigint,
		wNoOfOverDue	int default(0),
		wRealCustName NVARCHAR(30),
		wBorrowerCustomerRid BIGINT, -- 歸還人RID
		wRepayMan  nvarchar(100)-- 歸還人
	);
	Create table #sRtnNoOfOverDueList
	(		
		wRefTable		varchar(1), 		
		wRtnRID			bigint,
		wRefNo			varchar(15), 	
		wCreditDay		int,
		wRtnDate		datetime,
		wRtnDays		int,
		wIsLateRtn		int default(0),
		wNoOfOverDue	int default(0)
	);

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC
	
	-- for dbml edmx
	
  /*
  Declare  @MarkerReturnTypeList table (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCode_Old nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wRollSource varchar(8),
		wIOUDate datetime,
		wCheckOutDateTime dateTime,
		wTranType varchar(5),
		wTranTypeName nvarchar(20),
		wIOUAmount NUMERIC(18,4),
		wIOUAmountHKD NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRtnAmtHKD NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRemittance_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wUsrId nvarchar(15),
		wCurrCode varchar(3) NULL DEFAULT '',
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wRtnDays int,
		wNoOfOverDue	int default(0),
		wRealCustName NVARCHAR(30),	
		wRepayMan  nvarchar(100)
	)
	SELECT * FROM @MarkerReturnTypeList; return; 
	--*/
	
	---SHR Mode-------------------------------------------------------------------------------------------------	
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sDefaultMainCage VARCHAR(14)	
	Declare @sSHRInterfaceOn VARCHAR(1)='N'
	Declare @sCurrentDate Datetime
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)
			
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN 
		SET @sSHRInterfaceOn='Y'
	END
	---------------
	--
	
    --
    --Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null 
	-------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO
		@sCageList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCageCodeIn VARCHAR(14)
	    );

	delete from @sCompList where wCompNo = '';
	delete from @sCageList where wCageCodeIn = '';
	--Vaildate if company & cage filter is empty, Add all available company & cage into temp table 
	IF NOT EXISTS (SELECT 1 from @sCompList)
	BEGIN
		INSERT INTO
			@sCompList
		SELECT distinct
			c.wCompNo
		FROM
			dbo.mCompany c
		WHERE
			c.wStatus = 'A'
	END

	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		IF EXISTS (SELECT 1 from @sCompList)
			BEGIN
				INSERT INTO @sCageList
				SELECT distinct ca.wCageCodeIn
				from dbo.mCage ca
				INNER JOIN @sCompList sc ON sc.wCompNo = ca.wCompNo
			END
		ELSE BEGIN
			INSERT INTO
					@sCageList
			SELECT distinct
					ca.wCageCodeIn
			FROM
					dbo.mCage ca
			WHERE
				ca.wStatus = 'A'
		END
	END  

	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	


	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', '', '', '')
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)	
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage and wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
	end
	ELSE BEGIN
	
		-------------SHR--MODE-------------------
		
		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 AS wLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		WHERE
			((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
			(@pShowSubLevel IN ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn))
		---------------------------------------------
	END    

	---------------------------------------------------------------------------------------------------	
	--- Normal Marker
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)
	
	IF(@pMarkerType = 'N' OR @pMarkerType = 'O')  --2019-03-26 OP#26372,加O狀態,不包括營運和海外
	BEGIN
		WITH cteAllIOUTran AS (
		     SELECT wCompNo, wCageCodeIn, wRefNo, wRollSource, wCurDateTime, wCheckOutDateTime, wAgentCodeIn, wTranType, wAmount,
			wAmountHKD, wReturnType, wUpdBy, wCurrCode, wCreditDay, RowID, wCustomerRid, wIOUType, wRateType, wSourceFxRate, wSourceCurrCode, wPeriodCodeIn FROM dbo.eIOUTran AS eit
		     UNION ALL
		     SELECT wCompNo, wCageCodeIn, wRefNo, wRollSource, wCurDateTime, wCheckOutDateTime, wAgentCodeIn, wTranType, wAmount,
			wAmountHKD, wReturnType, wUpdBy, wCurrCode, wCreditDay, RowID, wCustomerRid, wIOUType, wRateType, wSourceFxRate, wSourceCurrCode, wPeriodCodeIn FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
		)
		Insert into #MarkerReturnTypeList (wCompNo,	wCompanyName, wCageCodeIn, wCageCName, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCodeIn, wAgentName,	wBorrower, wRefNo, wRollSource, wIOUDate, wCheckOutDateTime,
											wTranType, wTranTypeName, wIOUAmount, wIOUAmountHKD, wRtnAmt, wRtnAmtHKD, wDeposit_toM, wReturnM_toM, wCashChip_toM, wWinCash_toM, wComm_toM, wRemittance_toM,
											wRtnDate, wUpdBy, wUpdByName, wUsrId, wCurrCode, wPassDays, wCreditDay,	wOverDueDays, wRtnDays, wRefTable, wRID, wNoOfOverDue, wRealCustName, wBorrowerCustomerRid, wRepayMan)
		select rtn.wCompNo, comp.wCName as wCompanyName, rtn.wCageCodeIn, mc2.wCName AS wCageCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wAgentCode_Old, rtn.wAgentCodeIn, ag.wCName as wAgentName, '', 
			rtn.wRefNo,rtn.wRollSource, iou.wCurDateTime as wIOUDate, iou.wCheckOutDateTime, iou.wTranType, 
			(case iou.wTranType 
				when 'IO' then N'IOU'
				when 'SO' then N'股本'
				when 'CIO' then N'公司IOU'
				WHEN 'PO' THEN N'Poker Marker'
				else iou.wTranType 
				end) as wTranTypeName,
			iou.wAmount as wIOUAmount, 

			--iou.wAmountHKD as wIOUAmountHKD,
			wIOUAmountHKD = iou.wAmount * (CASE
								WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) 
								ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) 
							END),

			rtn.wAmount as wRtnAmt,
			rtn.wAmountHKD as wRtnAmtHKD,
			(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmount as wDeposit_toM,
			(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmount as wReturnM_toM,
			(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmount as wCashChip_toM,
			(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmount as wWinCash_toM,
			(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmount as wComm_toM,
			(case when rtn.wReturnType='T' then 1 else 0 end) * rtn.wAmount as wRemittance_toM,
			rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName, usr.wUsrId,
			rtn.wCurrCode,
			datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
			rtn.wCreditDay,
			--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
			(datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime)), @pCutOffDate)) + 1-rtn.wCreditDay as wOverDueDays,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays,
			'N' as wRefTable, 
			rtn.RowID as wRID, 
			0 as wNoOfOverDue,
			CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName,
			iou.wCustomerRid,
			isnull(mc.wCustCName,'') as wRepayMan
		from cteAllIOUTran rtn 
			inner join cteAllIOUTran iou on rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO','PO')
			inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
			inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
			inner join mCompany comp on comp.wCompNo=rtn.wCompNo 
			INNER JOIN dbo.mCage mc2 ON mc2.wCageCodeIn = rtn.wCageCodeIn
			left join mUsr usr on usr.RowID = rtn.wUpdBy 
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
			Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
			INNER JOIN @sCompList c ON c.wCompNo = rtn.wCompNo
			INNER JOIN @sCageList ca On ca.wCageCodeIn = rtn.wCageCodeIn
			LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON rtn.wRefNo = eicduh.wIOURefNo
			LEFT JOIN #tmpCurrRate curr
				ON curr.wCurrCode = 'HKD'
				AND curr.wToCurrCode = iou.wCurrCode
			LEFT JOIN #tmpCurrRate currSrc
				ON currSrc.wCurrCode = 'HKD'
				AND currSrc.wToCurrCode = iou.wSourceCurrCode
			LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
			OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR','PR')
		AND
			rtn.wCurDateTime between @pFDate and @pTDate
			--Convert(date, (CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END)) between Convert(date, @pFDate) and Convert(date, @pTDate  )
		--AND
		--	(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
		--AND 
		--	(@pCageCodeIn = '' OR rtn.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		AND
    		(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
		AND 
			(@pReturnType='' OR @pReturnType = rtn.wReturnType )
		AND
			((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType = '' Or iou.wIOUType = @pType)
		
		AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
	    AND
		     (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')

			 
		UPDATE rtn
		SET rtn.wBorrower = mc.wCustCName
		FROM #MarkerReturnTypeList rtn
		INNER JOIN dbo.mCustomer AS mc
		ON rtn.wBorrowerCustomerRid = mc.RowID
	END
	--- Special Marker
	IF ((@sSHRInterfaceOn = 'Y' AND @pMarkerType != 'O') OR @pMarkerType = 'Y' OR @pMarkerType = 'F') BEGIN   --2019-03-26 OP#26372,加O狀態,不包括營運和海外
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wRefNo, wRollSource, wLoanDateTime, wCheckOutDateTime, wTranType, wAmount, wAmountHKD,
			wReturnType, wCurDateTime, wUpdBy, wCurrCode, wCreditDay, wType, wAgentCodeIn, wCustomerRid, wRateType, wSourceFxRate, wSourceCurrCode, wPeriodCodeIn
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wRefNo, wRollSource, wLoanDateTime, wCheckOutDateTime, wTranType, wAmount, wAmountHKD,
			wReturnType, wCurDateTime, wUpdBy, wCurrCode, wCreditDay, wType, wAgentCodeIn, wCustomerRid, wRateType, wSourceFxRate, wSourceCurrCode, wPeriodCodeIn
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		Insert into #MarkerReturnTypeList (wCompNo,	wCompanyName, wCageCodeIn, wCageCName, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCodeIn, wAgentName,	wBorrower, wRefNo, wRollSource, wIOUDate, wCheckOutDateTime,
											wTranType, wTranTypeName, wIOUAmount, wIOUAmountHKD, wRtnAmt, wRtnAmtHKD, wDeposit_toM, wReturnM_toM, wCashChip_toM, wWinCash_toM, wComm_toM, wRemittance_toM,
											wRtnDate, wUpdBy, wUpdByName, wUsrId, wCurrCode, wPassDays, wCreditDay,	wOverDueDays, wRtnDays, wRefTable, wRID, wNoOfOverDue, wRealCustName, wBorrowerCustomerRid, wRepayMan)
		select rtn.wCompNo, comp.wCName as wCompanyName, rtn.wCageCodeIn, mc2.wCName AS wCageCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wAgentCode_Old, rtn.wAgentCodeIn, ag.wCName as wAgentName, '',
				rtn.wRefNo,rtn.wRollSource, iou.wLoanDateTime as wIOUDate, iou.wCheckOutDateTime, iou.wTranType, 
				(case iou.wTranType 
					when 'IO' then N'IOU'
					when 'SO' then N'股本'
					when 'CIO' then N'公司IOU'
					when 'TSO' then N'暫存'
					when 'CWO' then N'客人未取'
					else iou.wTranType 
					end) as wTranTypeName,
				iou.wAmount as wIOUAmount, 
				--iou.wAmountHKD as wIOUAmountHKD,
				wIOUAmountHKD = iou.wAmount * (CASE
								WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) 
								ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) 
							END),
				rtn.wAmount as wRtnAmt,
				rtn.wAmountHKD as wRtnAmtHKD,
				(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmountHKD as wDeposit_toM,
				(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmountHKD as wReturnM_toM,
				(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmountHKD as wCashChip_toM,
				(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmountHKD as wWinCash_toM,
				(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmountHKD as wComm_toM,
				(case when rtn.wReturnType='T' then 1 else 0 end) * rtn.wAmount as wRemittance_toM,
				rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName, usr.wUsrId,
				rtn.wCurrCode,
				datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				rtn.wCreditDay,
				--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
				(datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime)), @pCutOffDate)) + 1-rtn.wCreditDay as wOverDueDays,
				datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays,
				'S' as wRefTable, 
				rtn.RowID as wRID, 
				0 as wNoOfOverDue,
				CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName,
				iou.wCustomerRid,
				ISNULL(mc.wCustCName,'') as wRepayMan
			from cteAllSpecialIOUTran rtn 
				inner join cteAllSpecialIOUTran iou on rtn.wType = iou.wType And rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO','TSO','CWO')
				inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
				inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
				inner join mCompany comp on comp.wCompNo=rtn.wCompNo
				INNER JOIN dbo.mCage mc2 ON mc2.wCageCodeIn = rtn.wCageCodeIn 
				left join mUsr usr on usr.RowID = rtn.wUpdBy 
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
				LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
				Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
				INNER JOIN @sCompList c ON c.wCompNo = rtn.wCompNo
				INNER JOIN @sCageList ca On ca.wCageCodeIn = rtn.wCageCodeIn
				LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON rtn.wRefNo = eicduh.wIOURefNo
				LEFT JOIN #tmpCurrRate curr
					ON curr.wCurrCode = 'HKD'
					AND curr.wToCurrCode = iou.wCurrCode
				LEFT JOIN #tmpCurrRate currSrc
					ON currSrc.wCurrCode = 'HKD'
					AND currSrc.wToCurrCode = iou.wSourceCurrCode
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			where 
				((rtn.wType In ('F','Y') AND @pMarkerType = 'N') OR @pMarkerType = rtn.wType)
			And
				rtn.wTranType in ('SR', 'IR', 'CIR','TSR','CWR')
			AND
				rtn.wCurDateTime between @pFDate and @pTDate
				--Convert(date, (CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END)) between Convert(date, @pFDate) and Convert(date, @pTDate  )
			--AND
			--	(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
			--AND 
			--	(@pCageCodeIn = '' OR rtn.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			AND
    			(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
			AND 
				(@pReturnType='' OR @pReturnType = rtn.wReturnType )
			AND
				((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp
					OR ag.wViewGrp = @pLineGrp --20170503  R#30577 加上wLineGrp處理 
				)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
					
		
		AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)	
		   AND (rtn.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y' OR @pMarkerType != 'F')
		   AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')

		   UPDATE rtn
		   SET rtn.wBorrower = mc.wCustCName
		   FROM #MarkerReturnTypeList rtn
		   INNER JOIN dbo.mCustomer AS mc
		   ON rtn.wBorrowerCustomerRid = mc.RowID
	END

	--- 借貸單過期次數: 借貸單還款日數>限期, 計 +1 次過 期
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCreditDay, wCurDateTime, wTranType FROM dbo.eIOUTran AS eit with (nolock)	
		  UNION ALL
		  SELECT RowID, wRefNo, wCreditDay, wCurDateTime, wTranType FROM arch.vwIOUTran AS vit with (nolock)	
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCreditDay, wCurDateTime, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wCreditDay, wCurDateTime, wTranType FROM arch.vwSpecialIOUTran AS vsit
	)
	insert into #sRtnNoOfOverDueList (wRefTable, wRtnRID, wRefNo, wCreditDay, wRtnDate,	wRtnDays)
		select
			lst.wRefTable, 		
			rtn.RowID as wRtnRID,
			rtn.wRefNo, 	
			rtn.wCreditDay,
			rtn.wCurDateTime,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays
		from 
			cteAllIOUTran rtn	
		inner join 
			cteAllIOUTran iou on iou.wRefNo =rtn.wRefNo  and iou.wTranType in ('SO','IO','CIO','PO')
		inner join 
			#MarkerReturnTypeList lst on lst.wRefNo=rtn.wRefNo and lst.wRefTable='N'
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR','PR')
		union all
		select
			lst.wRefTable, 		
			rtn.RowID as wRtnRID,
			rtn.wRefNo, 	
			rtn.wCreditDay,
			rtn.wCurDateTime,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays
		from 
			cteAllSpecialIOUTran rtn with (nolock)		
		inner join 
			cteAllSpecialIOUTran iou with (nolock) on iou.wRefNo =rtn.wRefNo  and iou.wTranType in ('SO','IO','CIO','TSO','CWO')
		inner join 
			#MarkerReturnTypeList lst on lst.wRefNo=rtn.wRefNo and lst.wRefTable='S'
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR','TSR','CWR')

	
	update t set 
		t.wIsLateRtn=1
	from 
		#sRtnNoOfOverDueList t
	where 
		wRtnDays>wCreditDay

	;with cteTran as (		
		SELECT 
			t.wRefTable,
			t.wRtnRID,
			ROW_NUMBER() OVER (PARTITION BY wRefTable, wRefNo ORDER BY wRefTable, wRefNo, wRtnDate) as wNoOfOverDue
		from 
			#sRtnNoOfOverDueList t
		where 
			t.wIsLateRtn =1

	)
	update t set 
		t.wNoOfOverDue=c.wNoOfOverDue
	from 
		#MarkerReturnTypeList t
	inner join 
		cteTran c on c.wRefTable=t.wRefTable and c.wRtnRID=t.wRID
	----------------------------------------------------------------------------------------------

	--- return Result
	SELECT 
		m.wCompNo, 
		m.wCompanyName,
		comp.wTitle AS wCompCName_TT, 
		m.wCageCodeIn, 
		m.wCageCName, 
		cage.wTitle AS wCageCName_TT,
		m.wAgentCode, 
		m.wAgentCode_Display, 
		m.wAgentCode_Old, 
		m.wAgentCodeIn, 
		m.wAgentName,	
		m.wBorrower, 
		m.wRefNo, 
		m.wRollSource, 
		m.wIOUDate,
		m.wCheckOutDateTime,
		m.wTranType, 
		m.wTranTypeName, 
		m.wIOUAmount, 
		m.wIOUAmountHKD, 
		m.wRtnAmt, 
		m.wRtnAmtHKD, 
		m.wDeposit_toM, 
		m.wReturnM_toM, 
		m.wCashChip_toM, 
		m.wWinCash_toM, 
		m.wRemittance_toM,
		m.wComm_toM,
		m.wRtnDate, 
		m.wUpdBy, 
		m.wUpdByName, 
		m.wUsrId, 
		m.wCurrCode, 
		m.wPassDays, 
		m.wCreditDay,	
		m.wOverDueDays, 
		m.wRtnDays, 
		m.wNoOfOverDue,
		m.wRealCustName,
		m.WRepayMan
	FROM 
		#MarkerReturnTypeList m
	LEFT JOIN dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' 
		AND comp.wCode = m.wCompNo 
		AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' 
		AND cage.wCode = m.wCageCodeIn 
		AND cage.wLang = @pLang

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerReturnTypeList') IS NOT NULL
		DROP TABLE #MarkerReturnTypeList
	IF OBJECT_ID('tempdb..#sRtnNoOfOverDueList') IS NOT NULL
		DROP TABLE #sRtnNoOfOverDueList
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;
	IF OBJECT_ID('tempdb..#tmpCurrRate') is not null
	    DROP TABLE #tmpCurrRate;
	EXEC sp_xml_removedocument @sDocHandle
END









GO
