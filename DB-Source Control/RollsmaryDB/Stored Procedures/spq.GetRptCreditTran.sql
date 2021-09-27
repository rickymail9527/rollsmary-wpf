SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸批額報表
*/
CREATE PROCEDURE [spq].[GetRptCreditTran] (
    -- exec [dbo].[spqCreditTranReport] @pAgentCodeIn=N'',@pIncludeAll=N'',@pUcredit=0,@pUcreditShare=0,@pShareCredit=0,@pMthInt=0,@pCompNo=0,@pType=N'A',@pLineGrp=N'',@pCashLoan=0,@pYellowCredit=0,@pForeignCredit=0,@pIncludeDownLine=N'N',@pDirectCreditAcc='',@pSearchType=N'',@pFDate='2015-01-01 00:00:00',@pTDate='2017-09-25 10:00:10', @pForeignCapital=0
    --exec spqCreditTranReport N'1000010209',N'Y',0,0,0,0,0,N'A','',0,0,0,'N','N','','2012-01-01','2014-08-09'
    --exec spq.GetRptCreditTran N'',N'Y',0,0,0,0,0, N'A','',0,0,0,'N', 'N','N', '','2015-10-01','2016-11-16', 0,'Y','N','N'
    @pAgentCodeIn		    VARCHAR(14) = '',
    @pIncludeAll		    VARCHAR(1),  --Y for 所有記錄,O for 有效
    @pUcredit			    NUMERIC(18, 4),
    @pUcreditShare		    NUMERIC(18, 4),
    @pShareCredit		    NUMERIC(18, 4),
    @pMthInt			    NUMERIC(18, 4),
    @pCompNo			    INT,
    @pType			    VARCHAR(1),  --A for all ,C for 可簽額,U for U可簽額, S for 股本, P for 海外股本, M for 月息 , L for 現金貸款,Y for 營運貸款,F for 海外貸款
    @pLineGrp			    NVARCHAR(10),
    @pCashLoan			    NUMERIC(18, 4),
    @pYellowCredit		    NUMERIC(18, 4),
    @pForeignCredit		    NUMERIC(18, 4),
	@pPokerCredit		    NUMERIC(18, 4),
    @pIncludeDownLine	    VARCHAR(1),  --Y = 包所以下線 N= 之顯示自己
    @pDirectCreditAcc	    VARCHAR(1),  --Y = 只顯示公司授信戶口
    @pIsLvl2Credit		    VARCHAR(1),  -- Y = 只顯示二級授信
    @pSearchType		    VARCHAR(15), -- '' for All, 'IncreaseAmt' for 加額,'DecreaseAmt' for 減額,'StopM' for 停M,'CancelStopM' for 取消停M
    @pFDate			    DATETIME2,
    @pTDate			    DATETIME2,
    @pForeignCapital	    NUMERIC(18, 4),
    @pDisplayInactiveAccount VARCHAR(1),  --Y = 顯示不活躍戶口
    @pDeductFreezeM		    VARCHAR(1),  --Y = 扣除凍結數
    @pNoBadDebts		    VARCHAR(1)	  --Y = 不顯示壊賬戶口
)
AS

