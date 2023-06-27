SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCapitalTran_Store]

		/*
			版面: 凍結存款單管理, 月息單管理, 股本管理, 凍結借貸卡管理, B數, 電投
		*/
		@pAgentCodeIn			varchar(14),
		@pAgentCName			nvarchar(30),
		@pLineGrp				nvarchar(10),
		@pType					char(1),
		@pStatus				char(1) = '',
		@pTranType				char(2),
		@pRefNo					varchar(15),
		@pCompNo				int,
		@pCageCodeIn			VARCHAR(14),
		@pCurrCode				VARCHAR(3),
		@pLocation				VARCHAR(50),
		@pLocationGrp			VARCHAR(15),
		@pFmDate				DATETIME2 = NULL,
		@pToDate				DATETIME2 = NULL,
		@pShowStoreOutstanding	char(1),
		@pDayIssueInterest		smallint,
		@pIOUType				varchar(10),
		@pIOURefNo              VARCHAR(15) ='',
		@pDept					VARCHAR(15) = '',
		@pEstUnHoldDate			DATE = NULL,
		@pSort					varchar(200),		
		@pPageNum				int,
		@pPageSize				INT
		
AS
BEGIN
	/*
	-- added on 24/02/2021
	EXEC spq.GetCapitalTran_Store @pAgentCodeIn = '1000010317',               -- varchar(14)
                              @pAgentCName = N'',               -- nvarchar(30)
                              @pLineGrp = N'',                  -- nvarchar(10)
                              @pType = 'H',                      -- char(1)
                              @pStatus = '',                    -- char(1)
                              @pTranType = '',                  -- char(2)
                              @pRefNo = '',                     -- varchar(15)
                              @pCompNo = 0,                     -- int
                              @pCageCodeIn = '',                -- varchar(14)
                              @pCurrCode = 'HKD',                  -- varchar(3)
                              @pLocation = 'macau',                  -- varchar(50)
                              @pLocationGrp = '',               -- varchar(15)
                              @pFmDate = NULL, -- datetime2(7)
                              @pToDate = NULL, -- datetime2(7)
                              @pShowStoreOutstanding = 'N',      -- char(1)
                              @pDayIssueInterest = 0,           -- smallint
                              @pIOUType = '',                   -- varchar(10)
                              @pIOURefNo = '',                  -- varchar(15)
                              @pDept = '',                      -- varchar(15)
							  @pEstUnHoldDate = '',			-- date
                              @pSort = '|wCurDateTime_DESC|',                      -- varchar(200)
                              @pPageNum = 1,                    -- int
                              @pPageSize = 20                    -- int
	

	*/
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCapitalTran VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = ISNULL(@pFmDate, '1900-01-01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT; 	

	SET @sTable = 'eIOUTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT; 	

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = CASE WHEN @pType = 'M' THEN 'CAPITALTRAN_M_LST' 
													WHEN @pType = 'H' THEN 'CAPITALTRAN_H_LST'
													WHEN @pType = 'F' THEN 'CAPITALTRAN_F_LST'
													WHEN @pType = 'S' THEN 'CAPITALTRAN_S_LST'
												ELSE 'CAPITALTRAN_M_LST' END
                        )
    END

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, wSysRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo, wCounter, wEstUnHoldDate 
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, wSysRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo, wCounter , NULL AS wEstUnHoldDate
		FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
	),cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
	),cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wType FROM arch.vwSpecialIOUTran AS vsit
	),tResult AS (
		SELECT 		  ct.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, 
                         ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName, '') AS wDepositor, ct.wRefNo, ct.wChipCode, ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wAmount, ct.wAmount_ToNew, 
                         ct.wTotSetAmt, ct.wAmount AS wCashPendingAmount, ct.wAmountHKD, ct.wAmount_ToNewHKD, ct.wTotSetAmtHKD, ct.wAmount AS wCashPendingAmountHKD, 
                         ct.wType, ct.wMType, ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wGrpTotAmt, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, u.wCName AS wUpdByCName,
                         ct.wUpdDt, ct.wIsInternal, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURid, ct.wIOUType, ct.wIOURefNo, m.wCName AS wCompCName, 
						 a.wAgentCode,
						  --(CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
                         a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wTel, a.wAgentCode_Old, 
                         a.wAgentCode_Src, ct.wIsIncludeCredit, ct.wRate, ct.wIsVoid, ct.wVoidRid, ct.wOperateRefNo, ct.wForeignTourNo, ct.wBPlayRefNo, ct.wToken, 
                         u.wCName AS wUserName, ct.wDayIssueInterest, 
						 a.wAgentCode_Display,
						 --(CASE WHEN a.wLineGrp = 'V' THEN '('+a.wAgentCode_Old+')'+a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
						  (CASE WHEN ct.wType = 'M' THEN CAST(ctAmt.wMthInterestAmt AS NUMERIC(18, 4)) 
                         ELSE 0 END) AS wMthInterestAmt, (CASE WHEN ct.wType = 'M' THEN CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) 
                         AS wMthInterestAmtGroup, (CASE WHEN ct.wType = 'S' THEN CAST(ctAmt.wCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmt, 
                         (CASE WHEN ct.wType = 'S' THEN CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmtGroup, 
                         (CASE WHEN ct.wType = 'F' THEN CAST(ctAmt.wFreezeAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmt, 
                         (CASE WHEN ct.wType = 'F' THEN CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmtGroup, 
                         (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmt.wYellowAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmt, 
                         (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmtGroup, 
                         (CASE WHEN ct.wType = 'H' THEN CAST(ctAmt.wHoldChipAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmt, 
                         (CASE WHEN ct.wType = 'H' THEN CAST(ctAmtGroup.wHoldChipAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmtGroup, 
                         (CASE WHEN ct.wType = 'O' THEN CAST(ctAmt.wOperateAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmt, 
                         (CASE WHEN ct.wType = 'O' THEN CAST(ctAmtGroup.wOperateAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmtGroup, 

						 CASE WHEN ((ct.wType = 'M' OR ct.wType = 'H') AND ct.wTranType = 'CR' OR ct.wIsVoid = 'Y') THEN 0 
						 WHEN ct.wType = 'H' AND (ISNULL(ct.wIOURefNo,'') != '' OR ct.wIsVoid = 'Y') THEN 0 ELSE (ct.wAmount - ct.wAmount_ToNew - ct.wTotSetAmt) END AS wTotalPendingAmount,
						  
						 CAST(NULL AS VARCHAR(10)) AS wNewRefNo, uu.wCName AS wAuthCName, ct.wCustomerRid AS wCustomerRowID, ct.wFBPlayRefNo,tn.wIOUType AS wIOUTranType,
						 mc2.wCName AS wCageCName, ct.wCounter,
						 ISNULL(md.wCode, '') AS wDeptCode, ISNULL(md.wCName, '') AS wDeptCName,
						 ct.wEstUnHoldDate -- added on 24/02/2021
				FROM     cteAllCapitalTran AS ct WITH (NOLOCK) LEFT OUTER JOIN
                         dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo LEFT OUTER JOIN
                         dbo.mAgent AS a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON ct.wUpdBy = u.RowID LEFT OUTER JOIN
                         dbo.mUsr AS uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID LEFT OUTER JOIN
                             (SELECT wAgentCodeIn, wCompNo, wCurrCode, SUM(wMthInterestAmt) AS wMthInterestAmt, SUM(wCapitalAmt) AS wCapitalAmt, SUM(wFreezeAmt) 
                               AS wFreezeAmt, SUM(wYellowAmt) AS wYellowAmt, SUM(wHoldChipAmt) AS wHoldChipAmt, SUM(wOperateAmt) AS wOperateAmt
                               FROM dbo.mAgentBal
                               GROUP BY wAgentCodeIn, wCompNo, wCurrCode) AS ctAmt ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND ct.wCompNo = ctAmt.wCompNo AND
								ct.wCurrCode = ctAmt.wCurrCode LEFT OUTER JOIN
                             (SELECT mAgentBal_1.wAgentCodeIn, mc.wLocationGrp, SUM(mAgentBal_1.wMthInterestAmt) AS wMthInterestAmtGroup, SUM(mAgentBal_1.wCapitalAmt) 
                               AS wCapitalAmtGroup, SUM(mAgentBal_1.wFreezeAmt) AS wFreezeAmtGroup, SUM(mAgentBal_1.wYellowAmt) AS wYellowAmtGroup, 
                               SUM(mAgentBal_1.wHoldChipAmt) AS wHoldChipAmtGroup, SUM(mAgentBal_1.wOperateAmt) AS wOperateAmtGroup
                               FROM dbo.mAgentBal AS mAgentBal_1 INNER JOIN
                                    dbo.mCompany AS mc ON mAgentBal_1.wCompNo = mc.wCompNo
                               GROUP BY mAgentBal_1.wAgentCodeIn, mc.wLocationGrp) AS ctAmtGroup ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND 
                         ctAmtGroup.wLocationGrp = m.wLocationGrp LEFT OUTER JOIN
                         dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy LEFT OUTER JOIN
                         dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID LEFT OUTER JOIN
						 dbo.mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode LEFT OUTER JOIN
						 (
							SELECT DISTINCT wRefNo,wIOUType FROM cteAllIOUTran
							UNION ALL
							SELECT DISTINCT wRefNo,wType AS wIOUType FROM cteAllSpecialIOUTran
						 ) AS tn on tn.wRefNo = ISNULL(ct.wIOURefNo,'')
						 LEFT JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = ct.wCageCodeIn
						 LEFT JOIN dbo.mDepartment AS md ON md.wCode = u.wDept AND md.wUserLineGrp = u.wLineGrp
		  WHERE (ISNULL(@pAgentCodeIn,'')='' OR ct.wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pAgentCName,'')='' OR a.wCName = @pAgentCName)
			AND (ISNULL(@pLineGrp,'')='' OR @pLineGrp IN(a.wLineGrp, a.wViewGrp))  -- 2017-5-15 R#30577 加上LineGrp處理->加多wViewGrp
			AND (ISNULL(@pType,'')='' OR CASE WHEN ct.wType = 'C' THEN 'S' ELSE ct.wType END = @pType)
			AND (ISNULL(@pStatus,CHAR(0))=CHAR(0) OR @pStatus = ' ' OR ct.wStatus = @pStatus)
			AND (ISNULL(@pTranType,'')='' OR wTranType LIKE ('%' + RTRIM(LTRIM(@pTranType)) + '%'))
			AND (ISNULL(@pRefNo,'')='' OR ct.wRefNo = @pRefNo)
			AND (ISNULL(@pCompNo,'') = '' OR ct.wCompNo = @pCompNo)
			AND (ISNULL(@pCurrCode,'')='' OR ct.wCurrCode = @pCurrCode)
			AND (ISNULL(@pLocation,'')='' OR m.wLocation = @pLocation)
			AND (ISNULL(@pLocationGrp,'')='' OR m.wLocationGrp = @pLocationGrp)
			AND (ISNULL(@pIOUType,'') ='' OR tn.wIOUType = @pIOUType)
			AND (@pDayIssueInterest=0 OR @pDayIssueInterest = ct.wDayIssueInterest)
			AND (ct.wCurDateTime BETWEEN @pFmDate AND @pToDate OR (@pFmDate IS NULL AND @pToDate IS NULL))
			AND (ISNULL(@pIOURefNo,'')='' OR ct.wIOURefNo = @pIOURefNo)
			AND (@pCageCodeIn = '' OR @pCageCodeIn = ct.wCageCodeIn)
			AND (ISNULL(@pDept,'') = '' OR @pDept = u.wDept)
			AND ( @pEstUnHoldDate IS NULL OR @pEstUnHoldDate = ct.wEstUnHoldDate) -- added on 24/02/2021
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)

	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
	WHERE (ISNULL(@pShowStoreOutstanding,'N')='N' OR (@pShowStoreOutstanding = 'Y' AND tResult.wTotalPendingAmount > 0))
	ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
			CASE WHEN CHARINDEX('|wOrgDate_DESC|', @pSort) = 1
                 THEN wOrgDate
            END DESC ,
            CASE WHEN CHARINDEX('|wOrgDate|', @pSort) = 1
                 THEN wOrgDate
            END,
			CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) = 1
                 THEN wCurDateTime
            END DESC ,
            CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) = 1
                 THEN wCurDateTime
            END,
			CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1
                 THEN wRefNo
            END DESC ,
            CASE WHEN CHARINDEX('|wRefNo|', @pSort) = 1
                 THEN wRefNo
            END,
			CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) = 1
                 THEN wAgentCode
            END DESC ,
            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) = 1
                 THEN wAgentCode
            END,
			CASE WHEN CHARINDEX('|wAmount_DESC|', @pSort) = 1
                 THEN wAmount
            END DESC ,
            CASE WHEN CHARINDEX('|wAmount|', @pSort) = 1
                 THEN wAmount
            END,
			CASE WHEN CHARINDEX('|wDayIssueInterest_DESC|', @pSort) = 1
                 THEN wDayIssueInterest
            END DESC ,
            CASE WHEN CHARINDEX('|wDayIssueInterest|', @pSort) = 1
                 THEN wDayIssueInterest
            END,
			CASE WHEN CHARINDEX('|wDate_DESC|', @pSort) = 1
                 THEN wDate
            END DESC ,
            CASE WHEN CHARINDEX('|wDate|', @pSort) = 1
                 THEN wDate
            END, --More than one
			CASE WHEN CHARINDEX('|wOrgDate_DESC|', @pSort) > 1
                 THEN wOrgDate
            END DESC ,
            CASE WHEN CHARINDEX('|wOrgDate|', @pSort) > 1
                 THEN wOrgDate
            END,
			CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) > 1
                 THEN wCurDateTime
            END DESC ,
            CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) > 1
                 THEN wCurDateTime
            END,
			CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) > 1
                 THEN wRefNo
            END DESC ,
            CASE WHEN CHARINDEX('|wRefNo|', @pSort) > 1
                 THEN wRefNo
            END,
			CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) > 1
                 THEN wAgentCode
            END DESC ,
            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) > 1
                 THEN wAgentCode
            END,
			CASE WHEN CHARINDEX('|wAmount_DESC|', @pSort) > 1
                 THEN wAmount
            END DESC ,
            CASE WHEN CHARINDEX('|wAmount|', @pSort) > 1
                 THEN wAmount
            END,
			CASE WHEN CHARINDEX('|wDayIssueInterest_DESC|', @pSort) > 1
                 THEN wDayIssueInterest
            END DESC ,
            CASE WHEN CHARINDEX('|wDayIssueInterest|', @pSort) > 1
                 THEN wDayIssueInterest
            END,
			CASE WHEN CHARINDEX('|wDate_DESC|', @pSort) > 1
                 THEN wDate
            END DESC ,
            CASE WHEN CHARINDEX('|wDate|', @pSort) > 1
                 THEN wDate
            END

	OFFSET (@pPageNum -1) *@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END




GO
