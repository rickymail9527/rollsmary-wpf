SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenSMS_AccountTypeUpV2] 
/* 
	版面:每天12:00job都會call一次，然後獲取所有的升級插入數據到eQueProcs,再發給對應的戶口和助理（R#45597,OP#16177） 
*/ 
AS 
BEGIN 
	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_ACCOUNTTYPEUPDOWN_V2' AND wValue = 'Y') 
	BEGIN 
		DECLARE @sDate DATETIME2(7) = dbo.fnUTC8Now(), --用今天,因為job是每天12點的時候會call的 
			@sXML XML; 
	 
		;WITH cteAgentCodeInMax AS( 
			SELECT wAgentCodeIn, MAX(wUpdDt) AS wUpdDt 
			FROM dbo.eAgentAccountTypeTranV2 WITH(NOLOCK) 
			WHERE wUpdDt > DATEADD(DAY,-1,@sDate) AND  --因為8點鐘update AccountType之後，客人離場還是會update AccountType的，所以要找回前一天12點之後 wAccountType的升降記錄 
				  wStatus IN ('U','-') AND 
				  ((wAccountTypeFm IN ('A01','1','2') AND wAccountTypeTo = 'A02') OR (wAccountTypeFm IN('A01','A02','1','2','3','4','5','6') AND wAccountTypeTo = 'A03')) --升到卓越或者至尊才有降的可能 
			GROUP BY wAgentCodeIn 
		),cteAgentCodeIn AS( 
			SELECT aatt.RowID AS wAgentAccountTypeTranV2Rid 
			FROM dbo.eAgentAccountTypeTranV2 aatt WITH(NOLOCK) 
			INNER JOIN cteAgentCodeInMax aim ON aim.wAgentCodeIn = aatt.wAgentCodeIn AND aim.wUpdDt = aatt.wUpdDt 
			WHERE aatt.wUpdDt > DATEADD(DAY,-1,@sDate) AND 
				  aatt.wStatus IN ('U','-') AND 
				  ((aatt.wAccountTypeFm IN ('A01','1','2') AND aatt.wAccountTypeTo = 'A02') OR (aatt.wAccountTypeFm IN('A01','A02','1','2','3','4','5','6') AND aatt.wAccountTypeTo = 'A03')) --升到卓越或者至尊才有降的可能 
		) 
 
		SELECT @sXML = (SELECT a.wAgentAccountTypeTranV2Rid 
						FROM cteAgentCodeIn a 
						FOR XML RAW('Record'), ROOT('DataSet')); 
 
		EXEC [spa].[SetQueProcs] 'ACCOUNTTYPE_UPV2SMS', @sXML, 0, ''; 
	END 
END 
GO
