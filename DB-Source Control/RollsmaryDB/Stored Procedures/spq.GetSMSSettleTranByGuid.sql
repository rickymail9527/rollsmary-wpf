SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSSettleTranByGuid]
(
/*綜合出佣SMS*/
	@pGuid VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;
	----DBML
	/*
	DECLARE @sRtn TABLE
	(
		RowID                         BIGINT         NOT NULL,
		wCompNo                       INT            NOT NULL,
		wCageCodeIn                   VARCHAR(14)    NOT NULL,
		wSettleTranNo                 VARCHAR(14),
		wYearMth                      VARCHAR(6),
		wDate                         DATE,
		wCurDateTime                  DATETIME2,
		wShift                        CHAR(1),
		wSettleType                   VARCHAR(1),
		wAgentCodeIn                  VARCHAR(14),
		wCurrCode                     VARCHAR(3),
		wC_Roll                       DECIMAL(18, 4),
		wC_Comm                       DECIMAL(18, 4),
		wC_Drink                      DECIMAL(18, 4),
		wS_Roll                       DECIMAL(18, 4),
		wS_Comm                       DECIMAL(18, 4),
		wS_Drink                      DECIMAL(18, 4),
		wI_Roll                       DECIMAL(18, 4),
		wI_Comm                       DECIMAL(18, 4),
		wI_Drink                      DECIMAL(18, 4),
		wCI_Roll                      DECIMAL(18, 4),
		wCI_Comm                      DECIMAL(18, 4),
		wCI_Drink                     DECIMAL(18, 4),
		wBFDrink                      DECIMAL(18, 4),
		wBFDrinkDeduct                DECIMAL(18, 4),
		wBFExp                        DECIMAL(18, 4),
		wBFExpDeduct                  DECIMAL(18, 4),
		wPenalty                      DECIMAL(18, 4),
		wPenaltyDeduct                DECIMAL(18, 4),
		wCurTotComm                   DECIMAL(18, 4),
		wCurTotDrink                  DECIMAL(18, 4),
		wCurTotExp                    DECIMAL(18, 4),
		wCurTotExp_Card               DECIMAL(18, 4),
		wDrinkToNextMonth             DECIMAL(18, 4),
		wDrinkToCash                  DECIMAL(18, 4),
		wDrinkRemain                  DECIMAL(18, 4),
		wExpRemain                    DECIMAL(18, 4),
		wExpRemainFinal_Normal        DECIMAL(18, 4),
		wExpRemainFinal_Card          DECIMAL(18, 4),
		wCommission                   DECIMAL(18, 4),
		wCommissionCutoff             DECIMAL(18, 4),
		wStatus                       CHAR(1)        NOT NULL,
		wPaidCompNo                   INT,
		wPaidDate                     DATE,
		wPaidShift                    VARCHAR(1),
		wPaidBy                       BIGINT,
		wPaidDt                       DATETIME2,
		wUpdBy                        BIGINT,
		wUpdDt                        DATETIME2,
		wSettleLineGrp                NVARCHAR(10),
		wCurTotDrinkRemain            DECIMAL(18, 4),
		wPaidByCName                  NVARCHAR(30),
		wPaidByEName                  NVARCHAR(40),
		wPaidByUsrId                  VARCHAR(15),
		wPaidCompCName                NVARCHAR(40),
		wPaidCompEName                NVARCHAR(50),
		wAgentCode                    NVARCHAR(20),
		wAgentCName                   NVARCHAR(30),
		wAgentEName                   NVARCHAR(40),
		wLineGrp                      NVARCHAR(10),
		wViewGrp                      NVARCHAR(10),
		wIOUAmt                       DECIMAL(38, 4),
		wAgentCode_Display            NVARCHAR(30),
		wRecByCName                   NVARCHAR(50),
		wRemark                       NVARCHAR(500),
		wRemarkCancel                 NVARCHAR(500),
		wDrinkToCashRate              DECIMAL(18, 4),
		wCurTotExp_Org                DECIMAL(18, 4),
		wCurTotExp_CardOrg            DECIMAL(18, 4),
		wCurTotExpFxRate              DECIMAL(12, 6),
		wGlobalPoint_InHKD            DECIMAL(18, 4),
		wGlobalPointUse_InHKD         DECIMAL(18, 4),
		wGlobalPointUse_InForeignCurr DECIMAL(18, 4),
		wGlobalPointFxRateToLocal     DECIMAL(12, 6),
		wCommissionCutoffHKD          DECIMAL(18, 4),
		wRealCommissionCutoffHKD      DECIMAL(31, 10),
		wLocationGrp                  VARCHAR(15),
		wLocationName                 NVARCHAR(50),
		wLocationEName                VARCHAR(30),
		wCentralUpdBy                 BIGINT,
		wCentralUpdbyCName            NVARCHAR(30),
		wAuthBy                       BIGINT,
		wAuthByCName                  NVARCHAR(30),
		wAuthByUsrId                  VARCHAR(15),
		wIVRAuthBy                    VARCHAR(14),
		wIVRAuthByCName               NVARCHAR(30),
		wIVRAuthDt                    DATETIME2,
		wCustomerRid                  BIGINT,
		wBFExpAmt                     DECIMAL(38, 4),
		wIsTryRun                     BIT,
		wCFLabel                      VARCHAR(30)
	);
	SELECT * FROM @sRtn RETURN
    --*/
	
	    ;WITH cteAllBFTran AS (
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
		  UNION ALL
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
	    ),
	    cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
		),
		cteAllSettleTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, 
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
			wCustomerRid, wRecBy, wRemark, wRemarkCancel, wGuid,
			wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt 
			FROM dbo.eSettleTran AS est
			WHERE wGuid = @pGuid
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, 
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
			wCustomerRid, wRecBy, wRemark, wRemarkCancel, wGuid,
			wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt
			FROM arch.vwSettleTran AS vst
			WHERE wGuid = @pGuid
		),
		CFLabel AS (
			SELECT t.wAgentCodeIn, MAX(mai.wType) AS wCFLabel
			FROM cteAllSettleTran t
			INNER JOIN RollsMary.dbo.mAgentIdentity AS mai ON mai.wAgentCodeIn = t.wAgentCodeIn
			WHERE mai.wValue = 'Y'
			AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )-- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示
			GROUP BY t.wAgentCodeIn
		)
		SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
			st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
			st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, st.wCurTotDrinkRemain, 
			u.wCName AS wPaidByCName, u.wName as wPaidByEName, u.wUsrId AS wPaidByUsrId,
			--c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			mclg.wLineGrpCompCName AS wPaidCompCName, mclg.wLineGrpCompEName AS wPaidCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,auth.wUsrId AS wAuthByUsrId,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun,
			ISNULL(cfl.wCFLabel,'') AS wCFLabel-- OP#45202[SMS]合資不活躍/合資不達標label結餘顯示
		FROM
			cteAllSettleTran st
		LEFT JOIN
			mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				wAgentCodeIn ,
				SUM(wAmountHKD - wTotSetAmtHKD) as wIOUAmt
			FROM  
				cteAllIOUTran 
			WHERE wTranType IN ('IO','SO','CIO','PO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			dbo.mCompanyLineGrp mclg ON st.wPaidCompNo = mclg.wCompNo AND mclg.wLineGrp = '' AND mclg.wExpireYearMth = ''
		LEFT JOIN 
			mCompany mc ON st.wCompNo = mc.wCompNo
		LEFT JOIN 
			mLookup ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			mCustomer cust ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(SELECT 
				wAgentCodeIn,
				SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
			FROM cteAllBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		LEFT JOIN CFLabel cfl ON cfl.wAgentCodeIn = st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
END
GO
