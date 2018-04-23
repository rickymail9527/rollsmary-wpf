/*
	存碼現況總數表
*/
CREATE PROCEDURE [spq].[GetRptChipTranSum]
(
	/*
		exec [spq].[GetRptChipTranSum] 0, '', '', '11/30/2014', 'S', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '11/30/2013', 'I', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '02/01/2013', 'B', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '', '10/23/2017', 'F', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '', '10/23/2017', 'F', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'Y'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '12/12/2013', 'M', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 10, '1000000001', '', '2014-01-13', 'F', '', '', 'N', 'Y', 'N', 0, 'macau', 'mac01', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '1000010180', '09/01/2014', 'B', '', '', 'N', 'N', 'N', 0, 'macau', 'mac01', 'N'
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
	@pIsShowComp_F			AS CHAR(1) = 'Y' -- Special for 凍M存卡報表 顯示場館+流水帳 / 不顯示場館及流水帳
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
	Declare @sStoreNoInt varchar(1)
    --SET @pTDate = GETDATE()

	/*
	-- use for dbml
	SELECT TOP 1 cs.wCompNo,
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
		CAST('' AS NVARCHAR(30)) AS wCustCName
	FROM eCapitalTran cs 
		inner join magent a on a.wAgentCodeIn=cs.wAgentCodeIn
		inner join mCompany c on c.wCompNo = cs.wCompNo
		INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
		
	RETURN
	
	*/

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
	--select * from #sAgentCodeIn;	
	--return;
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	IF @pIBType = 'I' begin
		----- 存單
		;WITH ChipSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, 
				ISNULL(SUM(CASE WHEN ct.wTranType='CR' THEN ISNULL(ct.wCashChip,0) + ISNULL(ct.wNNChip,0) ELSE 0 END),0)/@sAmtUnit AS wSettleTranAmt,
				SUM((CASE WHEN ct.wTranType='CS' THEN ISNULL(ct.wCashChip,0) + ISNULL(ct.wNNChip,0) ELSE 0 END))/@sAmtUnit AS wTranAmt,
				CAST(0  AS DECIMAL)  AS wRate, GETDATE() AS wSaveDate, CAST (0 AS SMALLINT) AS wDayIssueInterest, '' AS wRemark, '' AS wRefNo, '' AS wIOURefNo,
				wCurrCode
			FROM eChipTran ct
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				-- and ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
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
		with ChipSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM eChipTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,wCurrCode
			)
		SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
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
			Order by a.wAgentCode
	end
	ELSE IF (@pIBType = 'TB') begin
		----- 電投客人存卡
		with CustomerChipSum as (
			select ct.wCustomerRid,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt, CAST(0  as Decimal) as wRate,getdate() as wSaveDate, cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark, '' as wRefNo, '' as wIOURefNo, wCurrCode
			FROM eCustomerChipTran ct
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
		;WITH ChipSettle AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wRefNo, '' AS wIOURefNo, ISNULL(SUM(ct.wAmount),0) AS wSettleTranAmt,wCurrCode
			FROM eCapitalTran ct
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)				
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND ct.wTranType = 'CR'
				AND	ct.wType = @pIBType
				AND (@pDayIssueInterest=' ' OR ct.wDayIssueInterest=@pDayIssueInterest)
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wRefNo,wCurrCode
		)
		,ChipSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ISNULL(ct.wAmount,0)/@sAmtUnit AS wTranAmt, ISNULL(s.wSettleTranAmt,0)/@sAmtUnit  AS wSettleTranAmt, 
				   ct.wRate,ct.wDate AS wSaveDate,ct.wDayIssueInterest AS wDayIssueInterest,ct.wRemark AS wRemark,ct.wRefNo AS wRefNo, ct.wIOURefNo,ct.wCurrCode
			FROM eCapitalTran ct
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
	ELSE IF (@pIBType = 'F') begin
		
		WITH ChipSumCS AS (
			SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode
			FROM eCapitalTran ct
			INNER JOIN mCompany c on c.wCompNo = ct.wCompNo
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
				AND ct.wTranType = 'CS'
			GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
		),ChipSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode
			FROM ChipSumCS cs
			INNER JOIN eCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode
			WHERE ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
		)
		, ChipSum_Grp AS (
			SELECT cs.wCompNo, cs.wCageCodeIn, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName, mc.wCName AS wCageCName, cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				,ma.wAgentCode as wIOUAgentCode, ma.wAgentCode_Display as wIOUAgentCode_Display, ma.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN mCompany c on c.wCompNo = cs.wCompNo
				INNER JOIN dbo.mCage mc ON cs.wCageCodeIn = mc.wCageCodeIn
				Left join eIOUTran as EIOU on EIOU.wRefNo=cs.wIOURefNo and wTranType in ('SO', 'IO', 'CIO')
				left join mAgent as ma  on EIOU.wAgentCodeIn=ma.wAgentCodeIn
			WHERE
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
		)

		SELECT * INTO #ChipSum_Grp_F FROM ChipSum_Grp


		IF @pIsShowComp_F = 'Y'
		BEGIN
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
				wCustCName
			FROM #ChipSum_Grp_F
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
				wCustCName
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
		ELSE
		BEGIN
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
				wCustCName
			FROM #ChipSum_Grp_F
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
				wCustCName
			HAVING SUM(wTranAmt) <> 0
			ORDER BY wAgentCode
		END
	

	END
	ELSE IF (@pIBType = 'H' OR @pIBType = 'O') begin
		----- 保證金卡 H,
		----- 營運卡卡 O,
			with ChipSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,wCurrCode
			FROM eCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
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
		with StoreSum as (
			select ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM eCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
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
		;WITH StoreSum AS (
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt,CAST(0  AS DECIMAL)  AS wRate,GETDATE() AS wSaveDate,CAST (0 AS SMALLINT) AS wDayIssueInterest,
					'' AS wRemark,'' AS wRefNo, '' AS wIOURefNo ,wCurrCode
			FROM eCapitalTran ct
			WHERE (@pCompNo = 0 OR ct.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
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
			ORDER BY a.wAgentCode

	END
	
	IF OBJECT_ID('tempdb..#exAgentList') IS NOT NULL
		DROP TABLE #exAgentList

	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn

	IF OBJECT_ID('tempdb..#ChipSum_Grp_F') IS NOT NULL
		DROP TABLE #ChipSum_Grp_F
END






GO


