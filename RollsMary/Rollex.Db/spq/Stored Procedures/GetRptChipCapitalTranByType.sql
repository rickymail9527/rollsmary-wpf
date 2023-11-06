CREATE PROCEDURE  [spq].[GetRptChipCapitalTranByType]
(
	/*
		exec [spq].[GetRptChipCapitalTranByType] '', 'CS', '', '', '10/01/2013', '10/21/2013', 10, '', '', 'O', 'CA'
		exec [spq].[GetRptChipCapitalTranByType] '', 'CS', 'M', '', '02/01/2013', '10/21/2013', 10, '', '', 'O', 'CH'
		exec [spq].[GetRptChipCapitalTranByType] '', 'CS', 'F', '', '02/01/2013', '10/23/2016', 10, '','', '', 'O', 'CH',0,'macau', 'mac01','N','','N'
	*/
	@pAgentCodeIn AS VARCHAR(14) = NULL,
	@pTranType AS VARCHAR(2),
	@pType	AS VARCHAR(2),
	@pLineGrp AS NVARCHAR(10),
	@pFromDate AS DATETIME,
	@pToDate AS DATETIME,
	@pCompNo AS INT,
	@pCageCodeIn AS VARCHAR(14),
	@pAgentCName AS NVARCHAR(30),
	@pCustCName AS NVARCHAR(30),
	@pStatus AS VARCHAR(2),	
	@pReportType AS VARCHAR(2), --CA=vwChipTran CH=vwCapitalTran
	@pCustomerRid AS INT = 0,
	@pLocation AS VARCHAR(50)='macau',
	@pLocationGrp VARCHAR(15)='mac01',
	@pIsInternal VARCHAR(1) = 'N',
	@pDepositor NVARCHAR(30),
	@pIsInternalUse VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON	
	SET @pDepositor = ISNULL(@pDepositor, '');
	/*For DBML*/
/*
SELECT TOP 1
	c.RowID,
	c.wCompNo,
	c.wCageCodeIn,
	c.wDate,
	c.wCurDateTime,
	c.wOrgDate,
	c.wAgentCodeIn,
	c.wDepositor,
	c.wRefNo,
	c.wRefNo AS wIOURefNo,
	c.wCashChip,
	c.wNNChip,
	c.wCashChip AS wCashChip_Num,
	c.wRemark,
	'' as wSysRemark,
	c.wStatus,
	c.wLastSettleDate,
	c.wTotSetAmt_Cash,
	c.wGrpTotAmt_Cash,
	CAST('wComCName' AS NVARCHAR(30)) AS wCompCName,
	CAST('wCageCName' AS NVARCHAR(30)) AS wCageCName,
	c.wTotSetAmt_Cash AS wTotalAmount,
	CAST('wAgentCName' AS NVARCHAR(30)) AS wAgentCName,
	CAST('wUserName' AS NVARCHAR(30)) AS wUserName,
	CAST('wUsrId' AS NVARCHAR(15)) AS wUsrId,
	CAST('wAgentCode_Display' AS NVARCHAR(30)) AS wAgentCode_Display,
	c.wTotSetAmt_Cash AS wTotalPendingAmount,
	c.wTotSetAmt_Cash AS wTotalSetAmt,
	c.wTranType AS wTranType,
	CAST(0 AS NUMERIC(12,6)) AS wRate,
	CAST(0 AS SMALLINT) AS wDayIssueInterest,
	c.wCurrCode,
	CAST('wTelbCustomerID' AS VARCHAR(20)) AS wTelbCustomerID
	FROM eChipTran c
	RETURN
*/
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);
	
    ---------------------------------------------------------------------
    Declare @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int, @sDefaultMainCageCodeIn varchar(14)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)	
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
	
	-------------------------------------------------------------------------------
    -- Get AgentLevel List
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
	And convert(date, GETDATE()) between wStartDate And wEndDate
	----
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')
			
	END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn
	END

	IF @pAgentCodeIn='' BEGIN
		Insert into #sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', '','0','Y') 
			where wAgentCodeIn=wLvlAgentCodeIn
	END
    ----------------------------------------------------------------------------
	IF (@pReportType='CA') BEGIN

		IF (@pType = 'TB') BEGIN
			SELECT
				ct.RowID, ct.wDate, ct.wCurDateTime, ct.wOrgDate, ct.wAgentCodeIn,
				ct.wCompNo, ct.wCageCodeIn,
				isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, '' as wIOURefNo, ct.wCashChip AS wCashChip, ct.wNNChip as wNNChip, 
				convert(decimal, 0) as wCashChip_Num, ct.wRemark, '' as wSysRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash as wTotSetAmt_Cash, 
				ct.wGrpTotAmt_Cash as wGrpTotAmt_Cash,
				m.wCName AS wCompCName, cg.wCName AS wCageCName,
				(ct.wCashChip + ct.wNNChip) AS wTotalAmount,
				a.wCName AS wAgentCName, 
				u.wCName AS wUserName,
				u.wUsrId,
				a.wAgentCode_Display,
				--提單, 結存一定係零
				(CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
					(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END) AS wTotalPendingAmount,
				(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN) AS wTotalSetAmt,
				ct.wTranType, convert(decimal, 0) as wRate, convert(smallint, 0) as wDayIssueInterest,
				ct.wCurrCode, mc.wTelbCustomerID
			FROM
				eCustomerChipTran ct WITH (NOLOCK)
			LEFT JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
				mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN
				mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
			INNER JOIN 
				mCustomer mc on ct.wCustomerRid=mc.RowID
			LEFT JOIN 
				dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn 
			Where 
					(@pTranType='' or ct.wTranType=@pTranType)
				And	
					(@pType='' or ct.wType=@pType)
				And
					(@pLineGrp='' or a.wLineGrp=@pLineGrp OR a.wViewGrp = @pLineGrp)
				And
					(ISNULL(@pFromDate,'')='' or ct.wCurDateTime>@pFromDate)
				And
					(ISNULL(@pToDate,'')='' or ct.wCurDateTime<@pToDate)
				And 
					(@pCompNo=0 or ct.wCompNo=@pCompNo)
				And
					(@pCageCodeIn = '' or ct.wCageCodeIn = @pCageCodeIn)
				And
					(@pAgentCName='' or mc.wCustCName like '%' + @pAgentCName + '%')
				And 
					(@pStatus='' or ct.wStatus=@pStatus)
				And 
					(@pCustCName='' or isnull(mc.wCustCName,'') Like '%' + @pCustCName + '%')
				And
					(@pCustomerRid = 0 or ct.wCustomerRid = @pCustomerRid)
				And 
					(@pAgentCodeIn = '' or mc.wAgentCodeIn = @pAgentCodeIn)
				And
					(@pLocation= '' or m.wLocation = @pLocation)
				And
					(@pLocationGrp= '' or m.wLocationGrp = @pLocationGrp)
				And 
					(@pIsInternal = 'Y' or (ct.wIsInternal = @pIsInternal /*AND a.wType = 'AGENT'*/))
			    And 
					(@pDepositor = ''  or mc.wCustCName Like '%'+@pDepositor+'%')
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
			Order by 
				ct.wCurDateTime DESC
		END
		ELSE
		BEGIN
			SELECT
				ct.RowID, ct.wDate, ct.wCurDateTime, ct.wOrgDate, ct.wAgentCodeIn,
				ct.wCompNo,  ct.wCageCodeIn,
				ISNULL(mc.wCustCName,'') AS wDepositor, ct.wRefNo, '' AS wIOURefNo, ct.wCashChip AS wCashChip, ct.wNNChip AS wNNChip, 
				CONVERT(DECIMAL, 0) AS wCashChip_Num, ct.wRemark, ct.wSysRemark AS wSysRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash AS wTotSetAmt_Cash, 
				ct.wGrpTotAmt_Cash AS wGrpTotAmt_Cash,
				m.wCName AS wCompCName, cg.wCName AS wCageCName,
				(ct.wCashChip + ct.wNNChip) AS wTotalAmount,
				a.wCName AS wAgentCName, 
				u.wCName AS wUserName,
				u.wUsrId,
				a.wAgentCode_Display,
				--提單, 結存一定係零
				(CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
					(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END) AS wTotalPendingAmount,
				(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN) AS wTotalSetAmt,
				ct.wTranType, CONVERT(DECIMAL, 0) AS wRate, CONVERT(SMALLINT, 0) AS wDayIssueInterest,
				ct.wCurrCode, '' AS wTelbCustomerID
			FROM
				eChipTran ct WITH (NOLOCK)
			LEFT JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
				mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN
				mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
			LEFT JOIN
				(SELECT 
    				wAgentCodeIn, mc2.wLocationGrp, mab.wCurrCode, SUM(wStoreCashChip) AS wTotalCashChip 
				FROM 
    				mAgentBal mab WITH (NOLOCK)
				INNER JOIN 
					mCompany mc2 ON mab.wCompNo = mc2.wCompNo
				GROUP BY wAgentCodeIn, mc2.wLocationGrp, mab.wCurrCode) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wCurrCode
			LEFT JOIN 
				mCustomer mc ON ct.wCustomerRid=mc.RowID
			INNER JOIN 
				#sTmpLevelList tl ON tl.wAgentCodeIn=ct.wAgentCodeIn
			LEFT JOIN 
				dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn 
			WHERE 
					(@pTranType='' OR ct.wTranType=@pTranType)
				AND	
					(@pType='' OR ct.wType=@pType)
				AND
					(@pLineGrp='' OR a.wLineGrp=@pLineGrp OR a.wViewGrp = @pLineGrp)
				AND
					(ISNULL(@pFromDate,'')='' OR ct.wCurDateTime>@pFromDate)
				AND
					(ISNULL(@pToDate,'')='' OR ct.wCurDateTime<@pToDate)
				AND 
					(@pCompNo=0 OR ct.wCompNo=@pCompNo)
				AND 
					(@pCageCodeIn ='' OR ct.wCageCodeIn = @pCageCodeIn)
				AND
					(@pAgentCName='' OR a.wCName LIKE '%' + @pAgentCName + '%')
				AND 
					(@pStatus='' OR ct.wStatus=@pStatus)
				AND 
					(@pCustCName='' OR ISNULL(mc.wCustCName,'') LIKE '%' + @pCustCName + '%')
				AND
					(@pLocation= '' OR m.wLocation = @pLocation)
				AND
					(@pLocationGrp= '' OR m.wLocationGrp = @pLocationGrp)
				AND 
					(@pIsInternal = 'Y' OR (ct.wIsInternal = @pIsInternal /*AND a.wType = 'AGENT'*/))
				AND 
					(@pDepositor = ''  OR mc.wCustCName LIKE '%'+@pDepositor+'%')
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
			ORDER BY 
				ct.wCurDateTime DESC
		END
	END
	ELSE BEGIN
				SELECT
					ct.RowID, ct.wDate, ct.wCurDateTime,ct.wOrgDate, ct.wAgentCodeIn,
					ct.wCompNo, ct.wCageCodeIn,
					ISNULL(mc.wCustCName,'') AS wDepositor, ct.wRefNo, ISNULL(ct.wIOURefNo,'') AS wIOURefNo, CONVERT(DECIMAL, 0) AS wCashChip, CONVERT(DECIMAL, 0) AS wNNChip,
					ct.wAmount AS wCashChip_Num, ct.wRemark, ct.wSysRemark AS SysRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt AS wTotSetAmt_Cash, wGrpTotAmt AS wGrpTotAmt_Cash,
					m.wCName AS wCompCName, cg.wCName AS wCageCName,
					CONVERT(DECIMAL, 0) AS wTotalAmount,
					a.wCName AS wAgentCName,
					u.wCName AS wUserName,
					u.wUsrId,
					a.wAgentCode_Display,					
					(CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wTotSetAmt) END) AS wTotalPendingAmount, 
					ct.wTotSetAmt AS wTotalSetAmt,
					ct.wTranType, ct.wRate, ct.wDayIssueInterest,ct.wCurrCode, '' AS wTelbCustomerID
					--------------------------------
				FROM
					eCapitalTran ct WITH (NOLOCK)
				LEFT JOIN
					mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
				LEFT JOIN
					mCage cg  WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
				LEFT JOIN
					mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN
					mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
				LEFT JOIN
					mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
				LEFT JOIN
					(SELECT
        					wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode,
							SUM(wMthInterestAmt) AS wMthInterestAmt,
							SUM(wCapitalAmt) AS wCapitalAmt,
							SUM(wFreezeAmt) AS wFreezeAmt,
							SUM(wYellowAmt) AS wYellowAmt,
							SUM(wOperateAmt) AS wOperateAmt,
							SUM(wHoldChipAmt) AS wHoldChipAmt
					 FROM
        					mAgentBal
					 GROUP BY
        					wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode
					) AS ctAmt ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCageCodeIn = ctAmt.wCageCodeIn
					 AND ct.wCurrCode = ctAmt.wCurrCode
					--LEFT JOIN
    	--				(SELECT
     --   					wAgentCodeIn, wCurrCode,
					--		SUM(wMthInterestAmt) AS wMthInterestAmtGroup,
					--		SUM(wCapitalAmt) AS wCapitalAmtGroup,
					--		SUM(wFreezeAmt) AS wFreezeAmtGroup,
					--		SUM(wYellowAmt) AS wYellowAmtGroup,
					--		SUM(wOperateAmt) AS wOperateAmtGroup,
					--		SUM(wHoldChipAmt) AS wHoldChipAmtGroup
					--	FROM
     --   					mAgentBal
					--	GROUP BY
     --   					wAgentCodeIn, wCurrCode
					--	) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCurrCode = ctAmt.wCurrCode
					LEFT JOIN
    					mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy

				LEFT JOIN 
					mCustomer mc ON ct.wCustomerRid=mc.RowID
				INNER JOIN 
					#sTmpLevelList tl ON tl.wAgentCodeIn=ct.wAgentCodeIn
				LEFT JOIN 
					dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn 
				WHERE 
					(@pTranType='' OR ct.wTranType=@pTranType)
				AND	
					(@pType='' OR ct.wType=@pType)
				AND
					(@pLineGrp='' OR a.wLineGrp=@pLineGrp
						OR a.wViewGrp = @pLineGrp		--20170505  R#30577 加上wLineGrp處理
					)
				AND
					(ISNULL(@pFromDate,'')='' OR ct.wCurDateTime>@pFromDate)
				AND
					(ISNULL(@pToDate,'')='' OR ct.wCurDateTime<@pToDate)
				AND 
					(@pCompNo=0 OR ct.wCompNo=@pCompNo)
				AND 
					(@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND
					(@pAgentCName='' OR a.wCName LIKE '%' + @pAgentCName + '%')
				AND 
					(@pStatus='' OR ct.wStatus=@pStatus)
				AND 
					(@pCustCName='' OR ISNULL(mc.wCustCName,'') LIKE '%' + @pCustCName + '%')
				AND
					(@pLocation= '' OR m.wLocation = @pLocation)
				AND
					(@pLocationGrp= '' OR m.wLocationGrp = @pLocationGrp)
				AND 
					(@pIsInternal = 'Y' OR (ct.wIsInternal = @pIsInternal /*AND a.wType = 'AGENT'*/))
				AND 
					(@pDepositor = ''  OR mc.wCustCName LIKE '%'+@pDepositor+'%')
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
			ORDER BY 
				ct.wCurDateTime DESC

	END

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList

END