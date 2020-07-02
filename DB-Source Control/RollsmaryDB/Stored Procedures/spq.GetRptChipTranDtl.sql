SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼細數報表
*/
CREATE PROCEDURE [spq].[GetRptChipTranDtl]
(
	--exec [spq].[GetRptChipTranDtl] 0, '1000010180', '10/28/2014', '06/3/2016', 'B', '', '', 'N', '', 0, 'zh-TW','N','N'
	--exec [spq].[GetRptChipTranDtl] 0, '1000048718', '01/01/2017', '04/21/2017', 'G', '', '', 'N', '', 0, 'zh-TW','N','N'
	--2020-02-18 OP#36496 FEATURE 存碼細數表新增內部備註
	--2020-05-12 OP#38288 [Cage] 存碼報表增加篩選選項
	--2020-05-12 14:42 OP#38394,HIDE前外團櫃數報表記錄
	--2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	--2020-05-20 17:03 OP#38288 Fix 搜尋類型選擇凍結存款單（@pIBType='H'）時增加篩選選項，類型類型也過濾問題
	--2020-06-01_15:35:23  OP#38394, OP#38832 原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
	@pCompNo		AS INT,
	@pAgentCodeIn 	AS VARCHAR(14),
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIBType		AS VARCHAR(5),
	@pLineGrp 		AS NVARCHAR(10),
	@pRefNo 		AS VARCHAR(15),
	@pIsInternal	AS  VARCHAR(1) = 'N', --'Y' or 'N'
	@pLocation		AS VARCHAR(50),
	@pCustomerRID   AS INT = 0,
	@pLang			AS	VARCHAR(5)='zh-TW',
	@pIsSysTran		VARCHAR(5) = 'N', ----'Y'/'N', N＝顯示非系統操作　Y＝顯示全部
	@pIncludeInactiveAccount AS			VARCHAR(1) = 'N',
	@pShowPJHold		AS VARCHAR(1) = 'N',   --'Y'/'N'   'Y' = 只顯示司警凍結
	@pShowStoreHoldM	AS VARCHAR(1) = 'N'    --'Y'/'N'   'Y' = 只顯示卡錢更M
)
AS
BEGIN
	SET NOCOUNT ON

	--2020-05-13_10:09:22 加上UAT &  Live差異，未Sync回Local的部分(Original UAT Updated by ACS\carey.chan 2020-04-06 16:09)
	--IF ISNULL(@pIsSysTran,'') =''
	--BEGIN
		SET @pIsSysTran='Y';
	--END 

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustomerChipTran VARCHAR(1),
				@sUseArchCapitalTran VARCHAR(1),
				@sUseArchChipTran VARCHAR(1);

		SET @sTable = 'eCustomerChipTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustomerChipTran OUTPUT;	--varchar(1)

		SET @sTable = 'eCapitalTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCapitalTran OUTPUT;	--varchar(1)

		SET @sTable = 'eChipTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchChipTran OUTPUT;	--varchar(1)

		SET @pIsSysTran = ISNULL(@pIsSysTran, 'N')
	DECLARE @sAmtUnit int = 10000

    CREATE TABLE #taChipTran
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			VARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wCageCodeIn			VARCHAR(14) NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wDepositor			NVARCHAR(50) NULL DEFAULT '',
		wTranType 			varchar(2)	NULL DEFAULT '',
		wType				VARCHAR(2)	NULL DEFAULT '',
		wCSAmt				NUMERIC(18,4)	NULL,
		wCRAmt				NUMERIC(18,4)	NULL,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NULL DEFAULT 0,
		wRefNo 				varchar(15) NULL DEFAULT '',
		wUpUserRid			BIGINT NULL DEFAULT '',
		wRemark				NVARCHAR(MAX) NULL DEFAULT '',
		wSysRemark			NVARCHAR(MAX) NULL DEFAULT '',
		wCnt				INT NOT NULL,
		wCurrCode			VARCHAR(3),
		wTelbCustomerID     VARCHAR(25),
		wStoreType			VARCHAR(10),
		wIsSysTran			VARCHAR(5)
    )
	

	
	-- For dbml
