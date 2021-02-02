SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetExcludeUser]
(
	@pXML		    XML,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sThisTableName			VARCHAR(50) = 'ExcludeUser', -- For RowID
	    @sBeginTranCount		INT = 0,
		@sLoopStart				INT = 1,
		@sRowID					BIGINT = 0,
		@sDocHandle				INT,
		@sNow					datetime2 = dbo.fnUTC8Now()

	-- For dbml
	--SELECT  CAST(1 AS BIGINT) RowID
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mGift
	SELECT
	    RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		*
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,
		UserRID VARCHAR(15),
		RecType varchar (30),
		RecStatus varchar (1),
		EffectiveDate datetime2,
		ExpiryDate datetime2,
		UpdBy bigint,
		UpdDT datetime2,
		CrtBy bigint,
		CrtTimestamp datetime2,
		RecordState VARCHAR(1)
	)		
	    
	

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
		END
	        
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
		BEGIN
			IF (SELECT RecordState FROM #sDataSet WHERE RowNum = @sLoopStart) = 'I' BEGIN
				
					IF (SELECT COUNT(1) FROM #sDataSet ds
						INNER JOIN sunerp.dbo.ExcludeUser ecu ON ecu.UserRID=ds.UserRID AND ecu.RecStatus='A' AND ds.RecordState='I'
						WHERE ds.RowNum=@sLoopStart)>0 BEGIN

							SET @pErrCode = 1;
								RAISERROR (N'轄免用戶已存在', 16, 1);

					END
        

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
					INSERT INTO dbo.ExcludeUser
					(
						RowID,
						UserRID,
						RecType,
						RecStatus,
						EffectiveDate,
						ExpiryDate,
						UpdBy,
						UpdDT,
						CrtBy,
						CrtTimestamp
					)	   								
					SELECT @sRowID,
							dsseu.UserRID,
							dsseu.RecType,
							dsseu.RecStatus,
							dsseu.EffectiveDate,
							dsseu.ExpiryDate,
							dsseu.UpdBy,
							dsseu.UpdDT,
							dsseu.CrtBy,
							dsseu.CrtTimestamp
					FROM #sDataSet dsseu					
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet where RowNum = @sLoopStart) = 'U' BEGIN

					UPDATE 
						eu
					SET 								
					eu.RecType=dsseu.RecType,
					eu.RecStatus=dsseu.RecStatus,
					eu.EffectiveDate=dsseu.EffectiveDate,
					eu.ExpiryDate=dsseu.ExpiryDate,
					eu.UpdBy=dsseu.UpdBy,
					eu.UpdDT=dsseu.UpdDT
					FROM dbo.ExcludeUser eu
					INNER JOIN #sDataSet dsseu 
						ON eu.RowID = dsseu.RowID
					WHERE dsseu.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet where RowNum = @sLoopStart) = 'D' BEGIN

					UPDATE 
						eu
					SET 
							RecStatus='T' ,
							UpdDT=tmp.UpdDT,
							UpdBy=tmp.UpdBy		
					FROM dbo.ExcludeUser eu
					INNER JOIN #sDataSet tmp 
						ON tmp.RowID = eu.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END

				Set @sLoopStart = @sLoopStart + 1
		END

				
		-- Return RowID affected
		SELECT  RowID = RowID
		FROM    #sDataSet;
 				
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
		END
			
	END TRY
	BEGIN CATCH

		DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

        END;
        ELSE
            THROW;
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
