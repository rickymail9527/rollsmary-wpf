SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_SetTelebetGunnerType] (
	/*
		
		EXEC [apiSet].[SCM_SetTelebetGunnerType] '10010000', 'N', 0, ''
		Remark:RollsMary.WebAPI.SCM.Controllers.V3 的api:setGunnerType
	*/
	@pAdmissionID BIGINT,
	@pIsSCGunner CHAR(1) = 'N',
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0

	IF ( SELECT COUNT(1) FROM dbo.TelebetTran tt WITH (NOLOCK) WHERE tt.AdmissionID = @pAdmissionID ) <> 1
	BEGIN
		--Check AdmissionID validate
		SET @pErrCode = 1002
		SET @pErrMsg = 'ERR_INVALID_ADMISSION_ID'
	END
	ELSE
	BEGIN
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		UPDATE tt
		SET tt.IsSCGunner = @pIsSCGunner
		FROM dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
	END
END TRY
BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	
	IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END
	ELSE
		THROW
END CATCH
GO
