SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[Supreme_SetProcesSupremeAdminTerminate]
/*
*/
(
    @pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	--@pDeptJson       NVARCHAR(MAX),
    @pMainCompNo	INT=0,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'SupremeAdmin', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		  @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        --@sPreferenceSettingRID					BIGINT = 0,
		@sJson				    NVARCHAR(MAX),
		@sDeptJson				    NVARCHAR(MAX),
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
	    @sNonceToken VARCHAR(64),
		@sPermissionListJson nvarchar(max); -- added on 28/08/2019

	 DECLARE @sReturID TABLE (
	    	UserRid		BIGINT
	    )

		--SELECT UserRid from @@sReturID
		--RETURN 

	


	DECLARE @vDataSet_SetProcessSupremeAdmin  TABLE
    (
       UsrID VARCHAR(30)
    );



	DECLARE @vDataSet_SetSupremeAdmin  TABLE
    (		        
		[UserRID] [bigint],
		AdminName NVARCHAR(30),
		[CrtTimestamp] [datetime2],
		[RecStatus] [char] (1),
		[UpdBy] [BIGINT],
		[UpdDT] [datetime2] ,
		RecordState VARCHAR(1)
    );

	DECLARE @vDataSet_FunctionCodeList  TABLE
    (		        
		[FunctionCode] [varchar] (100)
    );

		
	 	 SELECT TestMode,
			   NonceToken,
			   LastUpdDT,
			   IsReturnResult
		INTO   #BaseJsonDataTable
		FROM
			dbo.fnGetBaseJson(@pBaseJson)

        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '')
			FROM #BaseJsonDataTable b
        END


			IF @pJSON <>''
			BEGIN
				INSERT INTO @vDataSet_SetProcessSupremeAdmin
				(
				    UsrID
				)
			
				SELECT  UsrID
				FROM OPENJSON(@pJSON)
				WITH
				(
					UsrID varchar(15) '$.UsrID'
				);
			
			



				INSERT INTO @vDataSet_SetSupremeAdmin
				(
				    UserRID,
				    AdminName,
				    CrtTimestamp,
				    RecStatus,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT sa.UserRID,
                       sa.AdminName,	
                       sa.CrtTimestamp,
                       'T' RecStatus,
                       1000000000 UpdBy,
                       @sNow UpdDT,
					   'U'
				FROM @vDataSet_SetProcessSupremeAdmin	 dsspsap
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId=dsspsap.UsrID
				INNER JOIN sunerp.dbo.SupremeAdmin sa ON sa.UserRID=mu.RowID 
			END;


			


	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END				
		
		IF (SELECT COUNT(1) FROM @vDataSet_SetSupremeAdmin) > 0 BEGIN 
				SET @sJson = ''
				SET @sJson =
				(SELECT *
				FROM @vDataSet_SetSupremeAdmin
						  FOR JSON PATH, INCLUDE_NULL_VALUES);


						  	
			INSERT INTO   @sReturID
			EXEC spa.SetSupremeAdmin @pBaseJson =@pBaseJson,             -- nvarchar(max)
			                         @pJson = @sJson,                 -- nvarchar(max)
			                         @pMainCompNo = 0,             -- int
			                         @pReturnResultSet = 'Y',       -- char(1)
			                         @pErrCode = @pErrCode OUTPUT, -- int
			                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		END									



		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT TOP 1 UserRID  FROM @sReturID 
		--	SELECT TOP 1 (RowID) AS RowID  FROM #sReturnRowID 
		--	ORDER BY RowID
		END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

					
DROP TABLE IF EXISTS #BaseJsonDataTable


END
GO
