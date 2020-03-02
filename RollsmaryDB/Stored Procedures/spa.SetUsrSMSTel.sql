SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetUsrSMSTel]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRtnTable		CHAR(1) = 'Y'
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eUsrSMSTel', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--DBML
		
		--SELECT RowID FROM @sReturnRowID
		--RETURN;
		
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

		BEGIN TRY

			--  Set_SetUsrSMSTel
			SELECT
				wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
				*
			INTO
				#sDataSet_SetUsrSMSTel
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, 
				wAgentCodeIn VARCHAR(14), 
				wCustomerRid VARCHAR(14), 
				wType VARCHAR(10), 
				wUserLineGrp NVARCHAR(10), 
				wDialCode VARCHAR(5), 
				wTel VARCHAR(20), 
				wSMSGrp VARCHAR(50), 
				wSeq INT,
				wManageLvlAgentCodeIn VARCHAR(14), 
				wCountryCode CHAR(3),
				wSunBinding CHAR(1),
				RecordState VARCHAR(1)
			)
					    

	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetUsrSMSTel))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetUsrSMSTel WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
						;WITH cteCountryTop AS(
							SELECT mc.wDialCode,MIN(mc.RowID) AS RowID
							FROM dbo.mCountry mc
							GROUP BY mc.wDialCode
						),cteCountry AS (
							SELECT mc.wDialCode, mc.wCountryCode
							FROM cteCountryTop ct
							INNER JOIN dbo.mCountry mc ON mc.RowID = ct.RowID
						)
						INSERT INTO 
							[dbo].[eUsrSMSTel](RowID,wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wSeq, wManageLvlAgentCodeIn, wCountryCode, wSunBinding)
						SELECT
								@sRowID,dss.wAgentCodeIn, dss.wCustomerRid, dss.wType, dss.wUserLineGrp, dss.wDialCode, dss.wTel, dss.wSMSGrp, ISNULL(dss.wSeq, 0), dss.wManageLvlAgentCodeIn, 
								IIF(ISNULL(dss.wCountryCode,'') = '', c.wCountryCode, dss.wCountryCode), dss.wSunBinding
						FROM
							#sDataSet_SetUsrSMSTel dss
						LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = dss.wAgentCodeIn
						LEFT JOIN cteCountry c ON c.wDialCode = dss.wDialCode
						WHERE 
							wRowNum = @sLoopStart
						AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS'

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetUsrSMSTel where wRowNum = @sLoopStart) = 'U' BEGIN

       					--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
						;WITH cteCountryTop AS(
							SELECT mc.wDialCode,MIN(mc.RowID) AS RowID
							FROM dbo.mCountry mc
							GROUP BY mc.wDialCode
						),cteCountry AS (
							SELECT mc.wDialCode, mc.wCountryCode
							FROM cteCountryTop ct
							INNER JOIN dbo.mCountry mc ON mc.RowID = ct.RowID
						)
						UPDATE 
							ct
						SET
							wAgentCodeIn = tmp.wAgentCodeIn, wCustomerRid = tmp.wCustomerRid, wType = tmp.wType, wUserLineGrp = tmp.wUserLineGrp, 
							wDialCode = tmp.wDialCode, wTel = tmp.wTel, wSMSGrp = tmp.wSMSGrp	, ct.wSeq = ISNULL(tmp.wSeq, ct.wSeq), ct.wManageLvlAgentCodeIn = tmp.wManageLvlAgentCodeIn,
							wCountryCode = IIF(ISNULL(tmp.wCountryCode,'') = '', c.wCountryCode, tmp.wCountryCode),
							wSunBinding =  ISNULL(tmp.wSunBinding, ct.wSunBinding)
						FROM
	            			[dbo].[eUsrSMSTel] ct 
						INNER JOIN
	            			#sDataSet_SetUsrSMSTel tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID
						LEFT JOIN cteCountry c ON c.wDialCode = tmp.wDialCode


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetUsrSMSTel where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now
						--SELECT * FROM 							
	     --       			[dbo].[eUsrSMSTel] ct 
						--INNER JOIN
	     --       			#sDataSet_SetUsrSMSTel tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

						DELETE ct
						FROM 							
	            			[dbo].[eUsrSMSTel] ct 
						INNER JOIN
	            			#sDataSet_SetUsrSMSTel tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetUsrSMSTel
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

			PRINT @sErrorNum
			PRINT @sCatchErrorMessage

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END

GO
