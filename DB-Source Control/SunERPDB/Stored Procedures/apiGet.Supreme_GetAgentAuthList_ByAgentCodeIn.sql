SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentAuthList_ByAgentCodeIn]
(						  
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pAgentCodeIn= ISNULL(@pAgentCodeIn, '')

	CREATE TABLE #sResultTable (
		DialCodeAndTel varchar (30),
		DialCode varchar(5),
		Tel varchar(50),
		SunBinding bit,
		AgentCodeIn varchar(14),
		AgentCode_Old nvarchar(20),
		AgentCode nvarchar(20),
		AgType varchar(50),
		AuthIdentity varchar(10),
		TypeTitle nvarchar(50),
		AccountType varchar(10),
		SeqNo int,
		AccStatus varchar(9),
		AccStatusTitle nvarchar(5),
		AuthName nvarchar(100),
		TotalCount int 
	)

	;WITH tResult AS (
		SELECT 
			DialCodeAndTel = CONCAT('+', saasd.AppAuthDialCode, '-', saasd.AppAuthTel),
			DialCode = saasd.AppAuthDialCode,
			Tel = saasd.AppAuthTel,
			SunBinding = CASE WHEN eust.RowID IS NULL THEN 0 ELSE 1 END,
			AgentCodeIn = saasd.AppAuthAgentCodeIn,
			AgentCode_Old = maAuth.wAgentCode_Old,
			AgentCode = maAuth.wAgentCode,
			AgType = maAuth.wType,
			AuthIdentity = maAuth.wAuthIdentity,
			TypeTitle = mluAuth.wTitle,
			AccountType =maAuth.wAccountType,
			SeqNo = mluAuth.wSeqNo,
			AccStatus =  CASE WHEN saasd.RecStatus = 'T' THEN 'TERMINATE' ELSE CASE WHEN eust.RowID IS NOT NULL THEN 'BOUND' ELSE 'APPLYING' END END,  --  'CANCELLING  -- TODO
			AccStatusTitle = CASE WHEN saasd.RecStatus = 'T' THEN N'已停用' ELSE CASE WHEN eust.RowID IS NOT NULL THEN N'已綁定' ELSE '申請綁定中' END END,  --  '取消綁定中 , 申請綁定中' -- TODO
			saas.AuthName
		FROM SUNERP.dbo.SupremeAppAuthSetting AS saas
		INNER JOIN SUNERP.dbo.SupremeAppAuthSettingDtl AS saasd ON saasd.AppAuthAgentCodeIn = saas.AppAuthAgentCodeIn --AND saasd.RecStatus = 'A'
				AND saasd.AppAuthDialCode = saas.AppAuthDialCode AND saasd.AppAuthTel = saas.AppAuthTel 
		LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wDialCode = saasd.AppAuthDialCode AND eust.wTel = saasd.AppAuthTel AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		INNER	JOIN RollsMary.dbo.mAgent AS maAuth ON maAuth.wAgentCodeIn = saasd.AppAuthAgentCodeIn --AND maAuth.wStatus = 'A'
		INNER JOIN RollsMary.dbo.mLookUp AS mluAuth ON mluAuth.wCode = CASE WHEN maAuth.wType = 'AGENT' THEN maAuth.wType ELSE maAuth.wAuthIdentity END AND mluAuth.wType = 'AUTH_IDENT'

		WHERE saasd.AgentCodeIn = @pAgentCodeIn
			--AND saasd.DialCode = @pDialCode
			--AND saasd.Tel = @pTel
	), tCount AS(
		SELECT TotalCount = COUNT(1) FROM tResult
	)
	INSERT INTO #sResultTable
	(
	    DialCodeAndTel,
		DialCode,
	    Tel,
	    SunBinding,
	    AgentCodeIn,
	    AgentCode_Old,
	    AgentCode,
	    AgType,
	    AuthIdentity,
	    TypeTitle,
	    AccountType,
	    SeqNo,
	    AccStatus,
	    AccStatusTitle,
	    AuthName,
	    TotalCount
	)
	SELECT 
		tResult.DialCodeAndTel,
        tResult.DialCode,
        tResult.Tel,
        tResult.SunBinding,
        tResult.AgentCodeIn,
        tResult.AgentCode_Old,
        tResult.AgentCode,
        tResult.AgType,
        tResult.AuthIdentity,
        tResult.TypeTitle,
        tResult.AccountType,
        tResult.SeqNo,
        tResult.AccStatus,
        tResult.AccStatusTitle,
        tResult.AuthName,
        tCount.TotalCount 
	FROM tResult, tCount

	SELECT * FROM #sResultTable ORDER BY DialCodeAndTel

	DROP TABLE IF EXISTS #sResultTable

END
GO
