SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentMDTel]
(
	@pXML		    XML,
	@pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pRtnTable		CHAR(1) = 'Y'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'AgentMDTel', -- For RowID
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
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSet_SetAgentMDTel
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			RefRID BIGINT, 
			RecType VARCHAR(10), 
			DialCode VARCHAR(5), 
			Tel VARCHAR(20), 
			Seq INT,
			CountryCode CHAR(3),
			Relation varchar(15),
			RecordState VARCHAR(1)
		)
					   
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAgentMDTel))
			BEGIN

				IF (SELECT RecordState FROM #sDataSet_SetAgentMDTel WHERE RowNum = @sLoopStart) = 'I' BEGIN
					
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
					--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
					;WITH cteCountryTop AS(
						SELECT mc.wDialCode,MIN(mc.RowID) AS RowID
						FROM RollsMary.dbo.mCountry mc
						GROUP BY mc.wDialCode
					),cteCountry AS (
						SELECT mc.wDialCode, mc.wCountryCode
						FROM cteCountryTop ct
						INNER JOIN RollsMary.dbo.mCountry mc ON mc.RowID = ct.RowID
					)
					INSERT INTO 
						[dbo].[AgentMDTel](RowID, RefRID, RecType,  DialCode, Tel, Seq, CountryCode, Relation, CrtBy, CrtDt, UpdBy, UpdDt, RecStatus)
					SELECT
							@sRowID, dss.RefRID, dss.RecType, dss.DialCode, dss.Tel, ISNULL(dss.Seq, 0), IIF(ISNULL(dss.CountryCode,'') = '', c.wCountryCode, dss.CountryCode),
							Relation, @pUpdBy, @sUpdDt, @pUpdBy, @sUpdDt, 'A'
					FROM
						#sDataSet_SetAgentMDTel dss
					LEFT JOIN cteCountry c ON c.wDialCode = dss.DialCode
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDTel where RowNum = @sLoopStart) = 'U' BEGIN

       				--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
					;WITH cteCountryTop AS(
						SELECT mc.wDialCode,MIN(mc.RowID) AS RowID
						FROM RollsMary.dbo.mCountry mc
						GROUP BY mc.wDialCode
					),cteCountry AS (
						SELECT mc.wDialCode, mc.wCountryCode
						FROM cteCountryTop ct
						INNER JOIN RollsMary.dbo.mCountry mc ON mc.RowID = ct.RowID
					)
					UPDATE 
						ct
					SET
						RefRID = tmp.RefRID, 
						RecType = tmp.RecType,
						DialCode = tmp.DialCode, 
						Tel = tmp.Tel, 
						ct.Seq = ISNULL(tmp.Seq, ct.Seq), 
						CountryCode = IIF(ISNULL(tmp.CountryCode,'') = '', c.wCountryCode, tmp.CountryCode),
						Relation = tmp.Relation,
						UpdBy = @pUpdBy,
						UpdDt = @sUpdDt
					FROM
	            		[dbo].[AgentMDTel] ct 
					INNER JOIN
	            		#sDataSet_SetAgentMDTel tmp ON tmp.RowNum = @sLoopStart AND ct.RowID = tmp.RowID
					LEFT JOIN cteCountry c ON c.wDialCode = tmp.DialCode


				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDTel where RowNum = @sLoopStart) = 'D' BEGIN

					--Delete mean update wExpireDate to now

					UPDATE 
						ct
					SET
						RecStatus = 'T',
						UpdBy = @pUpdBy,
						UpdDt = @sUpdDt
					FROM 							
	            		[dbo].[AgentMDTel] ct 
					INNER JOIN
	            		#sDataSet_SetAgentMDTel tmp ON tmp.RowNum = @sLoopStart AND ct.RowID = tmp.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END


		-- Return RowID affected
		IF (@pRtnTable = 'Y')
		BEGIN
			SELECT
	        	RowID = RowID
			FROM
	        	#sDataSet_SetAgentMDTel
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END

GO
