SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFinanceAppsLivePitRequestContent]
(
	/*
		exec [spq].[GetFinanceAppsLivePitRequestContent] N'CK634364' 
		exec [spq].[GetFinanceAppsLivePitRequestContent] N'' 
	*/
	@pQRCodeID  NVARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;	

	SELECT 
           falpr.CompNo AS companyNo,
		   mc.wCName AS companyName,
           falpr.CageCodeIn AS createAreaCode,
		   ma.wCName AS authorName,
		   custma.wAgentCode AS agentCode,
           falpr.CustName AS agentName,
           falpr.CustTel AS createPhoneNo,
		   '' AS remarks,
		   '' AS expiredAt,
           falpr.ResponseRemark AS content,
           falpr.AppointmentCode AS serviceNo,
           falpr.Title AS serviceTitle,
           falpr.CurrCode AS currencyCode,
           falpr.Amt AS amount,
		   '' AS createPhoneNo,
		   1 AS reservationType,
		  -- (CASE 
				--WHEN falpr.TranType = 'PAYCOMM'  --出佣
				--THEN N'出佣'
				--WHEN falpr.TranType = 'DEPOSIT'  --存款
				--THEN N'存款'
				--WHEN falpr.TranType = 'CASHCHECKIN'  --入場 (現金)
				--THEN N'入場(存卡)'
				--WHEN falpr.TranType = 'MARKERCHECKIN'  --入場 (簽碼)
				--THEN N'入場(簽碼)'
				--WHEN falpr.TranType = 'ADDCAPITAL'  --取款
				--THEN N'加彩'
				--WHEN falpr.TranType = 'WITHDRAWA'  --取款
				--THEN N'取款'
			 --  END
		  -- )AS serviceTypeName,
		   (CASE 
				WHEN falpr.TranType = 'PAYCOMM'  --出佣
				THEN 6
				WHEN falpr.TranType = 'DEPOSIT'  --存款
				THEN 2
				WHEN falpr.TranType = 'CASHCHECKIN'  --入場 (現金)
				THEN 4
				WHEN falpr.TranType = 'MARKERCHECKIN'  --入場 (簽碼)
				THEN 1
				WHEN falpr.TranType = 'WITHDRAWA'  --取款
				THEN 3
				WHEN falpr.TranType = 'ADDCAPITAL'  --取款
				THEN 5
			   END
		   )AS serviceType,
		   '' AS openType
	FROM dbo.FinanceAppsPitRequest falpr
	LEFT JOIN RollsMary.dbo.mCompany mc ON falpr.CompNo = mc.wCompNo
	LEFT JOIN RollsMary.dbo.mAgent ma  ON falpr.AgentCodeIn  = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent custma  ON falpr.CustReferRID  =custma.wAgentCodeIn
	WHERE falpr.QRCodeID = @pQRCodeID  AND ISNULL(@pQRCodeID, '') <> '' AND falpr.RecStatus = 'A'


						
END
GO