BEGIN
    SET NOCOUNT ON;

    --dbml
	/*
    DECLARE @rtn TABLE (
    wAgentCode				NVARCHAR(40),
    wAgentCode_Display		NVARCHAR(60),
    wCName					NVARCHAR(60),
    wTel					NVARCHAR(300),
    wIDNo					VARCHAR(50),
    CompanyName				NVARCHAR(60),
    wType					VARCHAR(10),
    wCreditDay				INT		    NOT NULL,
    wCreditAmt				NUMERIC(18, 4),
    wCreditAmtDiff			NUMERIC(18, 4),
    wCapitalAmt				NUMERIC(18, 4),
    wCapitalAmtDiff			NUMERIC(18, 4),
    wCashLoanAmt			NUMERIC(18, 4),
    wCashLoanAmtDiff			NUMERIC(18, 4),
    wCreditCapitalAmt		NUMERIC(18, 4),
    wCreditCapitalAmtDiff		NUMERIC(18, 4),
    wCreditAmtYellow			NUMERIC(18, 4),
    wCreditAmtYellowDiff		NUMERIC(18, 4),
    wCreditAmtForeign		NUMERIC(18, 4),
    wCreditAmtForeignDiff		NUMERIC(18, 4),
    wRemark				NVARCHAR(1000),
    wURemark				VARCHAR(20),
    wPercent				NUMERIC(18, 4),
    CreateDate				VARCHAR(10),
    wStatus				NVARCHAR(10),
    wLineGrp				NVARCHAR(10),
    wMasterCasinoCreditAmt	NUMERIC(18, 4),
    wMasterCasinoCreditAmtDiff NUMERIC(18, 4),
    wMthInterestAmt			NUMERIC(18, 6),
    wUpdDt					DATETIME2(7),
    wUpdateUser				NVARCHAR(60),
    wUsrId					VARCHAR(15),
    wCurrCode				VARCHAR(3),
    wForeignCapitalAmt		NUMERIC(18, 4),
    wForeignCapitalAmtDiff	NUMERIC(18, 4),
    wPokerCreditAmt			NUMERIC(18, 4),
    wPokerCreditAmtDiff		NUMERIC(18, 4),
	wRealOutstanding_Sum	NUMERIC(18, 4)
    );
    SELECT * FROM @rtn;
    RETURN;
	--*/

    SET @pDisplayInactiveAccount = CASE WHEN @pDisplayInactiveAccount = '' THEN 'N' ELSE @pDisplayInactiveAccount END;
    SET @pDeductFreezeM = CASE WHEN @pDeductFreezeM = '' THEN 'N' ELSE @pDeductFreezeM END;
    SET @pNoBadDebts = CASE WHEN @pNoBadDebts = '' THEN 'N' ELSE @pNoBadDebts END;

    DECLARE @rate DECIMAL;

    SET @rate = 10000;
		

    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------
    DECLARE @sExcludeLineGrp AS TABLE (wLineGrp NVARCHAR(10) PRIMARY KEY);

    INSERT INTO @sExcludeLineGrp (wLineGrp)
    SELECT wLineGrp
    FROM mCompanyLineGrp clg
    WHERE (   wLineGrp != ''
		    AND clg.wExpireYearMth = ''
		    AND wHaveCounter IN (1, -2)
		)
    GROUP BY wLineGrp;

    -- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
    DELETE FROM @sExcludeLineGrp WHERE wLineGrp IN ('Q', 'R');

    -- P當外線
    IF (SELECT COUNT(*)FROM @sExcludeLineGrp WHERE wLineGrp = 'P') = 0
    BEGIN
	   INSERT INTO @sExcludeLineGrp (wLineGrp) SELECT 'P';
    END;

    CREATE TABLE #sAgentGrouping (
	   wAgentCodeIn    VARCHAR(14) NOT NULL,
	   wLvlAgentCodeIn VARCHAR(14) NOT NULL UNIQUE
									(
									    wAgentCodeIn,
									    wLvlAgentCodeIn
									)
    );
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping
    ON #sAgentGrouping (wAgentCodeIn);

    CREATE TABLE #sAgentFilter (
	   wAgentCodeIn VARCHAR(14) PRIMARY KEY NOT NULL,
	   wAgentLevel	 INT,
	   wIsShareGrp	 CHAR(1),
	   wType		 VARCHAR(50),
	   wStatus	 CHAR(1)
    );

    CREATE TABLE #sFinalAgentFilter (
	   wAgentCodeIn VARCHAR(14) PRIMARY KEY NOT NULL,
	   wAgentLevel	 INT,
	   wIsShareGrp	 CHAR(1),
	   wType		 VARCHAR(50),
	   wStatus	 CHAR(1)
    );

    -- Temp use, for filter out 直接授信 & LineGrp
    INSERT INTO #sAgentFilter (   wAgentCodeIn,
						    wAgentLevel,
						    wIsShareGrp,
						    wType,
						    wStatus
						)
    SELECT
	   wAgentCodeIn,
	   a.wAgentLevel,
	   a.wIsShareGrp,
	   a.wType,
	   a.wStatus
    FROM mAgent a
    LEFT JOIN @sExcludeLineGrp filLineGrp ON a.wLineGrp = filLineGrp.wLineGrp
    WHERE wAgentLevel != 1
		AND (   @pDirectCreditAcc != 'Y'
			   OR ISNULL(wIsDirectCreditAcc, 'N') = 'Y'
		    ) -- WHEN 'Y', only takes wIsDirectCreditAcc
		AND filLineGrp.wLineGrp IS NULL;

    -- ★1.直接信貸 + 代理/股東線/全部  [有戶口/沒戶口] 
    IF @pDirectCreditAcc = 'Y'
    BEGIN
	   ----直接授信 = 自己加非直接授信下線 ----------------------------------------						
	   -- ★1.1 直接信貸 + 代理/股東線/全部  【沒戶口】
	   IF @pAgentCodeIn = ''
	   BEGIN
		  WITH cteDirectAgent AS
		  (
			 SELECT
				wAgentCodeIn = a.wAgentCodeIn,
				a.wAgentLevel
			 FROM mAgent a
			 INNER JOIN #sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			 WHERE ISNULL(a.wIsShareGrp, 'N') != 'Y'
				  AND a.wAgentLevel > 2
				  AND a.wType = 'AGENT'
				  AND a.wStatus = 'A'
		  ),
			  cteDirectCreditLevel AS
		  (
			 SELECT
				al.wAgentCodeIn,
				wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			 FROM dbo.mAgentLevel al
			 INNER JOIN cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			 WHERE al.wExpireYearMth = ''
			 GROUP BY al.wAgentCodeIn
		  )
		  INSERT INTO #sAgentGrouping (   wAgentCodeIn,
								    wLvlAgentCodeIn
								)
		  SELECT
			 dcal.wAgentCodeIn,
			 wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		  FROM cteDirectCreditLevel dcal
		  INNER JOIN dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn
									AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		  --INNER JOIN
		  --	#sAgentFilter filDirectCredit ON dcal.wAgentCodeIn = filDirectCredit.wAgentCodeIn 	
		  WHERE al.wExpireYearMth = ''
		  GROUP BY dcal.wAgentCodeIn,
				 al.wLvlAgentCodeIn;
	   END;
	   ELSE
	   BEGIN
		  ---★1.2 直接信貸 + 代理/股東線/全部 + 戶口   															   
		  ;WITH cteDirectAgent AS
		   (
			  SELECT
				 wAgentCodeIn = al.wAgentCodeIn,
				 wAgentLevel = MAX(filDirectCredit.wAgentLevel)
			  FROM mAgentLevel al
			  INNER JOIN #sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
			  WHERE al.wExpireYearMth = ''
				   AND al.wLvlAgentCodeIn = @pAgentCodeIn
			  GROUP BY al.wAgentCodeIn
		   ),
			   cteDirectCreditLevel AS
		   (
			  SELECT
				 al.wAgentCodeIn,
				 wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			  FROM dbo.mAgentLevel al
			  INNER JOIN cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			  WHERE al.wExpireYearMth = ''
			  GROUP BY al.wAgentCodeIn
		   )

		  --INSERT INTO
		  --	@sDirectGrouping (wAgentCodeIn, wLvlAgentCodeIn)

		  INSERT INTO #sAgentGrouping (   wAgentCodeIn,
								    wLvlAgentCodeIn
								)
		  SELECT
			 dcal.wAgentCodeIn,
			 wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		  FROM cteDirectCreditLevel dcal
		  INNER JOIN dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn
									AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		  --INNER JOIN
		  --	#sAgentFilter filDirectCredit ON dcal.wAgentCodeIn = filDirectCredit.wAgentCodeIn 	
		  WHERE al.wExpireYearMth = ''
		  GROUP BY dcal.wAgentCodeIn,
				 al.wLvlAgentCodeIn;
	   END;
    END;
    --★2.  全部 + 單一/包下線 , 戶口 + 代理/股東線/全部 + 單一/包下線  
    ---即，A.查詢"全部"; B.當填寫戶口時, 身份按"全部"查詢;  
    ELSE IF @pDirectCreditAcc = 'N'
    BEGIN

	   ---★2.1 全部 + 單一,  戶口 + 代理/股東線/全部 + 單一
	   --  (即  單一(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則不包含下線) )
	   IF @pIncludeDownLine = 'N'
	   BEGIN --全部+單一
		  INSERT INTO #sAgentGrouping (   wAgentCodeIn,
								    wLvlAgentCodeIn
								)
		  SELECT
			 al.wAgentCodeIn,
			 al.wAgentCodeIn
		  FROM mAgentLevel al
		  LEFT JOIN #sAgentFilter filDirectCredit ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
		  WHERE al.wExpireYearMth = ''
			   AND filDirectCredit.wAgentCodeIn IS NOT NULL
			   AND (	 @pAgentCodeIn = ''
					 OR al.wAgentCodeIn = @pAgentCodeIn
				  )
		  GROUP BY al.wAgentCodeIn,
				 al.wAgentCodeIn
		  ORDER BY al.wAgentCodeIn;
	   END;

	   ------★2.2 全部 + 包下線, 戶口 + 包下線----------------------------------------
	   ELSE IF @pIncludeDownLine = 'Y'
	   BEGIN --包下線			--全部+下線(若無搜索戶口,則包含下線所有戶口; 若有搜索戶口,則包含下線) 
		  -- When 'Y', @pAgentCodeIn Exists => mAgentLevel, else => All Agent
		  ----2.2.1 全部 + 包下線   = 自己連下線獨立顯示
		  IF @pAgentCodeIn = ''
		  BEGIN
			 INSERT INTO #sAgentGrouping (   wAgentCodeIn,
									   wLvlAgentCodeIn
								    )
			 SELECT
				a.wAgentCodeIn,
				a.wAgentCodeIn
			 FROM mAgent a
			 INNER JOIN #sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			 WHERE ISNULL(a.wIsShareGrp, 'N') != 'Y'
				  AND a.wAgentLevel > 2
				  AND a.wType = 'AGENT'
				  AND a.wStatus = 'A';

		  END;
		  ELSE
		  BEGIN
			 -- ★2.2.2戶口 + 包下線		
			 INSERT INTO #sAgentGrouping (   wAgentCodeIn,
									   wLvlAgentCodeIn
								    )
			 SELECT
				al.wAgentCodeIn,
				al.wAgentCodeIn
			 FROM mAgentLevel al
			 INNER JOIN #sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
			 WHERE al.wExpireYearMth = ''
				  --AND ISNULL(al.wIsShareGrp, 'N') != 'Y'
				  --AND al.wAgentLevel > 2
				  AND al.wLvlAgentCodeIn = @pAgentCodeIn
			 GROUP BY al.wAgentCodeIn;

		  END;

	   END;

    END;

    WITH cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wAmount, wAmountHKD, wTranType,wType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wAmount, wAmountHKD, wTranType, wType  FROM arch.vwCapitalTran AS vct WITH (nolock) 
	) ,
	cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),
	cteAllIOUPenaltySet AS (
	  SELECT wAgentCodeIn_Share, wCurDateTime, wCompNo, wType, wStatus, wAgentCodeIn, wCreditDay, wCreditDay_Share, wAgentCodeIn_Group,
	  wPenaltyRate, wPenaltyRate_Share FROM dbo.eIOUPenaltySet AS eips
	--   UNION ALL
	--   SELECT wAgentCodeIn_Share, wCurDateTime, wCompNo, wType, wStatus, wAgentCodeIn, wCreditDay, wCreditDay_Share, wAgentCodeIn_Group,
	--   wPenaltyRate, wPenaltyRate_Share FROM arch.vwIOUPenaltySet AS vips
    ),
	cteAgentBal AS
    (
	   --SELECT
	   --   	wAgentCodeIn, SUM(ab.wMthInterestAmt) AS wMthInterestAmt
	   --   FROM
	   --   	mAgentBal ab
	   --   GROUP BY
	   --   	wAgentCodeIn
	   -- Since Agent balance has no currency rate
	   SELECT
		  ct.wAgentCodeIn,
		  ct.wCurrCode,
		  SUM(wAmount  * CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END) AS wMthInterestAmt
	   FROM cteAllCapitalTran ct
	   WHERE wType = 'M'
		    AND
		    --(ISNULL(@pAgentCodeIn, '') !='' AND wAgentCodeIn = @pAgentCodeIn)	-- 20160919, marco, 臨時checking, 必需輸入AgentCodeIn
		    (   ISNULL(@pAgentCodeIn, '') = ''
			   OR wAgentCodeIn = @pAgentCodeIn
		    )
	   GROUP BY ct.wAgentCodeIn,
			  ct.wCurrCode
    ),
	    ctePenaltySetShare AS
    (
	   SELECT
		  wAgentCodeIn_Share,
		  MAX(s.wCurDateTime) AS wLastCurDateTime
	   FROM cteAllIOUPenaltySet s
	   INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON s.wCompNo = mc.wCompNo
										  AND mc.wLocationGrp = 'mac01'
	   WHERE s.wType = 'D'
		    AND s.wStatus = 'O'
		    AND s.wAgentCodeIn_Share != ''
	   GROUP BY wAgentCodeIn_Share
    ),
	    cteAgentIsFreezed AS
    (
	   -- 被上線凍M 之金額
	   SELECT
		  wAgentCodeIn = al.wLvlAgentCodeIn,
		  wIsFreezedAmtHKD = SUM(   CASE
								   WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ectd.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END
								   ELSE 0
							   END
						    ),
		  wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ectd.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
	   FROM cteAllCapitalTranFreezeDtl ectd
	   INNER JOIN dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
	   LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') AS scr ON ectd.wCurrCode = scr.wCurrCode
	   WHERE al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
		    AND al.wExpireYearMth = ''
	   GROUP BY al.wLvlAgentCodeIn
    ),
		cteAllCreditTran AS 
	(
		SELECT wCompNo, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark, wCreditAmtYellow, wCreditAmtForeign, wCreditAmtDiff, wCapitalAmtDiff,
		wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff,
		wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wCurrCode, wForeignCapitalAmt, wForeignCapitalAmtDiff, 
		ect.wPokerCreditAmt, ect.wPokerCreditAmtDiff--, ect.wPokerPropsCreditAmt, ect.wPokerProsCreditAmtDiff
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT wCompNo, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark, wCreditAmtYellow, wCreditAmtForeign, wCreditAmtDiff, wCapitalAmtDiff,
		wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff,
		wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wCurrCode, wForeignCapitalAmt, wForeignCapitalAmtDiff, 
		vct.wPokerCreditAmt, vct.wPokerCreditAmtDiff--, vct.wPokerPropsCreditAmt, vct.wPokerProsCreditAmtDiff
		FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	    cteAgentCredit AS
    (
	   SELECT
		  --ct.RowID, 
		  ct.wCompNo,
		  ct.wAgentCodeIn,
		  ct.wType,
		  wCreditDay = ISNULL(ps.wCreditDay, 0),
		  ct.wCreditAmt,
		  wCashLoanAmt = ISNULL(ct.wCashLoanAmt, 0),
		  ct.wCapitalAmt,
		  ISNULL(ct.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
		  --ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,
		  --ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
		  ISNULL(ct.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
		  ISNULL(ps.wPenaltyRate, 0) AS wPercent,
		  --ct.wGuarantorCodeIn, 
		  ct.wCreateDate,
		  ct.wRemark,
		  ct.wStatus,
		  ct.wUpdBy,
		  ct.wUpdDt,
		  ct.wURemark,
		  ct.wCreditAmtYellow,
		  ct.wCreditAmtForeign,
		  --a.wAgentCode, 
		  --a.wCName, a.wEName, 
		  a.wAllLevelAgentCodeIn,
		  a.wLineGrp,
		  a.wViewGrp,
		  --a.wIsDirectCreditAcc,
		  --u.wCName AS wUserCName, a.wAgentCode_Display,
		  --ct.wCreditForeign_Type, ct.wCreditYellow_Type,
		  ct.wCreditAmtDiff,
		  ct.wCapitalAmtDiff,
		  --ct.wMthInterestAmtDiff, 
		  ct.wCreditCapitalAmtDiff,
		  ct.wMasterCasinoCreditAmtDiff,
		  ct.wCashLoanAmtDiff,
		  ct.wCreditAmtYellowDiff,
		  ct.wCreditAmtForeignDiff,
		  ct.wURemarkDiff,
		  ct.wCreditYellow_TypeDiff,
		  ct.wCreditForeign_TypeDiff,
		  --ct.wIOUContractNo, ct.wAuthBy,
		  --ct.wLocationGrp, 
		  ct.wCurrCode,
		  --ct.wFxRate, 
		  --ct.wExpiryDateTime, 
		  ISNULL(ct.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
		  ISNULL(ct.wForeignCapitalAmtDiff, 0) AS wForeignCapitalAmtDiff,
		  ct.wPokerCreditAmt,
		  ct.wPokerCreditAmtDiff
	   FROM cteAllCreditTran ct
	   INNER JOIN dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN
		   (	  SELECT DISTINCT
				 v.wAgentCodeIn,
				 (CASE
					  WHEN i.wAgentCodeIn IS NOT NULL THEN i.wCreditDay
					  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wCreditDay_Share
					  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wCreditDay
					  ELSE 0
				  END
				 ) AS wCreditDay,
				 (CASE
					  WHEN i.wAgentCodeIn IS NOT NULL THEN i.wPenaltyRate
					  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wPenaltyRate_Share
					  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wPenaltyRate
					  ELSE 0
				  END
				 ) AS wPenaltyRate
			  FROM dbo.mAgentLevel v WITH (NOLOCK)
			  LEFT JOIN
				  (	 SELECT
						wAgentCodeIn_Group,
						wCreditDay,
						wPenaltyRate
					 FROM cteAllIOUPenaltySet s
					 INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON s.wCompNo = mc.wCompNo
														AND mc.wLocationGrp = 'mac01'
					 WHERE s.wType = 'D'
						  AND s.wStatus = 'O'
						  AND s.wAgentCodeIn_Share = ''
				  ) g ON g.wAgentCodeIn_Group = v.wLvlAgentCodeIn
			  LEFT JOIN
				  (	 SELECT
						wAgentCodeIn,
						wCreditDay,
						wPenaltyRate
					 FROM cteAllIOUPenaltySet s
					 INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON s.wCompNo = mc.wCompNo
														AND mc.wLocationGrp = 'mac01'
					 WHERE s.wType = 'I'
						  AND s.wStatus = 'O'
				  ) i ON i.wAgentCodeIn = v.wAgentCodeIn
			  LEFT JOIN
				  (	 SELECT
						s.wAgentCodeIn_Share,
						wCreditDay_Share,
						wPenaltyRate_Share
					 FROM cteAllIOUPenaltySet s
					 INNER JOIN ctePenaltySetShare cpss ON cpss.wAgentCodeIn_Share = s.wAgentCodeIn_Share
												    AND cpss.wLastCurDateTime = s.wCurDateTime
				  ) s ON s.wAgentCodeIn_Share = v.wAgentCodeIn
			  WHERE v.wExpireYearMth = ''
				   AND (	 g.wAgentCodeIn_Group IS NOT NULL
						 OR i.wAgentCodeIn IS NOT NULL
						 OR s.wAgentCodeIn_Share IS NOT NULL
					  )
		   ) ps ON ps.wAgentCodeIn = ct.wAgentCodeIn
	   WHERE (   @pDirectCreditAcc = ''
			   OR a.wIsDirectCreditAcc = @pDirectCreditAcc
		    )
		    AND (	  @pAgentCodeIn = ''
				  OR ((	@pIncludeDownLine = 'N'
						AND a.wAgentCodeIn = @pAgentCodeIn
					 )
					 OR (   @pIncludeDownLine = 'Y'
						   AND a.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%'
					 )
			    )
			   )
    /*
		LEFT JOIN 
			  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
			  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
			  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
			  FROM mAgentBal ma
			  LEFT JOIN (
					SELECT *
					FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
					) mcp
					ON ma.wCurrCode = mcp.wCurr

			   GROUP BY wAgentCodeIn)
			   agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn
			   */
    ),
	    cteCreditInfo AS
    (
	   SELECT
		  mAgentCredit.wAgentCodeIn,
		  (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F
		   + wRealOutstanding_Y
		  ) - CASE
				 WHEN @pDeductFreezeM = 'Y' THEN (CASE WHEN @pDirectCreditAcc = 'Y' THEN ISNULL(caif.wIsFreezedAmtLineHKD, 0)ELSE ISNULL(caif.wIsFreezedAmtHKD, 0)END)
				 ELSE 0
			 END AS wRealOutstanding_Sum
	   FROM dbo.mAgentCredit WITH (NOLOCK)
	   LEFT JOIN cteAgentIsFreezed AS caif ON caif.wAgentCodeIn = mAgentCredit.wAgentCodeIn
	   WHERE wType = 'LIVE'
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR mAgentCredit.wAgentCodeIn = @pAgentCodeIn
			   )
    )
    SELECT
	   ma.wAgentCode,
	   ma.wAgentCode_Display,
	   ma.wCName,
	   ma.wTel,
	   ma.wIDNo,
	   mc.wCName AS CompanyName,
	   ec.wType,
	   ec.wCreditDay,
	   ec.wCreditAmt,
	   ec.wCreditAmtDiff,
	   ec.wCapitalAmt,
	   ec.wCapitalAmtDiff,
	   ec.wCashLoanAmt,
	   ec.wCashLoanAmtDiff,
	   ISNULL(ec.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
	   ISNULL(ec.wCreditCapitalAmtDiff, 0) AS wCreditCapitalAmtDiff,
	   ISNULL(ec.wCreditAmtYellow, 0) AS wCreditAmtYellow,
	   ISNULL(ec.wCreditAmtYellowDiff, 0) AS wCreditAmtYellowDiff,
	   ISNULL(ec.wCreditAmtForeign, 0) AS wCreditAmtForeign,
	   ISNULL(ec.wCreditAmtForeignDiff, 0) AS wCreditAmtForeignDiff,
	   ec.wRemark,
	   ec.wURemark,
	   ec.wPercent,
	   CONVERT(VARCHAR(10), ec.wCreateDate, 101) AS CreateDate,
	   (CASE WHEN ec.wStatus = 'O' THEN N'有效' ELSE N'終止' END) AS wStatus,
	   ec.wLineGrp,
	   ec.wMasterCasinoCreditAmt,
	   ec.wMasterCasinoCreditAmtDiff,
	   CASE WHEN ISNULL(ec.wStatus, 'O') = 'O' THEN ISNULL(ab.wMthInterestAmt, 0)ELSE 0 END AS wMthInterestAmt,
	   ec.wUpdDt,
	   mu.wCName AS wUpdateUser,
	   mu.wUsrId,
	   ISNULL(ec.wCurrCode, 'HKD') AS wCurrCode,
	   ISNULL(ec.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
	   ISNULL(ec.wForeignCapitalAmtDiff, 0) AS wForeignCapitalAmtDiff,
	   ISNULL(ec.wPokerCreditAmt,0) AS wPokerCreditAmt,
	   ISNULL(ec.wPokerCreditAmtDiff,0) AS wPokerCreditAmtDiff,
	   --全線總簽額
	   ISNULL(crInfo.wRealOutstanding_Sum, 0) AS wRealOutstanding_Sum
    FROM dbo.mAgent AS ma WITH (NOLOCK)
    LEFT JOIN dbo.mAgentExt AS mae WITH (NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAgentCredit AS ec ON ma.wAgentCodeIn = ec.wAgentCodeIn
    LEFT JOIN dbo.mCompany AS mc WITH (NOLOCK) ON ec.wCompNo = mc.wCompNo
    LEFT JOIN cteAgentBal ab ON ma.wAgentCodeIn = ab.wAgentCodeIn
						  AND ec.wCurrCode = ab.wCurrCode
    LEFT JOIN cteCreditInfo crInfo ON crInfo.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN dbo.mUsr mu WITH (NOLOCK) ON ec.wUpdBy = mu.RowID
    WHERE (   @pLineGrp = ''
		    OR ec.wLineGrp = @pLineGrp
		    OR ec.wViewGrp = @pLineGrp --20170504  R#30577 加上wLineGrp處理
		)
		AND (   ma.wStatus = 'A'
			   OR (	ma.wStatus IN ('A', 'I')
					AND @pDisplayInactiveAccount = 'Y'
			)
		    )
		--AND
		--	(@pAgentCode = '' OR ma.wAgentCode = @pAgentCode ) 
		AND
		-- 20160919, marco, 臨時checking, 必需輸入AgentCodeIn
		--(ISNULL(@pAgentCodeIn, '') !='' AND 
		--	((@pIncludeDownLine = 'N' AND ec.wAgentCodeIn = @pAgentCodeIn) OR (@pIncludeDownLine = 'Y' AND ec.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%' ))
		--)
		--/*
		(   @pAgentCodeIn = ''
		    OR ((	  @pIncludeDownLine = 'N'
				  AND ec.wAgentCodeIn = @pAgentCodeIn
			   )
			   OR (	@pIncludeDownLine = 'Y'
					AND ec.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%'
			   )
		 )
		)
		--*/
		AND (   @pCompNo = 0
			   OR ec.wCompNo = @pCompNo
		    )
		AND (   @pDirectCreditAcc = ''
			   OR ma.wIsDirectCreditAcc = @pDirectCreditAcc
		    )
		AND ((   @pType = 'A'
			    AND (	  ISNULL(ec.wCreditAmt, 0) >= (@pUcredit * @rate)
					  OR ISNULL(ec.wCreditCapitalAmt, 0) >= (@pUcreditShare * @rate)
					  OR ISNULL(ec.wCapitalAmt, 0) >= (@pShareCredit * @rate)
					  OR ISNULL(ec.wForeignCapitalAmt, 0) >= (@pForeignCapital * @rate)
					  OR ISNULL(ab.wMthInterestAmt, 0) >= (@pMthInt * @rate)
					  OR ISNULL(ec.wCashLoanAmt, 0) >= (@pCashLoan * @rate)
					  OR ISNULL(ec.wCreditAmtYellow, 0) >= (@pYellowCredit * @rate)
					  OR ISNULL(ec.wCreditAmtForeign, 0) >= (@pForeignCredit * @rate)
					  OR ISNULL(ec.wPokerCreditAmt,0) >= (@pPokerCredit * @rate)
			 )
			)
			OR (	  @pType = 'C'
				  AND (ISNULL(ec.wCreditAmt, 0) >= (@pUcredit * @rate))
			   )
			OR (	  @pType = 'U'
				  AND (ISNULL(ec.wCreditCapitalAmt, 0) >= (@pUcreditShare * @rate))
			   )
			OR (	  @pType = 'S'
				  AND (ISNULL(ec.wCapitalAmt, 0) >= (@pShareCredit * @rate))
			   )
			OR (	  @pType = 'P'
				  AND (ISNULL(ec.wForeignCapitalAmt, 0) >= (@pForeignCapital * @rate))
			   )
			OR (	  @pType = 'M'
				  AND (ISNULL(ab.wMthInterestAmt, 0) >= (@pMthInt * @rate))
			   )
			OR (	  @pType = 'L'
				  AND (ISNULL(ec.wCashLoanAmt, 0) >= (@pCashLoan * @rate))
			   )
			OR (	  @pType = 'Y'
				  AND (ISNULL(ec.wCreditAmtYellow, 0) >= (@pYellowCredit * @rate))
			   )
			OR (	  @pType = 'F'
				  AND (ISNULL(ec.wCreditAmtForeign, 0) >= (@pForeignCredit * @rate))
			)
		    )
		AND (
		    (   @pSearchType = '')
		    OR (	 @pSearchType = 'StopM'
				 AND ec.wURemarkDiff LIKE '%PAUSE%'
			  )
		    OR (	 @pSearchType = 'CancelStopM'
				 AND ec.wURemarkDiff NOT LIKE '%PAUSE%'
			  )
		    OR (
				 @pSearchType = 'IncreaseAmt'
				 AND (ISNULL(ec.wCreditAmtDiff, 0) + ISNULL(ec.wCapitalAmtDiff, 0) + ISNULL(ec.wCreditCapitalAmtDiff, 0) + ISNULL(ec.wMasterCasinoCreditAmtDiff, 0)
					 + ISNULL(ec.wCashLoanAmtDiff, 0) + ISNULL(ec.wCreditAmtYellowDiff, 0) + ISNULL(ec.wCreditAmtForeignDiff, 0)
					) > 0
			  )
		    OR (
				 @pSearchType = 'DecreaseAmt'
				 AND (ISNULL(ec.wCreditAmtDiff, 0) + ISNULL(ec.wCapitalAmtDiff, 0) + ISNULL(ec.wCreditCapitalAmtDiff, 0) + ISNULL(ec.wMasterCasinoCreditAmtDiff, 0)
					 + ISNULL(ec.wCashLoanAmtDiff, 0) + ISNULL(ec.wCreditAmtYellowDiff, 0) + ISNULL(ec.wCreditAmtForeignDiff, 0)
					) < 0
			)
		    )
		AND ((   @pIsLvl2Credit = 'Y'
			    AND (	  ma.wType = 'AGENT'
					  AND ISNULL(ma.wLvl2CreditContractNo, '') <> ''
				   )
			    AND (	  @pIncludeAll = 'Y'
					  OR ISNULL(ec.wStatus, 'O') = 'O'
			 )
			)
			OR (	  @pIsLvl2Credit = 'N'
				  AND (	ec.wAgentCodeIn IS NOT NULL
						OR ab.wAgentCodeIn IS NOT NULL
					 )
				  AND (	CONVERT(DATE, ec.wUpdDt) >= @pFDate
						AND CONVERT(DATE, ec.wUpdDt) <= @pTDate
			    )
			   )
			   AND (	 @pIncludeAll = 'Y'
					 OR ec.wStatus = 'O'
				  )
		    )
		AND (   @pNoBadDebts = 'Y'
			   AND ISNULL(mae.wCreditBlackList, 'N') = 'N'
			   OR @pNoBadDebts = 'N'
		    )
	  ORDER BY ma.wAgentCode_Display, ec.wUpdDt desc
			;

	  IF object_id('tempdb..#sAgentGrouping') IS NOT NULL
	  DROP TABLE #sAgentGrouping
	  IF object_id('tempdb..#sAgentFilter') IS NOT NULL
	  DROP TABLE #sAgentFilter
	  IF object_id('tempdb..#sFinalAgentFilter') IS NOT NULL
	  DROP TABLE #sFinalAgentFilter
END;




GO
