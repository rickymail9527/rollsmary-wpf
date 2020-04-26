SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRemittanceTranExchange]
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

        DECLARE @sThisTableName VARCHAR(50) = 'RemittanceTranExchange' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sJsonOrg			NVARCHAR(MAX),
			@sJsonNew			NVARCHAR(MAX)
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		
		----------Base Param------------------------------------
		DECLARE @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetRemittanceTranExchange
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetRemittanceTranExchange sbdssrt)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(sbdssrt.TestMode, 0),
				@sNonceToken = ISNULL(sbdssrt.NonceToken, ''),
				@sLastUpdDT = ISNULL(@sLastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetRemittanceTranExchange sbdssrt
		END
		
		-------------------------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY BatchUUID ) ,
                *
        INTO    #sDataSet_SetRemittanceTranExchange
		FROM OPENJSON(@pJson) WITH (

				RowID  BIGINT '$.RowID'
				,CompNo  INT '$.CompNo'
				,CageCodeIn  varchar(14) '$.CageCodeIn'
				,BatchUUID  varchar(30) '$.BatchUUID'
				,CrtTimestamp  datetime2(7) '$.CrtTimestamp'
				,UUID  varchar(30) '$.UUID'
				,UpdBy  BIGINT '$.UpdBy'
				,UpdDT  datetime2(7) '$.UpdDT'
				,AuthBy  BIGINT '$.AuthBy'
				,ResponseStatus  Nvarchar(100) '$.ResponseStatus'
				,RecStatus VARCHAR(1) '$.RecStatus'
				,RemittanceRecStatus int '$.RemittanceRecStatus'
				,CancelRemark NVARCHAR(500) '$.CancelRemark'
				,ReservedBy BIGINT '$.ReservedBy'
				,RecordState VARCHAR(1)	'$.RecordState'		
					
			);

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--Checking-------------------------------------------------------
			IF EXISTS (SELECT  1
				FROM    #sDataSet_SetRemittanceTranExchange
				WHERE   RecordState IN ('U'))
			BEGIN
				IF EXISTS(
				SELECT 1 FROM [dbo].[RemittanceTranExchange] rt
				INNER JOIN #sDataSet_SetRemittanceTranExchange ds
				ON rt.RowID = ds.RowID
				WHERE ds.RecordState IN ('U')
				AND rt.UpdDT > @sLastUpdDT)
				BEGIN
					SET @pErrCode = 10999001
					SET @pErrMsg = N'記錄已經被修改, 請刷新版面後重新輸入'
					RAISERROR (@pErrMsg, 16, 1);
				END

				IF EXISTS(
				SELECT 1 FROM [dbo].[RemittanceTranExchange] rt
				INNER JOIN #sDataSet_SetRemittanceTranExchange ds
				ON rt.RowID = ds.RowID
				WHERE ds.RecordState IN ('U')
				AND rt.RecStatus IN ('T'))
				BEGIN
					SET @pErrCode = 10021001
					SET @pErrMsg = N'記錄已交易,不能修改'
					RAISERROR (@pErrMsg, 16, 1);
				END
			END		

			--------------------------------------------------------------------------------------------------------------
				
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetRemittanceTranExchange
						WHERE   RecordState = 'I' )
                BEGIN

					-- Del Record Added before
					DELETE ds 
					FROM #sDataSet_SetRemittanceTranExchange ds
					INNER JOIN dbo.RemittanceTranExchange rte
					ON ds.BatchUUID = rte.BatchUUID

					--------------------------------------------------------------------------------------------------------------

					-- Set RowID by Sequence
					UPDATE #sDataSet_SetRemittanceTranExchange
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRemittanceTranExchange

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetRemittanceTranExchange
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
																
								UPDATE #sDataSet_SetRemittanceTranExchange
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[RemittanceTranExchange]
                            ( RowID
							,CompNo
							,CageCodeIn
							,BatchUUID
							,CrtTimestamp
							,UUID
							,UpdBy
							,UpdDT
							,AuthBy
							,ResponseStatus
							,RecStatus
							,RemittanceRecStatus
							,CancelRemark
							,ReservedBy)
                    SELECT RowID
							,CompNo
							,CageCodeIn
							,BatchUUID
							,@sNow
							,UUID
							,UpdBy
							,@sNow
							,AuthBy
							,ResponseStatus
							,RecStatus
							,RemittanceRecStatus
							,ISNULL(CancelRemark,'')
							,ReservedBy
					FROM #sDataSet_SetRemittanceTranExchange
					WHERE   RecordState = 'I';

                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetRemittanceTranExchange
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE rt_t
					SET 
						--CompNo			= tmp.CompNo
						--CageCodeIn		= tmp.CageCodeIn
						--BatchUUID			= tmp.BatchUUID
						--CrtTimestamp		= tmp.CrtTimestamp
						UUID				= tmp.UUID
						,UpdBy				= tmp.UpdBy
						,UpdDT				= @sNow
						,AuthBy				= tmp.AuthBy
						--,ResponseStatus		= tmp.ResponseStatus
						,RecStatus			= tmp.RecStatus
						--,RemittanceRecStatus = tmp.RemittanceRecStatus
						,ReservedBy			= tmp.ReservedBy
					FROM [dbo].[RemittanceTranExchange] rt_t
						INNER JOIN #sDataSet_SetRemittanceTranExchange tmp
							ON rt_t.RowID = tmp.RowID
                    WHERE tmp.RecordState = 'U';
                END;

			--Sync Status
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetRemittanceTranExchange
						WHERE RecordState = 'S' )
                BEGIN
                    UPDATE rt_t
					SET 
						--CompNo			= tmp.CompNo
						--CageCodeIn		= tmp.CageCodeIn
						--BatchUUID			= tmp.BatchUUID
						--CrtTimestamp		= tmp.CrtTimestamp
						--UUID				= tmp.UUID
						--,UpdBy			= tmp.UpdBy
						--,UpdDT			= @sNow
						--,AuthBy			= tmp.AuthBy
						ResponseStatus		= CASE WHEN tmp.ResponseStatus = '' THEN 'SYNC OK' ELSE tmp.ResponseStatus END 
					FROM [dbo].[RemittanceTranExchange] rt_t
						INNER JOIN #sDataSet_SetRemittanceTranExchange tmp
							ON rt_t.RowID = tmp.RowID
                    WHERE tmp.RecordState = 'S';
                END;

		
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
				SELECT  RowID
				FROM #sDataSet_SetRemittanceTranExchange;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetRemittanceTranExchange') IS NOT NULL
            DROP TABLE #sDataSet_SetRemittanceTranExchange;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetRemittanceTranExchange') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetRemittanceTranExchange
    END;











GO
