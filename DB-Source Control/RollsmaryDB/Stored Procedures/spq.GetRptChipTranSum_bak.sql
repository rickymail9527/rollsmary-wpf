SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼現況總數表
*/
CREATE PROCEDURE [spq].[GetRptChipTranSum_bak]
(
	/*
		exec [spq].[GetRptChipTranSum] 0, '', '11/30/2014', 'S', '', '', 'N', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '', '11/30/2013', 'I', '', '', 'N', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '', '02/01/2013', 'B', '', '', 'N', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 0, '', '10/23/2013', 'F', '', '', 'N', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '', '12/12/2013', 'M', '', '', 'N', 'N', 'N'
		exec [spq].[GetRptChipTranSum] 10, '', '2014-01-13', 'F', '', '', 'N', 'Y', 'N'
		exec [spq].[GetRptChipTranSum] 0, '1000010180', '09/01/2014', 'B', '', '', 'N', 'N', 'N'
	*/
	@pCompNo		AS	INT,
	@pAgentCodeIn 	AS varchar(14),
	@pTDate			AS  DATETIME,
	@pIBType		AS	VARCHAR(5),
	@pLineGrp 		AS nvarchar(10),
	@pDayIssueInterest AS VARCHAR(5),
    @pIsInternal	AS  VARCHAR(1) = 'N', --'Y' or 'N'
	@pShowSubAgent as varchar(1) ='N', --'Y' or 'N'
	@pHaveInterestAcctOnly varchar(1) = 'N', --'Y' or 'N' (if 'Y', skip all mAgent-wInternalUse='Y', 負數及不收息之戶口)
	@pCustomerRid AS INT = 0,
	@pLoacation		AS  VARCHAR(50)='macau',
	@pLoacationGrp		AS  VARCHAR(15)='mac01'
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
	Declare @sStoreNoInt varchar(1)
    --SET @pTDate = GETDATE()
/*
	-- use for dbml
	SELECT top 1 cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wAmount as wTranAmt,
		  a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, getdate() as wSaveDate,cs.wDayIssueInterest,cs.wRemark,
		  cs.wRefNo, cs.wIOURefNo
		  ,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName, cs.wCurrCode
		  , CAST('' AS VARCHAR(25)) as wTelbCustomerID,  CAST('' AS NVARCHAR(30)) as wCustCName
	FROM eCapitalTran cs 
		inner join magent a on a.wAgentCodeIn=cs.wAgentCodeIn
		inner join mCompany c on c.wCompNo = cs.wCompNo;return
*/	
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

	--------------------------------------------------------------------------------
	-- Set @sStoreNoInt = (CASE WHEN @pHaveInterestAcctOnly ='Y' THEN 'N' ELSE '' END)
	--------------------------------------------------------------------------------
	create table #exAgentList (rAgentCodeIn varchar(14))
	INSERT INTO #exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);
	
	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
    )
    
    IF ISNULL(@pAgentCodeIn, '') != '' BEGIN
	    DECLARE @sYearMth varchar(6)
        
        SELECT @sYearMth = CAST(YEAR(@pTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@pTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@pTDate) AS VARCHAR(2))      
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or @pShowSubAgent ='Y' BEGIN
    		INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn, '0', 'Y')
	   	END
		ELSE BEGIN			
			INSERT INTO #sAgentCodeIn SELECT @pAgentCodeIn
		END
    END

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
		wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wType, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wTranType, wDayIssueInterest, wCurrCode,
		wAmount, wRate, wIOURefNo, wRemark, wDate, wIOUType
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllCapitalTran
	FROM cteAllCapitalTran ct WITH (nolock)
	WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)		
	AND ct.wCurDateTime <= @pTDate
	AND	ct.wType = @pIBType
	AND (@pAgentCodeIn ='' OR wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))	

	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wAgentCodeIn, wTranType, wCashChip, wNNChip, wCurrCode 
		FROM arch.vwChipTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllChipTran
	FROM cteAllChipTran ct WITH (nolock)
	WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
	AND (@pCompNo = 0 or ct.wCompNo = @pCompNo)
	AND	ct.wCurDateTime <= @pTDate
	AND	ct.wType = @pIBType
	AND (@pAgentCodeIn ='' OR ct.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
	--select * from #sAgentCodeIn;	
	--return;
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	if @pIBType = 'I' begin
		----- 存單
		;with ChipSum as (
			select ct.wCompNo, ct.wAgentCodeIn, 
				isnull(sum(CASE WHEN ct.wTranType='CR' THEN isnull(ct.wCashChip,0) + isnull(ct.wNNChip,0) ELSE 0 END),0)/@sAmtUnit as wSettleTranAmt,
				sum((CASE WHEN ct.wTranType='CS' THEN isnull(ct.wCashChip,0) + isnull(ct.wNNChip,0) ELSE 0 END))/@sAmtUnit as wTranAmt,
				CAST(0  as Decimal)  as wRate, getdate() as wSaveDate, cast (0 as smallint) as wDayIssueInterest, '' as wRemark, '' as wRefNo, '' as wIOURefNo,
				wCurrCode
			FROM #sAllChipTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				-- and ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn,wCurrCode
		)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), (cs.wTranAmt- cs.wSettleTranAmt)) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND -- remark at 2013/07/24 because some type is empty or other
				--((@pAgentCodeIn ='' OR cs.wAgentCodeIn = @pAgentCodeIn OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				--or (@pShowSubAgent = 'Y' and a.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))) 
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))

				--(SELECT wAgentCodein FROM mAgentLevel  where 
				--wLvlAgentCodeIn = @pAgentCodeIn and  (isNull(wExpireYearMth,'') = '') 
				--and wAgentCodeIn <> @pAgentCodeIn group by wAgentCodein) ))
				
				AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				--AND NOT (@pLineGrp = '' AND cs.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND round((cs.wTranAmt- cs.wSettleTranAmt),6) <> 0
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode	
	end
	else if (@pIBType = 'B') begin
		----- 存卡
		with ChipSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wCashChip + ct.wNNChip, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM #sAllChipTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn,wCurrCode
			)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
				--(SELECT wAgentCodein FROM mAgentLevel  where 
				--wLvlAgentCodeIn = @pAgentCodeIn and  (isNull(wExpireYearMth,'') = '') 
				--and wAgentCodeIn <> @pAgentCodeIn group by wAgentCodein) ))
				AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode
	end
	else if (@pIBType = 'TB') begin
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
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCustomerRid, ct.wCurrCode
			)
		SELECT 0 as wCompNo, mc.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), cs.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, '' as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				,mc.wTelbCustomerID, mc.wCustCName
			FROM CustomerChipSum cs
				left join mCustomer mc on mc.RowID = cs.wCustomerRid
				left join mAgent a on mc.wAgentCodeIn = a.wAgentCodeIn
				--inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE 
				(@pCustomerRid = 0 OR cs.wCustomerRid = @pCustomerRid)
				AND (@pAgentCodeIn = '' or mc.wAgentCodeIn = @pAgentCodeIn)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
			Order by mc.wTelbCustomerID
	end
	else if (@pIBType = 'M') begin
		----- 月息存單
		;with ChipSettle as (
			select ct.wCompNo, ct.wAgentCodeIn, ct.wRefNo, '' as wIOURefNo, isnull(sum(ct.wAmount),0) as wSettleTranAmt,wCurrCode
			FROM #sAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)				
				AND	ct.wCurDateTime <= @pTDate
				AND ct.wTranType = 'CR'
				AND	ct.wType = @pIBType
				AND (@pDayIssueInterest=' ' or ct.wDayIssueInterest=@pDayIssueInterest)
			Group by ct.wCompNo, ct.wAgentCodeIn, ct.wRefNo,wCurrCode
		)
		,ChipSum as (
			select ct.wCompNo, ct.wAgentCodeIn, isnull(ct.wAmount,0)/@sAmtUnit as wTranAmt, isnull(s.wSettleTranAmt,0)/@sAmtUnit  as wSettleTranAmt, 
				   ct.wRate,ct.wDate as wSaveDate,ct.wDayIssueInterest as wDayIssueInterest,ct.wRemark as wRemark,ct.wRefNo as wRefNo, ct.wIOURefNo,ct.wCurrCode
			FROM #sAllCapitalTran ct
				Left Join ChipSettle s on s.wCompNo=ct.wCompNo And s.wAgentCodeIn=ct.wAgentCodeIn And s.wRefNo=ct.wRefNo
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)				
				AND	ct.wCurDateTime <= @pTDate
				AND ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
				AND (@pDayIssueInterest=' ' or ct.wDayIssueInterest=@pDayIssueInterest)			
		)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), (cs.wTranAmt- cs.wSettleTranAmt)) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				--(SELECT wAgentCodein FROM mAgentLevel  where 
				--wLvlAgentCodeIn = @pAgentCodeIn and  (isNull(wExpireYearMth,'') = '') 
				--and wAgentCodeIn <> @pAgentCodeIn group by wAgentCodein) ))
				AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList))
					 OR a.wLineGrp = @pLineGrp)
				--AND NOT (@pLineGrp = '' AND cs.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND round((cs.wTranAmt- cs.wSettleTranAmt),6) <> 0
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode
	end
	else if (@pIBType = 'F') begin
		----- 凍M存卡
		--with ChipSum as (
		--	select ct.wCompNo, ct.wAgentCodeIn,
		--		SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
		--			isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
		--			'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,wCurrCode
		--	FROM eCapitalTran ct
		--	WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
		--		AND	ct.wCurDateTime <= @pTDate
		--		AND	ct.wType = @pIBType
		--	GROUP BY ct.wCompNo, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,wCurrCode
		--)
		--, ChipSum_Grp AS (
		--	SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
		--		a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
		--		cs.wRefNo, cs.wIOURefNo
		--		,ma.wAgentCode as wIOUAgentCode, ma.wAgentCode_Display as wIOUAgentCode_Display, ma.wCName as wIOUAgentName,cs.wCurrCode
		--		, '' as wTelbCustomerID, '' as wCustCName
		--	FROM ChipSum cs
		--		left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
		--		inner join mCompany c on c.wCompNo = cs.wCompNo
		--		Left join eIOUTran as EIOU on EIOU.wRefNo=cs.wIOURefNo and wTranType in ('SO', 'IO', 'CIO')
		--		left join mAgent as ma  on EIOU.wAgentCodeIn=ma.wAgentCodeIn
		--	WHERE
		--		(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
		--		AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
		--		AND round(cs.wTranAmt,6) <> 0
		--		And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
		--				And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
		--		AND (@pLoacation='' or c.wLocation= @pLoacation)
		--		AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
		--)

		WITH ChipSumCS AS (
			SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode
			FROM #sAllCapitalTran ct
			INNER JOIN mCompany c on c.wCompNo = ct.wCompNo
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
				AND ct.wTranType = 'CS'
			GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
		),ChipSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,ct.wCurrCode
			FROM ChipSumCS cs
			INNER JOIN #sAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode
			WHERE ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
		)
		, ChipSum_Grp AS (
			SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				,ma.wAgentCode as wIOUAgentCode, ma.wAgentCode_Display as wIOUAgentCode_Display, ma.wCName as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN mCompany c on c.wCompNo = cs.wCompNo
				Left join eIOUTran as EIOU on EIOU.wRefNo=cs.wIOURefNo and wTranType in ('SO', 'IO', 'CIO')
				left join mAgent as ma  on EIOU.wAgentCodeIn=ma.wAgentCodeIn
			WHERE
				(@pAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))
				AND	(@pLineGrp = '' OR a.wLineGrp = @pLineGrp)
				AND round(cs.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(cs.wTranAmt,6) > 0)))
		)


	SELECT 0 AS wCompNo,
		wAgentCodeIn,
		wType,
		SUM(wTranAmt) AS wTranAmt,
		wAgentCode,
		wAgentCode_Display,
		wAgentName,
		'' AS wCompName,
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
	FROM ChipSum_Grp
	GROUP BY wAgentCodeIn,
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

	end
	else if (@pIBType = 'H' or @pIBType = 'O') begin
		----- 保證金卡 H,
		----- 營運卡卡 O,
			with ChipSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate, getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, ct.wIOUType, ct.wIOURefNo ,wCurrCode
			FROM #sAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,wCurrCode
			)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,cs.wRate, cs.wSaveDate,cs.wDayIssueInterest,cs.wRemark,
				cs.wRefNo, cs.wIOURefNo
				--,ma.wAgentCode as wIOUAgentCode, ma.wAgentCode_Display as wIOUAgentCode_Display, ma.wCName as wIOUAgentName
				,'' as wIOUAgentCode, '' as wIOUAgentCode_Display, '' as wIOUAgentName,cs.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM ChipSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
				--Left join eIOUTran as EIOU on EIOU.wRefNo=cs.wIOURefNo and wTranType in ('SO', 'IO', 'CIO')
				--left join mAgent as ma  on EIOU.wAgentCodeIn=ma.wAgentCodeIn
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
	else if (@pIBType = 'S') begin
		----- 股本存卡
		with StoreSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM #sAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn,wCurrCode
			)


		SELECT ss.wCompNo, ss.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), ss.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,ss.wRate, ss.wSaveDate,ss.wDayIssueInterest,ss.wRemark,ss.wRefNo, ss.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,ss.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM StoreSum ss
				left join mAgent a on ss.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = ss.wCompNo
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR ss.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
				--(SELECT wAgentCodein FROM mAgentLevel  where 
				--wLvlAgentCodeIn = @pAgentCodeIn and  (isNull(wExpireYearMth,'') = '') 
				--and wAgentCodeIn <> @pAgentCodeIn group by wAgentCodein) ))
				AND	((@pLineGrp = '' and ss.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND round(ss.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(ss.wTranAmt,6) > 0)))
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode

	END
    
	else if (@pIBType = 'C') BEGIN
   
		----- 海外股本存卡
		;WITH StoreSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt,CAST(0  as Decimal)  as wRate,getdate() as wSaveDate,cast (0 as smallint) as wDayIssueInterest,
					'' as wRemark,'' as wRefNo, '' as wIOURefNo ,wCurrCode
			FROM #sAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
			GROUP BY ct.wCompNo, ct.wAgentCodeIn,wCurrCode
			)


		SELECT ss.wCompNo, ss.wAgentCodeIn, @pIBType as wType, convert(decimal(18,6), ss.wTranAmt) as wTranAmt,
				a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, c.wCName as wCompName,ss.wRate, ss.wSaveDate,ss.wDayIssueInterest,ss.wRemark,ss.wRefNo, ss.wIOURefNo
				,a.wAgentCode as wIOUAgentCode, a.wAgentCode_Display as wIOUAgentCode_Display, a.wCName as wIOUAgentName,ss.wCurrCode
				, '' as wTelbCustomerID, '' as wCustCName
			FROM StoreSum ss
				left join mAgent a on ss.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = ss.wCompNo
			WHERE -- (a.wType in ('Agent','STORE','STOREC')) AND  -- remark at 2013/07/24 because some type is empty or other
				(@pAgentCodeIn ='' OR ss.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn))				
				--(SELECT wAgentCodein FROM mAgentLevel  where 
				--wLvlAgentCodeIn = @pAgentCodeIn and  (isNull(wExpireYearMth,'') = '') 
				--and wAgentCodeIn <> @pAgentCodeIn group by wAgentCodein) ))
				AND	((@pLineGrp = '' and ss.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
				AND round(ss.wTranAmt,6) <> 0
				And (@pHaveInterestAcctOnly = 'N' Or (@pHaveInterestAcctOnly = 'Y' 
						And (a.wType = 'AGENT' And a.wStoreNoInt = 'N' And isnull(a.wInternalUse,'')= '' And round(ss.wTranAmt,6) > 0)))
				AND (@pLoacation='' or c.wLocation= @pLoacation)
				AND (@pLoacationGrp = '' or c.wLocationGrp = @pLoacationGrp)
			Order by a.wAgentCode

	end
	--else if (@pIBType = 'Y') begin
	--	----- 食貨存卡
	--end
	
	IF OBJECT_ID('tempdb..#exAgentList') IS NOT NULL
		DROP TABLE #exAgentList

	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn

	IF OBJECT_ID('tempdb..#sAllCapitalTran') IS NOT NULL
		DROP TABLE #sAllCapitalTran;
END






GO
