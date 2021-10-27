SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetRptChipCapitalTranByTypeNoInterest]
(
	/*
		exec [spq].[GetRptChipCapitalTranByType] '', 'CS', '', '', '10/01/2013', '10/21/2013', 10, '', '', 'O', 'CA',0,'macau', 'mac01','N','','N','N','N'
		exec [spq].[GetRptChipCapitalTranByType] '', 'CS', 'M', '', '02/01/2013', '10/21/2013', 10, '', '', 'O', 'CH',0,'macau', 'mac01','N','','N','N','N'
		exec [spq].[GetRptChipCapitalTranByType] '', 'CA', 'TB', '', '02/01/2013', '10/23/2016', 10, '','', '', 'O', 'CH',0,'macau', 'mac01','N','','N','N','N'
	    --2020-05-12 OP#38288 [Cage] 存碼報表增加篩選選項
		--2020-05-13_11:13:02 加上UAT &  Live差異，未Sync回Local的部分(Original UAT Updated by ACS\carey.chan 2020-04-06 16:08)
		--2020-05-20 17:07 OP#38288 Fix 搜尋類型選擇凍結存款單（@pType='H'）時增加篩選選項，類型類型也過濾問題
		--2020-12-07 OP#41854  存碼報表中加入授權人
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
	@pIsInternalUse VARCHAR(1) = 'N',
	@pIsSysTran VARCHAR(5) = 'N', ----'Y'/'N', N＝顯示非系統操作　Y＝顯示全部
	@pIncludeInactiveAccount VARCHAR(1) = 'N',
	@pDept VARCHAR(15) = '',
	@pShowPJHold		AS VARCHAR(1) = 'N',   --'Y'/'N'   'Y' = 只顯示司警凍結
	@pShowStoreHoldM	AS VARCHAR(1) = 'N'    --'Y'/'N'   'Y' = 只顯示卡錢更M
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustomerChipTran VARCHAR(1),
				@sUseArchCapitalTran VARCHAR(1),
				@sUseArchChipTran VARCHAR(1);
		
		
		SET @sTable = 'eCustomerChipTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustomerChipTran OUTPUT;	--varchar(1)

		SET @sTable = 'eCapitalTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCapitalTran OUTPUT;	--varchar(1)

		SET @sTable = 'eChipTran';
		SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchChipTran OUTPUT;	--varchar(1)

	SET @pDepositor = ISNULL(@pDepositor, '');
	SET @pIsSysTran = 'Y';--CASE WHEN ISNULL(@pIsSysTran, 'N') = '' THEN 'Y' ELSE ISNULL(@pIsSysTran, 'N') END 
	/*For DBML*/
/*
SELECT TOP 1
	c.RowID,
	c.wDate,
	c.wCurDateTime,
	c.wOrgDate,
	c.wAgentCodeIn,
	c.wCompNo,
	c.wCageCodeIn,
	CAST('wDepositor' AS NVARCHAR(30)) AS wDepositor,
	c.wRefNo,
	c.wIOURefNo,
	c.wCashChip,
	c.wNNChip,
	CAST(0 AS NUMERIC(18,6)) AS wCashChip_Num,
	c.wRemark,
	c.wSysRemark,
	c.wStatus,
	c.wLastSettleDate,
	c.wTotSetAmt_Cash,
	c.wGrpTotAmt_Cash,
	CAST('wComCName' AS NVARCHAR(30)) AS wCompCName,
	CAST('wCageCName' AS NVARCHAR(30)) AS wCageCName,
	c.wTotSetAmt_Cash AS wTotalAmount,
	CAST('wAgentCName' AS NVARCHAR(50)) AS wAgentCName,
	CAST('wUserName' AS NVARCHAR(30)) AS wUserName,
	CAST('wUsrId' AS VARCHAR(15)) AS wUsrId,
	CAST('wAgentCode_Display' AS NVARCHAR(30)) AS wAgentCode_Display,
	c.wTotSetAmt_Cash AS wTotalPendingAmount,
	c.wTotSetAmt_Cash AS wTotalSetAmt,
	c.wTranType AS wTranType,
	CAST(0 AS NUMERIC(12,6)) AS wRate,
	CAST(0 AS SMALLINT) AS wDayIssueInterest,
	c.wCurrCode,
	CAST('wTelbCustomerID' AS VARCHAR(30)) AS wTelbCustomerID,
	CAST('wStoreType' AS VARCHAR(10)) AS wStoreType,
	CAST('wIsSysTran' AS VARCHAR(1)) AS wIsSysTran,
	CAST('' AS NVARCHAR(50)) AS wDeptCName,
	CAST('wAuthByCName' AS NVARCHAR(30)) AS wAuthByCName
	FROM eChipTran c
	RETURN
--*/
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);
	
	create table #exLineGrpCompList (		
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wLineGrp NVARCHAR(10)
	)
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
	IF (@pAgentCodeIn != '') BEGIN
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
			SET @sSHRInterfaceOn = 'Y';
			INSERT INTO #sTmpLevelList
				SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')
			
		END
		ELSE BEGIN
			INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn
		END
	END

	/*
	IF @pAgentCodeIn='' BEGIN
	--	Insert into #sTmpLevelList
	--		SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', '','0','Y') 
	--		where wAgentCodeIn=wLvlAgentCodeIn

		--SELECT wAgentCodeIn 
		--	FROM mAgentLevel
		--	WHERE wEffectYearMth <= @sYearMth
		--			AND (wExpireYearMth='' OR wExpireYearMth >= @sYearMth)
		--			AND wAgentCodeIn= wLvlAgentCodeIn
		--UNION ALL
		--SELECT wAgentCodeIn
		--	FROM mAgent 
		--	WHERE wType IN ('STOREC','STORE','SYS')
	END
	*/

	IF @pLineGrp != '' BEGIN		
		INSERT INTO #exLineGrpCompList
			SELECT wCompNo, wCageCodeIn, wLineGrp		
			FROM mCompanyLineGrp
			WHERE wLineGrp=@pLineGrp And wExpireYearMth=''
				AND (@pCompNo=0 OR wCompNo=@pCompNo)
				AND (@pCageCodeIn ='' OR wCageCodeIn = @pCageCodeIn)
	END
    ----------------------------------------------------------------------------
	IF (@pReportType='CA') BEGIN

		IF (@pType = 'TB') BEGIN
			;WITH cteAllCustomerChipTran AS
			(
				SELECT RowID, wDate, wCurDateTime, wOrgDate, wAgentCodeIn, wCompNo, wCageCodeIn, wRefNo, wCashChip, wNNChip,
				wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wGrpTotAmt_Cash, wTranType, wType, wTotSetAmt_NN, wCurrCode,
				wUpdBy, wAuthBy, wCustomerRid, wIsInternal, wIsInterest, ecct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', ecct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ecct.wGuid) > 0) THEN 'N' ELSE 'Y' END
				FROM dbo.eCustomerChipTran AS ecct
				UNION ALL
				SELECT RowID, wDate, wCurDateTime, wOrgDate, wAgentCodeIn, wCompNo, wCageCodeIn, wRefNo, wCashChip, wNNChip,
				wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wGrpTotAmt_Cash, wTranType, wType, wTotSetAmt_NN, wCurrCode,
				wUpdBy, wAuthBy, wCustomerRid, wIsInternal, wIsInterest, vcct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', vcct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vcct.wGuid) > 0) THEN 'N' ELSE 'Y' END
				FROM arch.vwCustomerChipTran AS vcct WHERE @sUseArchCustomerChipTran = 'Y'
			)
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
				ct.wCurrCode, mc.wTelbCustomerID,
				ct.wStoreType,
				ct.wIsSysTran,
				ISNULL(md.wCName, '') AS wDeptCName,
				ISNULL(uu.wCName, N'') AS wAuthByCName
			FROM
				cteAllCustomerChipTran ct WITH (NOLOCK)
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
			LEFT JOIN 
				dbo.mDepartment AS md ON md.wCode = u.wDept AND md.wUserLineGrp = u.wLineGrp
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
                AND 
					wIsInterest = 'N'
			    And 
					(@pDepositor = ''  or mc.wCustCName Like '%'+@pDepositor+'%')
				AND 
					(@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)
				AND
					(@pDept = '' OR @pDept = u.wDept)
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
			Order by 
				ct.wCurDateTime DESC
		END
		ELSE
		BEGIN
			;WITH cteAllChipTran AS (
				SELECT RowID, wDate, wCurDateTime, wCashChip, wNNChip, wAgentCodeIn, wOrgDate, wCompNo, wCageCodeIn, wRefNo, wRemark,
				wSysRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wGrpTotAmt_Cash, wType, wTranType, wTotSetAmt_NN, wCurrCode,
				wUpdBy, wAuthBy, wCustomerRid, wIsInternal, wIsInterest, ect.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END
				FROM dbo.eChipTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wDate, wCurDateTime, wCashChip, wNNChip, wAgentCodeIn, wOrgDate, wCompNo, wCageCodeIn, wRefNo, wRemark,
				wSysRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wGrpTotAmt_Cash, wType, wTranType, wTotSetAmt_NN, wCurrCode,
				wUpdBy, wAuthBy, wCustomerRid, wIsInternal , wIsInterest, vct.wStoreType, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END
				FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArchChipTran = 'Y'
			)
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
				ct.wCurrCode, '' AS wTelbCustomerID,
				ct.wStoreType,
				ct.wIsSysTran,
				ISNULL(md.wCName, '') AS wDeptCName,
				ISNULL(uu.wCName, N'') AS wAuthByCName
			FROM
				cteAllChipTran ct WITH (NOLOCK)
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
			LEFT JOIN 
				#sTmpLevelList tl ON tl.wAgentCodeIn=ct.wAgentCodeIn
			LEFT JOIN 
				dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn 
			LEFT JOIN 
				#exLineGrpCompList exc ON exc.wCompNo = ct.wCompNo AND exc.wCageCodeIn = ct.wCageCodeIn AND exc.wLineGrp = a.wLineGrp
			LEFT JOIN 
				dbo.mDepartment AS md ON md.wCode = u.wDept AND md.wUserLineGrp = u.wLineGrp
			WHERE 
					(@pTranType='' OR ct.wTranType=@pTranType)
				AND	
					(@pType='' OR ct.wType=@pType)
				AND
					(@pLineGrp = '' 
						OR (@pLineGrp !='' AND a.wViewGrp = @pLineGrp)
						OR (@pLineGrp !='' AND a.wLineGrp = @pLineGrp AND exc.wCompNo IS NOT NULL)
					)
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
					wIsInterest = 'N'
				AND 
					(@pDepositor = ''  OR mc.wCustCName LIKE '%'+@pDepositor+'%')
				AND 
					(@pAgentCodeIn = '' OR tl.wAgentCodeIn IS NOT NULL)
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
				AND 
					(@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)
				AND
					(@pDept = '' OR @pDept = u.wDept)
			ORDER BY 
				ct.wCurDateTime DESC
		END
	END
	ELSE BEGIN
				;WITH cteAllCapitalTran AS (
					SELECT RowID, wDate, wCurDateTime, wOrgDate, wAgentCodeIn, wCompNo, wCageCodeIn, wRefNo, wIOURefNo, wAmount,
						   wRemark, wSysRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wType, wTranType, wRate,
						   wDayIssueInterest, wCurrCode, wUpdBy, wAuthBy, wCustomerRid, wIsInternal, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END,wMIType
					FROM dbo.eCapitalTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wDate, wCurDateTime, wOrgDate, wAgentCodeIn, wCompNo, wCageCodeIn, wRefNo, wIOURefNo, wAmount,
						   wRemark, wSysRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wType, wTranType, wRate,
						   wDayIssueInterest, wCurrCode, wUpdBy, wAuthBy, wCustomerRid, wIsInternal, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END,wMIType
					FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArchCapitalTran = 'Y'
				)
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
					ct.wTranType, ct.wRate, ct.wDayIssueInterest,ct.wCurrCode, '' AS wTelbCustomerID,
					'' AS wStoreType,
					ct.wIsSysTran,
					ISNULL(md.wCName, '') AS wDeptCName,
					ISNULL(uu.wCName, N'') AS wAuthByCName
					--------------------------------
				FROM
					cteAllCapitalTran ct WITH (NOLOCK)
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
				LEFT JOIN 
					#sTmpLevelList tl ON tl.wAgentCodeIn=ct.wAgentCodeIn
				LEFT JOIN 
					dbo.mAgentExt mae WITH (NOLOCK) ON a.wAgentCodeIn = mae.wAgentCodeIn 
				LEFT JOIN 
					dbo.mDepartment AS md ON md.wCode = u.wDept AND md.wUserLineGrp = u.wLineGrp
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
				AND 
					(@pAgentCodeIn = '' OR tl.wAgentCodeIn IS NOT NULL)
				--AND
				--	(@pIsInternalUse = 'Y' OR ISNULL(mae.wInternalUse,'') <> 'Y' OR a.wType <> 'AGENT')
				AND 
					(@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)
				AND
		            a.wAgentCodeIn IS NOT NULL --and (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
				AND
					(@pDept = '' OR @pDept = u.wDept)
                AND ( 
				         @pType <> 'H' OR --2020-05-20 17:07 OP#38288 Fix 搜尋類型選擇凍結存款單（@pType='H'）時增加篩選選項，類型類型也過濾問題
						(@pShowPJHold = 'Y' AND ct.wMIType ='PJ_HOLD' )
						OR
						(@pShowStoreHoldM = 'Y' AND ct.wMIType ='STORE_HOLD')
						OR
						( @pShowPJHold='N' AND @pShowStoreHoldM = 'N' )
					)
			ORDER BY 
				ct.wCurDateTime DESC

	END

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#exLineGrpCompList') IS NOT NULL 
		DROP TABLE #exLineGrpCompList		
END






GO
