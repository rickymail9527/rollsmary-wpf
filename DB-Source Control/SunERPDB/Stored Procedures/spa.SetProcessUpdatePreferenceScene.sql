SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [spa].[SetProcessUpdatePreferenceScene]
(
    @pBaseJson		NVARCHAR(MAX),
	@pPreferenceSceneJson	NVARCHAR(MAX),
	@pPreferenceSceneDtlJson			NVARCHAR(MAX),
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


	CREATE TABLE #sDataSet_SetPreferenceScene(
			RowNum bigint IDENTITY(1,1),	
			PreferenceSceneRID BIGINT, 
			[DeptRID] [bigint], 
			[DeptCode] [varchar] (20), 
			[SysPage] [varchar] (30),
			[SceneName] [nvarchar] (50), 
			[RecStatus] [char] (1),
			UpdDT datetime2(7),
			UpdBy bigint,
			CrtBy  BIGINT,
			CrtTimestamp datetime2(7),
			RecordState VARCHAR(1)
	)



	
	IF @pPreferenceSceneJson <>''
	BEGIN	
		INSERT INTO #sDataSet_SetPreferenceScene
		(		    
		    PreferenceSceneRID,
		    DeptRID,
		    DeptCode,
		    SysPage,
		    SceneName,
		    RecStatus,
		    UpdDT,
		    UpdBy,
		    CrtBy,
		    CrtTimestamp,
		    RecordState
		)	
	
		SELECT  PreferenceSceneRID,
                DeptRID,
                DeptCode,
                SysPage,
                SceneName,
                RecStatus,
                UpdDT,
                UpdBy,
                CrtBy,
                CrtTimestamp,
                RecordState  RecordState
		FROM OPENJSON(@pPreferenceSceneJson)
		WITH
		(
			PreferenceSceneRID BIGINT '$.PreferenceSceneRID',			
			[DeptRID] [BIGINT]  '$.DeptRID',	 
			[DeptCode] [varchar] (20) '$.DeptCode', 
			[SysPage] [varchar] (30) '$.SysPage',
			[SceneName] [nvarchar] (50) '$.SceneName', 
			[RecStatus] [char] (1) '$.RecStatus',
			UpdDT datetime2(7) '$.UpdDT',
			UpdBy BIGINT '$.UpdBy',
			CrtBy  BIGINT '$.CrtBy',
			CrtTimestamp datetime2(7) '$.CrtTimestamp'	,	
			RecordState varchar(1) '$.RecordState'
			);
			

