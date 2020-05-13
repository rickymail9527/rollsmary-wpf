SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼現況總數表
*/
CREATE PROCEDURE [spq].[GetRptChipTranSum]
(
	/*
		exec [spq].[GetRptChipTranSum] 0, '', '', '11/30/2014', 'S', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '11/30/2013', 'I', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '02/01/2013', 'B', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '', '10/23/2017', 'F', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '', '10/23/2017', 'F', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'Y', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '12/12/2013', 'M', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '2014-01-13', 'F', '', '', 'N', 'Y', 'N', 0, 'macau', 'mac01', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '1000010180', '09/01/2014', 'B', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N', 'N'

		2020-05-13 10:00 OP#38394,HIDE前外團櫃數報表記錄
		2020-05-13 10:06 OP#38288 [Cage] 存碼報表增加篩選選項
	*/
	@pCompNo				AS INT,
	@pCageCodeIn			AS VARCHAR(14),
	@pAgentCodeIn 			AS VARCHAR(14),
	@pTDate					AS DATETIME,
	@pIBType				AS VARCHAR(5),
	@pLineGrp 				AS NVARCHAR(10),
	@pDayIssueInterest		AS VARCHAR(5),
    @pIsInternal			AS VARCHAR(1) = 'N', --'Y' or 'N'
	@pShowSubAgent			AS VARCHAR(1) ='N', --'Y' or 'N'
	@pHaveInterestAcctOnly	AS VARCHAR(1) = 'N', --'Y' or 'N' (if 'Y', skip all mAgent-wInternalUse='Y', 負數及不收息之戶口)
	@pCustomerRid			AS INT = 0,
	@pLoacation				AS VARCHAR(50)='macau',
	@pLoacationGrp			AS VARCHAR(15)='mac01',
	@pIsShowComp_F			AS CHAR(1) = 'Y', -- Special for 凍M存卡報表 顯示場館+流水帳 / 不顯示場館及流水帳
	@pIncludeInactiveAccount AS			VARCHAR(1) = 'N',
	@pShowPJHold		AS VARCHAR(1) = 'N',   --'Y'/'N'   'Y' = 只顯示司警凍結
	@pShowStoreHoldM	AS VARCHAR(1) = 'N'    --'Y'/'N'   'Y' = 只顯示卡錢更M
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
	Declare @sStoreNoInt varchar(1)
    --SET @pTDate = GETDATE()

	
	-- use for dbml
/*	SELECT TOP 1 cs.wCompNo,
		cs.wCageCodeIn,
		cs.wAgentCodeIn,
		@pIBType AS wType,
		cs.wAmount AS wTranAmt,
		a.wAgentCode,
		a.wAgentCode_Display,
		a.wCName AS wAgentName,
		c.wCName AS wCompName,
		mc.wCName AS wCageCName,
		cs.wRate,
		getdate() AS wSaveDate,
		cs.wDayIssueInterest,
		cs.wRemark,
		cs.wRefNo,
		cs.wIOURefNo,
		a.wAgentCode AS wIOUAgentCode,
		a.wAgentCode_Display AS wIOUAgentCode_Display,
		a.wCName AS wIOUAgentName,
		cs.wCurrCode,
		CAST('' AS VARCHAR(25)) AS wTelbCustomerID,
		CAST('' AS NVARCHAR(30)) AS wCustCName,
		CONVERT(varchar(10),cs.wCurDateTime,120)  AS wCurDateTime
	FROM eCapitalTran cs 
		inner join magent a on a.wAgentCodeIn=cs.wAgentCodeIn
		inner join mCompany c on c.wCompNo = cs.wCompNo
		INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
		
	RETURN
	--*/


	--------------------------------------------------------------------------------
	-- Set @sStoreNoInt = (CASE WHEN @pHaveInterestAcctOnly ='Y' THEN 'N' ELSE '' END)
	--------------------------------------------------------------------------------
	create table #exAgentList (rAgentCodeIn varchar(14))
	INSERT INTO #exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn);
	
	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
    )
    
    IF ISNULL(@pAgentCodeIn, '') != '' BEGIN
	    DECLARE @sYearMth varchar(6)
        
        SELECT @sYearMth = CAST(YEAR(@pTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@pTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@pTDate) AS VARCHAR(2))      
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' OR @pShowSubAgent ='Y' BEGIN
    		INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn, '0', 'Y')
	   	END
		ELSE BEGIN			
			INSERT INTO #sAgentCodeIn SELECT @pAgentCodeIn
		END
    END

	--;WITH cteAllCapitalTran AS (
	--	SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	--	wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType
	--	FROM dbo.eCapitalTran AS ect WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	--	wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType
	--	FROM arch.vwCapitalTran AS vct WITH (nolock)
	--)
	--SELECT * INTO #sAllCapitalTran
	--FROM cteAllCapitalTran ct WITH (nolock)
	--WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)		
	--AND ct.wCurDateTime <= @pTDate
	--AND	ct.wType = @pIBType
	--AND (@pAgentCodeIn ='' OR wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))	

	--;WITH cteAllChipTran AS (
	--	SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode 
	--	FROM dbo.eChipTran AS ect WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode 
	--	FROM arch.vwChipTran AS vct WITH (nolock)
	--)
	--SELECT * INTO #sAllChipTran
	--FROM cteAllChipTran ct WITH (nolock)
	--WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
	--AND (@pCompNo = 0 or ct.wCompNo = @pCompNo)
	--AND	ct.wCurDateTime <= @pTDate
	--AND	ct.wType = @pIBType
	--AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
	--select * from #sAgentCodeIn;	
	--return;
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	IF @pIBType = 'I' begin
		----- 存單
	     ;WITH cteAllChipTran AS (
	          SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn 
	          FROM dbo.eChipTran AS ect WITH (NOLOCK)
	          UNION ALL
	          SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn 
	          FROM arch.vwChipTran AS vct WITH (NOLOCK)
	     ), ChipSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, 
				ISNULL(SUM(CASE WHEN ct.wTranType='CR' THEN ISNULL(ct.wCashChip,0) + ISNULL(ct.wNNChip,0) ELSE 0 END),0)/@sAmtUnit AS wSettleTranAmt,
				SUM((CASE WHEN ct.wTranType='CS' THEN ISNULL(ct.wCashChip,0) + ISNULL(ct.wNNChip,0) ELSE 0 END))/@sAmtUnit AS wTranAmt,
				CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate, CAST (0 AS SMALLINT) AS wDayIssueInterest, '' AS wRemark, '' AS wRefNo, '' AS wIOURefNo,
				wCurrCode
			FROM cteAllChipTran ct
			LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				-- and ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,wCurrCode
		)
		SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType AS wType, CONVERT(DECIMAL(18,6), (cs.wTranAmt- cs.wSettleTranAmt)) AS wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo,a.wAgentCode AS wIOUAgentCode, a.wAgentCode_Display AS wIOUAgentCode_Display, a.wCName AS wIOUAgentName,cs.wCurrCode
				, '' AS wTelbCustomerID, '' AS wCustCName
			FROM ChipSum cs
				LEFT JOIN mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN mCompany c ON c.wCompNo = cs.wCompNo
				INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND -- remark at 2013/07/24 because some type is empty or other
				--((@pAgentCodeIn ='' OR cs.wAgentCodeIn = @pAgentCodeIn OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				--or (@pShowSubAgent = 'Y' and a.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))) 
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	((@pLineGrp = '' AND cs.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM #exAgentList))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND ROUND((cs.wTranAmt- cs.wSettleTranAmt),6) <> 0
				AND (@pLoacation='' OR c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp)
			ORDER BY a.wAgentCode	
	END
	ELSE IF (@pIBType = 'B') begin
		----- 存卡
		IF	@pAgentCodeIn =''
		BEGIN

			WITH cteAllChipTran AS (
				  SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn  
				  FROM dbo.eChipTran AS ect WITH (nolock)
				  UNION ALL
				  SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn 
				  FROM arch.vwChipTran AS vct WITH (nolock)
			 ), ChipSum as (
				select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
						'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
				FROM cteAllChipTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
					AND	ct.wCurDateTime <= @pTDate
					AND	ct.wType = @pIBType
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,wCurrCode
			), ChipDtl AS (
			SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
					,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
					, '' as wTelbCustomerID, '' as wCustCName, a.wLineGrp
				FROM ChipSum cs
					INNER JOIN mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN mCompany c on c.wCompNo = cs.wCompNo
					INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
				WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
					AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
						 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
					AND round(cs.wTranAmt,6) <> 0
					And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
							And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
					AND (@pLoacation='' or c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
		
			)

			SELECT cd.wCompNo,
				   cd.wCageCodeIn,
				   cd.wAgentCodeIn,
				   cd.wType,
				   cd.wTranAmt,
				   cd.wAgentCode,
				   cd.wAgentCode_Display,
				   cd.wAgentName,
				   cd.wCompName,
				   cd.wCageCName,
				   cd.wRate,
				   cd.wSaveDate,
				   cd.wDayIssueInterest,
				   cd.wRemark,
				   cd.wRefNo,
				   cd.wIOURefNo,
				   cd.wIOUAgentCode,
				   cd.wIOUAgentCode_Display,
				   cd.wIOUAgentName,
				   cd.wCurrCode,
				   cd.wTelbCustomerID,
				   cd.wCustCName 
			FROM ChipDtl cd	
			LEFT JOIN dbo.mCompanyLineGrp mclg
			ON cd.wLineGrp = mclg.wLineGrp
			AND mclg.wExpireYearMth = ''
			AND mclg.wHaveCounter = 1
			AND cd.wCompNo = mclg.wCompNo
			AND cd.wCageCodeIn = mclg.wCageCodeIn
			AND mclg.wLineGrp != ''
			WHERE mclg.RowID IS NULL 
			Order by cd.wAgentCode
		END
		ELSE
		BEGIN

			WITH cteAllChipTran AS (
				  SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn 
				  FROM dbo.eChipTran AS ect WITH (nolock)
				  UNION ALL
				  SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode, wPeriodCodeIn 
				  FROM arch.vwChipTran AS vct WITH (nolock)
			 ), ChipSum as (
				select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
						'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
				FROM cteAllChipTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
					AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
					AND	ct.wCurDateTime <= @pTDate
					AND	ct.wType = @pIBType
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,wCurrCode
			), ChipDtl AS (
			SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
					,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
					, '' as wTelbCustomerID, '' as wCustCName, a.wLineGrp
				FROM ChipSum cs
					INNER JOIN mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN mCompany c on c.wCompNo = cs.wCompNo
					INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
					INNER JOIN #sAgentCodeIn sa ON cs.wAgentCodeIn = sa.wAgentCodeIn
				WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
					AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
						 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
					AND round(cs.wTranAmt,6) <> 0
					And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
							And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
					AND (@pLoacation='' or c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
		
			)

			SELECT cd.wCompNo,
				   cd.wCageCodeIn,
				   cd.wAgentCodeIn,
				   cd.wType,
				   cd.wTranAmt,
				   cd.wAgentCode,
				   cd.wAgentCode_Display,
				   cd.wAgentName,
				   cd.wCompName,
				   cd.wCageCName,
				   cd.wRate,
				   cd.wSaveDate,
				   cd.wDayIssueInterest,
				   cd.wRemark,
				   cd.wRefNo,
				   cd.wIOURefNo,
				   cd.wIOUAgentCode,
				   cd.wIOUAgentCode_Display,
				   cd.wIOUAgentName,
				   cd.wCurrCode,
				   cd.wTelbCustomerID,
				   cd.wCustCName 
			FROM ChipDtl cd	
			LEFT JOIN dbo.mCompanyLineGrp mclg
			ON cd.wLineGrp = mclg.wLineGrp
			AND mclg.wExpireYearMth = ''
			AND mclg.wHaveCounter = 1
			AND cd.wCompNo = mclg.wCompNo
			AND cd.wCageCodeIn = mclg.wCageCodeIn
			AND mclg.wLineGrp != ''
			WHERE mclg.RowID IS NULL 
			Order by cd.wAgentCode

		END
	end
	ELSE IF (@pIBType = 'TB') begin
		----- 電投客人存卡
		with cteAllCustomerChipTran AS
		(
			SELECT RowID, wCustomerRid, wTranType, wCashChip, wNNChip, wCurrCode, wCageCodeIn, wCompNo, wCurDateTime, wType FROM dbo.eCustomerChipTran AS ecct
			UNION
			SELECT RowID, wCustomerRid, wTranType, wCashChip, wNNChip, wCurrCode, wCageCodeIn, wCompNo, wCurDateTime, wType FROM arch.vwCustomerChipTran AS vcct
		), CustomerChipSum as (
			select ct.wCustomerRid,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt, CAST(0  as Decimal) as wRate,getdate() as wSaveDate, cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark, '' as wRefNo, '' as wIOURefNo, wCurrCode
			FROM cteAllCustomerChipTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCustomerRid, ct.wCurrCode
			)
		SELECT 0 as wCompNo, '' as wCageCodeIn, mc.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, '' as wCompName, '' as wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				,mc.wTelbCustomerID, mc.wCustCName
			FROM CustomerChipSum cs
				left join mCustomer mc on mc.RowID = cs.wCustomerRid
				left join mAgent a on mc.wAgentCodeIn = a.wAgentCodeIn
			WHERE 
				(@pCustomerRid = 0 OR cs.wCustomerRid = @pCustomerRid)
				AND (@pAgentCodeIn = '' or mc.wAgentCodeIn = @pAgentCodeIn)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
			Order by mc.wTelbCustomerID
	end
	ELSE IF (@pIBType = 'M') begin
		----- 月息存單
		;WITH cteAllCapitalTran AS (
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
	          UNION ALL
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
	     ), ChipSettle AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wRefNo, '' AS wIOURefNo, ISNULL(SUM(ct.wAmount),0) AS wSettleTranAmt,wCurrCode
			FROM cteAllCapitalTran ct
			LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)				
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND ct.wTranType = 'CR'
				AND	ct.wType = @pIBType
				AND (@pDayIssueInterest=' ' OR ct.wDayIssueInterest=@pDayIssueInterest)
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wRefNo,wCurrCode
		)
		,ChipSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ISNULL(ct.wAmount,0)/@sAmtUnit AS wTranAmt, ISNULL(s.wSettleTranAmt,0)/@sAmtUnit  AS wSettleTranAmt, 
				   ct.wRate,ct.wDate AS wSaveDate,ct.wDayIssueInterest AS wDayIssueInterest,ct.wRemark AS wRemark,ct.wRefNo AS wRefNo, ct.wIOURefNo,ct.wCurrCode
			FROM cteAllCapitalTran ct
			LEFT JOIN ChipSettle s
				ON s.wCompNo = ct.wCompNo
					AND s.wCageCodeIn = ct.wCageCodeIn
					AND s.wAgentCodeIn = ct.wAgentCodeIn
					AND s.wRefNo = ct.wRefNo
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)	
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)			
				AND	ct.wCurDateTime <= @pTDate
				AND ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
				AND (@pDayIssueInterest=' ' OR ct.wDayIssueInterest=@pDayIssueInterest)			
		)
		SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType AS wType, CONVERT(DECIMAL(18,6), (cs.wTranAmt- cs.wSettleTranAmt)) AS wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode AS wIOUAgentCode, a.wAgentCode_Display AS wIOUAgentCode_Display, a.wCName AS wIOUAgentName,cs.wCurrCode
				, '' AS wTelbCustomerID, '' AS wCustCName
			FROM ChipSum cs
				LEFT JOIN mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN mCompany c ON c.wCompNo = cs.wCompNo
				INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	((@pLineGrp = '' AND cs.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM #exAgentList))
					 OR a.wLineGrp = @pLineGrp
					 OR a.wViewGrp = @pLineGrp --20170509  R#30577 加上wLineGrp處理
					 )
				AND ROUND((cs.wTranAmt- cs.wSettleTranAmt),6) <> 0
				AND (@pLoacation='' OR c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp)
			ORDER BY a.wAgentCode
	END
	ELSE IF (@pIBType = 'FI') BEGIN
		/*
		 @pIsShowComp_F
		 
		 'Y' = 帳房睇
		 'N' = 信貸部睇

		 'Y' 凍M卡為出發點各館存卡數
		 'N' 借貸單為出發點,M單凍結數		
		*/

		IF @pIsShowComp_F = 'Y'
		BEGIN

			;WITH cteAllCapitalTran AS (
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			     UNION ALL
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
			), cteAllIOUTran AS (
				SELECT wRefNo, wTranType, wAgentCodeIn FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT wRefNo, wTranType, wAgentCodeIn FROM arch.vwIOUTran AS vit
		     ),
			ChipSumCS AS (
				SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode, CONVERT(varchar(10),MIN(ct.wCurDateTime),120)  AS wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM cteAllCapitalTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE 
					ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
					AND ct.wTranType = 'CS'
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
			),ChipSum AS (
				SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
						'' AS wRemark,'' AS wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode,
						cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSumCS cs
				INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
				WHERE ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode, cs.wCurDateTime
			), ChipSum_Grp AS (
				SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, wType = 'F', cs.wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
					cs.wRefNo, cs.wIOURefNo
					,ma.wAgentCode AS wIOUAgentCode, ma.wAgentCode_Display AS wIOUAgentCode_Display, ma.wCName AS wIOUAgentName,cs.wCurrCode
					, '' AS wTelbCustomerID, '' AS wCustCName,
					cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSum cs
					LEFT JOIN mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN mCompany c ON c.wCompNo = cs.wCompNo
					INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
					INNER JOIN cteAllIOUTran AS EIOU ON EIOU.wRefNo=cs.wIOURefNo AND wTranType IN ('SO', 'IO', 'CIO')
					LEFT JOIN mAgent AS ma  ON EIOU.wAgentCodeIn=ma.wAgentCodeIn
				WHERE
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCompNo = 0 OR cs.wCompNo = @pCompNo) 
					AND (@pCageCodeIn = '' OR cs.wCageCodeIn = @pCageCodeIn)
					AND (@pLoacation='' OR c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp)
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
					AND ROUND(cs.wTranAmt,6) <> 0
					AND (@pHaveInterestAcctOnly = 'N' OR (@pHaveInterestAcctOnly = 'Y' 
							AND (a.wType = 'AGENT' AND a.wStoreNoInt = 'N' AND ISNULL(a.wInternalUse,'')= '' AND ROUND(cs.wTranAmt,6) > 0)))
			)

			SELECT wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
				wType,
				SUM(wTranAmt) AS wTranAmt,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wCompName,
				wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime						--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			FROM ChipSum_Grp
			GROUP BY 
				wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
				wType,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wCompName,
				wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
		ELSE
		BEGIN

			;WITH cteAllCapitalTran AS (
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			     UNION ALL
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
			), cteAllIOUTran AS (
				SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM arch.vwIOUTran AS vit
			),
			ChipSumCS AS (
				SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode,CONVERT(varchar(10),MIN(ct.wCurDateTime),120)  AS wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM cteAllCapitalTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE 
					ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
					AND ct.wTranType = 'CS'
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
			),ChipSum AS (
				SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
						'' AS wRemark,'' AS wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode,
						cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSumCS cs
				INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
				WHERE ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode,cs.wCurDateTime	
			), ChipSum_Grp AS (
				SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, wType = 'F', cs.wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
					cs.wRefNo, cs.wIOURefNo
					,ma.wAgentCode AS wIOUAgentCode, ma.wAgentCode_Display AS wIOUAgentCode_Display, ma.wCName AS wIOUAgentName,cs.wCurrCode
					, '' AS wTelbCustomerID, '' AS wCustCName,
					cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSum cs
					LEFT JOIN dbo.mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN cteAllIOUTran AS EIOU ON EIOU.wRefNo=cs.wIOURefNo AND wTranType IN ('SO', 'IO', 'CIO')
					INNER JOIN dbo.mCompany c ON c.wCompNo = EIOU.wCompNo
					INNER JOIN dbo.mCage mc ON mc.wCageCodeIn = EIOU.wCageCodeIn
					LEFT JOIN dbo.mAgent AS ma  ON EIOU.wAgentCodeIn=ma.wAgentCodeIn
				WHERE
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCompNo = 0 OR EIOU.wCompNo = @pCompNo) 
					AND (@pCageCodeIn = '' OR EIOU.wCageCodeIn = @pCageCodeIn)
					AND (@pLoacation='' OR c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp) 
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
					AND ROUND(cs.wTranAmt,6) <> 0
					AND (@pHaveInterestAcctOnly = 'N' OR (@pHaveInterestAcctOnly = 'Y' 
							AND (a.wType = 'AGENT' AND a.wStoreNoInt = 'N' AND ISNULL(a.wInternalUse,'')= '' AND ROUND(cs.wTranAmt,6) > 0)))
			)

			SELECT 0 AS wCompNo,
				'' AS wCageCodeIn,
				wAgentCodeIn,
				wType,
				SUM(wTranAmt) AS wTranAmt,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				'' AS wCompName,
				'' AS wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			FROM ChipSum_Grp
			GROUP BY 
				wAgentCodeIn,
				wType,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
	

	END

	ELSE IF (@pIBType IN  ('FY','FF')) begin
		/*
		 @pIsShowComp_F
		 
		 'Y' = 帳房睇
		 'N' = 信貸部睇

		 'Y' 凍M卡為出發點各館存卡數
		 'N' 借貸單為出發點,M單凍結數		
		*/
		
		IF @pIsShowComp_F = 'Y'
		BEGIN

			;WITH cteAllCapitalTran AS (
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			     UNION ALL
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
			), cteAllIOUTran AS (
				SELECT wRefNo, wTranType, wAgentCodeIn FROM dbo.eSpecialIOUTran AS eit WHERE eit.wType = CASE WHEN @pIBType = 'FY' THEN 'Y' ELSE 'F' END 
				UNION ALL
				SELECT wRefNo, wTranType, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vit WHERE vit.wType = CASE WHEN @pIBType = 'FY' THEN 'Y' ELSE 'F' END
		     ),
			ChipSumCS AS (
				SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode, CONVERT(varchar(10),MIN(ct.wCurDateTime),120)  AS wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM cteAllCapitalTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE 
					ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
					AND ct.wTranType = 'CS'
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
			),ChipSum AS (
				SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
						'' AS wRemark,'' AS wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode,
						cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSumCS cs
				INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
				WHERE ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode, cs.wCurDateTime
			), ChipSum_Grp AS (
				SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, wType = 'F', cs.wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
					cs.wRefNo, cs.wIOURefNo
					,ma.wAgentCode AS wIOUAgentCode, ma.wAgentCode_Display AS wIOUAgentCode_Display, ma.wCName AS wIOUAgentName,cs.wCurrCode
					, '' AS wTelbCustomerID, '' AS wCustCName,
					cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSum cs
					LEFT JOIN mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN mCompany c ON c.wCompNo = cs.wCompNo
					INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
					INNER JOIN cteAllIOUTran AS EIOU ON EIOU.wRefNo=cs.wIOURefNo AND wTranType IN ('SO', 'IO', 'CIO')
					LEFT JOIN mAgent AS ma  ON EIOU.wAgentCodeIn=ma.wAgentCodeIn
				WHERE
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCompNo = 0 OR cs.wCompNo = @pCompNo) 
					AND (@pCageCodeIn = '' OR cs.wCageCodeIn = @pCageCodeIn)
					AND (@pLoacation='' OR c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp)
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
					AND ROUND(cs.wTranAmt,6) <> 0
					AND (@pHaveInterestAcctOnly = 'N' OR (@pHaveInterestAcctOnly = 'Y' 
							AND (a.wType = 'AGENT' AND a.wStoreNoInt = 'N' AND ISNULL(a.wInternalUse,'')= '' AND ROUND(cs.wTranAmt,6) > 0)))
			)

			SELECT wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
				wType,
				SUM(wTranAmt) AS wTranAmt,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wCompName,
				wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime						--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			FROM ChipSum_Grp
			GROUP BY 
				wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
				wType,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wCompName,
				wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
		ELSE
		BEGIN

			;WITH cteAllCapitalTran AS (
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			     UNION ALL
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
			     FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
			), cteAllIOUTran AS (
				SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM dbo.eSpecialIOUTran AS eit WHERE eit.wType = CASE WHEN @pIBType = 'FY' THEN 'Y' ELSE 'F' END
				UNION ALL
				SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vit WHERE vit.wType = CASE WHEN @pIBType = 'FY' THEN 'Y' ELSE 'F' END
			),
			ChipSumCS AS (
				SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode,CONVERT(varchar(10),MIN(ct.wCurDateTime),120)  AS wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM cteAllCapitalTran ct
				LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			    INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
				WHERE 
					ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
					AND ct.wTranType = 'CS'
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
					AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
				GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
			),ChipSum AS (
				SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
					SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
						ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
						'' AS wRemark,'' AS wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode,
						cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSumCS cs
				INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
				WHERE ct.wCurDateTime <= @pTDate
					AND	ct.wType = 'F'
				GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode,cs.wCurDateTime	
			), ChipSum_Grp AS (
				SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, wType = 'F', cs.wTranAmt,
					a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
					cs.wRefNo, cs.wIOURefNo
					,ma.wAgentCode AS wIOUAgentCode, ma.wAgentCode_Display AS wIOUAgentCode_Display, ma.wCName AS wIOUAgentName,cs.wCurrCode
					, '' AS wTelbCustomerID, '' AS wCustCName,
					cs.wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
				FROM ChipSum cs
					LEFT JOIN dbo.mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN cteAllIOUTran AS EIOU ON EIOU.wRefNo=cs.wIOURefNo AND wTranType IN ('SO', 'IO', 'CIO')
					INNER JOIN dbo.mCompany c ON c.wCompNo = EIOU.wCompNo
					INNER JOIN dbo.mCage mc ON mc.wCageCodeIn = EIOU.wCageCodeIn
					LEFT JOIN dbo.mAgent AS ma  ON EIOU.wAgentCodeIn=ma.wAgentCodeIn
				WHERE
					(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
					AND (@pCompNo = 0 OR EIOU.wCompNo = @pCompNo) 
					AND (@pCageCodeIn = '' OR EIOU.wCageCodeIn = @pCageCodeIn)
					AND (@pLoacation='' OR c.wLocation= @pLoacation)
					AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp) 
					AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
					AND ROUND(cs.wTranAmt,6) <> 0
					AND (@pHaveInterestAcctOnly = 'N' OR (@pHaveInterestAcctOnly = 'Y' 
							AND (a.wType = 'AGENT' AND a.wStoreNoInt = 'N' AND ISNULL(a.wInternalUse,'')= '' AND ROUND(cs.wTranAmt,6) > 0)))
			)

			SELECT 0 AS wCompNo,
				'' AS wCageCodeIn,
				wAgentCodeIn,
				wType,
				SUM(wTranAmt) AS wTranAmt,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				'' AS wCompName,
				'' AS wCageCName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			FROM ChipSum_Grp
			GROUP BY 
				wAgentCodeIn,
				wType,
				wAgentCode,
				wAgentCode_Display,
				wAgentName,
				wRate,
				wSaveDate,
				wDayIssueInterest,
				wRemark,
				wRefNo,
				wIOURefNo,
				wIOUAgentCode,
				wIOUAgentCode_Display,
				wIOUAgentName,
				wCurrCode,
				wTelbCustomerID,
				wCustCName,
				wCurDateTime			--20180516 OP#18514, 存碼現況總數表凍M存卡加欄位-開始凍結日期
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
	

	END

	ELSE IF (@pIBType = 'H' OR @pIBType = 'O') begin
		----- 保證金卡 H,
		----- 營運卡卡 O,
			with cteAllCapitalTran AS (
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn,wMIType
			     FROM dbo.eCapitalTran AS ect WITH (nolock)
			     UNION ALL
			     SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
			     wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn,wMIType
			     FROM arch.vwCapitalTran AS vct WITH (nolock)
			), ChipSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,wCurrCode
			FROM cteAllCapitalTran ct
			LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
			    AND (
						(@pShowPJHold = 'Y' AND ct.wMIType = 'PJ_HOLD' )
						OR
						(@pShowStoreHoldM = 'Y' AND ct.wMIType = 'STORE_HOLD')
						OR
						( @pShowPJHold = 'N' AND @pShowStoreHoldM = 'N' )
					)
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,wCurrCode
			)
			SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				,'' as wIOUAgentCode, '' as wIOUAgentCode_Display, '' as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
				INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
			WHERE
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode
	end
	ELSE IF (@pIBType = 'S' OR @pIBType = 'G') begin
		----- 股本存卡
		with cteAllCapitalTran AS (
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM dbo.eCapitalTran AS ect WITH (nolock)
	          UNION ALL
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM arch.vwCapitalTran AS vct WITH (nolock)
	     ), StoreSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM cteAllCapitalTran ct
			LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, wCurrCode
		)

		SELECT ss.wCompNo, ss.wCageCodeIn, ss.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), ss.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, ss.wRate, ss.wSaveDate,ss.wDayIssueInterest,ss.wRemark,ss.wRefNo, ss.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,ss.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM StoreSum ss
				left join mAgent a on ss.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = ss.wCompNo
				INNER JOIN dbo.mCage mc ON ss.wCageCodeIn = mc.wCageCodeIn
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR ss.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
				AND	((@pLineGrp = '' and ss.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND round(ss.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(ss.wTranAmt,6) > 0)))
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode

	END
    
	ELSE IF (@pIBType = 'C') BEGIN
   
		----- 海外股本存卡
		;WITH cteAllCapitalTran AS (
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
	          UNION ALL
	          SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
	          wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType, wPeriodCodeIn
	          FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
	     ), StoreSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate,GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
					'' AS wRemark,'' AS wRefNo, '' AS wIOURefNo ,wCurrCode
			FROM cteAllCapitalTran ct
			LEFT JOIN mAgent ag ON ct.wAgentCodeIn = ag.wAgentCodeIn
			INNER JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wViewGrp,'') = 'R') AND (sp.wYear + sp.wMonth) <= '201909')          --2020-05-12 OP#38394, R線唔顯示2019-09或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wViewGrp,'') = N'OW線') AND (sp.wYear + sp.wMonth) <= '202001')  --2020-05-12 OP#38394, 外OW線唔顯示2020-01或之前既記錄
				AND NOT ((ISNULL(ag.wLineGrp,'') = 'F' OR ISNULL(ag.wViewGrp,'') = 'F') AND (sp.wYear + sp.wMonth) <= '202004')          --2020-05-12 OP#38394, F線唔顯示2020-04或之前既記錄
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, wCurrCode
		)

		SELECT ss.wCompNo, ss.wCageCodeIn, ss.wAgentCodeIn, @pIBType AS wType, CONVERT(DECIMAL(18,6), ss.wTranAmt) AS wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentName, c.wCName AS wCompName, mc.wCName AS wCageCName, ss.wRate, ss.wSaveDate,ss.wDayIssueInterest,ss.wRemark,ss.wRefNo, ss.wIOURefNo
				,a.wAgentCode AS wIOUAgentCode, a.wAgentCode_Display AS wIOUAgentCode_Display, a.wCName AS wIOUAgentName,ss.wCurrCode
				, '' AS wTelbCustomerID, '' AS wCustCName
			FROM StoreSum ss
				LEFT JOIN mAgent a ON ss.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN mCompany c ON c.wCompNo = ss.wCompNo
				INNER JOIN dbo.mCage mc ON ss.wCageCodeIn = mc.wCageCodeIn
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR ss.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
				AND	((@pLineGrp = '' AND ss.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND ROUND(ss.wTranAmt,6) <> 0
				AND (@pHaveInterestAcctOnly = 'N' OR (@pHaveInterestAcctOnly = 'Y' 
						AND (a.wType = 'AGENT' AND a.wStoreNoInt = 'N' AND ISNULL(a.wInternalUse,'')= '' AND ROUND(ss.wTranAmt,6) > 0)))
				AND (@pLoacation='' OR c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' OR c.wLocationGrp = @pLoacationGrp)
				AND a.wAgentCodeIn IS NOT NULL and (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
			ORDER BY a.wAgentCode

	END
	
	IF OBJECT_ID('tempdb..#exAgentList') IS NOT NULL
		DROP TABLE #exAgentList

	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn

	IF OBJECT_ID('tempdb..#ChipSum_Grp_F') IS NOT NULL
		DROP TABLE #ChipSum_Grp_F

	IF OBJECT_ID('tempdb..#sAllCapitalTran') IS NOT NULL
		DROP TABLE #sAllCapitalTran;

	IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
		DROP TABLE #sAllChipTran;
END











GO