/*	
	DECLARE @taChipTran TABLE
    (
    	wRowId				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wCompName			NVARCHAR(10) NOT NULL,
		wAgentCodeIn		varchar(14) NOT NULL,
		wAgentCode          NVARCHAR(20) NOT NULL,
		wAgentName			NVARCHAR(30) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wRefNo				varchar(15) NULL DEFAULT '',
		wCSAmt				NUMERIC(18,4)	NULL,
		wCRAmt				NUMERIC(18,4)	NULL,
		wBalAmt				NUMERIC(18,4)	NULL DEFAULT 0,
		wDepositor			NVARCHAR(50) NULL DEFAULT '',
		wUpUserName			NVARCHAR(30) NOT NULL,
		wUpUsrId			VARCHAR(15) NOT NULL,
		wRemark				NVARCHAR(500) NULL DEFAULT '',
		wSysRemark			NVARCHAR(500) NULL DEFAULT '',
		wCurrCode			VARCHAR(3),
		wTelbCustomerID     VARCHAR(25),
		wStoreType			VARCHAR(10),
		wIsSysTran			VARCHAR(5)
    )

	select * from @taChipTran					
	return;
	--*/
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------


	declare @sBFAmt NUMERIC(18,4)
	declare @cuRowId bigint, @cuTranAmt NUMERIC(18,4), @cuBalAmt NUMERIC(18,4)

	declare @exAgentList table (rAgentCodeIn varchar(14))
	INSERT INTO @exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn)

	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
    )
    
    IF ISNULL(@pAgentCodeIn, '') != '' BEGIN
	    DECLARE @sYearMth varchar(6)        
        SELECT @sYearMth = CAST(YEAR(@pTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@pTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@pTDate) AS VARCHAR(2))     
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
    		INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,'', 'Y')
	   	END
    END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
	
	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

	IF (@pIBType = 'I' or @pIBType = 'B') BEGIN

		;WITH cteAllChipTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wTranType, wCashChip, wNNChip, wGrpTotAmt_Cash, wType,
			wRefNo, wUpdBy, wRemark, wSysRemark, wCustomerRid, wIsInternal, wCurrCode, ect.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END
			, wPeriodCodeIn
			FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wTranType, wCashChip, wNNChip, wGrpTotAmt_Cash, wType,
			wRefNo, wUpdBy, wRemark, wSysRemark, wCustomerRid, wIsInternal, wCurrCode, vct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END
			, wPeriodCodeIn
			FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArchChipTran = 'Y'
		)
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark,wSysRemark, wCnt,wCurrCode, wTelbCustomerID, wStoreType, wIsSysTran)
		SELECT	'D', ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wCurDateTime,isnull(mc.wCustCName,'') as wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) * -1 END) as wTranAmt, 
					ct.wGrpTotAmt_Cash AS wBalAmt,
					(CASE WHEN ct.wType = 'I' THEN isnull(wRefNo, '') ELSE '' END) as wRefNo, ct.wUpdBy, isnull(ct.wRemark,''),isnull(ct.wSysRemark,''), 1, ct.wCurrCode, '', ct.wStoreType, ct.wIsSysTran
				FROM cteAllChipTran ct 
						inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc on ct.wCustomerRid=mc.RowID
						LEFT JOIN dbo.mCompanyLineGrp mclg
						ON a.wLineGrp = mclg.wLineGrp
						AND mclg.wExpireYearMth = ''
						AND mclg.wHaveCounter = 1
						AND ct.wCompNo = mclg.wCompNo
						AND ct.wCageCodeIn = mclg.wCageCodeIn
						AND mclg.wLineGrp != ''
						LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
						OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE a.wLineGrp = mclg.wLineGrp
								AND ct.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime between @pFDate and @pTDate
					AND	ct.wType = @pIBType
					AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp
							OR a.wViewGrp = @pLineGrp	--20170505  R#30577 加上wLineGrp處理
						 )
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
					AND mclg.RowID IS NULL
					AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
	END
	ELSE IF (@pIBType = 'TB') BEGIN
		;WITH cteAllCustomerChipTran AS
		(
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCurDateTime, wTranType, wCashChip, wNNChip, wGrpTotAmt_Cash,
			wType, wRefNo, wUpdBy, wRemark, NULL AS wSysRemark, wCustomerRid, wIsInternal, wCurrCode , ecct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', ecct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ecct.wGuid) > 0) THEN 'N' ELSE 'Y' END
			, wPeriodCodeIn
			FROM dbo.eCustomerChipTran AS ecct
			UNION
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCurDateTime, wTranType, wCashChip, wNNChip, wGrpTotAmt_Cash,
			wType, wRefNo, wUpdBy, wRemark, NULL AS  wSysRemark, wCustomerRid, wIsInternal, wCurrCode, vcct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', vcct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vcct.wGuid) > 0) THEN 'N' ELSE 'Y' END
			, wPeriodCodeIn
			FROM arch.vwCustomerChipTran AS vcct WHERE @sUseArchCustomerChipTran = 'Y'
		)
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark, wSysRemark, wCnt,wCurrCode, wTelbCustomerID, wStoreType, wIsSysTran)
		SELECT	'D', ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wCurDateTime,isnull(mc.wCustCName,'') as wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE NULL END) as wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) * -1 END) as wTranAmt, 
					ct.wGrpTotAmt_Cash AS wBalAmt,
					(CASE WHEN ct.wType = 'I' THEN isnull(wRefNo, '') ELSE '' END) as wRefNo, ct.wUpdBy, isnull(ct.wRemark,''),isnull(ct.wSysRemark,''), 1, ct.wCurrCode, mc.wTelbCustomerID, ct.wStoreType, ct.wIsSysTran
				FROM cteAllCustomerChipTran ct 
						inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc on ct.wCustomerRid=mc.RowID
						LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
						OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE a.wLineGrp = mclg.wLineGrp
								AND ct.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime between @pFDate and @pTDate
					AND	ct.wType = @pIBType
					--AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCustomerRID = 0 OR ct.wCustomerRid = @pCustomerRID)
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp 
							OR a.wViewGrp = @pLineGrp	--20170505  R#30577 加上wLineGrp處理
						)
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
					AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
	END
    ELSE IF (@pIBType = 'M' OR @pIBType = 'Y' OR @pIBType = 'S' OR @pIBType = 'F' OR @pIBType = 'O' OR @pIBType = 'H' OR @pIBType = 'G' ) BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID,wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wGrpTotAmt, wType, wRefNo, wRemark,wSysRemark, 
			wIOURefNo, wUpdBy, wCurrCode , wCustomerRid, wIsInternal, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END,wMIType
		    , wPeriodCodeIn
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID,wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wGrpTotAmt, wType, wRefNo, wRemark,wSysRemark, 
			wIOURefNo, wUpdBy, wCurrCode , wCustomerRid, wIsInternal, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END,wMIType
			, wPeriodCodeIn
			FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArchCapitalTran = 'Y'
		)
		INSERT INTO 
			#taChipTran(wRptType,wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wDepositor, wTranType, wType, wCSAmt, wCRAmt, wTranAmt, wBalAmt, wRefNo, wUpUserRid, wRemark,wSysRemark, wCnt, wCurrCode, wTelbCustomerID, wStoreType, wIsSysTran)
		SELECT	'D', ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wCurDateTime,ISNULL(mc.wCustCName,'') AS wDepositor, ct.wTranType, ct.wType, 
					(CASE WHEN ct.wTranType = 'CS' THEN ISNULL(ct.wAmount, 0) ELSE NULL END) AS wCSAmt, 
					(CASE WHEN ct.wTranType = 'CR' THEN ISNULL(ct.wAmount, 0) ELSE NULL END) AS wCRAmt, 
					(CASE WHEN ct.wTranType = 'CS' THEN ISNULL(ct.wAmount, 0) ELSE ISNULL(ct.wAmount, 0) * -1 END) AS wTranAmt, 
					ct.wGrpTotAmt AS wBalAmt,
					(CASE WHEN ct.wType = 'M' THEN ISNULL(wRefNo, '') 
						  WHEN ct.wType = 'F' THEN ISNULL(wIOURefNo, '') ELSE '' END) AS wRefNo, ct.wUpdBy, ISNULL(ct.wRemark,''),ISNULL(ct.wSysRemark,''), 1, ct.wCurrCode, '', '', ct.wIsSysTran
				FROM cteAllCapitalTran ct 
						INNER JOIN mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT JOIN mCustomer mc ON ct.wCustomerRid=mc.RowID
						LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
						OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE a.wLineGrp = mclg.wLineGrp
								AND ct.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
				WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
					--AND a.wType IN ('AGENT','STORE','STOREC')
					AND	ct.wCurDateTime BETWEEN @pFDate AND @pTDate
					AND	ct.wType = @pIBType
					AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp 
							OR a.wViewGrp = @pLineGrp
						)
					AND (@pRefNo = '' OR ct.wRefNo = @pRefNo)
					AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn IN (SELECT rAgentCodeIn FROM @exAgentList))
					AND ct.wIsInternal = (CASE WHEN @pIsInternal = 'Y' THEN ct.wIsInternal ELSE @pIsInternal END)
					AND (@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)
					AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
					AND (
					     @pIBType <> 'H' OR --2020-05-20 17:03 OP#38288 Fix 搜尋類型選擇凍結存款單（@pIBType='H'）時增加篩選選項，類型類型也過濾問題
						(@pShowPJHold = 'Y' AND ct.wMIType ='PJ_HOLD' )
						OR
						(@pShowStoreHoldM = 'Y' AND ct.wMIType ='STORE_HOLD')
						OR
						( @pShowPJHold='N' AND @pShowStoreHoldM = 'N' )
					)
    END
	/* -- 計算前額, 每個交易既結餘, 已無需要
	if @pRefNo = '' begin
		INSERT INTO #taChipTran(wRptType, wCompNo, wAgentCodeIn, wTranDate, wTranAmt, wBalAmt, wUpUserRid, wCnt)
		SELECT 'B', 0, ct.wAgentCodeIn, @pFDate,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) *-1 END)) as wTranAmt,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN isnull(ct.wCashChip + ct.wNNChip, 0) ELSE isnull(ct.wCashChip + ct.wNNChip, 0) *-1 END)) as wBalAmt,
				1000000000 as wUpUserRid, 0
			FROM eChipTran ct 
				inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				--AND a.wType IN ('AGENT','STORE','STOREC')
				AND	ct.wCurDateTime < @pFDate
				AND	ct.wType = @pIBType
				AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn = @pAgentCodeIn OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
				AND NOT (@pLineGrp = '' AND ct.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
			GROUP BY ct.wAgentCodeIn

		Set @cuBalAmt = isNUll((Select top 1 wBalAmt from #taChipTran where wRptType='B'),0)

		DECLARE cuTran CURSOR local static read_only		
		FOR 
			SELECT wRowID, wTranAmt FROM #taChipTran where wRptType='D' order by wRefNo, wTranDate

		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @cuRowId, @cuTranAmt
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			set @cuBalAmt = @cuBalAmt + @cuTranAmt
			Update #taChipTran set wBalAmt = @cuBalAmt where wRowId = @cuRowId

			FETCH NEXT FROM cuTran INTO @cuRowId, @cuTranAmt
		END
		CLOSE cuTran
		DEALLOCATE cuTran

		INSERT INTO #taChipTran(wRptType, wCompNo, wAgentCodeIn, wTranDate, wBalAmt, wUpUserRid, wCnt)
		SELECT 'S', 0, wAgentCodeIn, @pTDate, sum(wTranAmt), 1000000000 as wUpUserRid, sum(wCnt)
			FROM #taChipTran
			GROUP BY  wAgentCodeIn 
	end
*/
	
	if isnull(@pLang,'')=''
		set @pLang='zh-TW'

	CREATE TABLE #sCompanyList 
	(
		wCompNo			INT, 
		wName			NVARCHAR(60),
		wShortName		NVARCHAR(20), 
		wCageCodeIn     VARCHAR(14),
		wCageName       NVARCHAR(50),
		wLocation		VARCHAR(50), 
		wLocationName	NVARCHAR(60),
		wLocationGrp	VARCHAR(15), 
		wStatus			CHAR(1),
		wLang			VARCHAR(15)
	)


	INSERT INTO #sCompanyList ( wCompNo, wName, wShortName, wCageCodeIn, wCageName, wLocation, wLocationName, wLocationGrp, wStatus, wLang)
			EXEC spq.GetRptCompNameByLang  @pLang


	SELECT 
    	t.wRowId, t.wRptType, 
		--isnull(comp.wShortName,'') as wCompName, 
		ISNULL(c.wCompNo, 0) AS wCompNo,
		ISNULL(c.wShortName,'') AS wCompName, 
		t.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentName, t.wTranDate, t.wRefNo,
		wCSAmt = (t.wCSAmt/@sAmtUnit), 
        wCRAmt =-1 * (t.wCRAmt/@sAmtUnit), 
        (t.wBalAmt/@sAmtUnit) AS wBalAmt, 
		t.wDepositor, ISNULL(u.wCName,'') AS wUpUserName, ISNULL(u.wUsrId,'') AS wUpUsrId, t.wRemark,t.wSysRemark,t.wCurrCode, t.wTelbCustomerID	, t.wStoreType, t.wIsSysTran
	FROM #taChipTran t
		INNER JOIN mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn
		--left join mCompany comp on t.wCompNo = comp.wCompNo 
		LEFT JOIN mUsr u ON t.wUpUserRid = u.RowID
		LEFT JOIN #sCompanyList c ON c.wCageCodeIn=t.wCageCodeIn 
	--WHERE (@pRefNo <> '' or t.wAgentCodeIn IN (Select wAgentCodeIn from @taChipTran where wRptType='S' and wBalAmt<>0 and wCnt<>0))
	WHERE (@pLocation='' OR c.wLocation=@pLocation)
	AND (@pIsSysTran = 'Y' OR @pIsSysTran = t.wIsSysTran)
	AND (ISNULL(a.wStatus,'')='A' OR @pIncludeInactiveAccount='Y')
	ORDER BY a.wAgentCode, wRptType, wRefNo, wTranDate


	IF OBJECT_ID('tempdb..#taChipTran') IS NOT NULL
		DROP TABLE #taChipTran
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
	IF OBJECT_ID('tempdb..#sCompanyList') IS NOT NULL
		DROP TABLE #sCompanyList	
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
	    DROP TABLE #sCompanyLineGrp;
END












GO
