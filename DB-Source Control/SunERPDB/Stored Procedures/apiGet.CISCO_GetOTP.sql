SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CISCO_GetOTP]
(@pRequestID BIGINT)
AS
BEGIN
    /*
		CISCO API 
		function name
		- get_agent_otp
		
		description 
		- Get One Time Password(OTP) By RequestID 

		Example:
		EXEC [apiGet].[CISCO_GetOTP] @pRequestID = 99000000010003 -- bigint 
	*/
    SET NOCOUNT ON;

    SELECT aat.OneTimePassword
    FROM dbo.FinanceAppsApiAuthTran aat
        INNER JOIN dbo.FinanceAppsApiAuthTranDtl aatd
            ON aat.RowID = aatd.RefRowID
    WHERE aat.RowID = @pRequestID
          AND aat.ProcessType = 'APPS_FORGOT_PASSWORD'
          AND aatd.ProcessID = 'REQUEST';
END;


GO
