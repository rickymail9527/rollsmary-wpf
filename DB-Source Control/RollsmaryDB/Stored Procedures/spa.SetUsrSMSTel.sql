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
			    wUpdBy BIGINT,
				wUpdDt DATETIME2(7),
				wStatus CHAR(1),
				RecordState VARCHAR(1)								
				, wReferrerRid BIGINT
			)
					    
			-- Validation format
			IF EXISTS(SELECT 1 FROM #sDataSet_SetUsrSMSTel t WHERE t.RecordState IN ('I','U') AND ((wDialCode IN ('852','853') AND LEN(wTel) NOT IN (0,8)) OR (wDialCode = '86' AND LEN(wTel) NOT IN (0, 7, 8, 11)))) BEGIN
	            SET @pErrCode = 1;
				RAISERROR ('Incorrect Length of tel number', 16, 1);
			END

			;WITH cteDataSMS AS (
				SELECT sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel
				FROM #sDataSet_SetUsrSMSTel AS sdssust
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sdssust.wAgentCodeIn AND (ma.wLineGrp NOT IN ('Q','V') AND ma.wShareGrp NOT IN ('EA')) AND (ma.wType = 'AGENT' OR (ma.wType = 'AUTH' AND ISNULL(ma.wAuthIdentity,'') = 'OWNER'))
				WHERE sdssust.RecordState = 'I' AND sdssust.wSMSGrp LIKE 'SMS_GRP%' AND sdssust.wAgentCodeIn IS NOT NULL
				GROUP BY sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel
			)
			UPDATE sdssust2 SET 
				sdssust2.wStatus = 'A'
			FROM cteDataSMS AS sdssust
			INNER JOIN #sDataSet_SetUsrSMSTel AS sdssust2 ON sdssust.wAgentCodeIn = sdssust2.wAgentCodeIn AND sdssust2.wDialCode = sdssust.wDialCode AND sdssust2.wTel = sdssust.wTel AND sdssust2.wSMSGrp = 'TEL_GRP_APP' AND RecordState <> 'D'


			;WITH cteDataSMS AS (
				SELECT sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel, sdssust.wUpdBy
				FROM #sDataSet_SetUsrSMSTel AS sdssust
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sdssust.wAgentCodeIn AND (ma.wLineGrp NOT IN ('Q','V') AND ma.wShareGrp NOT IN ('EA')) AND (ma.wType = 'AGENT' OR (ma.wType = 'AUTH' AND ISNULL(ma.wAuthIdentity,'') = 'OWNER'))
				LEFT JOIN #sDataSet_SetUsrSMSTel AS sdssust2 ON sdssust.wAgentCodeIn = sdssust2.wAgentCodeIn AND sdssust2.wDialCode = sdssust.wDialCode AND sdssust2.wTel = sdssust.wTel AND sdssust2.wSMSGrp = 'TEL_GRP_APP' AND sdssust2.RecordState IN ('I','U')
				WHERE sdssust.RecordState = 'I' AND sdssust.wSMSGrp LIKE 'SMS_GRP%' AND sdssust2.wAgentCodeIn IS NULL AND sdssust.wAgentCodeIn IS NOT NULL
				GROUP BY sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel, sdssust.wUpdBy
			)
			INSERT INTO #sDataSet_SetUsrSMSTel
			(
				wRowNum,
			    RowID,
			    wAgentCodeIn,
			    wCustomerRid,
			    wType,
			    wUserLineGrp,
			    wDialCode,
			    wTel,
			    wSMSGrp,
			    wSeq,
			    wManageLvlAgentCodeIn,
			    wCountryCode,
			    wSunBinding,
			    wUpdBy,
			    wUpdDt,
			    wStatus,
				wReferrerRid,
			    RecordState
			)
			SELECT NULL, 
				ISNULL(eust.RowID,0), cds.wAgentCodeIn, NULL, 'AGENT', NULL, cds.wDialCode, cds.wTel, 'TEL_GRP_APP', 0, NULL, '', 'Y'/*SunBinding*/, cds.wUpdBy, @sUpdDt, 'A', eust.wReferrerRid, IIF(ISNULL(eust.RowID,0) = 0, 'I', 'U')
			FROM cteDataSMS cds
			LEFT JOIN dbo.eUsrSMSTel AS eust ON eust.wAgentCodeIn = cds.wAgentCodeIn AND eust.wDialCode = cds.wDialCode AND eust.wTel = cds.wTel AND eust.wSMSGrp = 'TEL_GRP_APP'
			WHERE (eust.RowID IS NULL OR ISNULL(eust.wSunBinding,'N') = 'N')


			;WITH cteSetUsrSMSTel AS (
				SELECT sdssust.wAgentCodeIn, sdssust.wDialCode, sdssust.wTel, sdssust.wSMSGrp, ROW_NUMBER() OVER(ORDER BY RowID) AS wNewRowNum
				FROM #sDataSet_SetUsrSMSTel AS sdssust
				WHERE wRowNum IS NULL
			)
			UPDATE sdssust SET
				sdssust.wRowNum = (SELECT MAX(sdssust2.wRowNum) FROM #sDataSet_SetUsrSMSTel AS sdssust2) + cs.wNewRowNum
			FROM cteSetUsrSMSTel cs
			INNER JOIN #sDataSet_SetUsrSMSTel sdssust ON cs.wAgentCodeIn = sdssust.wAgentCodeIn AND cs.wDialCode = sdssust.wDialCode AND sdssust.wTel = cs.wTel AND sdssust.wSMSGrp = cs.wSMSGrp AND sdssust.wRowNum IS NULL

			--Handle RoliPad新開戶
			;WITH cteUsrSMSTel_ACCOUNT AS (
			      SELECT 
				  RowID,
			      wAgentCodeIn,
			      wCustomerRid,
			      wType,
			      wUserLineGrp,
			      wDialCode,
			      wTel,
			      wSMSGrp,
			      wSeq,
			      wManageLvlAgentCodeIn,
			      wCountryCode,
			      wSunBinding,
			      wUpdBy,
			      wUpdDt,
			      wStatus,
				  wReferrerRid,
			      RecordState
				  FROM #sDataSet_SetUsrSMSTel dssust
				  WHERE dssust.wSMSGrp = 'SMS_GRP_ACCOUNT'
			),
			cteUsrSMSTel_AGENTUPD AS (
			      SELECT 
				  dssust.wDialCode,
				  dssust.wTel,
				  dssust.wSMSGrp
				  FROM #sDataSet_SetUsrSMSTel dssust
				  WHERE dssust.wSMSGrp = 'SMS_GRP_AGENTUPD'
			),
			cteSetUsrSMSTel AS (
			SELECT 
			ROW_NUMBER() OVER(ORDER BY RowID) AS wNewRowNum,
			0 AS RowID,
			custa.wAgentCodeIn,
            custa.wCustomerRid,
			custa.wType,
			custa.wUserLineGrp,
			custa.wDialCode,
			custa.wTel,
			'SMS_GRP_AGENTUPD' AS wSMSGrp,
			custa.wSeq,
			custa.wManageLvlAgentCodeIn,
			custa.wCountryCode,
			custa.wSunBinding,
			custa.wUpdBy,
			custa.wUpdDt,
			custa.wStatus,
			custa.wReferrerRid,
			'I' AS RecordState
			FROM cteUsrSMSTel_ACCOUNT custa
			LEFT JOIN cteUsrSMSTel_AGENTUPD custau ON custa.wDialCode = custau.wDialCode AND custa.wTel = custau.wTel 
			WHERE ISNULL(custau.wDialCode,'') = '' 
			AND ISNULL(custau.wTel,'') = ''
			AND custa.RecordState = 'I'
			)
			INSERT INTO #sDataSet_SetUsrSMSTel
			(
				wRowNum,
			    RowID,
			    wAgentCodeIn,
			    wCustomerRid,
			    wType,
			    wUserLineGrp,
			    wDialCode,
			    wTel,
			    wSMSGrp,
			    wSeq,
			    wManageLvlAgentCodeIn,
			    wCountryCode,
			    wSunBinding,
			    wUpdBy,
			    wUpdDt,
			    wStatus,
				 wReferrerRid,
			    RecordState
		
			)
			
			SELECT 
			(SELECT MAX(sdssust2.wRowNum) FROM #sDataSet_SetUsrSMSTel AS sdssust2) + csust.wNewRowNum,
			0,
			csust.wAgentCodeIn,
            csust.wCustomerRid,
			csust.wType,
			csust.wUserLineGrp,
			csust.wDialCode,
			csust.wTel,
			'SMS_GRP_AGENTUPD',
			csust.wSeq,
			csust.wManageLvlAgentCodeIn,
			csust.wCountryCode,
			csust.wSunBinding,
			csust.wUpdBy,
			csust.wUpdDt,
			csust.wStatus,
			csust.wReferrerRid,
			'I'
			FROM cteSetUsrSMSTel csust
			LEFT JOIN dbo.eUsrSMSTel AS eust 
			ON csust.wAgentCodeIn = eust.wAgentCodeIn AND csust.wDialCode = eust.wDialCode AND csust.wTel = eust.wTel  
			AND eust.wSMSGrp = 'SMS_GRP_AGENTUPD' AND eust.wStatus = 'A'
			WHERE ISNULL(eust.RowID,0) = 0
			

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
							[dbo].[eUsrSMSTel](RowID,wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wSeq, wManageLvlAgentCodeIn, wCountryCode, wSunBinding,wUpdBy,wUpdDt,wStatus,wReferrerRid)
						SELECT
								@sRowID,dss.wAgentCodeIn, dss.wCustomerRid, dss.wType, dss.wUserLineGrp, dss.wDialCode, dss.wTel, dss.wSMSGrp, ISNULL(dss.wSeq, 0), dss.wManageLvlAgentCodeIn, 
								IIF(ISNULL(dss.wCountryCode,'') = '', c.wCountryCode, dss.wCountryCode), dss.wSunBinding, dss.wUpdBy,@sUpdDt, 'A', dss.wReferrerRid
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
							wSunBinding =  ISNULL(tmp.wSunBinding, ct.wSunBinding),
							ct.wReferrerRid = ISNULL(tmp.wReferrerRid, ct.wReferrerRid),
							wUpdBy = tmp.wUpdBy,
							ct.wUpdDt = @sUpdDt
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

						--DELETE ct
						--FROM 							
	     --       			[dbo].[eUsrSMSTel] ct 
						--INNER JOIN
	     --       			#sDataSet_SetUsrSMSTel tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID


						UPDATE 
							ct
						SET
							ct.wStatus = 'T',
							ct.wUpdBy = tmp.wUpdBy,
							ct.wUpdDt = @sUpdDt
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
