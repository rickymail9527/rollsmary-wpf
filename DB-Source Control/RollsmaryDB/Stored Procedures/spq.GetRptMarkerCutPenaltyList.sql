SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMarkerCutPenaltyList]
(	
	/*
		DECLARE @sCompNoXML XML
		DECLARE @sCageXML XML
		SET @sCompNoXML=CONVERT(XML,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		SET @sCageXML=CONVERT(XML,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		EXEC [spq].[GetRptMarkerCutPenaltyList] 
			@pAgentCodeIn = '1000010180', 
			@pShowSubLevel = 'Y', 
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pRefNo = '', 
			@pShowOverDueOnly = 'N', 
			@pCutOffDate = '09/01/2012', 
			@pShowLineGrp = '', 
			@pIncludeOthLineGrp = 'Y', 
			@pLineGrp = '', 
			@pType = '', 
			@pRollSource = '',
			@pIncludeInactiveAccount='N'

		OP#36164,借貸截息現況列表
		Remark:參考sp:GetRptMarkerList
	*/

	@pAgentCodeIn			 VARCHAR(14) = null,
	@pShowSubLevel			 VARCHAR(1) = null,  -- Y = 下線 / N = 單一
	@pCompNoXML				 XML,
	@pCageXML				 XML,
    @pRefNo					 VARCHAR(15) = NULL,
	@pShowOverDueOnly		 VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate			 DATETIME = NULL,	 --到期日
	@pShowLineGrp			 NVARCHAR(10),	     -- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		 VARCHAR(1),		 -- Include Other Line Group Counter (Y/N)	
	@pLineGrp				 NVARCHAR(10),	     
	@pType					 VARCHAR(5),         -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource			 VARCHAR(10),
	@pIncludeInactiveAccount VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml
	/*
	DECLARE @sRtnResult TABLE(
		wCurrCode VARCHAR(3), --貨幣
		wAgentCode NVARCHAR(20), --戶口(分組用)
		wCageCName NVARCHAR(30), --廳名
		wLineGrpName NVARCHAR(10), --線組
		wShareGrp NVARCHAR(15), --線組
		wAgentCode_Display NVARCHAR(30), --戶號
		wAgentCName NVARCHAR(50), --戶口名稱
		wBorrower NVARCHAR(30), --借款人
		wRealCustName NVARCHAR(30), --有實名登記客人名稱
		wCurDateTime DATETIME2(7), --貸款時間
		wPenaltyDate DATE, --罰息日期
		wRefNo VARCHAR(15), --單號碼
		wPenaltyRate NUMERIC(18,4), --息率
		wOutstanding_10k NUMERIC(18,4), --尚欠金額(萬)
		wOutstanding_10k_Round NUMERIC(18,1), --尚欠金額(四捨五入)(萬)
		wOutstanding_Penalty NUMERIC(18,1), --尚欠金額利息
		wFreezeAmt_10k NUMERIC(18,4), --凍結金額
		wFreezeAmt_10k_Round NUMERIC(18,1), --凍結金額(四捨五入)(萬)
		wFreezeAmt_Penalty NUMERIC(18,1), --凍結金額利息
		wFreezeAmtOutstanding_10k NUMERIC(18,4), --扣後尚欠(萬)
		wFreezeAmtOutstanding_10k_Round NUMERIC(18,1), --扣後尚欠(四捨五入)(萬)
		wFreezeAmtOutstanding_Penalty NUMERIC(18,1), --扣後尚欠利息
		wLvlAgent NVARCHAR(100), --上線
		wDirectCredit_AgentCode_Display NVARCHAR(30), --直接授信戶號
		wDirectCredit_AgentCName NVARCHAR(50), --直接授信戶口名稱
		wDirectCredit_CreditDay INT, --天期
		wDiffCreditDay INT, --天期差
		wTranTypeDesc NVARCHAR(50), --類型
		wRollSource VARCHAR(15), --借貸來源
		wRemark NVARCHAR(1500), --備註
		wPassDays INT, --日數
		wCreditDay INT, --限期
		wOverDueDays INT, --過期
		wBelongTo_DirectCredit_CreditDay INT, --屬授信天期
		wBelongTo_DirectCredit_DiffAmt_10k_Round NUMERIC(18,1), --屬授信天期差金額(四捨五入)(萬)
		wBelongTo_DirectCredit_DiffPenalty NUMERIC(18,1) --屬授信天期差利息
	)

	SELECT * FROM @sRtnResult
	RETURN
	--*/ 

	CREATE TABLE #sRtnResult (
		wCurrCode VARCHAR(3), --貨幣
		wAgentCode NVARCHAR(20), --戶口(分組用)
		wCageCName NVARCHAR(30), --廳名
		wLineGrpName NVARCHAR(10), --線組
		wShareGrp NVARCHAR(15), --線組
		wAgentCode_Display NVARCHAR(30), --戶號
		wAgentCName NVARCHAR(50), --戶口名稱
		wBorrower NVARCHAR(30), --借款人
		wRealCustName NVARCHAR(30), --有實名登記客人名稱
		wCurDateTime DATETIME2(7), --貸款時間
		wPenaltyDate DATE, --罰息日期
		wRefNo VARCHAR(15), --單號碼
		wPenaltyRate NUMERIC(18,4), --息率
		wOutstanding_10k NUMERIC(18,4), --尚欠金額(萬)
		wOutstanding_10k_Round NUMERIC(18,1), --尚欠金額(四捨五入)(萬)
		wOutstanding_Penalty NUMERIC(18,1), --尚欠金額利息
		wFreezeAmt_10k NUMERIC(18,4), --凍結金額
		wFreezeAmt_10k_Round NUMERIC(18,1), --凍結金額(四捨五入)(萬)
		wFreezeAmt_Penalty NUMERIC(18,1), --凍結金額利息
		wFreezeAmtOutstanding_10k NUMERIC(18,4), --扣後尚欠(萬)
		wFreezeAmtOutstanding_10k_Round NUMERIC(18,1), --扣後尚欠(四捨五入)(萬)
		wFreezeAmtOutstanding_Penalty NUMERIC(18,1), --扣後尚欠利息
		wLvlAgent NVARCHAR(100), --上線
		wDirectCredit_AgentCode_Display NVARCHAR(30), --直接授信戶口
		wDirectCredit_AgentCName NVARCHAR(50), --直接授信戶口名稱
		wDirectCredit_CreditDay INT, --天期
		wDiffCreditDay INT, --天期差
		wTranTypeDesc NVARCHAR(50), --類型
		wRollSource VARCHAR(15), --借貸來源
		wRemark NVARCHAR(1500), --備註
		wPassDays INT, --日數
		wCreditDay INT, --限期
		wOverDueDays INT, --過期
		wBelongTo_DirectCredit_CreditDay INT, --屬授信天期
		wBelongTo_DirectCredit_DiffAmt_10k_Round NUMERIC(18,1), --屬授信天期差金額(四捨五入)(萬)
		wBelongTo_DirectCredit_DiffPenalty NUMERIC(18,1) --屬授信天期差利息
	)

	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
    (
        wCompNo INT PRIMARY KEY
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	DECLARE @sRollSource TABLE(
		wRollSource VARCHAR(15)
	)

   	CREATE TABLE #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn VARCHAR(14)
	) 	

	CREATE TABLE #sAfterRtnList
    (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),		
        wAgentCodeIn VARCHAR(14),
        wAfterSettleAmt NUMERIC(18,4) DEFAULT 0,
		wCurrCode VARCHAR(3) NULL DEFAULT ''
    );
	CREATE TABLE #sAfterSpecialRtnList
    (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),		
        wAgentCodeIn VARCHAR(14),
        wAfterSettleAmt NUMERIC(18,4) DEFAULT 0,
		wCurrCode VARCHAR(3) NULL DEFAULT ''
    );

	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wLevel INT
	);

	CREATE TABLE #MarkerList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(15),
		wAgentCodeIn VARCHAR(14),
		wAgentCode  NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wBorrower NVARCHAR(30),
		wCurDateTime DATETIME2(7),
		wPenaltyDate DATE,
		wRefNo VARCHAR(15),
		wPenaltyRate NUMERIC(18,4),
		wRollSource VARCHAR(15),
		wOutstanding NUMERIC(18,4),
		wLvlAgent NVARCHAR(100),
		wTranType VARCHAR(5),
		wTranTypeDesc NVARCHAR(50),
		wRemark NVARCHAR(1500),
		wPassDays INT,
		wCreditDay INT,
		wOverDueDays INT,
		wSort1 NVARCHAR(30),
		wSort2 NVARCHAR(30),
		wSort3 NVARCHAR(30),
		wCurrCode VARCHAR(3) NULL DEFAULT '',
		wRealCustName NVARCHAR(30)
	);

	CREATE TABLE #sDirectCreditAccAgentList(
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX index_AgentCodeIn ON #sDirectCreditAccAgentList(wAgentCodeIn)

	CREATE TABLE #sAllDirectCreditAccList(
		wAgentCodeIn VARCHAR(14),
		wAgentType VARCHAR(20) --用於跟mCreditDaySet mapping
	)
	CREATE INDEX index_AgentCodeIn ON #sAllDirectCreditAccList(wAgentCodeIn)

	CREATE TABLE #sDirectCreditIOUPenaltySet(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15),
		wCreditDay INT
	)

	CREATE TABLE #sLocationGrpList(
		wRowNum INT IDENTITY(1,1),
		wLocation VARCHAR(50),
		wLocationGrp VARCHAR(15)
	)

	CREATE TABLE #sIOUPenaltySet_Global(
		wLocation VARCHAR(50),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15)
	)
	CREATE INDEX index_all ON #sIOUPenaltySet_Global(wLocation,wLocationGrp,wCurrCode,wRollSource)

	CREATE TABLE #sIOUPenaltySet(
		wCompNo INT,
		wCurDateTime DATETIME2(7),
		wAgentCodeIn_Group VARCHAR(14),
		wAgentCodeIn_Share VARCHAR(14),
		wCreditDay_Share INT,
		wAgentCodeIn VARCHAR(14),
		wCreditDay INT,
		wType CHAR(1),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15),
		wLocationGrp VARCHAR(15)
	)
	CREATE INDEX index_all ON #sIOUPenaltySet(wLocationGrp,wCurrCode,wRollSource)

    ---------------------------------------------------------------------
    DECLARE @sCurrentDate DATETIME

	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(DATE, GETDATE()) THEN CONVERT(DATE, GETDATE()) ELSE @pCutOffDate END)

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO @sCompList
	SELECT DISTINCT *	
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCompNo INT
	);

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO @sCageList
	SELECT DISTINCT *	
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCageCodeIn VARCHAR(14)
	);

	DELETE FROM @sCompList WHERE wCompNo = '';
	DELETE FROM @sCageList WHERE wCageCodeIn = '';

	--Vaildate IF company & cage filter is empty, Add all available company & cage INTO temp table 
	IF NOT EXISTS (SELECT 1 FROM @sCompList)
	BEGIN
		INSERT INTO @sCompList
		SELECT DISTINCT c.wCompNo
		FROM dbo.mCompany c
		WHERE c.wStatus = 'A'
	END

	--Handle No Cage Input FROM API Problem
	IF NOT EXISTS (SELECT 1 FROM @sCageList) 
	BEGIN
		IF EXISTS (SELECT 1 FROM @sCompList)
		BEGIN
			INSERT INTO @sCageList
			SELECT DISTINCT ca.wCageCodeIn
			FROM dbo.mCage ca
			INNER JOIN @sCompList sc ON sc.wCompNo = ca.wCompNo
		END
		ELSE BEGIN
			INSERT INTO @sCageList
			SELECT DISTINCT ca.wCageCodeIn
			FROM dbo.mCage ca
			WHERE ca.wStatus = 'A'
		END
	END 

	IF (@pIncludeOthLineGrp = 'N') 
	BEGIN
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo 
		FROM dbo.fnCounterExcludeLineGrpByStr(
			(SELECT STUFF((SELECT ','+ CONVERT(VARCHAR(15),c.wCompNo)
			 FROM @sCompList c
			 FOR XML PATH(''), TYPE).value('.', 'VARCHAR(200)'),1,1,''))
		)	
	END

	---------------------------------------------------------------------------------------------------	

	SELECT fgcla.wCurrCode AS wCurrCode, fgcla.wToCurrCode AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrList_All('', 'HKD', '', '') fgcla

	-- Get AgentLevel List
	DECLARE @sYearMth VARCHAR(6), @sDefaultMainCompNo INT, @sCompShiftDate DATETIME, @sDefaultMainCage VARCHAR(14)
	DECLARE @sLocationGrp VARCHAR(15)
	SET @sLocationGrp = (SELECT TOP 1 wLocationGrp FROM dbo.mCompany WHERE wCompNo IN (SELECT wCompNo FROM @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)

	SELECT @sYearMth = wYear + wMonth 
	FROM dbo.mSettlePeriod 
	WHERE wCompNo = @sDefaultMainCompNo AND 
	      wCageCodeIn = @sDefaultMainCage AND 
		  CONVERT(DATE, GETDATE()) BETWEEN wStartDate AND wEndDate 

	IF (@sYearMth IS NULL) 
	BEGIN
		SET @sCompShiftDate = (SELECT MAX(wDate) FROM dbo.eCompShift WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND wComplete=0)
		SELECT @sYearMth = wYear+wMonth 
		FROM dbo.mSettlePeriod 
		WHERE wCompNo = @sDefaultMainCompNo AND 
			  wCageCodeIn = @sDefaultMainCage AND 
			  CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	IF (@pAgentCodeIn = '') 
	BEGIN		
		INSERT INTO #sTmpLevelList 
		SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 
		FROM dbo.mAgentLevel vs
		WHERE (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth ='' OR vs.wExpireYearMth >= @sYearMth)) AND
			  ((@pShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn) OR @pShowSubLevel IN ('Y'))
	END
	ELSE 
	BEGIN
		-------------SHR--MODE-------------------
		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 AS wLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		WHERE (@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
			  (@pShowSubLevel IN ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn)
		----------------------------------------------------------------------------
	END	

	-- SHR_MODE ---------------------------------------------------------------- 
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N' 
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' 
	BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchIOUTran VARCHAR(1),
			@sUseArchSpecialIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@pCutOffDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- VARCHAR(50)
		                @pDateTime = @sDateTime,	 -- VARCHAR(20)
						@pUseArch = @sUseArchIOUTran OUTPUT;	--VARCHAR(1)

	SET @sTable = 'eSpecialIOUTran';
	SET @sDateTime = ISNULL(@pCutOffDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- VARCHAR(50)
		                        @pDateTime = @sDateTime, -- VARCHAR(20)
								@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--VARCHAR(1)

    ;WITH cteAllIOUTran AS (
		SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCurDateTime, wIOUType FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCurDateTime, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
    )
    INSERT INTO #sAfterRtnList
	SELECT REPLACE(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, SUM(e.wAmount), e.wCurrCode 
	FROM cteAllIOUTran e
	INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=e.wAgentCodeIn
	WHERE CONVERT(DATE, e.wCurDateTime) > @pCutOffDate AND
		  e.wTranType IN ('SR','IR','CIR') AND
		  (@pAgentCodeIn = '' OR v.wLvlAgentCodeIn = @pAgentCodeIn) AND
		  (@pType ='' OR e.wIOUType = @pType)
	GROUP BY e.wTranType, e.wRefNo, e.wAgentCodeIn, e.wCurrCode
		
	IF (@sSHRInterfaceOn = 'Y') 
	BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		INSERT INTO #sAfterSpecialRtnList
		SELECT REPLACE(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, SUM(e.wAmountHKD), 'HKD' AS wCurrCode 
		FROM cteAllSpecialIOUTran e
		INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = e.wAgentCodeIn
		WHERE e.wType IN ('F','Y') AND
			  CONVERT(DATE, e.wCurDateTime) > @pCutOffDate AND
			  e.wTranType IN ('SR','IR','CIR','TSR','CWR') AND
			  (@pAgentCodeIn = '' OR v.wLvlAgentCodeIn = @pAgentCodeIn)
		GROUP BY e.wTranType, e.wRefNo, e.wAgentCodeIn, e.wCurrCode
	END

	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	;WITH cteAllIOUTran AS (
		SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
			   wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPenaltyRate, wRateType, wFxRate 
		FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
		       wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPenaltyRate, wRateType, wFxRate 
		FROM arch.vwIOUTran AS vit 
		WHERE @sUseArchIOUTran = 'Y'
    )
	INSERT INTO #MarkerList
			( wCompNo, wCageCodeIn, wShareGrp, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
				wCurDateTime, wPenaltyDate, wRefNo, wPenaltyRate, wRollSource, wOutstanding, wLvlAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
				wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode, wRealCustName  )		
    SELECT iou.wCompNo,
		   iou.wCageCodeIn,
		   IIF(ag.wShareGrp IS NULL,'',CONCAT('(',ag.wShareGrp,')')),
		   iou.wAgentCodeIn,
           ag.wAgentCode,
		   ag.wAgentCode_Display,
           ag.wCName AS wAgentCName,
		   ISNULL(mc.wCustCName,'') AS wBorrower, 
           iou.wCurDateTime,
		   CONVERT(DATE,DATEADD(DAY,iou.wCreditDay,ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))),
           iou.wRefNo,
		   iou.wPenaltyRate,
		   ISNULL(iou.wRollSource,''),
		   (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) AS wOutstanding,
		   (CASE WHEN agParent.wAgentCode = agParent.wCName THEN agParent.wAgentCode_Display ELSE agParent.wAgentCode_Display + '/' + agParent.wCName END) AS wLvlAgent,
           iou.wTranType, 
		   dbo.fnIOUTranTypeDesc(iou.wTranType) AS wTranTypeDesc,
           iou.wRemark,
		   DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 AS wPassDays, 
		   iou.wCreditDay,
		   (DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)) + 1-iou.wCreditDay AS wOverDueDays ,
		   ag.wSort1, ag.wSort2, ag.wSort3,
		   iou.wCurrCode,
		   CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
    FROM cteAllIOUTran iou
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn
	INNER JOIN dbo.mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn 
	INNER JOIN dbo.mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
	LEFT JOIN dbo.mAgent agParent ON agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
	LEFT JOIN #sAfterRtnList ir ON ir.wTranType=iou.wTranType AND ir.wRefNo=iou.wRefNo AND ir.wAgentCodeIn=iou.wAgentCodeIn
	LEFT JOIN dbo.mCustomer mc ON iou.wCustomerRid=mc.RowID
	INNER JOIN @sCompList c ON iou.wCompNo = c.wCompNo
	INNER JOIN @sCageList ca ON iou.wCageCodeIn = ca.wCageCodeIn
	LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo	
	LEFT JOIN #sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
    WHERE iou.wTranType IN ('SO', 'IO', 'CIO','PO') AND
    	  (iou.wStatus = 'O' OR CONVERT(DATE, iou.wLastSettleDate) > @pCutOffDate) AND
    	  (@pRefNo = '' OR iou.wRefNo = @pRefNo) AND
		  (
		  	(@pLineGrp = '' AND NOT EXISTS (SELECT * FROM #TmpExcludeAgentLst t WHERE t.rAgentCodeIn = iou.wAgentCodeIn AND t.rCompNo = iou.wCompNo)) OR
		  	ag.wLineGrp = @pLineGrp OR 
			ag.wViewGrp = @pLineGrp
		  ) AND
		  ((DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
		   (CASE WHEN @pShowOverDueOnly = 'N' THEN ((DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) ELSE 0 END)) AND
		  (iou.wTranType IN ('IO','CIO','PO') OR (iou.wTranType IN ('SO') AND ag2.wShareLevel = ag.wShareLevel) OR ag2.wShareLevel IS NULL) AND
		  CONVERT(DATE, iou.wCurDateTime) <= @pCutOffDate	AND
		  (@pShowLineGrp='' OR ag2.wLineGrp=@pShowLineGrp) AND
		  (@pType ='' OR iou.wIOUType = @pType) AND
		  (@pRollSource = '' OR iou.wRollSource = @pRollSource) AND
		  (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
	------------------------------------------------------------------------------------------------------------
	-- Special Marker
    -- 外線唔顯示SHR MODE的營運借貸數
	IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') 
	BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark,
				   wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wPenaltyRate
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark,
			       wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wPenaltyRate  
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchIOUTran = 'Y'
		)
		INSERT INTO #MarkerList
				( wCompNo, wCageCodeIn, wShareGrp, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
					wCurDateTime, wPenaltyDate, wRefNo, wPenaltyRate, wRollSource, wOutstanding, wLvlAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
					wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode, wRealCustName )
		SELECT iou.wCompNo,
			   iou.wCageCodeIn,
			   IIF(ag.wShareGrp IS NULL,'',CONCAT('(',ag.wShareGrp,')')),
			   iou.wAgentCodeIn,
			   ag.wAgentCode,
			   ag.wAgentCode_Display,
			   ag.wCName AS wAgentCName,
			   ISNULL(mc.wCustCName,'') AS wBorrower, 
			   iou.wCurDateTime,
			   CONVERT(DATE,DATEADD(DAY,iou.wCreditDay,iou.wCurDateTime)),
			   iou.wRefNo,
			   iou.wPenaltyRate,
			   ISNULL(iou.wRollSource,''),
			   (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) AS wOutstanding,
			   (CASE WHEN agParent.wAgentCode = agParent.wCName THEN agParent.wAgentCode_Display ELSE agParent.wAgentCode_Display + '/' + agParent.wCName END) AS wLvlAgent,
			   iou.wTranType, 
			   dbo.fnIOUTranTypeDesc(iou.wTranType) AS wTranTypeDesc,
			   iou.wRemark,
			   DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @sCurrentDate) + 1 AS wPassDays, 
			   iou.wCreditDay,
			   (DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @pCutOffDate)) + 1-iou.wCreditDay AS wOverDueDays ,
			   ag.wSort1, ag.wSort2, ag.wSort3,
			   iou.wCurrCode,
			   CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
		FROM cteAllSpecialIOUTran iou
		INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn
		INNER JOIN dbo.mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn 
		INNER JOIN dbo.mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN dbo.mAgent agParent ON agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		LEFT JOIN #sAfterSpecialRtnList ir ON ir.wTranType=iou.wTranType AND ir.wRefNo=iou.wRefNo AND ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN dbo.mCustomer mc ON iou.wCustomerRid=mc.RowID
		INNER JOIN @sCompList c ON iou.wCompNo = c.wCompNo
		INNER JOIN @sCageList ca ON iou.wCageCodeIn = ca.wCageCodeIn
		LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo	
		WHERE iou.wType IN ('F','Y') AND
			  iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND
    		  (iou.wStatus = 'O' OR CONVERT(DATE, iou.wLastSettleDate) > @pCutOffDate) AND
    		  (@pRefNo = '' OR iou.wRefNo = @pRefNo) AND
			  (
				(@pLineGrp = '' AND NOT EXISTS (SELECT * FROM #TmpExcludeAgentLst t WHERE t.rAgentCodeIn = iou.wAgentCodeIn AND t.rCompNo = iou.wCompNo)) OR
				ag.wLineGrp = @pLineGrp OR
				ag.wLineGrp = @pLineGrp  --20170503  R#30577 加上wLineGrp處理
			  ) AND
			  ((DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			   (CASE WHEN @pShowOverDueOnly = 'N' THEN ((DATEDIFF(DAY, CONVERT(DATE, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) ELSE 0 END)) AND
			  (iou.wTranType IN ('IO','CIO') OR (iou.wTranType IN ('SO','TSO','CWO') AND ag2.wShareLevel = ag.wShareLevel) OR ag2.wShareLevel IS NULL)	AND
			  CONVERT(DATE, iou.wCurDateTime) <= @pCutOffDate	AND
			  (@pShowLineGrp='' OR ag2.wLineGrp = @pShowLineGrp) AND
			  (@pRollSource = '' OR iou.wRollSource = @pRollSource) AND
			  (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
	END

	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--獲取直接授信戶口和天期，參考sp:[spq].[GetRptSplitIOUPenaltyStatus]
	DECLARE @sRecIndex INT = 1, 
			@sRecCount INT = 0,  
			@sLocation VARCHAR(50);

	INSERT INTO @sRollSource
	(
		wRollSource
	)
	VALUES
	(''), --空白，因為看到eIOUTran有wRollSource為NULL的情況
	('CAPITAL'), --股本
	('CAPITAL_M'), --股本M
	('MTHINT'), --月息
	('MTHINT_M'), --月息M
	('MASTER'), --娛樂場額
	('CREDIT'), --批額
	('POKER'), --POKER
	('CIO'), -- 公司U
	('IOU'), --IOU
	('HOLD_STORE'), --凍咭
	('HOLD_COMM'), --HOLD佣出M
	('TIMELY') --及時M

	INSERT INTO #sLocationGrpList
	(	
		wLocation,
		wLocationGrp
	)
	SELECT mc.wLocation,mc.wLocationGrp
	FROM RollsMary.dbo.mCompany mc
	WHERE mc.wStatus = 'A'
	GROUP BY mc.wLocation,mc.wLocationGrp

	SELECT @sRecCount = COUNT(1) FROM #sLocationGrpList

	WHILE(@sRecIndex <= @sRecCount)
	BEGIN
		SELECT @sLocation = slgl.wLocation, @sLocationGrp = slgl.wLocationGrp 
		FROM #sLocationGrpList slgl 
		WHERE slgl.wRowNum = @sRecIndex

		;WITH cteCurrList AS(
			SELECT item AS wCurrCode
			FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
						SELECT ',' + mc.wCurrCodeAvailable
						FROM RollsMary.dbo.mCompany mc 
						WHERE mc.wLocationGrp = @sLocationGrp
						FOR XML PATH('')
						), ',')
			WHERE item != ''
			GROUP BY item
		)
		INSERT INTO #sIOUPenaltySet_Global
		(
			wLocation,
			wLocationGrp,
			wCurrCode,
			wRollSource
		)
		SELECT @sLocation, @sLocationGrp, ccl.wCurrCode, srs.wRollSource
		FROM cteCurrList ccl
		INNER JOIN @sRollSource srs ON 1 = 1

		SET @sRecIndex =  @sRecIndex + 1
	END

	--參考[RollsMary].[dbo].[fnGetDirectCreditAccAgentList]
	--獲取戶口的直接授信戶口，如果沒有的話，wAgentLevel = 1, wLvlAgentCodeIn = null
	;WITH cteAgentList AS(
		SELECT ml.wAgentCodeIn
		FROM #MarkerList ml
		GROUP BY ml.wAgentCodeIn
	),cteDirectLevel AS (
		SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
		FROM dbo.mAgentLevel mal
		INNER JOIN cteAgentList cal ON cal.wAgentCodeIn = mal.wAgentCodeIn
		INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND mal2.wAgentCodeIn <> mal2.wLvlAgentCodeIn AND (mal2.wEffectYearMth <= @sYearMth AND (mal2.wExpireYearMth = '' OR mal2.wExpireYearMth >= @sYearMth))
		INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1) --如果沒有直接授信的話就用第3層
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth))
		GROUP BY mal.wAgentCodeIn
	)	
	INSERT INTO #sDirectCreditAccAgentList
	(
		wAgentCodeIn,
		wLvlAgentCodeIn
	)
	SELECT cdl.wAgentCodeIn, IIF(cdl.wDirectLevel = 1, NULL, mal.wLvlAgentCodeIn)
	FROM cteDirectLevel cdl
	INNER JOIN dbo.mAgentLevel mal ON cdl.wAgentCodeIn = mal.wAgentCodeIn AND (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND mal.wAgentLevel = cdl.wDirectLevel 

	--獲取所有的直接授信戶口
	;WITH cteAllDirectCreditAccList AS(
		SELECT wLvlAgentCodeIn AS wAgentCodeIn
		FROM #sDirectCreditAccAgentList
		GROUP BY wLvlAgentCodeIn
	),cteAgentBal AS(
		SELECT mab.wAgentCodeIn
		FROM dbo.mAgentBal mab
		GROUP BY mab.wAgentCodeIn
		HAVING SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt) > 0
	)
	INSERT INTO #sAllDirectCreditAccList
	(
		wAgentCodeIn,
		wAgentType
	)
	SELECT cadcal.wAgentCodeIn, IIF(cab.wAgentCodeIn IS NOT NULL,'PARTICIPANT','AGENT')
	FROM cteAllDirectCreditAccList cadcal
	LEFT JOIN cteAgentBal cab ON cab.wAgentCodeIn = cadcal.wAgentCodeIn

	--獲取罰息設定
	INSERT INTO #sIOUPenaltySet
	(
		wCompNo,
		wCurDateTime,
		wAgentCodeIn_Group,
		wAgentCodeIn_Share,
		wCreditDay_Share,
		wAgentCodeIn,
		wCreditDay,
		wType,
		wCurrCode,
		wRollSource,
		wLocationGrp
	)
	SELECT eips.wCompNo,
		   eips.wCurDateTime,
		   eips.wAgentCodeIn_Group,
		   eips.wAgentCodeIn_Share,
		   eips.wCreditDay_Share,
		   eips.wAgentCodeIn,
		   eips.wCreditDay,
		   eips.wType,
		   eips.wCurrCode,
		   eips.wRollSource,
		   mc.wLocationGrp
	FROM dbo.eIOUPenaltySet eips
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eips.wCompNo
	WHERE eips.wStatus = 'O'

	--獲取所有直接授信的免息天期
	;WITH cteIOUPenaltySet_I AS( --獨立戶口
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC,eips.wRollSource DESC,eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn = sadcal.wAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		WHERE eips.wType = 'I'
	),cteIOUPenaltySet_DS AS( --股東
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay_Share, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC,eips.wRollSource DESC, mal.wAgentLevel, eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = sadcal.wAgentCodeIn
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn_Share = mal.wLvlAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  eips.wType = 'D' AND
			  ma.wShareLevel = mal.wShareLevel
	),cteIOUPenaltySet_DG AS( --股東組
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay_Share, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC, eips.wRollSource DESC, mal.wAgentLevel, eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = sadcal.wAgentCodeIn
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn_Group = mal.wLvlAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  eips.wType = 'D' AND
			  mal.wIsShareGrp = 'Y'
	),cteCreditDaySetDefaultN AS( --如果eIOUPenaltySet找不到組合，用mCreditDaySet wIsDefault = 'N'
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, mcds.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY mcds.wCurrCode DESC,mcds.wRollSource DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN dbo.mCreditDaySet mcds ON mcds.wLocation = cipsg.wLocation AND mcds.wAgentType = sadcal.wAgentType AND (mcds.wCurrCode = cipsg.wCurrCode OR mcds.wCurrCode = '') AND (mcds.wRollSource = cipsg.wRollSource OR mcds.wRollSource = '')
		WHERE mcds.wIsDefault = 'N'
	),cteCreditDaySetDefaultY AS( --如果mCreditDaySet wIsDefault = 'N',找不到組合，用mCreditDaySet wIsDefault = 'Y'
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, mcds.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY mcds.wCurrCode DESC,mcds.wRollSource DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN dbo.mCreditDaySet mcds ON mcds.wLocation = cipsg.wLocation AND mcds.wAgentType = sadcal.wAgentType AND (mcds.wCurrCode = cipsg.wCurrCode OR mcds.wCurrCode = '') AND (mcds.wRollSource = cipsg.wRollSource OR mcds.wRollSource = '')
		WHERE mcds.wIsDefault = 'Y'
	)
	INSERT INTO #sDirectCreditIOUPenaltySet
	(
		wAgentCodeIn,
		wLocationGrp,
		wCurrCode,
		wRollSource,
		wCreditDay
	)
	SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, COALESCE(cipsi.wCreditDay,cipsds.wCreditDay_Share,cipsdg.wCreditDay_Share,ccdsdn.wCreditDay,ccdsdy.wCreditDay,15) AS wCreditDay
	FROM #sAllDirectCreditAccList sadcal
	INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
	LEFT JOIN cteIOUPenaltySet_I cipsi ON cipsi.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsi.wLocationGrp = cipsg.wLocationGrp AND cipsi.wCurrCode = cipsg.wCurrCode AND cipsi.wRollSource = cipsg.wRollSource AND cipsi.wRowNum = 1
	LEFT JOIN cteIOUPenaltySet_DS cipsds ON cipsds.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsds.wLocationGrp = cipsg.wLocationGrp AND cipsds.wCurrCode = cipsg.wCurrCode AND cipsds.wRollSource = cipsg.wRollSource AND cipsds.wRowNum = 1
	LEFT JOIN cteIOUPenaltySet_DG cipsdg ON cipsdg.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsdg.wLocationGrp = cipsg.wLocationGrp AND cipsdg.wCurrCode = cipsg.wCurrCode AND cipsdg.wRollSource = cipsg.wRollSource AND cipsdg.wRowNum = 1
	LEFT JOIN cteCreditDaySetDefaultN ccdsdn ON ccdsdn.wAgentCodeIn = sadcal.wAgentCodeIn AND ccdsdn.wLocationGrp = cipsg.wLocationGrp AND ccdsdn.wCurrCode = cipsg.wCurrCode AND ccdsdn.wRollSource = cipsg.wRollSource AND ccdsdn.wRowNum = 1
	LEFT JOIN cteCreditDaySetDefaultY ccdsdy ON ccdsdy.wAgentCodeIn = sadcal.wAgentCodeIn AND ccdsdy.wLocationGrp = cipsg.wLocationGrp AND ccdsdy.wCurrCode = cipsg.wCurrCode AND ccdsdy.wRollSource = cipsg.wRollSource AND ccdsdy.wRowNum = 1

	------------------------------------------------------------------------------------------------------------------------------------------------

	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT ectfd.RowID, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wIOURefNo, ectfd.wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT vctfd.RowID, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wIOURefNo, vctfd.wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),cteFreezeAmt AS(
		SELECT m.wRefNo, SUM(ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) AS wFreezeAmt
		FROM #MarkerList m
		LEFT JOIN cteAllCapitalTranFreezeDtl ectfd ON ectfd.wIOURefNo = m.wRefNo AND ectfd.wCurrCode = m.wCurrCode
		GROUP BY m.wRefNo    
	),cteAgentBal AS(
		SELECT mab.wAgentCodeIn
		FROM dbo.mAgentBal mab
		GROUP BY mab.wAgentCodeIn
		HAVING SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt) > 0
	),cteShareAgentLevel AS(
		SELECT ml.wAgentCodeIn,MIN(mal.wAgentLevel + 1) AS wAgentLevel --股東組的下一層(看最頂的股東組，User特別要求，說： 因為2線股東睇一次線的CASE 比較多)
		FROM #MarkerList ml
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = ml.wAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  mal.wIsShareGrp = 'Y'
		GROUP BY ml.wAgentCodeIn
	),cteShareLineAgentList AS(
		SELECT csal.wAgentCodeIn --股東組的下一層如果是股東就是股東線，否則就是代理線，注意：股東組正常是不會有借貸單的
		FROM cteShareAgentLevel csal
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = csal.wAgentCodeIn AND mal.wAgentLevel = csal.wAgentLevel
		INNER JOIN cteAgentBal cab ON cab.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  cab.wAgentCodeIn IS NOT NULL
		GROUP BY csal.wAgentCodeIn
	)
	INSERT INTO #sRtnResult
	(
	    wCurrCode,
		wAgentCode,
	    wCageCName,
	    wLineGrpName,
	    wShareGrp,
	    wAgentCode_Display,
	    wAgentCName,
	    wBorrower,
	    wRealCustName,
	    wCurDateTime,
	    wPenaltyDate,
	    wRefNo,
	    wPenaltyRate,
	    wOutstanding_10k,
	    wOutstanding_10k_Round,
	    wOutstanding_Penalty,
	    wFreezeAmt_10k,
	    wFreezeAmt_10k_Round,
	    wFreezeAmt_Penalty,
	    wFreezeAmtOutstanding_10k,
	    wFreezeAmtOutstanding_10k_Round,
	    wFreezeAmtOutstanding_Penalty,
	    wLvlAgent,
	    wDirectCredit_AgentCode_Display,
	    wDirectCredit_AgentCName,
	    wDirectCredit_CreditDay,
	    wDiffCreditDay,
	    wTranTypeDesc,
	    wRollSource,
	    wRemark,
	    wPassDays,
	    wCreditDay,
	    wOverDueDays,
	    wBelongTo_DirectCredit_CreditDay,
	    wBelongTo_DirectCredit_DiffAmt_10k_Round,
	    wBelongTo_DirectCredit_DiffPenalty
	)
	SELECT m.wCurrCode, --貨幣
		   m.wAgentCode, --戶口(分組用)
		   mcg.wCName AS wCageCName, --廳名
		   IIF(cslal.wAgentCodeIn IS NOT NULL,N'股東線組',N'代理線組') AS wLineGrpName, --線組
		   m.wShareGrp, --線組
		   m.wAgentCode_Display, --戶號
		   m.wAgentCName, --戶口名稱
		   m.wBorrower, --借款人
		   m.wRealCustName, --有實名登記客人名稱
		   m.wCurDateTime, --貸款時間
		   m.wPenaltyDate, --罰息日期
		   m.wRefNo, --單號碼
		   m.wPenaltyRate, --息率
		   (m.wOutstanding/10000) AS wOutstanding_10k, --尚欠金額(萬)
		   ROUND(m.wOutstanding/10000,1) AS wOutstanding_10k_Round, --尚欠金額(四捨五入)(萬)
		   (ROUND(m.wOutstanding/10000,1) * 10) AS wOutstanding_Penalty, --尚欠金額利息
		   (ISNULL(cfa.wFreezeAmt,0)/10000) AS wFreezeAmt_10k, --凍結金額(萬)
		   ROUND(ISNULL(cfa.wFreezeAmt,0)/10000,1) AS wFreezeAmt_10k_Round, --凍結金額(四捨五入)(萬)
		   (ROUND(ISNULL(cfa.wFreezeAmt,0)/10000,1) * 10) AS wFreezeAmt_Penalty, --凍結金額利息
		   ((ISNULL(m.wOutstanding,0) - ISNULL(cfa.wFreezeAmt,0))/10000) AS wFreezeAmtOutstanding_10k, --扣後尚欠(萬)
		   ROUND(((ISNULL(m.wOutstanding,0) - ISNULL(cfa.wFreezeAmt,0))/10000),1) AS wFreezeAmtOutstanding_10k_Round, --扣後尚欠(四捨五入)(萬)
		   (ROUND(((ISNULL(m.wOutstanding,0) - ISNULL(cfa.wFreezeAmt,0))/10000),1)*10) AS wFreezeAmtOutstanding_Penalty, --扣後尚欠利息
		   m.wLvlAgent, --上線
		   ma.wAgentCode_Display AS wDirectCredit_AgentCode_Display,--直接授信戶口
		   ma.wCName AS wDirectCredit_AgentCName,--直接授信戶口名稱
		   ISNULL(sdcips.wCreditDay,0) AS wDirectCredit_CreditDay, --天期
		   IIF(m.wCreditDay <= ISNULL(sdcips.wCreditDay,0),sdcips.wCreditDay - m.wCreditDay,NULL) AS wDiffCreditDay,--天期差
		   m.wTranTypeDesc, --類型
		   m.wRollSource, --借貸來源
		   m.wRemark, --備註
		   m.wPassDays, --日數
		   m.wCreditDay,--限期
		   m.wOverDueDays, --過期
		   IIF(m.wOverDueDays >= 0 AND m.wOverDueDays <= (ISNULL(sdcips.wCreditDay,0)-m.wCreditDay),m.wOverDueDays,NULL) AS wBelongTo_DirectCredit_CreditDay, --屬授信天期
		   IIF(m.wOverDueDays >= 0 AND m.wOverDueDays <= (ISNULL(sdcips.wCreditDay,0)-m.wCreditDay),ROUND(((ISNULL(m.wOutstanding,0) - ISNULL(cfa.wFreezeAmt,0))/10000),1),NULL) AS wBelongTo_DirectCredit_DiffAmt_10k_Round, --屬授信天期差金額(四捨五入)(萬)
		   IIF(m.wOverDueDays >= 0 AND m.wOverDueDays <= (ISNULL(sdcips.wCreditDay,0)-m.wCreditDay),ROUND(((ISNULL(m.wOutstanding,0) - ISNULL(cfa.wFreezeAmt,0))/10000),1)*10,NULL) AS wBelongTo_DirectCredit_DiffPenalty --屬授信天期差利息
	FROM #MarkerList m
	INNER JOIN dbo.mCompany mc ON mc.wCompNo = m.wCompNo
	INNER JOIN dbo.mCage mcg ON mcg.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN cteFreezeAmt cfa ON cfa.wRefNo = m.wRefNo
	LEFT JOIN #sDirectCreditAccAgentList sdcaa ON sdcaa.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN #sDirectCreditIOUPenaltySet sdcips ON sdcips.wAgentCodeIn = sdcaa.wLvlAgentCodeIn AND sdcips.wLocationGrp = mc.wLocationGrp AND sdcips.wRollSource = m.wRollSource AND sdcips.wCurrCode = m.wCurrCode
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sdcips.wAgentCodeIn
	LEFT JOIN cteShareLineAgentList cslal ON cslal.wAgentCodeIn = m.wAgentCodeIn
	ORDER BY m.wSort1, m.wSort2, m.wSort3, m.wCurDateTime DESC

	SELECT *
	FROM #sRtnResult
        
	IF OBJECT_ID('tempdb..#sRtnResult') IS NOT NULL
		DROP TABLE #sRtnResult
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterSpecialRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecialRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerList') IS NOT NULL
		DROP TABLE #MarkerList
	IF OBJECT_ID('tempdb..#sDirectCreditAccAgentList') IS NOT NULL
		DROP TABLE #sDirectCreditAccAgentList
	IF OBJECT_ID('tempdb..#sAllDirectCreditAccList') IS NOT NULL
		DROP TABLE #sAllDirectCreditAccList
	IF OBJECT_ID('tempdb..#sDirectCreditIOUPenaltySet') IS NOT NULL
		DROP TABLE #sDirectCreditIOUPenaltySet
	IF OBJECT_ID('tempdb..#sLocationGrpList') IS NOT NULL
		DROP TABLE #sLocationGrpList
	IF OBJECT_ID('tempdb..#sIOUPenaltySet_Global') IS NOT NULL
		DROP TABLE #sIOUPenaltySet_Global
	IF OBJECT_ID('tempdb..#sIOUPenaltySet') IS NOT NULL
		DROP TABLE #sIOUPenaltySet
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	EXEC sys.sp_xml_removedocument @sDocHandle

END


GO
