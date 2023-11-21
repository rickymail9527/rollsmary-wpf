SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSTelebetWalletAgentAssignPoint] (
/*
版面: api: telebetAssignPoint call 完發SMS
Remark: R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點)， 參考sp:GetSMSTelebetWalletAgentAssignPoint
Exec  [telb].[SCMv3_GetSMSTelebetWalletAgentAssignPoint]  10000000010555

*/
	@pRowID BIGINT --SUNERP.dbo.TelebetWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;

/*
錢包至電投戶口

聯盟E城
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
		    @sUUID  VARCHAR(30),
			@sAdmissionID BIGINT,  
			@sCRAmount  NUMERIC(18,4),
			@sTableAmt DECIMAL(18,4),--臺面數,即好E投累計點數額
			@sCurrCode  VARCHAR(3),
			@sTelbCust_Display NVARCHAR(30),
			@sTelbCustCName  NVARCHAR(30),
			@sWalletTotalBalStr NVARCHAR(200) = N'', --好E投累計點數額  CNY:1,234  萬 HKD:548  萬
			@sTelbTranVer INT, --1 = 電投, 2 = 好易投
			@sRatio NUMERIC(18,4)

	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --telb.eTelebetAgentWalletTran.RowID
		AgentCodeIn VARCHAR(14) NOT NULL,
		LineGrpCompCName NVARCHAR(40), --Line2
		AgentCode_Display NVARCHAR(30), --Line3 A
		AgentCName NVARCHAR(50),--Line3 B
		TelbCust_Display  NVARCHAR(30), --Line4 A
		TelbCustCName     NVARCHAR(30), --Line4 B
		CRAmount          NUMERIC(18,4), --Line5 A
		CRCurrCode          VARCHAR(3),   --Line5 A + B
		Point			 NUMERIC(18,4),--Line6
		WalletTotalBalStr NVARCHAR(200), --Line8 ~ 9
		UpdByCName NVARCHAR(30), --Line11
		AuthByCName NVARCHAR(30),--Line12
		UpdDt DATETIME2(7) NOT NULL, --Line13
		RatioStr NVARCHAR(30),
		TelbTranVer INT
	);

	SELECT @sAgentCodeIn = AgentCodeIn, @sUUID = UUID
	FROM SUNERP.dbo.TelebetWalletTran
	WHERE RowID = @pRowID;

	SELECT 	@sTelbCust_Display =  c.wTelbCustomerID, --客人: (JJ) 456組 9999-0001 必勝客 
	        @sTelbCustCName = c.wCustCName,
			@sAdmissionID = tt.AdmissionID,
			@sTelbTranVer = tt.TelbTranVer,
			@sRatio = tt.Ratio
	FROM SUNERP.dbo.TelebetTranDtl AS ttd 
	INNER JOIN SUNERP.dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer AS c ON tt.CustomerRID = c.RowID 
	LEFT JOIN RollsMary.dbo.mAgent AS m ON m.wAgentCodeIn = @sAgentCodeIn
	WHERE ttd.UUID = @sUUID;

	--更新 2018-07-11 12:00 USER CONFIRM 是SHOW 客人的枱面數
	--貨幣跟eTelebetTran,  不用顯示多貨幣.
	--未離場用這種方法拿已經是最新的
	SELECT @sTableAmt = tghb.CustCurTableBal / 10000
	FROM SUNERP.dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @sAdmissionID
		
    SELECT @sCurrCode = CurrCode FROM SUNERP.dbo.TelebetTran WHERE AdmissionID = @sAdmissionID;
	IF ISNULL(@sCurrCode,'') = ''
	BEGIN
		SELECT @sCurrCode = CurrCode FROM SUNERP.dbo.TelebetWalletTran WHERE RowID = @pRowID; 
	END	

	SET @sWalletTotalBalStr = CONCAT(@sCurrCode, ':', FORMAT(ISNULL(@sTableAmt,0),N'#,##0.#### 萬'))	 
	
	INSERT INTO @sRtnTable ( RowID,
	                         AgentCodeIn,
	                         LineGrpCompCName,
	                         AgentCode_Display,
	                         AgentCName,
	                         TelbCust_Display,
	                         TelbCustCName,
	                         CRAmount,
	                         CRCurrCode,
	                         Point,
	                         WalletTotalBalStr,
	                         UpdByCName,
	                         AuthByCName,
	                         UpdDt, 
							 RatioStr,
							 TelbTranVer)
	SELECT  twt.RowID,
			twt.AgentCodeIn,
			clg.wLineGrpCompCName,
			ma.wAgentCode_Display,
			ma.wCName,
			@sTelbCust_Display,
			@sTelbCustCName,
			twt.Amount * (1-twt.Ratio/100),
			twt.CurrCode,
			twt.Amount,
			@sWalletTotalBalStr,
			u.wCName,
			au.wCName,
			twt.UpdDT,
			CONCAT(' - ',FORMAT(@sRatio,N'#,##0.####'),'%') AS wRatioStr,
			@sTelbTranVer
	FROM SUNERP.dbo.TelebetWalletTran twt 
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = twt.AgentCodeIn 
	LEFT JOIN RollsMary.dbo.mCompanyLineGrp clg ON clg.wCompNo = twt.CompNo AND clg.wCageCodeIn = twt.CageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
	LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = twt.UpdBy 
	LEFT JOIN RollsMary.dbo.mUsr au ON au.RowID = twt.AuthBy 
	WHERE twt.RowID = @pRowID


	SELECT *  FROM @sRtnTable;

END

GO
