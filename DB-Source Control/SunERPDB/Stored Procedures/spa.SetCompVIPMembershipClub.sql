SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetCompVIPMembershipClub]
	(
	    @pJSON		    NVARCHAR(MAX),
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRtnTable		CHAR(1) = 'Y'
	)
AS
BEGIN
		SET NOCOUNT ON;

		CREATE TABLE #sDataSet_SetCompVIPMembershipClub
		(
			wRowNum BIGINT,
			RowID BIGINT, 
			wCompNo INT,
			wCode VARCHAR(30),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			RecordState VARCHAR(1)
		);

		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mCompMemberClub', -- For RowID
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
	
	    INSERT INTO #sDataSet_SetCompVIPMembershipClub
		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
				*
		FROM OPENJSON(@pJSON)
			WITH 
			(
				RowID BIGINT, 
				wCompNo int,
				wCode varchar(30),
				wUpdBy bigint,
				wUpdDt datetime2(7),
				RecordState VARCHAR(1)
			);

		BEGIN TRY

			--  Set_SetCompVIPMembershipClub
				
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCompVIPMembershipClub))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetCompVIPMembershipClub WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						INSERT INTO 
							RollsMary.[dbo].[mCompMemberClub](RowID,wCompNo, wCode, wUpdBy, wUpdDt)
						SELECT
							@sRowID,dss.wCompNo, dss.wCode, dss.wUpdBy, GETDATE()
						FROM
							#sDataSet_SetCompVIPMembershipClub dss
						WHERE 
							dss.wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompVIPMembershipClub where wRowNum = @sLoopStart) = 'U' BEGIN
       				
						UPDATE 
							ct
						SET
							wCompNo = tmp.wCompNo, wCode = tmp.wCode, wUpdBy = tmp.wUpdBy, wUpdDt = GETDATE()
						FROM
	            			RollsMary.[dbo].[mCompMemberClub] ct 
						INNER JOIN
	            			#sDataSet_SetCompVIPMembershipClub tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCompVIPMembershipClub where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						DELETE ct
						FROM 							
	            			RollsMary.[dbo].[mCompMemberClub] ct 
						INNER JOIN
	            			#sDataSet_SetCompVIPMembershipClub tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			-- Return RowID affected
			IF (@pRtnTable = 'Y')
			BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetCompVIPMembershipClub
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
	  		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
END
GO
