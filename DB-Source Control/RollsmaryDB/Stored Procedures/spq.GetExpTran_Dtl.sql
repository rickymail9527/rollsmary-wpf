SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTran_Dtl]
(
	/*
		版面：查數易-->消費-->會員卡消費額popup
		exec spq.GetExpTran_Dtl '1000010180', '', '1000004244', 'UO', 'E', '201506', '','','',10,'',1,20
		2019-08-16  dbml缺少字段，加上
	*/
	@pAgentCodeIn			AS VARCHAR(14) = '',
	@pCageCodeIn			AS VARCHAR(14) = '',
	@pCardCodeIn			AS VARCHAR(14) = '',
	@pExpGroup				AS VARCHAR(10)='',		-- '' or 'UO'
	@pExpType				AS VARCHAR(2)='',
	@pYearMth				AS VARCHAR(6),
	@pLineGrp				AS NVARCHAR(10),
	@pExcludePrePayCard		AS VARCHAR(1)='' ,--Y = 不包包括預付卡的消費
	@pLocationGrp			AS VARCHAR(15)='',
    @pCompNo			    AS INT=0,
	@pCurCode               AS VARCHAR(3),
	@pPageNum				AS INT,
	@pPageSize				AS INT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	--FOR DBML
		--SELECT c.RowID, c.wCompNo, c.wCageCodeIn, c.wTranNo, c.wDate, c.wCurDateTime, c.wShift, c.wAgentCodeIn, c.wCardCodeIn, 
  --              c.wCustName, c.wShopName, 
		--		c.wProductDetail,c.wProductCategory,c.wExpCategory,   --2019-08-16  dbml缺少字段，加上
		--		c.wExpTypeCode, c.wCName, c.wExpTargetCode, c.wExpCode, c.wExpSubCode1, c.wCurCode, 
  --              c.wRoomNo, c.wRoomCfmCode, c.wRoomBookDt, c.wRoomCheckInDt, c.wRoomDeptDt, c.wNight, c.wUnit, c.wPrice, c.wRoomExpAmt, 
  --              c.wAmount, c.wInAmt, c.wOutAmt, c.wExpLocation, c.wVoucherNo, c.wVoucherDt, c.wRemark, c.wPeriodCodeIn, c.wExpType, 
  --              c.wExpGroup, c.wDeductType, c.wPrtPage, c.wPrtRow, c.wUpdBy, c.wUpdDt, c.wFmDateTime, c.wToDateTime, c.wFmDate, c.wToDate, 
  --              c.wTotSetAmt, c.wOutstandAmt, c.wExpSite, c.wIsAdj, c.wMemberCardNo, c.wCompCName, c.wCompEName, c.wCompSeq, 
  --              c.wUpdCName, c.wUpdEName, c.wAgentCode, c.wAgentCode_Old, c.wAgentCode_Src, c.wAgentCode_SrcStr, c.wAgentCName, 
  --              c.wAgentEName, c.wUpLvlAgentCodeIn, c.wAllLevelAgentCodeIn, c.wLineGrp, c.wExpTargetCName, c.wExpTargetEName, 
  --              c.wExpCName, c.wExpEName, c.wExpSubCName, c.wExpSubEName, c.wPrtGrp, c.wExpDesc, c.wYearMth, c.wUpdExpItem, 
  --              c.wAgentCode_Display
		--		,c.wFxRateHKD
		--		,c.wAmountActual_CRM
		--		,c.wExtUpdBy
		--		,c.wExpDesc AS wOrgExpDesc
		--		,N'' AS wAuthorizer_CRM
		--		,c.wAmount AS wAmountHKD
		--      ,1 AS wRecordCount
		--FROM vwExpTran c;return;
	
	SET @pPageSize = ISNULL(@pPageSize, 20);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	--2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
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
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	-- SHR_MODE ----------------------------------------------------------------	
	declare @sTmpLevelList table(
    --CREATE TABLE @sTmpLevelList (
    	wAgentCodeIn varchar(14) Primary Key 
    )

    Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO @sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO @sTmpLevelList Select @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;With cteSettlePeriod AS( --2018-03-02 OP#16132 戶口的消費額間隔性出錯
		SELECT sp.wYear, sp.wMonth,sp.wPeriodCodeIn
		FROM dbo.mSettlePeriod AS sp WITH (NOLOCK)
		WHERE sp.wYear = LEFT(@pYearMth, 4)
			AND sp.wMonth = RIGHT(@pYearMth, 2)
	),cteAllExpTran AS (
		SELECT 
				eet.RowID, eet.wCompNo, eet.wCageCodeIn, eet.wTranNo, eet.wDate, eet.wCurDateTime, eet.wShift, eet.wAgentCodeIn, eet.wCardCodeIn, eet.wCustName, 
				eet.wShopName, eet.wExpTypeCode, eet.wExpTargetCode, eet.wExpCode, eet.wExpSubCode1, eet.wCurCode, eet.wRoomNo, eet.wRoomCfmCode, eet.wRoomBookDt,
				eet.wForeignTranRefNo, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wNight, eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wAmount, eet.wVoucherDt, eet.wRemark,
				eet.wPeriodCodeIn, eet.wExpType, eet.wExpLocation, eet.wVoucherNo, eet.wExpGroup, eet.wDeductType, eet.wPrtPage, eet.wPrtRow, eet.wTotSetAmt,
				eet.wUpdBy, eet.wUpdDt, eet.wExpSite, eet.wIsAdj, eet.wFxRateHKD, eet.wFxRateRMB, wAmountActual_CRM, wExtUpdBy, wExpDesc, wProductDetail, wProductCategory, wExpCategory,
				sp.wYear, sp.wMonth, eet.wAuthorizer_CRM
			FROM
				cteSettlePeriod AS sp WITH (NOLOCK) INNER JOIN
				dbo.eExpTran AS eet WITH (NOLOCK) ON sp.wPeriodCodeIn = eet.wPeriodCodeIn
		UNION ALL
		SELECT 
				vet.RowID, vet.wCompNo, vet.wCageCodeIn, vet.wTranNo, vet.wDate, vet.wCurDateTime, vet.wShift, vet.wAgentCodeIn, vet.wCardCodeIn, vet.wCustName, 
				vet.wShopName, vet.wExpTypeCode, vet.wExpTargetCode, vet.wExpCode, vet.wExpSubCode1, vet.wCurCode, vet.wRoomNo, vet.wRoomCfmCode, vet.wRoomBookDt,
				vet.wForeignTranRefNo, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wNight, vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wAmount, vet.wVoucherDt, vet.wRemark,
				vet.wPeriodCodeIn, vet.wExpType, vet.wExpLocation, vet.wVoucherNo, vet.wExpGroup, vet.wDeductType, vet.wPrtPage, vet.wPrtRow, vet.wTotSetAmt,
				vet.wUpdBy, vet.wUpdDt, vet.wExpSite, vet.wIsAdj, vet.wFxRateHKD, vet.wFxRateRMB, wAmountActual_CRM, wExtUpdBy, wExpDesc, wProductDetail, wProductCategory, wExpCategory,
				sp.wYear, sp.wMonth, vet.wAuthorizer_CRM
			FROM 
				cteSettlePeriod AS sp WITH (NOLOCK) INNER JOIN
				arch.vwExpTran AS vet WITH (NOLOCK) ON sp.wPeriodCodeIn = vet.wPeriodCodeIn
			 WHERE @sUseArcheExpTran = 'Y'
	),cteExpTran AS( --2018-03-02 OP#16132 戶口的消費額間隔性出錯
		SELECT e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, 
				e.wShopName, e.wExpTypeCode, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt,
				e.wForeignTranRefNo, e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, e.wAmount, e.wVoucherDt, e.wRemark,
				e.wPeriodCodeIn, e.wExpType, e.wExpLocation, e.wVoucherNo, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wTotSetAmt,
				e.wUpdBy, e.wUpdDt, e.wExpSite, e.wIsAdj, e.wFxRateHKD, e.wFxRateRMB, e.wAmountActual_CRM, e.wExtUpdBy, e.wExpDesc, e.wProductDetail, e.wProductCategory, e.wExpCategory,
				e.wYear, e.wMonth, e.wAuthorizer_CRM
		FROM cteAllExpTran e
		WHERE (@pAgentCodeIn = '' OR EXISTS(SELECT 1 FROM @sTmpLevelList tll WHERE tll.wAgentCodeIn = e.wAgentCodeIn)) --2018-03-02 OP#16132 戶口的消費額間隔性出錯
			AND (@pCageCodeIn = '' OR @pCageCodeIn = '0' Or e.wCageCodeIn = @pCageCodeIn)
			AND (@pCardCodeIn ='' OR e.wCardCodeIn = @pCardCodeIn)
			AND ((@pExpGroup = '' AND e.wExpGroup != 'UO') Or (@pExpGroup != '' AND e.wExpGroup = @pExpGroup))
			AND (@pExpType = '' OR (@pExpType = 'E' AND (e.wExpType = '' OR e.wExpType = 'E')) OR (e.wExpType = @pExpType))
			AND (@pExcludePrePayCard = '' OR isnull(e.wDeductType, '') !='X')
			AND (ISNULL(@pCompNo,0) = 0 OR e.wCompNo = @pCompNo)
			AND (ISNULL(@pCurCode,'') = '' OR e.wCurCode = @pCurCode)
	),cteExpense as (
		SELECT 
			e.wType,
			e.wExpCode,
			e.wExpTypeCode,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCName,
			e.wEName,
			e.wPrtGrp
		FROM 
			mExpense e
		INNER JOIN 
			mCompany c on e.wCompNo = c.wCompNo
		INNER JOIN
			mCage cg on e.wCageCodeIn = cg.wCageCodeIn
		WHERE 
			wType IN ('TARGET', 'EXPITEM', 'TYPE')
		 AND 
        	(@pCageCodeIn = '' OR  e.wCageCodeIn = @pCageCodeIn)
		 AND 
			(@pLocationGrp = '' OR c.wLocationGrp = @pLocationGrp)
    )
	,cteData AS (
	SELECT e.RowID
		,e.wCompNo
		,e.wCageCodeIn
		,e.wTranNo
		,e.wDate
		,e.wCurDateTime
		,e.wShift
		,e.wAgentCodeIn
		,e.wCardCodeIn
		,e.wCustName
		,e.wShopName
		,e.wProductDetail
		,e.wProductCategory
		,e.wExpCategory
		,e.wExpTypeCode
		,em4.wCName
		,e.wExpTargetCode
		,e.wExpCode
		,e.wExpSubCode1
		,e.wCurCode
		,e.wRoomNo
		,e.wRoomCfmCode
		,e.wRoomBookDt
		,e.wRoomCheckInDt
		,e.wRoomDeptDt
		,e.wNight
		,e.wUnit
		,convert(NUMERIC(18, 4), e.wPrice) AS wPrice
		,e.wRoomExpAmt
		,e.wAmount
		,(
			CASE 
				WHEN e.wAmount >= 0
					THEN e.wAmount
				ELSE 0
				END
			) AS wInAmt
		,(
			CASE 
				WHEN e.wAmount < 0
					THEN e.wAmount * - 1
				ELSE 0
				END
			) AS wOutAmt
		,e.wExpLocation
		,e.wVoucherNo
		,e.wVoucherDt
		,e.wRemark
		,e.wPeriodCodeIn
		,e.wExpType
		,e.wExpGroup
		,e.wDeductType
		,e.wPrtPage
		,e.wPrtRow
		,e.wUpdBy
		,e.wUpdDt
		,e.wCurDateTime AS wFmDateTime
		,e.wCurDateTime AS wToDateTime
		,e.wDate AS wFmDate
		,e.wDate AS wToDate
		,e.wTotSetAmt
		,(
			CASE 
				WHEN e.wAmount > 0
					THEN (e.wAmount - e.wTotSetAmt)
				ELSE 0
				END
			) AS wOutstandAmt
		,e.wExpSite
		,e.wIsAdj
		,ac.wCardNo AS wMemberCardNo
		,c.wCName AS wCompCName
		,c.wEName AS wCompEName
		,cg.wCName AS wCageCName
		,cg.wEName AS wCageEName
		,c.wSortSeq AS wCompSeq
		,p.wCName AS wUpdCName
		,p.wName AS wUpdEName
		,a.wAgentCode
		,a.wAgentCode_Old
		,a.wAgentCode_Src
		,CONCAT (
			'|'
			,a.wAgentCode_Src
			,'|'
			,a.wAgentCode_Old
			,'|'
			) AS wAgentCode_SrcStr
		,a.wCName AS wAgentCName
		,a.wEName AS wAgentEName
		,a.wUpLvlAgentCodeIn
		,a.wAllLevelAgentCodeIn
		,a.wLineGrp
		,em1.wCName AS wExpTargetCName
		,em1.wEName AS wExpTargetEName
		,em2.wCName AS wExpCName
		,em2.wEName AS wExpEName
		,em3.wCName AS wExpSubCName
		,em3.wEName AS wExpSubEName
		,em1.wPrtGrp
		,CONCAT (
			ISNULL(em1.wCName, N'')
			,(
				CASE 
					WHEN isnull(em1.wCName, '') <> ''
						AND isnull(em2.wCName, '') <> ''
						THEN ' - '
					ELSE ''
					END
				)
			,(
				CASE 
					WHEN em2.wCName IS NOT NULL
						THEN em2.wCName
					ELSE ''
					END
				)
			,(
				CASE 
					WHEN isnull(em2.wCName, '') <> ''
						AND isnull(em3.wCName, '') <> ''
						THEN ' - '
					ELSE ''
					END
				)
			,(
				CASE 
					WHEN em3.wCName IS NOT NULL
						THEN em3.wCName
					ELSE ''
					END
				)
			) AS wExpDesc
		,CONCAT(e.wYear, e.wMonth) AS wYearMth
		,0 AS wUpdExpItem
		,a.wAgentCode_Display
		,e.wFxRateHKD
		,e.wAmountActual_CRM
		,e.wExtUpdBy
		,e.wExpDesc AS wOrgExpDesc
		,e.wAuthorizer_CRM
		,(ISNULL(e.wAmount, 0) * ISNULL(curr.wFxRate_Mth, 0)) AS wAmountHKD --2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
		--INTO #temp
	FROM cteExpTran AS e
	LEFT OUTER JOIN dbo.mCompany AS c ON c.wCompNo = e.wCompNo
	LEFT OUTER JOIN dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn
	LEFT OUTER JOIN dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn
		AND a.wType = 'AGENT'
	LEFT OUTER JOIN dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn
		AND ac.wCardCodeIn = e.wCardCodeIn
	LEFT OUTER JOIN cteExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo
		AND em1.wCageCodeIn = e.wCageCodeIn
		AND em1.wExpCode = e.wExpTargetCode
		AND em1.wType = 'TARGET'
	LEFT OUTER JOIN cteExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo
		AND em2.wCageCodeIn = e.wCageCodeIn
		AND em2.wExpCode = e.wExpCode
		AND em2.wType = 'EXPITEM'
	LEFT OUTER JOIN cteExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo
		AND em3.wCageCodeIn = e.wCageCodeIn
		AND em3.wExpCode = e.wExpSubCode1
		AND em3.wType = 'EXPITEM'
	LEFT OUTER JOIN cteExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo
		AND em4.wCageCodeIn = e.wCageCodeIn
		AND em4.wExpTypeCode = e.wExpTypeCode
		AND em4.wType = 'TYPE'
	LEFT OUTER JOIN #tmpCurrRate AS curr ON curr.wCurrCode = e.wCurCode
	WHERE (
			@pLineGrp = ''
			OR a.wLineGrp = @pLineGrp
			OR a.wViewGrp = @pLineGrp
			) --2017-4-25  R#30398 加上wLineGrp處理
		AND (
			@pLocationGrp = ''
			OR c.wLocationGrp = @pLocationGrp
			)
	),cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT * FROM cteData cd,
		cteCnt cc 
	ORDER BY cd.wCurDateTime DESC
		,cd.wVoucherDt
		,cd.wRoomBookDt
		,cd.wRoomCheckInDt
		,cd.wRoomDeptDt
	OFFSET (@pPageNum -1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
