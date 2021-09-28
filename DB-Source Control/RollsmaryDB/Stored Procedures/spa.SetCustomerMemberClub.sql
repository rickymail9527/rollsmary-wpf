SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Tinsley Lau
-- Create date: 2017-09-12
-- Description:	Set Customer Member Club
-- =============================================
CREATE PROCEDURE [spa].[SetCustomerMemberClub]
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
	        @sThisTableName			VARCHAR(50) = 'mCustomerMemberClub', -- For RowID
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

			--  Set_SetCustomerMemberClub
			SELECT
				wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
				*
			INTO
				#sDataSet_SetCustomerMemberClub
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, 
				wMemberClubRID bigint ,
				wAgentCodeIn varchar(14),
				wCustomerRID bigint,
				wMemberClubID varchar(50),
				wUpdBy bigint,
				wUpdDt datetime2(7),
				RecordState VARCHAR(1)
			)					    
				
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCustomerMemberClub))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetCustomerMemberClub WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						INSERT INTO 
							[dbo].[mCustomerMemberClub](RowID,wAgentCodeIn,wCustomerRID,wMemberClubID,wMemberClubRID,wUpdBy,wUpdDt)
						SELECT
								@sRowID,dss.wAgentCodeIn, dss.wCustomerRID, dss.wMemberClubID,dss.wMemberClubRID,dss.wUpdBy, @sUpdDt
						FROM
							#sDataSet_SetCustomerMemberClub dss
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCustomerMemberClub where wRowNum = @sLoopStart) = 'U' BEGIN

       				
						UPDATE 
							ct
						SET
							wAgentCodeIn = tmp.wAgentCodeIn, wCustomerRID = tmp.wCustomerRID,
							wMemberClubID = tmp.wMemberClubID, wMemberClubRID = tmp.wMemberClubRID, wUpdBy = tmp.wUpdBy, wUpdDt = @sUpdDt
						FROM
	            			[dbo].[mCustomerMemberClub] ct 
						INNER JOIN
	            			#sDataSet_SetCustomerMemberClub tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCustomerMemberClub where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						DELETE ct
						FROM 							
	            			[dbo].[mCustomerMemberClub] ct 
						INNER JOIN
	            			#sDataSet_SetCustomerMemberClub tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetCustomerMemberClub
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
