SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPreferenceSceneDtl]
/*
*/
(
    @pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT = 0,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PreferenceSceneDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1, 
		@sJson				    NVARCHAR(MAX),
		@sDeptJson				    NVARCHAR(MAX),
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		INT = 0,	
	    @sNonceToken VARCHAR(64),
		@sLoopCount INT=1; 

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);


	



	DECLARE @vDataSet_SetPreferenceSceneDtl  TABLE
    (	
		RowNum bigint IDENTITY(1,1),	
        PreferenceSceneDtlRID BIGINT, 
	    PreferenceSceneRID BIGINT,
	    PreferenceSettingRID  BIGINT,
	    ShowType VARCHAR(20),
	    PageNo int, 
	    PageType VARCHAR(20),
	    IsShow CHAR(1),
		IsReadOnly CHAR(1),
		IsMust CHAR(1),
		IsSingle CHAR(1),
		RecSeq int,
		RecStatus char(1),
		UpdBy bigint,
		UpdDT datetime2(7),
		CrtBy  BIGINT,
		CrtTimestamp datetime2(7),
		RecordState VARCHAR(1)
    );


	CREATE TABLE #sPreferenceSceneDtlRID (
		RowID BIGINT
	)
	
    -- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	IF @pJSON <>''
	BEGIN


	


		INSERT INTO @vDataSet_SetPreferenceSceneDtl
		(
		    PreferenceSceneDtlRID,
		    PreferenceSceneRID,
		    PreferenceSettingRID,
		    ShowType,
		    PageNo,
		    PageType,
		    IsShow,
		    IsReadOnly,
		    IsMust,
		    IsSingle,
		    RecSeq,
		    RecStatus,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp,
		    RecordState
		)	
	
		SELECT  PreferenceSceneDtlRID,
				PreferenceSceneRID,
				PreferenceSettingRID,
				ShowType,
				PageNo,
				PageType,
				IsShow,
				IsReadOnly,
				IsMust,
				IsSingle,
				RecSeq,
				RecStatus,
				UpdBy,
				UpdDT,
				CrtBy,
				CrtTimestamp,
				RecordState
		FROM OPENJSON(@pJSON)
		WITH
		(
			PreferenceSceneDtlRID BIGINT '$.PreferenceSceneDtlRID',
			PreferenceSceneRID BIGINT '$.PreferenceSceneRID',
			PreferenceSettingRID  BIGINT  '$.PreferenceSettingRID',
			ShowType VARCHAR(20)  '$.ShowType',
			PageNo INT  '$.PageNo', 
			PageType VARCHAR(20)  '$.PageType',
			IsShow CHAR(1)  '$.IsShow',
			IsReadOnly CHAR(1)  '$.IsReadOnly',
			IsMust CHAR(1)  '$.IsMust',
			IsSingle CHAR(1)  '$.IsSingle',
			RecSeq INT  '$.RecSeq',
			RecStatus char(1)  '$.RecStatus',
			UpdBy BIGINT  '$.UpdBy',
			UpdDT datetime2(7)  '$.UpdDT',
			CrtBy  BIGINT  '$.CrtBy',
			CrtTimestamp datetime2(7)  '$.CrtTimestamp',
			RecordState VARCHAR(1)  '$.RecordState'
			);
	END;



	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END



		IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceSceneDtl p)
		BEGIN
		 WHILE(@sLoopCount<= (SELECT MAX(RowNum) FROM @vDataSet_SetPreferenceSceneDtl )) BEGIN

			IF ( SELECT RecordState FROM @vDataSet_SetPreferenceSceneDtl WHERE RowNum=@sLoopCount)='I' BEGIN			                                                                                           
				PRINT 'Insert'


				IF (SELECT COUNT(1) FROM DBO.PreferenceSceneDtl  psd
				INNER JOIN @vDataSet_SetPreferenceSceneDtl spsd ON spsd.PreferenceSceneRID=psd.PreferenceSceneRID AND spsd.PreferenceSettingRID=psd.PreferenceSettingRID AND psd.RecStatus='A' AND spsd.RowNum=@sLoopCount)>0 BEGIN
				
					RAISERROR ('Preference Setting is already exist', 16, 1);
				End



		
		SET @sJson = ''
		 SELECT @sJson =
		( SELECT  
                  PreferenceSceneDtlRID AS RowID,
                  PreferenceSceneRID,
                  PreferenceSettingRID,
                  ShowType,
                  PageNo,
                  PageType,
                  IsShow,
                  IsReadOnly,
                  IsMust,
                  IsSingle,
                  RecSeq,
                  RecStatus,
                  UpdBy,
                  ISNULL(UpdDT,@sNow) as UpdDT,
                  UpdBy AS  CrtBy,
                  ISNULL(CrtTimestamp, @sNow) AS CrtTimestamp,
                  RecordState
				  FROM @vDataSet_SetPreferenceSceneDtl 
				  WHERE RowNum=@sLoopCount
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

				INSERT INTO #sPreferenceSceneDtlRID ( RowID )		
				EXEC spa.SetPreferenceSceneDtl @pBaseJson =@pBaseJson,              -- nvarchar(max)
				                               @pJson = @sJson,                  -- nvarchar(max)
				                               @pMainCompNo = 0,              -- int
				                               @pIsReturnRID = 'Y',            -- char(1)
				                               @pErrCode = @pErrCode OUTPUT, -- int
				                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				
			

			  
			END ELSE IF ( SELECT RecordState FROM @vDataSet_SetPreferenceSceneDtl WHERE RowNum=@sLoopCount)='U' BEGIN
				PRINT 'Update'     
				
				

				  
		SET @sJson = ''
		 SELECT @sJson =
		( SELECT  
                 psd.RowID,
                 psd.PreferenceSceneRID,
                 psd.PreferenceSettingRID,
                 psd.ShowType,
                 psd.PageNo,
                 psd.PageType,
                 psd.IsShow,
                 psd.IsReadOnly,
                 psd.IsMust,
                 psd.IsSingle,
                 psd.RecSeq,
                 psd.RecStatus,
                 psd.UpdBy,
                 psd.UpdDT,
                 psd.CrtBy,
                 psd.CrtTimestamp,
                 'D'AS RecordState
				  FROM @vDataSet_SetPreferenceSceneDtl dspsd
				  INNER JOIN dbo.PreferenceSceneDtl psd  ON psd.RowID=dspsd.PreferenceSceneDtlRID
				  WHERE RowNum=@sLoopCount
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						
		        INSERT INTO #sPreferenceSceneDtlRID ( RowID )		
				EXEC spa.SetPreferenceSceneDtl @pBaseJson =@pBaseJson,              -- nvarchar(max)
				                               @pJson = @sJson,                  -- nvarchar(max)
				                               @pMainCompNo = 0,              -- int
				                               @pIsReturnRID = 'Y',            -- char(1)
				                               @pErrCode = @pErrCode OUTPUT, -- int
				                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			



		 SET @sJson = ''
		 SELECT @sJson =
		( SELECT  
                  PreferenceSceneDtlRID AS RowID,
                  PreferenceSceneRID,
                  PreferenceSettingRID,
                  ShowType,
                  PageNo,
                  PageType,
                  IsShow,
                  IsReadOnly,
                  IsMust,
                  IsSingle,
                  RecSeq,
                  RecStatus,
                  UpdBy,
				  ISNULL(UpdDT,@sNow) as UpdDT,
                  CrtBy,
                  CrtTimestamp,
                  'I' AS RecordState
				  FROM @vDataSet_SetPreferenceSceneDtl 
				  WHERE RowNum=@sLoopCount
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						
		        INSERT INTO #sPreferenceSceneDtlRID ( RowID )		
				EXEC spa.SetPreferenceSceneDtl @pBaseJson =@pBaseJson,              -- nvarchar(max)
				                               @pJson = @sJson,                  -- nvarchar(max)
				                               @pMainCompNo = 0,              -- int
				                               @pIsReturnRID = 'Y',            -- char(1)
				                               @pErrCode = @pErrCode OUTPUT, -- int
				                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			



			END   ELSE IF ( SELECT RecordState FROM @vDataSet_SetPreferenceSceneDtl WHERE RowNum=@sLoopCount)='D' BEGIN
				PRINT 'Term'

					SET @sJson = ''
		 SELECT @sJson =
		( SELECT  
                  PreferenceSceneDtlRID AS RowID,
                  PreferenceSceneRID,
                  PreferenceSettingRID,
                  ShowType,
                  PageNo,
                  PageType,
                  IsShow,
                  IsReadOnly,
                  IsMust,
                  IsSingle,
                  RecSeq,
                  RecStatus,
                  UpdBy,
                  ISNULL(UpdDT,@sNow) as UpdDT,
                  CrtBy,
                  CrtTimestamp,
                  RecordState
				  FROM @vDataSet_SetPreferenceSceneDtl 
				  WHERE RowNum=@sLoopCount
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						
		        INSERT INTO #sPreferenceSceneDtlRID ( RowID )		
				EXEC spa.SetPreferenceSceneDtl @pBaseJson =@pBaseJson,              -- nvarchar(max)
				                               @pJson = @sJson,                  -- nvarchar(max)
				                               @pMainCompNo = 0,              -- int
				                               @pIsReturnRID = 'Y',            -- char(1)
				                               @pErrCode = @pErrCode OUTPUT, -- int
				                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			


			END
			   



			SET  @sLoopCount=@sLoopCount+1;

		 END         

		END

    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN			
			SELECT  (RowID) AS RowID  FROM #sPreferenceSceneDtlRID 
			ORDER BY RowID
		END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sPreferenceSceneDtlRID') IS NOT NULL
        DROP TABLE #sPreferenceSceneDtlRID;


END
GO
