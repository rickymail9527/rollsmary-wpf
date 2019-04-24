	

CREATE PROCEDURE [CRMspa].[SetShop]
    (
		/*
			declare @pXML XML
			set @pXML=''
			exec CRMspa.SetCRMShop  @pXML, 'I', 10, '2321321321', 0 , ''			
		*/
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'mCRMShop' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
	   
	    -- dbml
		--DECLARE @sReturnRowID TABLE 
		--(
		--	RowID bigint not null,
		--	wType varchar(15),
		--	wCName nvarchar(100),
		--	wEName  varchar(100),
		--	wHotelRID bigint,
		--	wCountryCode varchar(3),
		--	wAddress nvarchar(200),
		--	wStyleRID bigint,
		--	wClass varchar(10),
		--	wOpenHour nvarchar(50),
		--	wMenu nvarchar(500),
		--	wSeat nvarchar(100),
		--	wIsCreditPay char(1),
		--	wIsBTM char(1),
		--	wTel nvarchar(50),		
		--	wMinCharge nvarchar(50),
		--	wRemark nvarchar(500),
		--	wCreateBy bigint,
		--	wStatus char(1),
		--	wLineGrp nvarchar(10),
		--	wUpdBy bigint,
		--	wUpdDt datetime2(7) 
		--)   
		--SELECT * FROM @sReturnRowID; RETURN
		

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCRMShop
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wType varchar(15),
			wCName nvarchar(100),
			wEName  varchar(100),
			wHotelRID bigint,
			wCountryCode varchar(3),
			wAddress nvarchar(200),
			wStyleRID bigint,
			wClass varchar(10),
			wOpenHour nvarchar(50),
			wMenu nvarchar(500),
			wSeat nvarchar(100),
			wIsCreditPay char(1),
			wIsBTM char(1),
			wTel nvarchar(50),		
			wMinCharge nvarchar(50),
			wRemark nvarchar(500),
			wCreateBy bigint,
			wStatus char(1),
			wLineGrp nvarchar(10),
			wUpdBy bigint,
			wUpdDt datetime2(7) 
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'I'
                BEGIN
				if exists(	Select * 
							from 
								dbo.mCRMShop m
							inner join 	
								#sDataSet tmp on m.wCName=tmp.wCName and m.wType=tmp.wType
						  )
					begin 						
						SET @pErrCode = 2;
						RAISERROR ('Duplicated Transaction is not allowed', 16, 1)
					end
				-- Set RowID by Sequence
				
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
				-- Insert				    		        
                INSERT  INTO dbo.mCRMShop
                        (RowID, wType, wCName, wEName, wHotelRID, wCountryCode, wAddress, wStyleRID, 
						 wClass, wOpenHour, wMenu, wSeat, wIsCreditPay, wIsBTM, wTel, 
                         wMinCharge, wCreateBy, wRemark, wStatus, wLineGrp, wUpdBy, wUpdDt)
                    SELECT 
						RowID, wType, wCName, wEName, wHotelRID, wCountryCode, wAddress, wStyleRID, 
						wClass, wOpenHour, wMenu, wSeat, wIsCreditPay, wIsBTM, wTel, 
						wMinCharge, wCreateBy, wRemark, wStatus, wLineGrp, wUpdBy, SYSDATETIME() --wUpdDt

                    FROM    
						#sDataSet;
                END;
            ELSE IF @pActionType = 'U'
                BEGIN
                    UPDATE  ct
                    SET     
                        wType 		= tmp.wType, 
						wCName 		= tmp.wCName, 
						wEName 		= tmp.wEName ,
						wHotelRID 	= tmp.wHotelRID, 
						wCountryCode= tmp.wCountryCode, 
						wAddress 	= tmp.wAddress, 
						wStyleRID 	= tmp.wStyleRID, 
						wClass 		= tmp.wClass ,
						wOpenHour 	= tmp.wOpenHour, 
						wMenu 		= tmp.wMenu ,
						wSeat 		= tmp.wSeat ,
						wIsCreditPay= tmp.wIsCreditPay ,
						wIsBTM 		= tmp.wIsBTM ,
						wTel 		= tmp.wTel,					
						wMinCharge 	= tmp.wMinCharge ,
						wRemark 	= tmp.wRemark, 
						wCreateBy 	= tmp.wCreateBy ,
						wStatus 	= tmp.wStatus ,
						wLineGrp 	= tmp.wLineGrp ,
						wUpdBy 		= tmp.wUpdBy ,
						wUpdDt		= SYSDATETIME()  --	tmp.wUpdDt
                    FROM    
						dbo.mCRMShop ct
                    INNER JOIN 
						#sDataSet tmp ON ct.RowID = tmp.RowID;
                END;
             ELSE IF @pActionType = 'D'
                BEGIN
					DECLARE @sType VARCHAR(15);
					SELECT TOP 1
							@sType = wType
					FROM    #sDataSet;
                            
					IF ( @sType IN ( 'RESTAURANT', 'SPA') )			--餐廳/SPA
						BEGIN
							DELETE  dbo.mCRMShop
							WHERE   RowID IN ( SELECT RowID
												FROM   #sDataSet );
						END;
					ELSE
						BEGIN
							SET @pErrCode = 1;
							RAISERROR ('Deleted operation is not allowed', 16, 1);                                
						END;
				END
	
			-- Return RowID affected
            SELECT  *
            FROM    #sDataSet; 
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
			
			-- Return RowID affected
	        SELECT  *
            FROM    #sDataSet; 

	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		
    END;