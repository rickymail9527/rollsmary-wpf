SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptTelebetTranTransferFund]
(
/*
 版面：報表->E城-> e城點數轉移報表
 Remark: SCM V3 (OP#23489, [SCM V3] 報表)
 exec [spq].[GetRptTelebetTranTransferFund] '2018-10-04 02:01:43','2019-12-04 02:01:43',0
*/
	@pFromDate DATETIME,
	@pToDate DATETIME,
	@pTelbTranVer INT -- 0 所有 1 電投  2 好E投
)
AS 
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sFromDate DATETIME2,
			@sToDate  DATETIME2

	SET @sFromDate = CONVERT(DATE,@pFromDate);
	SET @sToDate =  CONVERT(DATE,DATEADD(DD,1,@pToDate))


	;WITH cteTelTranGrp AS (
		SELECT ttd.RefRID, MAX(Amount) AS Amount,
		   CrtTimestamp = 	MAX(ttd.CrtTimestamp),
		   UpdBy = MAX(UpdBy),
		   FromAdmissionID =  (SELECT TOP 1 AdmissionID FROM dbo.TelebetTranDtl  WHERE RefRID = ttd.RefRID AND ActionType = 'TRANSFER_FUND_OUT'),
		   ToAdmissionID =  (SELECT TOP 1 AdmissionID FROM dbo.TelebetTranDtl  WHERE RefRID = ttd.RefRID  AND ActionType = 'TRANSFER_FUND_IN')
		FROM dbo.TelebetTranDtl ttd
		WHERE ttd.ActionType IN('TRANSFER_FUND_IN','TRANSFER_FUND_OUT') AND
			  ttd.CrtTimestamp >= @pFromDate AND 
			  ttd.CrtTimestamp < @sToDate
		GROUP BY ttd.RefRID
	),cteResult AS (
		SELECT ttg.*,
		       CASE ttf.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END AS FromTelbTranVerName,
			   CASE ttt.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END AS ToTelbTranVerName,
			   ttf.AgentCodeIn,
			   AgentCode_Display =  ma.wAgentCode_Display,
			   AgentCName =  ma.wCName,
			   ActionType = 'TRANSFER_FUND',
			   ttf.CurrCode,
		   	   CustName = c.wCustCName,
			   --TelbCustomerNumID = c.wTelbCustomerNumID,
			   TelbCustomerNumID = c.wTelbCustomerID,--2019-04-18,電投客人編號--格式：JJ59999-0017
			   UpdByCName = u.wCName 
		FROM cteTelTranGrp ttg 
		INNER JOIN dbo.TelebetTran ttf ON ttf.AdmissionID =  ttg.FromAdmissionID
		INNER JOIN dbo.TelebetTran ttt ON ttt.AdmissionID = ttg.ToAdmissionID
		INNER JOIN RollsMary.dbo.mAgent ma ON ttf.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mCustomer c ON c.RowID = ttf.CustomerRID
		LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ttg.UpdBy
		WHERE (ISNULL(@pTelbTranVer,0) = 0 OR ttf.TelbTranVer = @pTelbTranVer)
	)
	SELECT * FROM cteResult;

END
GO
