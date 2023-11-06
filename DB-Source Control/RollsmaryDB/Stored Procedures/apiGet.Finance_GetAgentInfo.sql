SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentInfo]
(	
	/*
		Finance App
		4.5 Get Sub Agent Info 下線管理-下線戶口資料
	*/
	/*
		exec [apiGet].[Finance_GetAgentInfo] '1000010180'
	*/
	@pAgentCodeIn		VARCHAR(14),
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON;

	
    --FOR DBML
    
	--SELECT
	--	wUpLvlAgentCodeIn	= CAST('' AS VARCHAR(14)), 
	--	wAgentCodeIn		= CAST('' AS VARCHAR(14)),
	--	wAgentCode			= CAST('' AS NVARCHAR(20)), 
	--	wAgentCode_Display = CAST('' AS NVARCHAR(30)), 
	--	wCName				= CAST('' AS NVARCHAR(50)), 
	--	wNationalityCode_TT = CAST('TT_COUNTRY' AS VARCHAR(50)),		-- wNationalityCode Translate Type
	--	wNationalityCode	= CAST('' AS CHAR(3)),
	--	wNationality		= CAST('' AS NVARCHAR(100)), 
	--	wSex				= CAST('' AS CHAR(1)), 
	--	wAccountTypeCode_TT = CAST('TT_ACC_TYPE' AS varchar(50)),		-- wAccountTypeCode Translate Type
	--	wAccountTypeCode	= CAST('' AS VARCHAR(30)), 
	--	wAccountType		= CAST('' AS NVARCHAR(50)), 
	--	wCreateDate			= GETDATE(),
	--	wTel				= CAST('' AS NVARCHAR(150)), 
	--	wTelSMS				= CAST('' AS VARCHAR(200)), 
	--	wTelSMS_Roll		= CAST('' AS VARCHAR(200)), 
	--	wIDNo				= CAST('' AS VARCHAR(50)) 
	--RETURN;
    
	
	SELECT 
		a.wUpLvlAgentCodeIn, 
		a.wAgentCodeIn,
		a.wAgentCode, 
		a.wAgentCode_Display,
		a.wCName, 
		'TT_COUNTRY' as wNationalityCode_TT,
		c.wCountryCode as wNationalityCode,
		c.wCName as wNationality, 
		a.wSex, 
		'TT_ACC_TYPE' as wAccountTypeCode_TT,
		'1' as wAccountTypeCode,
		a.wAccountType AS wAgentTiers,
		p.wTitle as wAccountType, 
		a.wCreateDate, 
		a.wTel, 
		a.wTelSMS, 
		a.wTelSMS_Roll, 
		wIDNo
	FROM
		mAgent a 
		left Join mcountry c on c.wCountryCode=a.wNationality
		Left Join mlookup p on p.wType = 'AGENT_ACCT_TYPE' And p.wCode = a.wAccountType
	WHERE a.wAgentCodeIn = @pAgentCodeIn;
END




GO
