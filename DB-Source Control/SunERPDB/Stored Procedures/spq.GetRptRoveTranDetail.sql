SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptRoveTranDetail]
  (
	/*版面:巨額交易資料報表
	2019-10-30 fix 客戶證件號碼不對問題
	2019-10-30_21:51:15  OP#34160  Fix Join重複數據, 金額重複出到Report明顯不合理  ***simon***
	2019-11-12 fix 離場 @pTDate 過濾不對問題
	2019-11-14 fix 成本PitTranCapital計算不對問題
	2019-11-19 入場多個Marker單時，合併為一行

	EXEC spq.GetRptRoveTranDetail '2100054264',0,'','2019-11-01','2019-11-20'
	*/
      @pAgentCodeIn VARCHAR(14) = '',
      @pCompNo INT = 0,
	  @pCageCodeIn VARCHAR(14) = '',
      @pFDate DATETIME2 = NULL,
      @pTDate DATETIME2 = NULL
    )
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRtnList TABLE (
			TranDate    DATETIME2,       --交易時間
            TranType		VARCHAR(10), --交易類型:CI 開工,CO 完場,RM 回M,CS 存款,CR 取款
			CurrCode        VARCHAR(3),  --交易貨幣
			CompNo		    INT,         --
			CompCName		NVARCHAR(60),--埸館
			CageCodeIn		VARCHAR(14), 
			AgentCodeIn	    VARCHAR(14), 
			AgentCode		NVARCHAR(20),
            AgentCode_Display NVARCHAR(30),
            AgentCode_Old	NVARCHAR(20),
			AgentCName	    NVARCHAR(50),
			AgentIDNo       VARCHAR(50),  --戶口證件號碼
			CustomerID      BIGINT, 
			CustName        NVARCHAR(50), --客人
			CusIDNo         VARCHAR(30),  --客人證件號碼
			VIPCardNo       VARCHAR(200),  --客人VIP卡號
			CapitalAmtM     NUMERIC(18,4),--本金(M)
			PitIOURefNo     VARCHAR(500),  --借款單編號
			CapitalAmtCC    NUMERIC(18,4),--本金(卡C)
			CapitalAmtC    NUMERIC(18,4), --本金(C)
			CapitalAmtWC    NUMERIC(18,4), --本金(WC)
		    CapitalAmtCA    NUMERIC(18,4), --本金(現碼)
		    CapitalAmtSM    NUMERIC(18,4), --本金(存M)
		    CapitalAmtCH    NUMERIC(18,4), --本金(泥)
		    CapitalAmtCCRD    NUMERIC(18,4), --本金(碌卡)
		    CapitalAmtWKM    NUMERIC(18,4), --本金(工作碼M)
		    CapitalAmtWKC    NUMERIC(18,4), --本金(工作碼C)
		    CapitalAmtPM    NUMERIC(18,4), --本金(Poker碼M)
		    CapitalAmtPC    NUMERIC(18,4), --本金(Poker碼C)
            CapitalAmtSum    NUMERIC(18,4), --本金(總本金)
		    WinLossAmt         NUMERIC(18,4),--輸贏數
		    LeaveAmtR    NUMERIC(18,4),   --離枱(回M)
		    LeaveAmtD    NUMERIC(18,4),   --離枱(存)
		    LeaveAmtT    NUMERIC(18,4),   --離枱(袋)
		    LeaveAmtTIP    NUMERIC(18,4),   --離枱(小費)
		    LeaveAmtK    NUMERIC(18,4),   --離枱(取現)
		    LeaveAmtS    NUMERIC(18,4),   --離枱(轉)
		   IOUAmount    NUMERIC(18,4),    --借款
		   IOUSetAmount    NUMERIC(18,4), --還款
		   IOURefNo        VARCHAR(15),   --借款單編號
		   RoveRefNo       VARCHAR(30),   --巨額報告書編號
		   StoreType       VARCHAR(10),   --存取類型 TRANSFER 轉賬，CASH 現金，
		   StoreCurrCode   VARCHAR(3),    --存取貨幣
		   StoreTranType   VARCHAR(2),    --類別
		   StoreAmt      NUMERIC(18,4),   --存取金額
		   Remark     NVARCHAR(2000)       --備註
		);
	/*--dbml
	SELECT * FROM @sRtnList
	RETURN  
	--*/

    --開工，完場
	;WITH ctePitTran AS (
		SELECT pt.RowID,pt.CompNo, mc.wCName AS CompCName,pt.CageCodeIn, pt.AgentCodeIn,pt.CurrCode, pt.CheckInDT, pt.CheckOutDT,pt.RollTranNo,pt.RecStatus ,pt.Remark
		FROM SUNERP.dbo.PitTran AS pt
		INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
		WHERE  (ISNULL(@pCompNo,0) = 0 OR pt.CompNo = @pCompNo)
				AND(@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
				AND(@pFDate IS NULL OR pt.CheckInDT >= @pFDate OR (pt.RecStatus = 'T' AND pt.CheckOutDT >= @pFDate))
                AND(@pTDate IS NULL OR pt.CheckInDT <= @pTDate  OR (pt.RecStatus = 'T' AND pt.CheckOutDT <= @pFDate))
				AND(ISNULL(@pAgentCodeIn,'') = ''OR pt.AgentCodeIn = ISNULL(@pAgentCodeIn,''))
	),ctePitTranCapital AS (
		SELECT ptc.PitTranRID, ptc.RecType, ptc.LeaveAction, ptc.AmtType,SUM(ptc.Amt) AS Amt
		FROM ctePitTran tpt
		INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
		WHERE ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID,ptc.RecType, ptc.LeaveAction, ptc.AmtType
	),ctePitTranCapitalType AS(
	    SELECT ptc.PitTranRID,
		CapitalAmtC = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'C' THEN ptc.Amt ELSE 0 END),
		CapitalAmtCA = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'CA' THEN ptc.Amt ELSE 0 END),
		CapitalAmtCC = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'CC' THEN ptc.Amt ELSE 0 END),
		CapitalAmtCCRD = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'CCRD' THEN ptc.Amt ELSE 0 END),
		CapitalAmtCH = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'CH' THEN ptc.Amt ELSE 0 END),
		CapitalAmtCMM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'CMM' THEN ptc.Amt ELSE 0 END),
		CapitalAmtM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'M' THEN ptc.Amt ELSE 0 END),
		CapitalAmtMM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'MM' THEN ptc.Amt ELSE 0 END),
		CapitalAmtPC = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'PC' THEN ptc.Amt ELSE 0 END),
		CapitalAmtPM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'PM' THEN ptc.Amt ELSE 0 END),
        CapitalAmtSM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'SM' THEN ptc.Amt ELSE 0 END),
		CapitalAmtWC = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'WC' THEN ptc.Amt ELSE 0 END),
		CapitalAmtWKC = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'WKC' THEN ptc.Amt ELSE 0 END),
		CapitalAmtWKM = SUM(CASE WHEN ptc.RecType= 'Capital' AND ptc.AmtType = 'WKM' THEN ptc.Amt ELSE 0 END),
		CapitalAmtSum =  SUM(CASE WHEN ptc.RecType= 'Capital' THEN ptc.Amt ELSE 0 END),
		LeaveAmtBTIP = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'BTIP' THEN ptc.Amt ELSE 0 END),
		LeaveAmtD = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'D' THEN ptc.Amt ELSE 0 END),
		LeaveAmtK = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'K' THEN ptc.Amt ELSE 0 END),
		LeaveAmtR = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'R' THEN ptc.Amt ELSE 0 END),
		LeaveAmtS = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'S' THEN ptc.Amt ELSE 0 END),
		LeaveAmtT = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'T' THEN ptc.Amt ELSE 0 END),
        LeaveAmtTIP = SUM(CASE WHEN ptc.RecType= 'Leave' AND ptc.LeaveAction = 'TIP' THEN ptc.Amt ELSE 0 END),
		LeaveAmtSum = SUM(CASE WHEN ptc.RecType= 'Leave' THEN ptc.Amt ELSE 0 END)
		FROM ctePitTranCapital ptc
		GROUP BY ptc.PitTranRID
	),
	ctePitCust AS (
	   --去掉重複, 因爲PitTran裏面有金額, 金額Record重複顯示出Report明顯不合理. 2019-10-30_21:51:15 ***simon***
		SELECT pt.RowID AS PitTranRID, STRING_AGG(ci.IDNo,',') AS IDNo, MAX(ptc.ReferRID) AS ReferRID, 
				STRING_AGG(IIF(ptc.CustType IN('OWNER'), '',ptc.CustName),'') AS CustName --OWNER爲戶主,不顯示
			FROM  ctePitTran pt
			LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
			LEFT JOIN SUNERP.dbo.CustomerID ci ON ptc.ReferRID=ci.RowID AND ptc.CustType = 'CUST'
			GROUP BY pt.RowID
	),cteIOURefNo AS (
	   --2019-11-19 入場多個Marker單時，合併為一行
	   SELECT wTranNo, wIOURefNo = CONVERT(VARCHAR(500),(SELECT wIOURefNo + ',' FROM Rollsmary.dbo.eRollTranDtlIOU WHERE wTranNo = rti.wTranNo FOR XML PATH('')))
	   FROM Rollsmary.dbo.eRollTranDtlIOU rti 
	   GROUP BY wTranNo
	)
	INSERT INTO @sRtnList
	SELECT pt.CheckInDT AS TranDate, 'CI' AS TranType, pt.CurrCode, pt.CompNo, pt.CompCName,pt.CageCodeIn, ma.wAgentCodeIn AS AgentCodeIn,ma.wAgentCode AS AgentCode,
	       ma.wAgentCode_Display AS AgentCodeDisplay, ma.wAgentCode_Old AS AgentCodeOld, ma.wCName AS AgentCName,ma.wIDNo AS AgentIDNo,
		   cpc.ReferRID AS CustomerID, cpc.CustName,cpc.IDNo AS CusIDNo,'' AS VIPCardNo,ISNULL(ptct.CapitalAmtM,0) AS CapitalAmtM, IIF(rti.wIOURefNo IS NULL,'',LEFT(rti.wIOURefNo,LEN(rti.wIOURefNo) - 1)) AS PitIOURefNo,
		   ISNULL(ptct.CapitalAmtCC,0) AS CapitalAmtCC,ISNULL(ptct.CapitalAmtC,0) AS CapitalAmtC,ISNULL(ptct.CapitalAmtWC,0) AS CapitalAmtWC,
		   ISNULL(ptct.CapitalAmtCA,0) AS CapitalAmtCA,ISNULL(ptct.CapitalAmtSM,0) AS CapitalAmtSM,ISNULL(ptct.CapitalAmtCH,0) AS CapitalAmtCH,
		   ISNULL(ptct.CapitalAmtCCRD,0) AS CapitalAmtCCRD,ISNULL(ptct.CapitalAmtWKM,0) AS CapitalAmtWKM,
		   ISNULL(ptct.CapitalAmtWKC,0) AS CapitalAmtWKC,ISNULL(ptct.CapitalAmtPM,0) AS CapitalAmtPM,ISNULL(ptct.CapitalAmtPC,0) AS CapitalAmtPC,
           ISNULL(ptct.CapitalAmtSum,0) AS CapitalAmtSum, 0 AS WinLossAmt,
		   0 AS LeaveAmtR,0 AS LeaveAmtD,0 AS LeaveAmtT,
		   0 AS LeaveAmtTIP,0 AS LeaveAmtK,0 AS LeaveAmtS,0 AS IOUAmount,0 AS IOUSetAmount,'' AS IOURefNo,
		   '' AS RoveRefNo, '' AS StoreType, '' AS StoreCurrCode, '' AS StoreTranType, 0 AS StoreAmt, pt.Remark
	FROM ctePitTran pt 
	INNER JOIN Rollsmary.dbo.mAgent ma On pt.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN ctePitCust cpc ON cpc.PitTranRID = pt.RowID
	--LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID 
	--LEFT JOIN SUNERP.dbo.CustomerID ci ON ptc.ReferRID=ci.RowID AND ptc.CustType = 'CUST'
	--LEFT JOIN SUNERP.dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
	LEFT JOIN cteIOURefNo rti ON rti.wTranNo = pt.RollTranNo
	LEFT JOIN ctePitTranCapitalType ptct On ptct.PitTranRID =  pt.RowID 
	WHERE (@pFDate IS NULL OR pt.CheckInDT >= @pFDate)
          AND(@pTDate IS NULL OR pt.CheckInDT <= @pTDate)
	UNION ALL
	SELECT pt.CheckOutDT AS TranDate, 'CO' AS TranType, pt.CurrCode, pt.CompNo, pt.CompCName,pt.CageCodeIn, ma.wAgentCodeIn AS AgentCodeIn,ma.wAgentCode AS AgentCode,
	       ma.wAgentCode_Display AS AgentCodeDisplay, ma.wAgentCode_Old AS AgentCodeOld, ma.wCName AS AgentCName,ma.wIDNo AS AgentIDNo,
		   cpc.ReferRID AS CustomerID, cpc.CustName,cpc.IDNo AS CusIDNo,'' AS VIPCardNo,0 AS CapitalAmtM, '' AS PitIOURefNo,
		   0 AS CapitalAmtCC,0 AS CapitalAmtC,0 AS CapitalAmtWC,
		   0 AS CapitalAmtCA,0 AS CapitalAmtSM,0 AS CapitalAmtCH,
		   0 AS CapitalAmtCCRD,0 AS CapitalAmtWKM,
		   0 AS CapitalAmtWKC,0 AS CapitalAmtPM,0 AS CapitalAmtPC,
           0 AS CapitalAmtSum, (ISNULL(ptct.LeaveAmtSum,0) - ISNULL(ptct.CapitalAmtSum,0)) AS WinLossAmt,
		   ISNULL(ptct.LeaveAmtR,0) AS LeaveAmtR,ISNULL(ptct.LeaveAmtD,0) AS LeaveAmtD,ISNULL(ptct.LeaveAmtT,0) AS LeaveAmtT,
		   ISNULL(ptct.LeaveAmtTIP,0) AS LeaveAmtTIP,ISNULL(ptct.LeaveAmtK,0) AS LeaveAmtK,ISNULL(ptct.LeaveAmtS,0) AS LeaveAmtS,0 AS IOUAmount,0 AS IOUSetAmount,'' AS IOURefNo,
		   '' AS RoveRefNo, '' AS StoreType, '' AS  StoreCurrCode, '' AS StoreTranType, 0 AS StoreAmt, pt.Remark
	FROM ctePitTran pt 
	INNER JOIN Rollsmary.dbo.mAgent ma On pt.AgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN ctePitCust cpc ON cpc.PitTranRID = pt.RowID
	--LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID 
	--LEFT JOIN SUNERP.dbo.CustomerID ci ON ptc.ReferRID=ci.RowID AND ptc.CustType = 'CUST'
	--LEFT JOIN Rollsmary.dbo.mCustomer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
	--LEFT JOIN Rollsmary.dbo.eRollTranDtlIOU rti ON rti.wTranNo = pt.RollTranNo
	LEFT JOIN ctePitTranCapitalType ptct On ptct.PitTranRID =  pt.RowID 
	WHERE pt.RecStatus = 'T' AND (@pFDate IS NULL OR  pt.CheckOutDT >= @pFDate)
                AND(@pTDate IS NULL  OR pt.CheckOutDT <= @pTDate)


	--回M
	;WITH cteIOU AS (
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wTranType, wAgentCodeIn, wRefNo, wCurrCode, wAmount, wRemark,
	         wStatus, wTotSetAmt,  wCustomerRid, wVoidRid, wIsVoid, wAmountHKD, wTotSetAmtHKD, wGuid, wRoveRefNo
	   FROM  Rollsmary.dbo.eIOUTran iou 
	)
	INSERT INTO @sRtnList
    SELECT ioub.wCurDateTime AS TranDate, 'RM' AS TranType, ioub.wCurrCode AS CurrCode, ioub.wCompNo AS CompNo, mc.wCName AS CompCName,ioub.wCageCodeIn AS CageCodeIn, ma.wAgentCodeIn AS AgentCodeIn, ma.wAgentCode AS AgentCode,
	       ma.wAgentCode_Display AS AgentCodeDisplay, ma.wAgentCode_Old AS AgentCodeOld, ma.wCName AS AgentCName,ma.wIDNo AS AgentIDNo,
		   ioub.wCustomerRid AS CustomerID, ct.wCustCName AS CustName, ct.wIDNo AS CusIDNo,'' AS VIPCardNo, 0 AS CapitalAmtM, '' AS PitIOURefNo,
		   0 AS CapitalAmtCC,0 AS CapitalAmtC,0 AS CapitalAmtWC,
		   0 AS CapitalAmtCA,0 AS CapitalAmtSM,0 AS CapitalAmtCH,
		   0 AS CapitalAmtCCRD,0 AS CapitalAmtWKM,
		   0 AS CapitalAmtWKC,0 AS CapitalAmtPM,0 AS CapitalAmtPC,
           0 AS CapitalAmtSum,0 AS WinLossAmt,
		   0 AS LeaveAmtR,0 AS LeaveAmtD,0 AS LeaveAmtT,
		   0 AS LeaveAmtTIP,0 AS LeaveAmtK,0 AS LeaveAmtS, iou.wAmount AS IOUAmount,(ioub.wAmount * -1) AS IOUSetAmount, ioub.wRefNo AS IOURefNo,
		   ioub.wRoveRefNo AS RoveRefNo, '' AS StoreType, '' AS  StoreCurrCode, '' AS StoreTranType, 0 AS StoreAmt, ioub.wRemark AS wRemark
	FROM  cteIOU ioub 
	INNER JOIN Rollsmary.dbo.mAgent ma On ioub.wAgentCodeIn = ma.wAgentCodeIn 
	INNER JOIN cteIOU iou ON iou.wRefNo = ioub.wRefNo AND RIGHT(iou.wTranType,1) = 'O'
	INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = ioub.wCompNo
	LEFT JOIN Rollsmary.dbo.mCustomer ct ON ioub.wCustomerRid = ct.RowID 
    WHERE  ioub.wIsVoid = 'N' AND RIGHT(ioub.wTranType,1) = 'R' AND (ISNULL(@pCompNo,0) = 0 OR ioub.wCompNo = @pCompNo)
				AND(@pCageCodeIn = '' OR ioub.wCageCodeIn = @pCageCodeIn)
				AND(@pFDate IS NULL OR ioub.wCurDateTime >= @pFDate)
                AND(@pTDate  IS NULL OR ioub.wCurDateTime <= @pTDate)
				AND(ISNULL(@pAgentCodeIn,'') = ''OR ioub.wAgentCodeIn = ISNULL(@pAgentCodeIn,''))

    --存款，取款
	;WITH cteChipTran AS(
	    SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wTranType, wAgentCodeIn, wRefNo, wChipCode, wCashChip,
		       wStoreType, wType, wSysRemark, wRemark, wStatus,  wGuid, wUpdBy, wUpdDt, wIOURefNo, wCustomerRid, wCurrCode, wFxRate
		FROM RollsMary.[dbo].[eChipTran] 
	)
	INSERT INTO @sRtnList
	SELECT ct.wCurDateTime AS TranDate, ct.wTranType AS TranType, ct.wCurrCode AS CurrCode, ct.wCompNo AS CompNo, mc.wCName AS CompCName,ct.wCageCodeIn AS CageCodeIn, ma.wAgentCodeIn AS AgentCodeIn, ma.wAgentCode AS AgentCode,
	       ma.wAgentCode_Display AS AgentCodeDisplay, ma.wAgentCode_Old AS AgentCodeOld, ma.wCName AS AgentCName,ma.wIDNo AS AgentIDNo,
		   ct.wCustomerRid AS CustomerID, c.wCustCName AS CustName, c.wIDNo AS CusIDNo,'' AS VIPCardNo, 0 AS CapitalAmtM, '' AS PitIOURefNo,
		   0 AS CapitalAmtCC,0 AS CapitalAmtC,0 AS CapitalAmtWC,
		   0 AS CapitalAmtCA,0 AS CapitalAmtSM,0 AS CapitalAmtCH,
		   0 AS CapitalAmtCCRD,0 AS CapitalAmtWKM,
		   0 AS CapitalAmtWKC,0 AS CapitalAmtPM,0 AS CapitalAmtPC,
           0 AS CapitalAmtSum,0 AS WinLossAmt,
		   0 AS LeaveAmtR,0 AS LeaveAmtD,0 AS LeaveAmtT,
		   0 AS LeaveAmtTIP,0 AS LeaveAmtK,0 AS LeaveAmtS,
		   0 AS IOUAmount,0 AS IOUSetAmount, '' AS IOURefNo,
		   '' AS RoveRefNo, CASE WHEN EXISTS(SELECT 1 FROM cteChipTran ctt WHERE ctt.wGuid = ct.wGuid AND ctt.wTranType <> ct.wTranType) THEN 'TRANSFER' ELSE 'CASH' END AS StoreType, 
		   ct.wCurrCode AS  StoreCurrCode, ct.wTranType AS StoreTranType, CASE WHEN ct.wTranType = 'CS' THEN ct.wCashChip ELSE ct.wCashChip * -1 END AS StoreAmt, ct.wRemark AS wRemark
	FROM cteChipTran ct
	INNER JOIN Rollsmary.dbo.mAgent ma On ct.wAgentCodeIn = ma.wAgentCodeIn 
	INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = ct.wCompNo
	LEFT JOIN Rollsmary.dbo.mCustomer c ON ct.wCustomerRid = c.RowID 
    WHERE  ct.wStatus = 'O' AND (ISNULL(@pCompNo,0) = 0 OR ct.wCompNo = @pCompNo)
				AND(@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				AND(@pFDate IS NULL OR ct.wCurDateTime >= @pFDate)
                AND(@pTDate  IS NULL OR ct.wCurDateTime <= @pTDate)
				AND(ISNULL(@pAgentCodeIn,'') = ''OR ct.wAgentCodeIn = ISNULL(@pAgentCodeIn,''))


	--vipID
	;WITH cteVIPCardLst AS
     (
 	   SELECT c.wAgentCodeIn,c.wCustomerRID, comp.wCompNo,c.wMemberClubID
 	   FROM Rollsmary.dbo.mCustomerMemberClub AS c
 	   INNER JOIN Rollsmary.dbo.mLookUp l ON l.wType = 'MEMBERSHIP_CLUB'
 						  AND c.wMemberClubRID = l.wSeqNo
 	   INNER JOIN Rollsmary.dbo.mCompMemberClub comp ON comp.wCode = l.wCode
     ),cteGroupedVIPCard AS
     (
 	   SELECT vcl.wAgentCodeIn,vcl.wCustomerRID,vcl.wCompNo,
 		      wMemberClubID = STUFF((   SELECT ', ' + vcl2.wMemberClubID
 							   FROM cteVIPCardLst AS vcl2
 							   WHERE vcl2.wAgentCodeIn = vcl.wAgentCodeIn
 								    AND vcl2.wCustomerRID = vcl.wCustomerRID
 								    AND vcl2.wCompNo = vcl.wCompNo
 							   FOR XML PATH('')
 						    ), 1, 2, ''
 						   )
 	   FROM cteVIPCardLst AS vcl
 	   GROUP BY vcl.wAgentCodeIn,vcl.wCustomerRID,vcl.wCompNo
     )
	 UPDATE @sRtnList SET VIPCardNo = gc.wMemberClubID FROM @sRtnList rl
	 INNER JOIN cteGroupedVIPCard gc ON gc.wAgentCodeIn = rl.AgentCodeIn AND gc.wCompNo = rl.CompNo AND gc.wCustomerRID = rl.CustomerID

	SELECT * FROM @sRtnList
	ORDER BY TranDate

END
GO
