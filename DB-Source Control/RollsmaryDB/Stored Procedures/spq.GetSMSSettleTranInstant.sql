SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSSettleTranInstant] (
	@pSettleTranNo varchar(20)
	)
AS
BEGIN
	SET NOCOUNT ON;
	----DBML
	/*
	DECLARE @tmpRtn TABLE
	(
		RowID                   BIGINT        NOT NULL,
		wCompNo                 INT           NOT NULL,
		wCageCodeIn             VARCHAR(14)   NOT NULL,
		wSettleTranNo           VARCHAR(20),
		wYearMth                VARCHAR(6),
		wDate                   DATE,
		wCurDateTime            DATETIME2,
		wShift                  CHAR(1),
		wSettleType             VARCHAR(2),
		wAgentCodeIn            VARCHAR(14),
		wCurrCode               VARCHAR(3),
		wFxRate                 DECIMAL(12, 6),
		wC_Roll                 DECIMAL(18, 4),
		wC_Comm                 DECIMAL(18, 4),
		wC_Drink                DECIMAL(18, 4),
		wS_Roll                 DECIMAL(18, 4),
		wS_Comm                 DECIMAL(18, 4),
		wS_Drink                DECIMAL(18, 4),
		wI_Roll                 DECIMAL(18, 4),
		wI_Comm                 DECIMAL(18, 4),
		wI_Drink                DECIMAL(18, 4),
		wCI_Roll                DECIMAL(18, 4),
		wCI_Comm                DECIMAL(18, 4),
		wCI_Drink               DECIMAL(18, 4),
		wBFDrink                DECIMAL(18, 4),
		wBFDrinkDeduct          DECIMAL(18, 4),
		wBFExp                  DECIMAL(18, 4),
		wBFExpDeduct            DECIMAL(18, 4),
		wPenalty                DECIMAL(18, 4),
		wPenaltyDeduct          DECIMAL(18, 4),
		wCurTotComm             DECIMAL(18, 4),
		wCurTotDrink            DECIMAL(18, 4),
		wCurTotExp              DECIMAL(18, 4),
		wCurTotExp_Card         DECIMAL(18, 4),
		wDrinkToNextMonth       DECIMAL(18, 4),
		wDrinkToCash            DECIMAL(18, 4),
		wDrinkRemain            DECIMAL(18, 4),
		wExpRemain              DECIMAL(18, 4),
		wCommission             DECIMAL(18, 4),
		wCommissionCutoff       DECIMAL(18, 4),
		wSettleCurrCode         VARCHAR(3),
		wSettleFxRate           DECIMAL(12, 6),
		wSettleCommissionCutoff DECIMAL(18, 4),
		wPaidAtMacau            CHAR(1),
		wStatus                 VARCHAR(1)    NOT NULL,
		wPaidCompNo             INT,
		wPaidDate               DATE,
		wPaidShift              VARCHAR(50),
		wPaidBy                 BIGINT,
		wPaidDt                 DATETIME2,
		wUpdBy                  BIGINT,
		wUpdDt                  DATETIME2,
		wSettleLineGrp          NVARCHAR(10),
		wPaidByCName            NVARCHAR(30),
		wPaidByUsrId            VARCHAR(15),
		wPaidCompCName          NVARCHAR(30),
		wAgentCode              NVARCHAR(20),
		wAgentCName             NVARCHAR(50),
		wLineGrp                NVARCHAR(10),
		wViewGrp                NVARCHAR(10),
		wIOUAmt                 DECIMAL(38, 4),
		wAgentCode_Display      NVARCHAR(30),
		wVoidCompNo             INT,
		wVoidCompCName          NVARCHAR(30),
		wVoidDate               DATE,
		wVoidDateTime           DATETIME2,
		wVoidShift              CHAR(10),
		wVoidUpdBy              BIGINT,
		wVoidByCName            NVARCHAR(30),
		wVoidUpdDt              DATETIME2,
		wType                   VARCHAR(50),
		wRefSettleTranNo        VARCHAR(50),
		wToAgentCodeIn          VARCHAR(14),
		wToAgentCode            NVARCHAR(20),
		wToAgentCName           NVARCHAR(50),
		wIsRunMonthEnd          INT           NOT NULL,
		wLastCompShiftYearMth   NVARCHAR(6),
		wCompLocationGrp        VARCHAR(15),
		wCustomerRid            BIGINT,
		wRecByCName             NVARCHAR(30),
		wRemark                 NVARCHAR(100),
		wAgentEName             NVARCHAR(40),
		wLocationName           NVARCHAR(50),
		wLocationEName          VARCHAR(30),
		wPaidByEName            NVARCHAR(40),
		wPaidCompEName          NVARCHAR(40),
		wRemarkCancel           NVARCHAR(100),
		wCommissionCutoffHKD    DECIMAL(18, 4),
		wEliteMember            VARCHAR(15)   NOT NULL,
		wEliteMemberName        NVARCHAR(3),
		wCommissionLst          NVARCHAR(MAX),
		wAuthBy                 BIGINT,
		wAuthByCName            NVARCHAR(30),
		wAuthByUsrId            VARCHAR(15),
		wStoreCashStr           NVARCHAR(500),
		wToStoreCashStr         NVARCHAR(500),
		wRollingStr             NVARCHAR(500),
		wToAgentEName           NVARCHAR(40),
		wToAgentCode_Display    NVARCHAR(30),
		wIsCashCust             VARCHAR(1),
		wCFLabel                VARCHAR(30)
	);
	SELECT * FROM @tmpRtn; RETURN
	--*/
	DECLARE @sStoreCashStr AS NVARCHAR(500),@sToStoreCashStr AS NVARCHAR(500),@sRollingStr AS NVARCHAR(500), @sAgentCodeIn varchar(14), @sToAgentCodeIn varchar(14), @sCurrCode varchar(3), @sCompNo AS INT, @sCFLabel VARCHAR(30)

	;WITH cteAllSettleTranInstant AS (
		SELECT RowID, wAgentCodeIn,esti.wToAgentCodeIn, wCompNo, wCurrCode, wSettleTranNo FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn,vsti.wToAgentCodeIn, wCompNo, wCurrCode, wSettleTranNo FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
	)
	SELECT @sAgentCodeIn = st.wAgentCodeIn, @sToAgentCodeIn = st.wToAgentCodeIn, @sCompNo = st.wCompNo, @sCurrCode = st.wCurrCode
	FROM
		cteAllSettleTranInstant st 
	WHERE 
		st.wSettleTranNo = @pSettleTranNo

	----------------------------------------------------------------------------------------------------------------------------------------------
	--get cf label
	SELECT @sCFLabel = mai.wType
	FROM RollsMary.dbo.mAgentIdentity AS mai
    WHERE mai.wValue = 'Y'
          AND mai.wAgentCodeIn = @sAgentCodeIn
          AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )-- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示
	----------------------------------------------------------------------------------------------------------------------------------------------

	DECLARE @results varchar(500)
	SELECT DISTINCT @results = COALESCE(@results + ',', '') +   wCurrCodeAvailable
	FROM mCompany GROUP BY wCurrCodeAvailable
	SELECT @results
	IF (@sCFLabel IS NULL)-- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示, 折合港幣顯示
	BEGIN
		;WITH cteStore AS(
			SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  , 
				CASE WHEN wCurrCode = @sCurrCode THEN 0 ELSE 1 END AS wOrder 
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sAgentCodeIn
			LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
			LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
			ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
			GROUP BY cur.item,wCurrCode
			HAVING ISNULL(SUM(mab.wStoreCashChip),0) <> 0
		)
		SELECT @sStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore cs --WHERE cs.wAmt <> 0
			) mab 
		GROUP BY wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')

		;WITH cteStore AS(
			SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  , 
				CASE WHEN wCurrCode = @sCurrCode THEN 0 ELSE 1 END AS wOrder 
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sToAgentCodeIn
			LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
			LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
			ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sToAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
			GROUP BY cur.item,wCurrCode
			HAVING ISNULL(SUM(mab.wStoreCashChip),0) <> 0
		)
		SELECT @sToStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore cs --WHERE cs.wAmt <> 0
			) mab 
		GROUP BY wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')
	END
	ELSE BEGIN
		;WITH cteStore AS(
			SELECT 'ALLSTORE' + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip * ISNULL( ca.wFxRate, 1 )),0) AS NVARCHAR(30)) AS wAmt  , --折合港幣顯示(按日匯率)
				 1 AS wOrder 
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sAgentCodeIn
			LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
			LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
				ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
			LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') as ca ON mab.wCurrCode = ca.wCurrCode--折合港幣匯率
			HAVING ISNULL(SUM(mab.wStoreCashChip* ISNULL( ca.wFxRate, 1 )),0) <> 0
		)
		SELECT @sStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore cs --WHERE cs.wAmt <> 0
			) mab 
		GROUP BY wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')

		;WITH cteStore AS(
			SELECT 'ALLSTORE' + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip * ISNULL( ca.wFxRate, 1 )),0) AS NVARCHAR(30)) AS wAmt  , --折合港幣顯示(按日匯率)
				 1 AS wOrder 
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sToAgentCodeIn
			LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp AND @sCompNo = mclg.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wHaveCounter = 1 
			LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
				ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @sToAgentCodeIn AND isnull(mab.wLineGrp,'') = isnull(mclg.wLineGrp,'')
			LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') as ca ON mab.wCurrCode = ca.wCurrCode--折合港幣匯率
			HAVING ISNULL(SUM(mab.wStoreCashChip* ISNULL( ca.wFxRate, 1 )),0) <> 0
		)
		SELECT @sToStoreCashStr = ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore cs --WHERE cs.wAmt <> 0
			) mab 
		GROUP BY wAmt,mab.wOrder ORDER BY mab.wOrder  FOR XML PATH('')), '')
	END

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wRolling, wCurrCode, wSettleInstantTranNo, wAgentCodeIn from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wRolling, wCurrCode, wSettleInstantTranNo, wAgentCodeIn from dbo.eRollTranDtl WITH (nolock)
	), cteRoll AS(
		SELECT ert.wCurrCode + ',' + CAST(ISNULL(SUM(ert.wRolling * -1),0) AS NVARCHAR(30)) AS wAmt,
			CASE WHEN wCurrCode = @sCurrCode THEN 0 ELSE 1 END AS wOrder
		FROM cteAllRollTranDtl ert
		WHERE ert.wSettleInstantTranNo = @pSettleTranNo AND ert.wAgentCodeIn = @sAgentCodeIn
		GROUP BY ert.wCurrCode
	)
	SELECT @sRollingStr = ISNULL((SELECT cr.wAmt + '||' FROM cteRoll cr 
	GROUP BY cr.wAmt, cr.wOrder ORDER BY cr.wOrder FOR XML PATH('')),'')

	;WITH cteAllIOUTran AS (
			  SELECT RowID, wAgentCodeIn, wTranType, wAmount FROM dbo.eIOUTran AS eit WITH (nolock)
			  UNION ALL
			  SELECT RowID, wAgentCodeIn, wTranType, wAmount FROM arch.vwIOUTran AS vit WITH (nolock)
			),
	cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleTranNo , wCurrCode, wComm, wTranType, wType FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo , wCurrCode, wComm, wTranType, wType FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	),
	cteAllSettleTranInstant AS (
		SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, 
		wCurrCode,wFxRate, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, 
		wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, 
		wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 
		wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wPaidAtMacau , wType, wStatus, wPaidCompNo, wVoidDate, wPaidDate,
		wVoidShift, wPaidShift, wVoidUpdBy, wPaidBy, wVoidUpdDt, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wVoidCompNo, wVoidDateTime,
		wRefSettleTranNo, wToAgentCodeIn, wCustomerRid, wRemark, wRemarkCancel, wCommissionCutoffHKD, wEliteMember, wAuthBy, wVoidAuthBy
		FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, 
		wCurrCode,wFxRate, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, 
		wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, 
		wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 
		wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wPaidAtMacau , wType, wStatus, wPaidCompNo, wVoidDate, wPaidDate,
		wVoidShift, wPaidShift, wVoidUpdBy, wPaidBy, wVoidUpdDt, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wVoidCompNo, wVoidDateTime,
		wRefSettleTranNo, wToAgentCodeIn, wCustomerRid, wRemark, wRemarkCancel, wCommissionCutoffHKD, wEliteMember, wAuthBy, wVoidAuthBy 
		FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
	),cteAllSettleTran AS (
	   SELECT wYearMth, wAgentCodeIn FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wYearMth, wAgentCodeIn FROM arch.vwSettleTran AS vst
	),
	cteDs AS (
	 SELECT
	  wSettleTranNo , wCurrCode, sum(wComm) AS wComm, wTranType, wType
	 FROM 
	  cteAllSettleTranInstantDtlSum WITH (NOLOCK)
	 WHERE       
	  wTranType = 'CCD' 
	  AND wSettleTranNo = @pSettleTranNo
	 GROUP BY 
	  wSettleTranNo, wCurrCode, wTranType, wType
	)
	SELECT
		st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
		st.wSettleType, st.wAgentCodeIn, st.wCurrCode,st.wFxRate, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
		st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
		st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
		st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
		st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wCommission, st.wCommissionCutoff, 
		st.wSettleCurrCode, st.wSettleFxRate, st.wSettleCommissionCutoff, st.wPaidAtMacau,
		(CASE WHEN st.wType='VOID' THEN 'X' ELSE st.wStatus END) AS wStatus, 
		st.wPaidCompNo, 
		(CASE WHEN st.wType='VOID' THEN st.wVoidDate  ELSE st.wPaidDate END) AS wPaidDate, 
		(CASE WHEN st.wType='VOID' THEN st.wVoidShift ELSE st.wPaidShift END) AS wPaidShift, 
		(CASE WHEN st.wType='VOID' THEN st.wVoidUpdBy ELSE st.wPaidBy END) AS wPaidBy, 
		(CASE WHEN st.wType='VOID' THEN st.wVoidUpdDt ELSE st.wPaidDt END) AS wPaidDt, 
		st.wUpdBy, 
		st.wUpdDt, 
		st.wSettleLineGrp,
	    (CASE WHEN st.wType='VOID' THEN vu.wCName ELSE u.wCName END) AS wPaidByCName,
		(CASE WHEN st.wType='VOID' THEN vu.wUsrId ELSE u.wUsrId END) AS wPaidByUsrId,
	    (CASE WHEN st.wType='VOID' THEN v.wCName ELSE c.wCName END)  AS wPaidCompCName,
	    a.wAgentCode, a.wCName AS wAgentCName,
	    st.wSettleLineGrp AS wLineGrp,
		a.wViewGrp,
	    iou.wIOUAmt, a.wAgentCode_Display,
		st.wVoidCompNo ,
		v.wCName AS wVoidCompCName,
		st.wVoidDate,
		st.wVoidDateTime ,
		st.wVoidShift,
		st.wVoidUpdBy,
		vu.wCName AS wVoidByCName,
		st.wVoidUpdDt,
		st.wType,
		st.wRefSettleTranNo,
		st.wToAgentCodeIn,
		b.wAgentCode AS wToAgentCode, b.wCName AS wToAgentCName	,
		(CASE WHEN ISNULL(mthend.wCount,0)>=1 THEN 1 ELSE 0 END) AS wIsRunMonthEnd,
		-- Test
		-- '201301' as wLastCompShiftYearMth
		CAST(lstP.wLastCompShiftYearMth AS NVARCHAR(6)) AS wLastCompShiftYearMth,
		c1.wLocationGrp AS wCompLocationGrp,
		st.wCustomerRid AS wCustomerRid,
		cust.wCustCName AS wRecByCName,
		st.wRemark AS wRemark,
		a.wEName AS wAgentEName,
		ml.wTitle AS wLocationName,
		ml.wCode AS wLocationEName,
		u.wName AS wPaidByEName,
		c.wEName AS wPaidCompEName,
		st.wRemarkCancel,
		st.wCommissionCutoffHKD
		,ISNULL(st.wEliteMember,'') AS wEliteMember
		,mm.wEliteMemberName
		--,(CASE WHEN st.wType='NORMAL' THEN
		--			ISNULL(s.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,''))
		--		ELSE
		--			ISNULL(vo.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,''))
		--		END
		--  ) AS wCommissionLst
		,ISNULL(s.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,'')) AS wCommissionLst
		,ISNULL(st.wVoidAuthBy,st.wAuthBy) AS wAuthBy, ISNULL(vauth.wCName, auth.wCName) AS wAuthByCName,ISNULL(vauth.wUsrId, auth.wUsrId) AS wAuthByUsrId
		,@sStoreCashStr AS wStoreCashStr
		,@sToStoreCashStr AS wToStoreCashStr
		,@sRollingStr AS wRollingStr,
		b.wEName AS wToAgentEName, b.wAgentCode_Display AS wToAgentCode_Display,
		dbo.fnGetCashCustByAgent(st.wAgentCodeIn) AS wIsCashCust,
		ISNULL(@sCFLabel,'') AS wCFLabel
	FROM
		cteAllSettleTranInstant st
	LEFT JOIN
		mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mAgent b ON st.wToAgentCodeIn = b.wAgentCodeIn
	LEFT JOIN
		mUsr u ON st.wPaidBy = u.RowID
	LEFT JOIN
		mUsr vu ON st.wVoidUpdBy = vu.RowID
	LEFT JOIN
		(
	    SELECT
	    	wAgentCodeIn,
	        SUM(CASE WHEN wTranType IN ('IO','SO','CIO','PO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
	    FROM
	    	cteAllIOUTran
	    GROUP BY
	    	wAgentCodeIn
	    ) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
	LEFT JOIN
		mCompany c ON st.wPaidCompNo = c.wCompNo
	LEFT JOIN
		mCompany v ON st.wVoidCompNo = v.wCompNo
	LEFT JOIN
		mCompany c1 ON st.wCompNo = c1.wCompNo
	LEFT JOIN
		mCustomer cust ON st.wCustomerRid = cust.RowID
	LEFT JOIN 
		mLookup ml ON c1.wLocation = ml.wCode AND ml.wType ='COUNTRY'
	LEFT JOIN
		mUsr auth ON st.wAuthBy = auth.RowID
	LEFT JOIN
		mUsr vauth ON st.wVoidAuthBy = vauth.RowID
	LEFT JOIN
		(
		SELECT wYearMth,
			wAgentCodeIn, 
			COUNT(*) AS wCount 
		FROM cteAllSettleTran 
		GROUP BY 
		wYearMth, wAgentCodeIn 
		) AS mthend ON mthend.wAgentCodeIn =st.wAgentCodeIn AND mthend.wYearMth=st.wYearMth 
	LEFT JOIN 
		(SELECT c.wLocationGrp, MAX(sp.wYear+sp.wMonth) AS wLastCompShiftYearMth
				FROM eCompShift e			
				INNER JOIN mSettlePeriod sp ON sp.wCompNo= e.wCompNo AND sp.wCageCodeIn = e.wCageCodeIn AND e.wDate BETWEEN sp.wStartDate AND sp.wEndDate
				INNER JOIN mCompany c ON c.wCompNo = c.wCompNo
				WHERE wComplete =0
				GROUP BY c.wLocationGrp
		) AS lstP ON lstP.wLocationGrp = c1.wLocationGrp 
	
	LEFT JOIN
		(SELECT 'ROYALTY' AS wEliteMemberType,
				N'尊貴卡' AS wEliteMemberName
				) AS mm ON mm.wEliteMemberType=st.wEliteMember 
	 CROSS APPLY (SELECT STUFF((SELECT '/' + dbo.FormatNumber(wComm,0,0)+' '+wCurrCode 
				FROM cteDs o WHERE o.wSettleTranNo = st.wSettleTranNo AND o.wTranType='CCD' AND o.wType='NORMAL'
				 FOR XML PATH('')),1,1,'') AS wCommissionLst) s
	 --CROSS APPLY (SELECT STUFF((SELECT '/' + dbo.FormatNumber(wComm*-1,0,0)+' '+wCurrCode 
		--		FROM cteDs o WHERE o.wSettleTranNo = st.wRefSettleTranNo AND o.wTranType='HD' AND o.wType='VOID'
		--		 FOR XML PATH('')),1,1,'') AS wCommissionLst) vo
		WHERE st.wSettleTranNo = @pSettleTranNo
END




GO
