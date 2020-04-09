SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetSMSTelebetWalletAgentAssignPoint] (
/*
版面:  好E投錢包SMS  -> 電投戶口錢包->Queue
Remark: 2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
Exec  [telb].[GetSMSTelebetWalletAgentAssignPoint]  10000000010251

*/
	@pRowID BIGINT --telb.eTelebetAgentWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;

/*
錢包至電投戶口

好E投買點     --Line1  wEasyBetBuyPoint 
馬尼拉晨麗2太陽城   --Line2 
(JJ) 456組 9999 陳大文  --Line3 A + B
客人: (JJ) 456組 9999-0001 必勝客 --Line4 A + B
支出金額: 100萬 CNY (有HKD，CNY)  --Line5
點數買入：100 萬  --Line6
好E投累計點數額：(客人買點後，電投戶口好E投的累計點數，包括已買點數) --Line7
CNY:1,234  萬  --Line8 ~ 9
HKD:548  萬  
             --Line10
跟單員工: 100563  --Line11
授權主管: 14020009  --Line12
入數日期: 2017-08-16 23:26 UTC+8  --Line13
(如有任何查詢，請致電聯絡我們，查詢電話： +63-2299-1988) --Line14

*/
	DECLARE @sAgentCodeIn  VARCHAR(14),
		    @sGuid  VARCHAR(30),
			@sSessionID BIGINT,  
			@sCRAmount  NUMERIC(18,4),
			@sTableAmt DECIMAL(18,4),--臺面數,即好E投累計點數額
			@sCurrCode  VARCHAR(3),
			@sTelbCust_Display NVARCHAR(30),
			@sTelbCustCName  NVARCHAR(30),
			@sWalletTotalBalStr NVARCHAR(200) = N'' --好E投累計點數額  CNY:1,234  萬 HKD:548  萬

	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --telb.eTelebetAgentWalletTran.RowID
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wLineGrpCompCName NVARCHAR(40), --Line2
		wAgentCode_Display NVARCHAR(30), --Line3 A
		wAgentCName NVARCHAR(30),--Line3 B
		wTelbCust_Display  NVARCHAR(30), --Line4 A
		wTelbCustCName     NVARCHAR(30), --Line4 B
		wCRAmount          NUMERIC(18,4), --Line5 A
		wCRCurrCode          VARCHAR(3),   --Line5 A + B
		wPoint			 NUMERIC(18,4),--Line6
		wWalletTotalBalStr NVARCHAR(200), --Line8 ~ 9
		wUpdByCName NVARCHAR(30), --Line11
		wAuthByCName NVARCHAR(30),--Line12
		wUpdDt DATETIME2(7) NOT NULL --Line13
	);
	--好E投累計點數額  CNY:1,234  萬 HKD:548  萬 
	DECLARE @sWalletBal TABLE(
		wRowNum INT,
		wCurrCode VARCHAR(3),
		wAmountMsg  NVARCHAR(20)
	);

	SELECT @sAgentCodeIn = wAgentCodeIn, @sGuid = wGuid
		FROM telb.eTelebetAgentWalletTran
		WHERE RowID = @pRowID;

	SELECT 	@sTelbCust_Display =  c.wTelbCustomerID, --客人: (JJ) 456組 9999-0001 必勝客 
	        @sTelbCustCName = c.wCustCName,
			@sSessionID = tt.wSessionID
		FROM dbo.eTelebetTranDtl AS ttd INNER JOIN
				dbo.eTelebetTran AS tt ON ttd.wTelebetTranRid = tt.RowID INNER JOIN
				dbo.mCustomer AS c ON tt.wCustomerRid = c.RowID LEFT JOIN	
				dbo.mAgent AS m ON m.wAgentCodeIn = @sAgentCodeIn
		WHERE ttd.wGuid = @sGuid;

	--更新 2018-07-11 12:00 USER CONFIRM 是SHOW 客人的台面數
	--貨幣跟eTelebetTran,  不用顯示多貨幣.
	;WITH cteWinLoss
	AS (
		SELECT eebgh.wSessionID,
		SUM(eebgh.wWinlossAmt) AS wWinLoss
		FROM telb.eEasyBetGameHist eebgh
		WHERE eebgh.wSessionID = @sSessionID
		AND eebgh.wTranType = 'BH'
		GROUP BY eebgh.wSessionID
		),
	cteTelebetAmt
	AS (
		SELECT ett.wSessionID,
		SUM(CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE - 1 END * ettd.wAmount) AS wAmount
		FROM dbo.eTelebetTranDtl ettd
		INNER JOIN dbo.eTelebetTran ett
		ON ett.RowID = ettd.wTelebetTranRid
		WHERE ett.wSessionID = @sSessionID
		AND wtype IN ('FUND_IN', 'FUND_OUT')
		GROUP BY ett.wSessionID
		)		
	SELECT @sTableAmt = (ct.wAmount + ISNULL(cw.wWinLoss, 0)) / 10000 
		FROM cteTelebetAmt ct
			LEFT JOIN cteWinLoss cw
				ON cw.wSessionID = ct.wSessionID
		
    SELECT @sCurrCode = wCurrCode FROM dbo.eTelebetTran WHERE wSessionID = @sSessionID;
	IF ISNULL(@sCurrCode,'') = ''
	BEGIN
		SELECT @sCurrCode = wCurrCode FROM telb.eTelebetAgentWalletTran WHERE RowID = @pRowID; 
	END	

	SET @sWalletTotalBalStr = CONCAT(@sCurrCode, ':', FORMAT(ISNULL(@sTableAmt,0),N'#,##0.#### 萬'))	 
	
	INSERT INTO @sRtnTable ( RowID,
	                         wAgentCodeIn,
	                         wLineGrpCompCName,
	                         wAgentCode_Display,
	                         wAgentCName,
	                         wTelbCust_Display,
	                         wTelbCustCName,
	                         wCRAmount,
	                         wCRCurrCode,
	                         wPoint,
	                         wWalletTotalBalStr,
	                         wUpdByCName,
	                         wAuthByCName,
	                         wUpdDt )
	SELECT tawt.RowID,
			tawt.wAgentCodeIn,
			clg.wLineGrpCompCName,
			ma.wAgentCode_Display,
			ma.wCName,
			@sTelbCust_Display,
			@sTelbCustCName,
			tawt.wAmount * (1-tawt.wRatio/100),
			tawt.wCurrCode,
			tawt.wAmount,
			@sWalletTotalBalStr,
			u.wCName,
			au.wCName,
			tawt.wUpdDt
		FROM telb.eTelebetAgentWalletTran tawt LEFT JOIN
			 dbo.mAgent ma ON ma.wAgentCodeIn = tawt.wAgentCodeIn LEFT JOIN
             dbo.mCompanyLineGrp clg ON clg.wCompNo = tawt.wCompNo AND clg.wCageCodeIn = tawt.wCageCodeIn AND  clg.wExpireYearMth = '' AND clg.wLineGrp = ''  LEFT JOIN	
			 dbo.mUsr u ON u.RowID = tawt.wUpdBy LEFT JOIN
			 dbo.mUsr au ON au.RowID = tawt.wAuthBy 
		WHERE tawt.RowID = @pRowID


	SELECT *  FROM @sRtnTable;

END
GO
