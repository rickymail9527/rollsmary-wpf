SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVwChipCapitalTranByType]
(
	/*
		exec dbo.spqGetVwChipCapitalTranByType '', 'CS', '', '', '10/01/2013', '10/21/2013', 10, '', '', 'O', 'CA'
		exec dbo.spqGetVwChipCapitalTranByType '', 'CS', 'M', '', '02/01/2013', '10/21/2013', 10, '', '', 'O', 'CH'
		exec dbo.spqGetVwChipCapitalTranByType '', 'CS', 'F', '', '02/01/2013', '10/23/2013', 10, '', '', 'O', 'CH'
	*/
	@pAgentCodeIn as varchar(14) = null,
	@pTranType as varchar(2),
	@pType	as varchar(2),
	@pLineGrp as nvarchar(10),
	@pFromDate as datetime,
	@pToDate as datetime,
	@pCompNo as int,
	@pAgentCName as nvarchar(30),
	@pCustCName as nvarchar(30),
	@pStatus as varchar(2),	
	@pReportType as varchar(2), --CA=vwChipTran CH=vwCapitalTran
	@pCustomerRid as int = 0,
	@pLocation as varchar(50)='macau',
	@pLocationGrp varchar(15)='mac01',
	@pIsInternal VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON	
	/* For Edmx
	DECLARE @tmp TABLE (
		RowID BIGINT,
		--wCompNo INT, 
		--wCageCodeIn varchar(14), 
		wDate DATETIME,
		wCurDateTime DATETIME,
		--wShift NVARCHAR(1), 
		wOrgDate DATETIME,
		--wCounter NVARCHAR(2),
		wTranType VARCHAR(2),
		wAgentCodeIn VARCHAR(14),
		wDepositor NVARCHAR(30),
		wRefNo VARCHAR(15),
		--wChipCode varchar(10), 
		wCashChip NUMERIC(18, 4),
		wNNChip NUMERIC(18, 4),
		--wCashChip_ToNew NUMERIC(18,4), 
		--wNNChip_ToNew NUMERIC(18,4), 
		--wStoreType NVARCHAR(10), 
		--wType NVARCHAR(10), 
		wRemark NVARCHAR(500),
		wStatus NVARCHAR(2),
		--wLastSettleDate DATETIME, 
		wTotSetAmt_Cash NUMERIC(18, 4),
		--wTotSetAmt NUMERIC(18,4), 
		-- wTotSetAmt_NN NUMERIC(18,4), 
		wGrpTotAmt_Cash NUMERIC(18, 4),
		--wPeriodCodeIn varchar(14), 
		--wPrtPage INT, 
		--wPrtRow INT, 
		--wLinkRefNo varchar(15), 
		--wGuid VARCHAR(30), 
		--wUpdBy BIGINT, 
		--wUpdDt DATETIME, 
		--wIsInternal VARCHAR(1), 
		--wInterestYearMth varchar(6), 
		--wIsInterest VARCHAR(1), 
		--wAuthBy BIGINT, 
		wIOURefNo VARCHAR(15),
		wCompCName NVARCHAR(30),
		wTotalAmount NUMERIC(18, 4),
		--wAgentCode NVARCHAR(20), 
		--wAgentCode_Old NVARCHAR(20), 
		--wAgentCode_Src NVARCHAR(20), 
		wAgentCName NVARCHAR(30),
		--wAgentEName NVARCHAR(40),	
		--wUpLvlAgentCodeIn varchar(14), 
		--wAllLevelAgentCodeIn NVARCHAR(200), 
		--wLineGrp nvarchar(10), 
		--wTel NVARCHAR(150), 
		wUserName NVARCHAR(30),
		--wCashPendingAmount NUMERIC(18,4), 
		--wNNPendingAmount NUMERIC(18,4), 
		wAgentCode_Display NVARCHAR(30),
		wTotalPendingAmount NUMERIC(18, 4),
		wTotalSetAmt NUMERIC(18, 4),
		--wTotalCashChip NUMERIC(18,4), 
		--wNewRefNo varchar(15), 
		--wAuthCName NVARCHAR(30), 
		--wCustomerRowID BIGINT
		wRate NUMERIC,
		wCashChip_Num NUMERIC,
		wDayIssueInterest SMALLINT,
		wCurrCode NVARCHAR(10),
		wTelbCustomerID VARCHAR(20)
		);

	SELECT *
	FROM @tmp

	RETURN
	--*/

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
	);
	
    ---------------------------------------------------------------------
    Declare @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)	
	
	-------------------------------------------------------------------------------
    -- Get AgentLevel List
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate
	----
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,'0','Y')
			
	END
	ELSE BEGIN
		Insert into #sTmpLevelList Select @pAgentCodeIn
	END

	IF @pAgentCodeIn='' BEGIN
		Insert into #sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y', '', '','0','Y') 
			where wAgentCodeIn=wLvlAgentCodeIn
	END

	create table #exLineGrpCompList (wCompNo int)
	IF (@pLineGrp != '') BEGIN
		INSERT INTO #exLineGrpCompList(wCompNo)			
			Select wCompNo from mCompanyLineGrp Where wLineGrp=@pLineGrp And wExpireYearMth=''
	END

    ----------------------------------------------------------------------------
	IF (@pReportType='CA') BEGIN

		IF (@pType = 'TB') BEGIN
			SELECT
				ct.RowID, ct.wDate, ct.wCurDateTime, ct.wOrgDate, ct.wAgentCodeIn, 
				isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, '' as wIOURefNo, convert(decimal, ct.wCashChip) as wCashChip, convert(decimal, ct.wNNChip) as wNNChip, 
				convert(decimal, 0) as wCashChip_Num, ct.wRemark, ct.wStatus, ct.wLastSettleDate, convert(decimal, ct.wTotSetAmt_Cash) as wTotSetAmt_Cash, 
				--convert(decimal, ct.wGrpTotAmt_Cash) as wGrpTotAmt_Cash,
				convert(decimal, (CASE WHEN @pLineGrp='Q' THEN ct.wTotSetAmt_Cash ELSE ct.wGrpTotAmt_Cash END)) AS wGrpTotAmt_Cash,
				m.wCName AS wCompCName,
				convert(decimal, (ct.wCashChip + ct.wNNChip)) AS wTotalAmount,
				a.wCName AS wAgentCName, 
				u.wCName AS wUserName,
				a.wAgentCode_Display,
				--提單, 結存一定係零
				convert(decimal, (CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
					(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END)) AS wTotalPendingAmount,
				convert(decimal,(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN)) AS wTotalSetAmt,
				ct.wTranType, convert(decimal, 0) as wRate, convert(smallint, 0) as wDayIssueInterest,
				ct.wCurrCode, mc.wTelbCustomerID
			FROM
				eCustomerChipTran ct WITH (NOLOCK)
			INNER JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			INNER JOIN
				mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN
				mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
			INNER JOIN 
				mCustomer mc on ct.wCustomerRid=mc.RowID

			Where 
					(@pTranType='' or ct.wTranType=@pTranType)
				And	
					(@pType='' or ct.wType=@pType)
				And
					(@pLineGrp='' 
					OR 
					 (a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))					 
					OR 
					a.wViewGrp = @pLineGrp)
				And
					(ISNULL(@pFromDate,'')='' or ct.wCurDateTime>@pFromDate)
				And
					(ISNULL(@pToDate,'')='' or ct.wCurDateTime<@pToDate)
				And 
					(@pCompNo=0 or ct.wCompNo=@pCompNo)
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
					(@pIsInternal = 'Y' or ct.wIsInternal = @pIsInternal)
			Order by 
				ct.wCurDateTime DESC
		END
		else
		BEGIN
			SELECT
				ct.RowID, ct.wDate, ct.wCurDateTime, ct.wOrgDate, ct.wAgentCodeIn, 
				isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, '' as wIOURefNo, convert(decimal, ct.wCashChip) as wCashChip, convert(decimal, ct.wNNChip) as wNNChip, 
				convert(decimal, 0) as wCashChip_Num, ct.wRemark, ct.wStatus, ct.wLastSettleDate, convert(decimal, ct.wTotSetAmt_Cash) as wTotSetAmt_Cash, 
				--convert(decimal, ct.wGrpTotAmt_Cash) as wGrpTotAmt_Cash,
				convert(decimal, (CASE WHEN @pLineGrp='Q' THEN ct.wTotSetAmt_Cash ELSE ct.wGrpTotAmt_Cash END)) AS wGrpTotAmt_Cash,
				m.wCName AS wCompCName,
				convert(decimal, (ct.wCashChip + ct.wNNChip)) AS wTotalAmount,
				a.wCName AS wAgentCName, 
				u.wCName AS wUserName,
				a.wAgentCode_Display,
				--提單, 結存一定係零
				convert(decimal, (CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
					(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END)) AS wTotalPendingAmount,
				convert(decimal,(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN)) AS wTotalSetAmt,
				ct.wTranType, convert(decimal, 0) as wRate, convert(smallint, 0) as wDayIssueInterest,
				ct.wCurrCode, '' as wTelbCustomerID
			FROM
				eChipTran ct WITH (NOLOCK)
			INNER JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			INNER JOIN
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
				mCustomer mc on ct.wCustomerRid=mc.RowID
			INNER JOIN 
				#sTmpLevelList tl on tl.wAgentCodeIn=ct.wAgentCodeIn

			Where 
					(@pTranType='' or ct.wTranType=@pTranType)
				And	
					(@pType='' or ct.wType=@pType)
				And
					(@pLineGrp='' 
					OR 
					 (a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))					
					OR
					 a.wViewGrp = @pLineGrp)
				And
					(ISNULL(@pFromDate,'')='' or ct.wCurDateTime>@pFromDate)
				And
					(ISNULL(@pToDate,'')='' or ct.wCurDateTime<@pToDate)
				And 
					(@pCompNo=0 or ct.wCompNo=@pCompNo)
				And
					(@pAgentCName='' or a.wCName like '%' + @pAgentCName + '%')
				And 
					(@pStatus='' or ct.wStatus=@pStatus)
				And 
					(@pCustCName='' or isnull(mc.wCustCName,'') Like '%' + @pCustCName + '%')
				And
					(@pLocation= '' or m.wLocation = @pLocation)
				And
					(@pLocationGrp= '' or m.wLocationGrp = @pLocationGrp)
				And 
					(@pIsInternal = 'Y' or ct.wIsInternal = @pIsInternal)
			Order by 
				ct.wCurDateTime DESC
		END
	END
	ELSE BEGIN
				SELECT
					ct.RowID, ct.wDate, ct.wCurDateTime,ct.wOrgDate, ct.wAgentCodeIn, 
					isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, isnull(ct.wIOURefNo,'') as wIOURefNo, convert(decimal, 0) as wCashChip, convert(decimal, 0) as wNNChip,
					ct.wAmount as wCashChip_Num, ct.wRemark,ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt as wTotSetAmt_Cash, wGrpTotAmt as wGrpTotAmt_Cash,
					m.wCName AS wCompCName,
					convert(decimal, 0) AS wTotalAmount,
					a.wCName AS wAgentCName,
					u.wCName AS wUserName,
					a.wAgentCode_Display,					
					(CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wTotSetAmt) END) as wTotalPendingAmount, 
					ct.wTotSetAmt as wTotalSetAmt,
					ct.wTranType, ct.wRate, ct.wDayIssueInterest,ct.wCurrCode, '' as wTelbCustomerID
					--------------------------------
				FROM
					eCapitalTran ct WITH (NOLOCK)
				INNER JOIN
					mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
				INNER JOIN
					mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN
					mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
				LEFT JOIN
					mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
				LEFT JOIN
					(SELECT
        					wAgentCodeIn, wCompNo, wCurrCode,
							SUM(wMthInterestAmt) AS wMthInterestAmt,
							SUM(wCapitalAmt) AS wCapitalAmt,
							SUM(wFreezeAmt) AS wFreezeAmt,
							SUM(wYellowAmt) AS wYellowAmt,
							SUM(wOperateAmt) AS wOperateAmt,
							SUM(wHoldChipAmt) AS wHoldChipAmt
					 FROM
        					mAgentBal
					 GROUP BY
        					wAgentCodeIn, wCompNo, wCurrCode
					) AS ctAmt ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode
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
					mCustomer mc on ct.wCustomerRid=mc.RowID
				INNER JOIN 
				#sTmpLevelList tl on tl.wAgentCodeIn=ct.wAgentCodeIn
				Where 
					(@pTranType='' or ct.wTranType=@pTranType)
				And	
					(@pType='' or ct.wType=@pType)
				And
					(@pLineGrp='' 
					OR 
					 (a.wLineGrp = @pLineGrp And ct.wCompNo In (Select wCompNo FROM #exLineGrpCompList))					
					OR
					 a.wViewGrp = @pLineGrp)
				And
					(ISNULL(@pFromDate,'')='' or ct.wCurDateTime>@pFromDate)
				And
					(ISNULL(@pToDate,'')='' or ct.wCurDateTime<@pToDate)
				And 
					(@pCompNo=0 or ct.wCompNo=@pCompNo)
				And
					(@pAgentCName='' or a.wCName like '%' + @pAgentCName + '%')
				And 
					(@pStatus='' or ct.wStatus=@pStatus)
				And 
					(@pCustCName='' or isnull(mc.wCustCName,'') Like '%' + @pCustCName + '%')
				And
					(@pLocation= '' or m.wLocation = @pLocation)
				And
					(@pLocationGrp= '' or m.wLocationGrp = @pLocationGrp)
				And 
					(@pIsInternal = 'Y' or ct.wIsInternal = @pIsInternal)
			Order by 
				ct.wCurDateTime DESC

	END

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList

END



GO
