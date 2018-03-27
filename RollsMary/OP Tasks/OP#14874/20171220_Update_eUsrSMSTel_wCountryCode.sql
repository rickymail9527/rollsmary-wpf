--Update eUsrSMSTel Data
BEGIN TRAN 
	UPDATE tel
	SET tel.wCountryCode = c.wCountryCode
	FROM dbo.eUsrSMSTel tel
	LEFT JOIN dbo.mCountry c ON c.wDialCode = tel.wDialCode
	WHERE tel.wCountryCode IS null
ROLLBACK

