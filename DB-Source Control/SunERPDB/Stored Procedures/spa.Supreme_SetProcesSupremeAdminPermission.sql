SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[Supreme_SetProcesSupremeAdminPermission]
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
        @sThisTableName			VARCHAR(50) = 'SupremeAdminPermission', -- For RowID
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

	


	DECLARE @vDataSet_SetProcessSupremeAdminPermission  TABLE
    (
       UsrID VARCHAR(30),
  	   PermissionListJson nvarchar(max)
    );


	DECLARE @vDataSet_SetSupremeAdminPermission  TABLE
    (		        
		[UserRid] [bigint],
		[FunctionCode] [varchar] (100),
		[CrtTimestamp] [datetime2],
		[RecStatus] [char] (1),
		[UpdBy] [BIGINT],
		[UpdDT] [datetime2] ,
		RecordState VARCHAR(1)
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
				INSERT INTO @vDataSet_SetProcessSupremeAdminPermission
				(
				    UsrID,
				    PermissionListJson
				)
			
				SELECT  UsrID,
						PermissionList
				FROM OPENJSON(@pJSON)
				WITH
				(
					UsrID varchar(15) '$.UsrID',
					PermissionList nvarchar(max) AS JSON
				);
						  

				set  @sPermissionListJson =(SELECT PermissionListJson FROM @vDataSet_SetProcessSupremeAdminPermission)
					   

				INSERT INTO @vDataSet_FunctionCodeList
				(
				    FunctionCode
				)
				SELECT
					FunctionCode
				FROM
					OPENJSON(@sPermissionListJson) 
				WITH (
					FunctionCode VARCHAR(100) '$.FunctionCode'
				)

							 


				INSERT INTO   @vDataSet_SetSupremeAdminPermission
				(
				    UserRID,
				    FunctionCode,
				    CrtTimestamp,
				    RecStatus,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT mu.RowID,
                     sap.FunctionCode,
                     sap.CrtTimestamp,
                     'T' RecStatus,
                     sap.UpdBy,
                     sap.UpdDT,
					 'U'
				FROM @vDataSet_SetProcessSupremeAdminPermission dsspsap
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId=dsspsap.UsrID
				INNER JOIN SUNERP.dbo.SupremeAdminPermission sap ON sap.UserRid=mu.RowID	AND SAP.RecStatus='A'
				LEFT JOIN @vDataSet_FunctionCodeList dsfcl ON dsfcl.FunctionCode = sap.FunctionCode
				WHERE dsfcl.FunctionCode IS NULL	 AND sap.RecStatus='A'
				UNION ALL
					SELECT mu.RowID,
                       CASE WHEN sapt.UserRid IS NOT NULL THEN sapt.FunctionCode ELSE dsfcl.FunctionCode END FunctionCode,
                     CASE WHEN sapt.UserRid IS NOT NULL THEN sapt.CrtTimestamp ELSE @sNow  END CrtTimestamp,
                     'A' RecStatus,
                    CASE WHEN sapt.UserRid IS NOT NULL THEN  sapt.UpdBy ELSE 1000000000  END UpdBy  ,
                     @sNow UpdDT,
					CASE WHEN sapt.UserRid IS NOT NULL THEN 'U' ELSE 'I' END
				FROM @vDataSet_SetProcessSupremeAdminPermission dsspsap
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId=dsspsap.UsrID
				OUTER APPLY @vDataSet_FunctionCodeList dsfcl 			  
				LEFT JOIN SUNERP.dbo.SupremeAdminPermission sap ON sap.UserRid=mu.RowID AND sap.FunctionCode=dsfcl.FunctionCode   AND sap.RecStatus='A'				
				LEFT JOIN SUNERP.dbo.SupremeAdminPermission sapt ON sapt.UserRid=mu.RowID AND sapt.FunctionCode=dsfcl.FunctionCode   AND sapt.RecStatus='T'
			    WHERE sap.FunctionCode IS NULL
			

							  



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
				SELECT mu.RowID,mu.wCName,@sNow,'A',1000000000  ,@sNow	,'I'
				FROM @vDataSet_SetProcessSupremeAdminPermission	 dsspsap
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId=dsspsap.UsrID
				LEFT JOIN sunerp.dbo.SupremeAdmin sa ON sa.UserRID=mu.RowID 
				WHERE sa.UserRID IS NULL
				UNION ALL
                SELECT mu.RowID,mu.wCName,sa.CrtTimestamp,'A',1000000000  ,@sNow	,'U'
				FROM @vDataSet_SetProcessSupremeAdminPermission	 dsspsap
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.wUsrId=dsspsap.UsrID
				INNER  JOIN sunerp.dbo.SupremeAdmin sa ON sa.UserRID=mu.RowID 
			--	WHERE sa.RecStatus='A'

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

		IF (SELECT COUNT(1) FROM @vDataSet_SetSupremeAdminPermission) > 0 BEGIN 
				SET @sJson = ''
				SET @sJson =
				(SELECT *
				FROM @vDataSet_SetSupremeAdminPermission
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
						  	
			INSERT INTO   @sReturID
			EXEC spa.SetSupremeAdminPermission  @pBaseJson =@pBaseJson,             -- nvarchar(max)
			                         @pJson = @sJson,                 -- nvarchar(max)
			                         @pMainCompNo = 0,             -- int
			                         @pReturnResultSet = 'N',       -- char(1)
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
