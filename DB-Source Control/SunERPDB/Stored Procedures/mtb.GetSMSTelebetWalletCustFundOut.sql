SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSTelebetWalletCustFundOut] (   
/*
版面:  call api: telebetFundOut 或者 call sp: [telb].[SCMv3_ActionEasybetExchange] 後發SMS  
Remark: R#54743, OP#23490, [API+SP] 電投戶口至代理錢包,  
exec  [telb].[SCMv3_GetSMSTelebetWalletCustFundOut] 10000000010555
*/
	@pRowID BIGINT --telb.eTelebetAgentWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;
	
		DECLARE @sAgentCodeIn  VARCHAR(14),
		    @sUUID  VARCHAR(30),
			@sAdmissionID BIGINT, 
			@sTableAmt DECIMAL(18,4),--臺面數,即好E投累計點數額
			@sCurrCode  VARCHAR(3),
			@sTelbCust_Display NVARCHAR(30),
			@sTelbCustCName  NVARCHAR(30),
			@sWalletTotalBalStr NVARCHAR(200) = N'', --好E投累計點數：(客人賣點後，電投戶口好E投的累計點數，不包括已賣點數)  
												--4,234 萬 CNY
												--124 萬 HKD 
			@sRatio NUMERIC(18,4)


	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --telb.eTelebetAgentWalletTran.RowID
		AgentCodeIn VARCHAR(14) NOT NULL,
		LineGrpCompCName NVARCHAR(40), --Line2
		AgentCode_Display NVARCHAR(30), --Line3 A
		AgentCName NVARCHAR(30),--Line3 B
		TelbCust_Display  NVARCHAR(30), --Line4 A
		TelbCustCName     NVARCHAR(30), --Line4 B
		FundOutAmount          NUMERIC(18,4), --Line5 A
		FundOutCurrCode          VARCHAR(3),   --Line5 A + B
		Point			 NUMERIC(18,4),--Line6
		WalletTotalBalStr NVARCHAR(200), --Line8 ~ 9
		UpdByCName NVARCHAR(30), --Line11
		AuthByCName NVARCHAR(30),--Line12
		UpdDt DATETIME2(7) NOT NULL, --Line13
		RatioStr NVARCHAR(30)
	);
	

	SELECT @sAgentCodeIn = AgentCodeIn, @sUUID = UUID
	FROM SUNERP.dbo.TelebetWalletTran
	WHERE RowID = @pRowID;

	SELECT 	@sTelbCust_Display =  c.wTelbCustomerID, --客人: (JJ) 456組 9999-0001 必勝客 
	        @sTelbCustCName = c.wCustCName,
			@sAdmissionID = tt.AdmissionID,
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

	SET @sWalletTotalBalStr = CONCAT(FORMAT(ISNULL(@sTableAmt,0),N'#,##0.#### 萬 '),@sCurrCode)	 

	INSERT INTO @sRtnTable ( RowID,
	                         AgentCodeIn,
	                         LineGrpCompCName,
	                         AgentCode_Display,
	                         AgentCName,
	                         TelbCust_Display,
	                         TelbCustCName,
	                         FundOutAmount,
	                         FundOutCurrCode,
	                         Point,
	                         WalletTotalBalStr,
	                         UpdByCName,
	                         AuthByCName,
	                         UpdDt,
							 RatioStr )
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
			CONCAT(' - ',FORMAT(@sRatio,N'#,##0.####'),'%') AS wRatioStr
	FROM SUNERP.dbo.TelebetWalletTran twt 
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = twt.AgentCodeIn 
	LEFT JOIN RollsMary.dbo.mCompanyLineGrp clg ON clg.wCompNo = twt.CompNo AND clg.wCageCodeIn = twt.CageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
	LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = twt.UpdBy 
	LEFT JOIN RollsMary.dbo.mUsr au ON au.RowID = twt.AuthBy 
	WHERE twt.RowID = @pRowID


	SELECT *  FROM @sRtnTable;

END

GO