--	UPDATE  sdsps SET sdsps.RecordState= CASE WHEN ISNULL(sdsps.PreferenceSceneRID,0)=0 THEN 'I' ELSE CASE WHEN sdsps.RecStatus='A' THEN 'U' ELSE 'D' END END
	--FROM  #sDataSet_SetPreferenceScene sdsps

	END;
		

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
	

	CREATE TABLE #sPreferenceSceneRID (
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

	IF @pPreferenceSceneDtlJson <>''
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
		FROM OPENJSON(@pPreferenceSceneDtlJson)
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



		IF EXISTS(SELECT 1 FROM #sDataSet_SetPreferenceScene p)
		BEGIN
		 WHILE(@sLoopCount<= (SELECT MAX(RowNum) FROM #sDataSet_SetPreferenceScene )) BEGIN

			IF ( SELECT RecordState FROM #sDataSet_SetPreferenceScene WHERE RowNum=@sLoopCount)='I' BEGIN				
				PRINT 'Insert'

		IF (SELECT COUNT(1) FROM dbo.PreferenceScene ps 
			INNER JOIN #sDataSet_SetPreferenceScene sdssps ON sdssps.DeptCode=ps.DeptCode AND sdssps.SysPage =ps.SysPage AND ps.RecStatus='A' WHERE RowNum=@sLoopCount ) >0 BEGIN
			RAISERROR ('Preference Scene is already exist', 16, 1);
		END
        
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
						 ISNULL(PreferenceSceneRID,0) AS  RowID,
						 ISNULL(md.RowID,0) AS DeptRID,
						 DeptCode,
						 SysPage,
						 SceneName,
						 RecStatus,
						ISNULL(UpdDT,@sNow) as UpdDT,
						 UpdBy,
						 CrtBy,
						ISNULL(CrtTimestamp,@sNow)  CrtTimestamp,
						 RecordState		
						  FROM #sDataSet_SetPreferenceScene dsps
						  LEFT JOIN RollsMary.dbo.mDepartment md ON  md.wActive = 'A' AND md.wUserLineGrp = '' AND  md.wCode=dsps.DeptCode
						  WHERE RowNum=@sLoopCount
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sPreferenceSceneRID ( RowID )				
				   EXEC spa.SetPreferenceScene @pBaseJson =@pBaseJson,             -- nvarchar(max)
										 @pJson =@sJson,                 -- nvarchar(max)
										 @pMainCompNo = 0,             -- int
										 @pIsReturnRID = 'Y',           -- char(1)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							  
							  							  
									  

					DECLARE @sPreferenceSceneRID BIGINT =(SELECT RowID FROM  #sPreferenceSceneRID)

				
					UPDATE @vDataSet_SetPreferenceSceneDtl SET PreferenceSceneRID=@sPreferenceSceneRID

					SET @sJson = ''
						SELECT @sJson =
						( SELECT  
								  PreferenceSceneDtlRID AS RowID ,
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
								 -- WHERE RowNum=@sLoopCount
								  FOR JSON PATH, INCLUDE_NULL_VALUES)
						
								
			--INSERT INTO #sPreferenceSceneDtlRID ( RowID )		
					EXEC spa.SetPreferenceSceneDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
														  @pJson =@sJson,                 -- nvarchar(max)
														  @pMainCompNo = 0,             -- int
														  @pIsReturnRID = 'N',           -- char(1)
														  @pErrCode = @pErrCode OUTPUT, -- int
														  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
				
			
		END ELSE IF ( SELECT RecordState FROM #sDataSet_SetPreferenceScene WHERE RowNum=@sLoopCount)='U' BEGIN
				PRINT 'Update'     

				
		IF (SELECT COUNT(1) FROM dbo.PreferenceScene ps 
			INNER JOIN #sDataSet_SetPreferenceScene sdssps ON sdssps.DeptCode=ps.DeptCode AND sdssps.SysPage =ps.SysPage AND ps.RecStatus='A' 
			WHERE RowNum=@sLoopCount 			
			) >0  AND 
			(SELECT COUNT(1) FROM dbo.PreferenceScene ps 
			INNER JOIN #sDataSet_SetPreferenceScene sdssps ON ps.RowID=sdssps.PreferenceSceneRID 
			WHERE RowNum=@sLoopCount AND ps.RecStatus='T' AND sdssps.RecStatus='A'
			) >0
			BEGIN
			RAISERROR ('Preference Scene is already exist', 16, 1);
		END

				 SET @sJson = ''
				 set @sJson =
				( SELECT  
						 ISNULL(PreferenceSceneRID,0) AS  RowID,
						 ISNULL(md.RowID,0) AS DeptRID,
						 DeptCode,
						 SysPage,
						 SceneName,
						 RecStatus,
						ISNULL(UpdDT,@sNow) as UpdDT,
						 UpdBy,
						 CrtBy,
						ISNULL(CrtTimestamp,@sNow)  CrtTimestamp,
						 RecordState		
						  FROM #sDataSet_SetPreferenceScene dsps
						  LEFT JOIN RollsMary.dbo.mDepartment md ON  md.wActive = 'A' AND md.wUserLineGrp = '' AND  md.wCode=dsps.DeptCode
						  WHERE RowNum=@sLoopCount
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sPreferenceSceneRID ( RowID )				
				   EXEC spa.SetPreferenceScene @pBaseJson =@pBaseJson,             -- nvarchar(max)
										 @pJson =@sJson,                 -- nvarchar(max)
										 @pMainCompNo = 0,             -- int
										 @pIsReturnRID = 'Y',           -- char(1)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							  


							  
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
					SELECT 0,
                           spsd.PreferenceSceneRID,
                           spsd.PreferenceSettingRID,
                           spsd.ShowType,
                           spsd.PageNo,
                           spsd.PageType,
                           spsd.IsShow,
                           spsd.IsReadOnly,
                           spsd.IsMust,
                           spsd.IsSingle,
                           spsd.RecSeq,
                           spsd.RecStatus,
                           spsd.UpdBy,
                           @sNow,
                           spsd.CrtBy,
                           @sNow,
                           'I' RecordState					
					FROM @vDataSet_SetPreferenceSceneDtl spsd  
					WHERE spsd.RecordState='U'
							  
					UPDATE @vDataSet_SetPreferenceSceneDtl SET RecordState='D' WHERE RecordState='U'


					SET @sJson = ''
						SELECT @sJson =
						( SELECT  
								  PreferenceSceneDtlRID AS RowID ,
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
								  FOR JSON PATH, INCLUDE_NULL_VALUES)
						

								
					EXEC spa.SetPreferenceSceneDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
														  @pJson =@sJson,                 -- nvarchar(max)
														  @pMainCompNo = 0,             -- int
														  @pIsReturnRID = 'N',           -- char(1)
														  @pErrCode = @pErrCode OUTPUT, -- int
														  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		END   ELSE IF ( SELECT RecordState FROM #sDataSet_SetPreferenceScene WHERE RowNum=@sLoopCount)='D' BEGIN
				PRINT 'Term'

			
				   SET @sJson = ''
				 set @sJson =
				( SELECT  
						 ISNULL(PreferenceSceneRID,0) AS  RowID,
						 ISNULL(md.RowID,0) AS DeptRID,
						 DeptCode,
						 SysPage,
						 SceneName,
						 RecStatus,
						ISNULL(UpdDT,@sNow) as UpdDT,
						 UpdBy,
						 CrtBy,
						ISNULL(CrtTimestamp,@sNow)  CrtTimestamp,
						 RecordState		
						  FROM #sDataSet_SetPreferenceScene dsps
						  LEFT JOIN RollsMary.dbo.mDepartment md ON  md.wActive = 'A' AND md.wUserLineGrp = '' AND  md.wCode=dsps.DeptCode
						  WHERE RowNum=@sLoopCount
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sPreferenceSceneRID ( RowID )				
				   EXEC spa.SetPreferenceScene @pBaseJson =@pBaseJson,             -- nvarchar(max)
										 @pJson =@sJson,                 -- nvarchar(max)
										 @pMainCompNo = 0,             -- int
										 @pIsReturnRID = 'Y',           -- char(1)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							  


							  

							  /*
					SET @sJson = ''
						SELECT @sJson =
						( SELECT  
								  PreferenceSceneDtlRID ,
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
					EXEC spa.SetProcessPreferenceSceneDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
														  @pJson =@sJson,                 -- nvarchar(max)
														  @pMainCompNo = 0,             -- int
														  @pIsReturnRID = 'Y',           -- char(1)
														  @pErrCode = @pErrCode OUTPUT, -- int
													  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
*/	
			END
			   



			SET  @sLoopCount=@sLoopCount+1;

		 END         

		END

    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN			
			SELECT  (RowID) AS RowID  FROM #sPreferenceSceneRID 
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
