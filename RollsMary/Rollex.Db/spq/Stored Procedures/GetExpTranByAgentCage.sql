CREATE PROCEDURE [spq].[GetExpTranByAgentCage]
(
	/*
		版面：查數易-->集團概況-->消費額popup

		exec spq.GetExpTranByAgentCage '1000010016', '', '', '', '', '201302', ''	-- A
		exec spq.GetExpTranByAgentCage '1000010180', '', '', '', 'I', '201302', ''	-- AA1
		exec spq.GetExpTranByAgentCage '1000010180', '', '', 'UO', '', '201302', ''	-- AA1
		exec spq.GetExpTranByAgentCage '1000010180', '0', '', '', '', '201302', '','','philip01'	-- AA1
		exec spq.GetExpTranByAgentCage '1000010180', '', '', 'UO', '', '201302', ''
	*/
	@pAgentCodeIn			AS varchar(14) = '',
	@pCageCodeIn			AS varchar(14) = '',
	@pCardCodeIn			AS varchar(14) = '',
	@pExpGroup				AS varchar(10)='',		-- '' or 'UO'
	@pExpType				AS varchar(2)='',
	@pYearMth				AS varchar(6),
	@pLineGrp				AS nvarchar(10),
	@pExcludePrePayCard		AS VARCHAR(1)='',--Y = 不包包括預付卡的消費
	@pLocationGrp			AS VARCHAR(15)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
		SELECT c.RowID, c.wCompNo, c.wCageCodeIn, c.wTranNo, c.wDate, c.wCurDateTime, c.wShift, c.wAgentCodeIn, c.wCardCodeIn, 
                c.wCustName, c.wShopName, c.wExpTypeCode, c.wCName, c.wExpTargetCode, c.wExpCode, c.wExpSubCode1, c.wCurCode, 
                c.wRoomNo, c.wRoomCfmCode, c.wRoomBookDt, c.wRoomCheckInDt, c.wRoomDeptDt, c.wNight, c.wUnit, c.wPrice, c.wRoomExpAmt, 
                c.wAmount, c.wInAmt, c.wOutAmt, c.wExpLocation, c.wVoucherNo, c.wVoucherDt, c.wRemark, c.wPeriodCodeIn, c.wExpType, 
                c.wExpGroup, c.wDeductType, c.wPrtPage, c.wPrtRow, c.wUpdBy, c.wUpdDt, c.wFmDateTime, c.wToDateTime, c.wFmDate, c.wToDate, 
                c.wTotSetAmt, c.wOutstandAmt, c.wExpSite, c.wIsAdj, c.wMemberCardNo, c.wCompCName, c.wCompEName, c.wCompSeq, 
                c.wUpdCName, c.wUpdEName, c.wAgentCode, c.wAgentCode_Old, c.wAgentCode_Src, c.wAgentCode_SrcStr, c.wAgentCName, 
                c.wAgentEName, c.wUpLvlAgentCodeIn, c.wAllLevelAgentCodeIn, c.wLineGrp, c.wExpTargetCName, c.wExpTargetEName, 
                c.wExpCName, c.wExpEName, c.wExpSubCName, c.wExpSubEName, c.wPrtGrp, c.wExpDesc, c.wYearMth, c.wUpdExpItem, 
                c.wAgentCode_Display
		FROM vwExpTran c;return;
	*/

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
	;With cteExpense as (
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
		And 
        	(@pCageCodeIn = '' OR  e.wCageCodeIn = @pCageCodeIn)
		And
			(@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
    )
	----------------------------------------------------------------------------
	SELECT e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, 
           e.wExpTypeCode, em4.wCName, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt, 
           e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, convert(numeric(18,4),e.wPrice) as wPrice, e.wRoomExpAmt, e.wAmount, (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) 
           AS wInAmt, (CASE WHEN e.wAmount < 0 THEN e.wAmount * - 1 ELSE 0 END) AS wOutAmt, e.wExpLocation, e.wVoucherNo, e.wVoucherDt, e.wRemark, 
           e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wUpdBy, e.wUpdDt, e.wCurDateTime AS wFmDateTime, 
           e.wCurDateTime AS wToDateTime, e.wDate AS wFmDate, e.wDate AS wToDate, e.wTotSetAmt, (CASE WHEN e.wAmount > 0 THEN (e.wAmount - e.wTotSetAmt) 
           ELSE 0 END) AS wOutstandAmt, e.wExpSite, e.wIsAdj, ac.wCardNo AS wMemberCardNo, c.wCName AS wCompCName, c.wEName AS wCompEName, cg.wCName AS wCageCName, cg.wEName AS wCageEName,
           c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
           '|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, 
			a.wAllLevelAgentCodeIn, a.wLineGrp, em1.wCName AS wExpTargetCName, em1.wEName AS wExpTargetEName, em2.wCName AS wExpCName, 
            em2.wEName AS wExpEName, em3.wCName AS wExpSubCName, em3.wEName AS wExpSubEName, em1.wPrtGrp, ISNULL(em1.wCName, N'') 
            + (CASE WHEN isnull(em1.wCName, '') <> '' AND isnull(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
            THEN em2.wCName ELSE '' END) + (CASE WHEN isnull(em2.wCName, '') <> '' AND isnull(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
            + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc, sp.wYear + sp.wMonth AS wYearMth, 0 AS wUpdExpItem, 
            a.wAgentCode_Display, e.wFxRateHKD, e.wAmountActual_CRM, e.wExtUpdBy, e.wExpDesc AS wOrgExpDesc
		--INTO #temp
		FROM 
			dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
                         dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
						 dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
                         dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
                         dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
                         dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn AND ac.wCardCodeIn = e.wCardCodeIn LEFT OUTER JOIN
                         cteExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
                         cteExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
                         cteExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' LEFT OUTER JOIN
                         cteExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
		WHERE 
			(@pAgentCodeIn = '' Or e.wAgentCodeIn In (Select wAgentCodeIn From @sTmpLevelList))
			And sp.wYear + sp.wMonth = @pYearMth 
			And (@pCageCodeIn = '' Or @pCageCodeIn = '0' Or e.wCageCodeIn = @pCageCodeIn)
			And (@pCardCodeIn ='' Or e.wCardCodeIn = @pCardCodeIn)
			And ((@pExpGroup = '' And e.wExpGroup != 'UO') Or (@pExpGroup != '' And e.wExpGroup = @pExpGroup)) 
			And (@pExpType = '' Or (@pExpType = 'E' And (e.wExpType = '' Or e.wExpType = 'E')) Or (e.wExpType = @pExpType))
			And (@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp) --2017-4-25  R#30398 加上wLineGrp處理
			And (@pExcludePrePayCard = '' or isnull(e.wDeductType, '') !='X')
			And	(@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
		ORDER BY 
			e.wDate, e.wVoucherDt, e.wRoomBookDt, e.wRoomCheckInDt, e.wRoomDeptDt
			-- And (@pExcludePrePayCard = '' or ac.wType != 9)

	--EXEC tempdb.dbo.sp_help N'#temp';
	--drop table #temp

	--IF OBJECT_ID('tempdb..@sTmpLevelList') IS NOT NULL
	--	DROP TABLE @sTmpLevelList

END