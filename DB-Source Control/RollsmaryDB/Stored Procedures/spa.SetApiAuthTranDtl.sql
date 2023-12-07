SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetApiAuthTranDtl]
	(
		/*
			API Key Table
		*/
		
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
		@pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eApiAuthTranDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	  
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetApiAuthTranDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wRefRowID BIGINT , wProcessID varchar(50), wStartDateTime datetime2, wQueryStr nvarchar(max)
	    )		
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			
	        
	        IF @pActionType = 'I' BEGIN			
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetApiAuthTranDtl SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetApiAuthTranDtl
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
					UPDATE #sDataSet_SetApiAuthTranDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        				
				INSERT INTO 
					dbo.eApiAuthTranDtl (RowID, wRefRowID, wProcessID, wStartDateTime, wQueryStr)
				SELECT	            	
					RowID, wRefRowID, wProcessID, wStartDateTime, wQueryStr
				FROM
					#sDataSet_SetApiAuthTranDtl

				UPDATE #sDataSet_SetApiAuthTranDtl SET RowID = SCOPE_IDENTITY()
				
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN

				RAISERROR (N'No Update', 16, 1);
				--UPDATE 
				--	d
	   --         SET
	   --         	wRefRowID=tmp.wRefRowID, 
				--	wProcessID=tmp.wProcessID,
				--	wStartDateTime=tmp.wStartDateTime, 					
				--	wQueryStr=tmp.wQueryStr 					
	   --         FROM
	   --         	dbo.eApiAuthTranDtl d 
	   --         INNER JOIN
	   --         	#sDataSet_SetApiAuthTranDtl tmp ON d.RowID = tmp.RowID

	        END
	        ELSE IF @pActionType = 'D' BEGIN						
				RAISERROR (N'No Delete', 16, 1);
	        END
	
            SELECT  RowID = RowID
            FROM    #sDataSet_SetApiAuthTranDtl;


			-- Agent 入面LABEL - CF_HADTRANSACTION -- 用於免審批限額 -- 戶主/幕佬用IPAD3BO
			IF	@pActionType = 'I' 
			AND EXISTS (SELECT 1 
			FROM eApiAuthTran eaat 
			INNER JOIN #sDataSet_SetApiAuthTranDtl dtl 
			ON eaat.RowID = dtl.wRefRowID
			LEFT JOIN dbo.mAgent ma
			ON eaat.wAgentCodeIn_Auth = ma.wAgentCodeIn			
			AND ma.wStatus = 'A'
			WHERE dtl.wProcessID = 'RESPONSE_CHECKING_PASS'
				AND eaat.wType IN ('IPAD3BO','PITPAD')
				AND eaat.wProcessType = 'IVR_PARTIAL'
				AND (eaat.wAgentCodeIn_Auth = '' OR ma.wAuthIdentity IN ('BOSS','OWNER'))  )
			BEGIN
				IF (SELECT COUNT(1)
				FROM #sDataSet_SetApiAuthTranDtl dtl
				INNER JOIN dbo.eApiAuthTran eaat		
				ON dtl.wRefRowID = eaat.RowID
				LEFT JOIN dbo.mAgentIdentity mai 						
				ON mai.wAgentCodeIn = eaat.wAgentCodeIn				
				AND eaat.wType IN ('IPAD3BO','PITPAD')
				AND eaat.wProcessType = 'IVR_PARTIAL' 
				AND mai.wType = 'CF_HADTRANSACTION'
				WHERE dtl.wProcessID = 'RESPONSE_CHECKING_PASS' 
				AND mai.RowID IS NULL ) > 0
				BEGIN

					DECLARE @sAgentIdentityXML NVARCHAR(max)
					SET @sAgentIdentityXML = 
					(SELECT eaat.wAgentCodeIn,
						0 AS wDeptRid,
						'CF_HADTRANSACTION' AS wType,
						'Y' AS wValue,
						GETDATE() AS wCurDateTime,
						1000000000 AS wUpdBy,
						GETDATE() AS wUpdDt,
						'' AS wRemark,
						NULL AS wAithBy,
						'I' AS RecordState
						FROM #sDataSet_SetApiAuthTranDtl dtl
						INNER JOIN dbo.eApiAuthTran eaat		
						ON dtl.wRefRowID = eaat.RowID
						LEFT JOIN dbo.mAgentIdentity mai 						
						ON mai.wAgentCodeIn = eaat.wAgentCodeIn				
						AND eaat.wType IN ('IPAD3BO','PITPAD')
						AND eaat.wProcessType = 'IVR_PARTIAL' 
						AND mai.wType = 'CF_HADTRANSACTION'
						WHERE dtl.wProcessID = 'RESPONSE_CHECKING_PASS' 
						AND mai.RowID IS NULL
					FOR XML RAW('Record'), ROOT('DataSet'))

					DECLARE @pmiErrCode INT,
					        @pmiErrMsg NVARCHAR(200);
					EXEC spa.SetAgentIdentity @pXML = @sAgentIdentityXML,                 -- xml
					                          @pMainCompNo = @pMainCompNo,             -- int
					                          @pIsReturnRowID = 'N',         -- char(1)
					                          @pNonceToken = '',            -- varchar(64)
					                          @pErrCode = @pmiErrCode OUTPUT, -- int
					                          @pErrMsg = @pmiErrMsg OUTPUT;    -- nvarchar(200)
				END; 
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
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
		
		IF OBJECT_ID('tempdb..#sDataSet_SetApiAuthTranDtl') IS NOT NULL 
			DROP TABLE #sDataSet_SetApiAuthTranDtl
	END
GO
