SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--spq.GetRtpTelebetTranTransferFund
CREATE PROCEDURE [spq].[GetRtpTelebetTranTransferFund]
(
/*
 版面：報表->E城-> e城點數轉移報表
 Remark: SCM V3 (OP#23489, [SCM V3] 報表)
 exec [spq].[GetRtpTelebetTranTransferFund] '2018-10-04 02:01:43','2019-12-04 02:01:43'
*/
	@pFromDate datetime,
	@pToDate datetime
)
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sFromDate datetime2,
		@sToDate  datetime2

	set @sFromDate = convert(date,@pFromDate);

	set @sToDate =  convert(date,DATEADD(DD,1,@pToDate))


	;WITH cteTelTranGrp AS (
		SELECT ttd.RefRID, MAX(Amount) AS Amount,
		   CrtTimestamp = 	MAX(ttd.CrtTimestamp),
		   UpdBy = max(UpdBy),
		   FromAdmissionID =  (SELECT top 1 AdmissionID FROM dbo.TelebetTranDtl  where RefRID = ttd.RefRID AND ActionType = 'TRANSFER_FUND_OUT'),
		   ToAdmissionID =  (SELECT top 1 AdmissionID FROM dbo.TelebetTranDtl  where RefRID = ttd.RefRID  AND ActionType = 'TRANSFER_FUND_IN')
		 FROM dbo.TelebetTranDtl ttd
			WHERE ttd.ActionType IN('TRANSFER_FUND_IN','TRANSFER_FUND_OUT') AND
					ttd.CrtTimestamp >= @pFromDate AND ttd.CrtTimestamp < @sToDate
			GROUP BY ttd.RefRID
	),cteResult AS (
		SELECT ttg.*,
			   tt.AgentCodeIn,
			   AgentCode_Display =  ma.wAgentCode_Display,
			   AgentCName =  ma.wCName,
			   ActionType = 'TRANSFER_FUND',
			   tt.CurrCode,
		   		CustName = c.wCustCName,
			
			   UpdByCName = u.wCName 
			FROM cteTelTranGrp ttg 
				INNER JOIN dbo.TelebetTran tt ON ttg.FromAdmissionID = tt.AdmissionID
				INNER JOIN RollsMary.dbo.mAgent ma ON tt.AgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mCustomer c ON c.RowID = tt.CustomerRID
				LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ttg.UpdBy
	)
	SELECT * FROM cteResult;

END
GO
