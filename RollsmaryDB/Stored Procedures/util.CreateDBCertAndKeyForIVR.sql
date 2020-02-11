SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateDBCertAndKeyForIVR]
AS
BEGIN

	IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE symmetric_key_id = 101) BEGIN
    	CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'JayLin853'
	END

	CREATE CERTIFICATE RollexCert 
	WITH SUBJECT = 'Rollex853'

	CREATE SYMMETRIC KEY RollexKey 
    WITH ALGORITHM = AES_256 
    ENCRYPTION BY CERTIFICATE RollexCert; 


	OPEN SYMMETRIC KEY RollexKey 
	DECRYPTION BY CERTIFICATE RollexCert;

	-- Example
	DECLARE @sCypher VARCHAR(MAX)
	SELECT @sCypher = EncryptByKey(Key_GUID('RollexKey') 
    	,'333333' , 1, HashBytes('SHA1', CONVERT( varbinary , '1234'))); 

	SELECT CONVERT(varchar,   DecryptByKey(@sCypher, 1 ,HashBytes('SHA1', CONVERT(varbinary, '1234'))))

-- End Example

END



GO
