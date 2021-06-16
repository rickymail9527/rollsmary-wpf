SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRemittanceShift]
    (
	  @pBaseJson NVARCHAR(MAX),
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'RemittanceShift' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sCageCodeIn		VARCHAR(14) = '',
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sEndDt				DATETIME2 = '2099-01-01 00:00:00.0000000',
			@sUpdBy				BIGINT


		DECLARE	@sCurrentShiftDate	DATE,
			@sNextShiftDate		DATE = FORMAT(DATEADD(DAY,1,@sNow),'yyyy-MM-dd'),
			@sShiftTime			DATETIME2 = @sNow 
			        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		
		----------Base Param------------------------------------
		DECLARE @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetRemittanceShift
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetRemittanceShift sbdssrt)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(sbdssrt.TestMode, 0),
				@sNonceToken = ISNULL(sbdssrt.NonceToken, ''),
				@sLastUpdDT = ISNULL(@sLastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetRemittanceShift sbdssrt
		END
		
		-------------------------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetRemittanceShift
		FROM OPENJSON(@pJson) WITH (
				CompNo				INT					'$.CompNo',
				CageCodeIn			VARCHAR(14)         '$.CageCodeIn',
				CrtTimestamp		DATETIME2(7)		'$.CrtTimestamp',
				UpdBy				BIGINT				'$.UpdBy',
				UpdDT				DATETIME2(7)        '$.UpdDT',
				AuthBy				BIGINT				'$.AuthBy'
			);

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			SELECT @sCageCodeIn = CageCodeIn,
			@sUpdBy = UpdBy
			FROM #sDataSet_SetRemittanceShift

			SELECT TOP 1 @sCurrentShiftDate = rs.RemittanceDate 
			FROM dbo.RemittanceShift rs 
			WHERE rs.CageCodeIn = @sCageCodeIn ORDER BY rs.RemittanceDate desc

			--Checking-------------------------------------------------------
	
			IF	@sCurrentShiftDate = @sNextShiftDate
			BEGIN
				SET @pErrCode = 10022001
				SET @pErrMsg = N'重覆截更'
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF	@sUpdBy = 1000000000 AND @sCurrentShiftDate IS NOT NULL  
			BEGIN
				SET @pErrCode = 10022002
				SET @pErrMsg = N'重覆截更'
				RAISERROR (@pErrMsg, 16, 1);
			END

			--------------------------------------------------------------------------------------------------------------
			
			UPDATE rs SET rs.EndDT = @sShiftTime, rs.UpdDT = @sNow
			FROM dbo.RemittanceShift rs WHERE rs.CageCodeIn = @sCageCodeIn AND rs.RemittanceDate =  @sCurrentShiftDate
				
        
			INSERT INTO [dbo].[RemittanceShift]
			(
				CompNo			
				,CageCodeIn		
				,RemittanceDate	
				,RemittanceYear	
				,RemittanceMonth	
				,CrtTimestamp	
				,StartDT			
				,EndDT			
				,UpdBy			
				,UpdDT			
				,AuthBy	
			)
			SELECT CompNo			
				,CageCodeIn		
				,@sNextShiftDate AS RemittanceDate	
				,FORMAT(@sNextShiftDate, 'yyyy') AS RemittanceYear	
				,FORMAT(@sNextShiftDate, 'MM') AS RemittanceMonth	
				,@sShiftTime AS CrtTimestamp	
				,@sShiftTime AS StartDT			
				,@sEndDt AS EndDT			
				,UpdBy			
				,@sNow AS UpdDT			
				,AuthBy
			FROM #sDataSet_SetRemittanceShift 
			
			------------------------------------------------------------------------------------------------------------------------------------------	
				  

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT CompNo			
				,CageCodeIn		
				,@sNextShiftDate AS RemittanceDate	
				,FORMAT(@sNextShiftDate, 'yyyy') AS RemittanceYear	
				,FORMAT(@sNextShiftDate, 'MM') AS RemittanceMonth	
				,@sShiftTime AS CrtTimestamp	
				,@sShiftTime AS StartDT			
				,@sEndDt AS EndDT			
				,UpdBy			
				,@sNow AS UpdDT			
				,AuthBy
				FROM #sDataSet_SetRemittanceShift;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			--SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @pErrCode, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
           			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_SetRemittanceShift') IS NOT NULL
            DROP TABLE #sDataSet_SetRemittanceShift;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetRemittanceShift') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetRemittanceShift
    END;












GO
