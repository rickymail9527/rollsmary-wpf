SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSTelebeAgentBuyPoint] (
/*
版面: 電投買點SMS

Exec  [telb].[SCMv3_GetSMSTelebeAgentBuyPoint]  10000000010555

*/
	@pTelebetTranDtlRID BIGINT --SUNERP.dbo.TelebetWalletTran.RowID
)AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*
聯盟E城
電投買點
(XX) 345組 22058 董夢夢
佔成: (XX) 345組 22058 - 50%

客人: XX22058-0006 6
支出金額: 10 萬 HKD
點數買入: 20 萬

跟單員工: 系統 
授權主管: 系統
入數日期: 2019-04-03 19:28 UTC+8
(如有任何查詢，請致電聯絡我們，查詢電話： +63-2299-1988)

*/
	DECLARE @sAuthByUsrId VARCHAR(15),
			@sAgentRatio NUMERIC(18,4)

	DECLARE @sRtnTable TABLE(
		RowID  BIGINT,        --dbo.TelebetTranDtl.RowID
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30), --Line3 A
		AgentCName NVARCHAR(50),--Line3 B
		RatioStr NVARCHAR(30),
		TelbCust_Display  NVARCHAR(30), --Line4 A
		TelbCustCName     NVARCHAR(30), --Line4 B
		CRAmount          NUMERIC(18,4) NOT NULL DEFAULT 0, --Line5 A
		CRCurrCode          VARCHAR(3),   --Line5 A + B
		Point			 NUMERIC(18,4) NOT NULL DEFAULT 0,--Line6
		UpdByUsrId VARCHAR(15), --Line11
		AuthByUsrId VARCHAR(15),--Line12
		UpdDt DATETIME2(7) NOT NULL--Line13
	);

	SELECT @sAuthByUsrId = mu.wUsrId
	FROM SUNERP.dbo.TelebetTranDtlFundInRef ttdfir
	INNER JOIN RollsMary.dbo.eChipTran ct ON ct.wGuid = ttdfir.UUID
	INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ct.wAuthBy
	WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
		  ttdfir.ActionType = 'CHIPB'

	SELECT @sAgentRatio = ISNULL(ebpta.wRatio,0)  
	FROM SUNERP.dbo.TelebetTranDtl ttd  
	INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	LEFT JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	LEFT JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ttd.RowID = @pTelebetTranDtlRID  
	
	INSERT INTO @sRtnTable ( RowID,
	                         AgentCodeIn,
	                         AgentCode_Display,
	                         AgentCName,
							 RatioStr,
	                         TelbCust_Display,
	                         TelbCustCName,
	                         CRAmount,
	                         CRCurrCode,
	                         Point,
	                         UpdByUsrId,
	                         AuthByUsrId,
	                         UpdDt)
	SELECT ttd.RowID,
		   tt.AgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName,
		   CONCAT(' - ',FORMAT(ISNULL(@sAgentRatio,tt.Ratio),N'#,##0.####'),'%') AS wRatioStr,
		   c.wTelbCustomerID,
		   c.wCustCName,
		   ttd.Amount * (1-ISNULL(@sAgentRatio,tt.Ratio)/100),
		   tt.CurrCode,
		   ttd.Amount,
		   u.wUsrId AS wUpdByUsrId,
		   ISNULL(@sAuthByUsrId,''),
		   ttd.UpdDT
	FROM SUNERP.dbo.TelebetTranDtl ttd
	INNER JOIN SUNERP.dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer AS c ON tt.CustomerRID = c.RowID 
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ttd.UpdBy 
	WHERE ttd.RowID = @pTelebetTranDtlRID;


	SELECT *  FROM @sRtnTable;

END
GO
