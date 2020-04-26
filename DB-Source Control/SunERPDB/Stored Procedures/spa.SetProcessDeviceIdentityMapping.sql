SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessDeviceIdentityMapping]
/*
*/
(
	@pXML        XML,
	@pAction	 VARCHAR(50),
	@pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode	 INT = 0 OUTPUT,
    @pErrMsg	 NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sDeviceIdentityMappingXML XML,
		@sNow DATETIME2(7) = dbo.fnUTC8Now();

	--for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/



	 DECLARE @vDataSet_SetDeviceIdentityMapping  TABLE
    (
        RowNum   BIGINT,
		RowID   BIGINT,
		IdentityType VARCHAR(50),
		ReferTable VARCHAR(50),
		ReferRID BIGINT,
		DialCode VARCHAR(5),  
        Tel VARCHAR(20),
		Model VARCHAR(20),
		DeviceID NVARCHAR(200),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDt DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7)
    );

	INSERT INTO @vDataSet_SetDeviceIdentityMapping
    (
        RowNum,
		RowID,
		IdentityType,
		ReferTable,
		ReferRID,
		DialCode,  
        Tel,
		Model,
		DeviceID,
		RecStatus,
		UpdBy,
		UpdDt,
		CrtBy,
		CrtTimestamp
    )   
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'bigint')) AS RowNum, 
	  	   T.tmp.value('@RowID', 'bigint')                  AS RowID, 
		   T.tmp.value('@IdentityType', 'VARCHAR(50)')      AS IdentityType,    
		   T.tmp.value('@ReferTable', 'VARCHAR(50)')	    AS ReferTable,
           T.tmp.value('@ReferRID','BIGINT')		        AS ReferRID,
		   T.tmp.value('@DialCode','VARCHAR(5)')		    AS DialCode,
		   T.tmp.value('@Tel', 'VARCHAR(20)')		        AS Tel,		
		   T.tmp.value('@Model','VARCHAR(20)')		        AS Model,
		   T.tmp.value('@DeviceID','NVARCHAR(200)')		    AS DeviceID,
		   T.tmp.value('@RecStatus','CHAR(1)')		        AS RecStatus,
		   T.tmp.value('@UpdBy','BIGINT')		            AS UpdBy,
		   T.tmp.value('@UpdDt','DATETIME2(7)')	            AS UpdDt,
		   T.tmp.value('@CrtBy','BIGINT')		            AS CrtBy,
		   T.tmp.value('@CrtTimestamp','DATETIME2(7)')	    AS CrtTimestamp
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp);

	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			IF @pAction = 'SET' BEGIN
				--SET @sDeviceIdentityMappingXML = (
				--	SELECT 
				--	    dim.RowID,
				--		dim.IdentityType,
				--		dim.ReferTable,
				--		dim.ReferRID,
				--		dim.DialCode,
				--		dim.Tel,
				--		dim.Model,
				--		dim.DeviceID,
				--		'T' AS RecStatus,				
				--		dssdim.UpdBy,
				--		@sNow AS UpdDt,
				--	    dim.CrtBy,
				--		dssdim.CrtTimestamp,
				--		'U' AS RecordState
				--	FROM @vDataSet_SetDeviceIdentityMapping dssdim 
				--	INNER JOIN dbo.DeviceIdentityMapping dim ON dim.DialCode = dssdim.DialCode AND dim.Tel = dssdim.Tel AND dim.IdentityType = dssdim.IdentityType
				--	FOR XML RAW('Record'), ROOT('DataSet')
				--) 	

				--EXEC spa.SetDeviceIdentityMapping @pXML = @sDeviceIdentityMappingXML,                 -- xml
				--                       @pMainCompNo = 10,             -- int
				--                       @pTestMode = 0,               -- int
				--                       @pNonceToken = '',            -- varchar(64)
				--                       @pErrCode = @pErrCode OUTPUT, -- int
				--                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			    SET @sDeviceIdentityMappingXML = (
					SELECT 
					    0 AS RowID,
						dssdim.IdentityType,
						ISNULL(dssdim.ReferTable,'') AS ReferTable,
						ISNULL(dssdim.ReferRID,0) AS ReferRID,
						dssdim.DialCode,
						dssdim.Tel,
						dssdim.Model,
						dssdim.DeviceID,
						'A' AS RecStatus,				
						0 AS UpdBy,
						@sNow AS UpdDt,
					    0 AS CrtBy,
						dssdim.CrtTimestamp,
						'I' AS RecordState
					FROM @vDataSet_SetDeviceIdentityMapping dssdim 
					FOR XML RAW('Record'), ROOT('DataSet')
				) 	
				
				EXEC spa.SetDeviceIdentityMapping @pXML = @sDeviceIdentityMappingXML,                 -- xml
				                       @pMainCompNo = 10,             -- int
				                       @pTestMode = 0,               -- int
				                       @pNonceToken = '',            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END
			ELSE IF @pAction = 'CHECK' BEGIN
					SELECT dim.RowID AS RequestID
					FROM @vDataSet_SetDeviceIdentityMapping dssdim
					INNER JOIN dbo.DeviceIdentityMapping dim ON dim.IdentityType = dssdim.IdentityType 
					                                         AND dim.DialCode = dssdim.DialCode 
															 AND dim.Tel = dssdim.tel 
															 AND dim.DeviceID = dssdim.DeviceID
					                                         AND dim.RecStatus = 'A'
				
			END
			
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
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
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      
    END CATCH

END
GO
