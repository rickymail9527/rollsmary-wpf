SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPreferenceTran]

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
        @sThisTableName			VARCHAR(50) = 'PreferenceTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1, 
		@sJson				    NVARCHAR(MAX)='',
		@sDeptJson				    NVARCHAR(MAX)='',
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		INT = 0,	
	    @sNonceToken VARCHAR(64),
		@sLoopCount INT=1; 

	-- DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	  --  )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
		
	DECLARE @vDataSet_SetPreferenceTran  TABLE
    (	RowNum BIGINT IDENTITY(1,1),
        [RowID] [bigint]  ,
		[RefTable] [varchar] (50)  ,
		[RefRid] [bigint],
		[PreferenceRID] [bigint] ,
		[PreferenceType] [varchar] (50) ,
		[IsLike] [char] (1)  ,
		[IsOther] [char] (1) ,
		[RecValue] [nvarchar] (50) ,
		[RecValueNum] [numeric] (22, 6) ,
		[Remark] [nvarchar] (200) ,
		[RecStatus] [char] (1) ,
		[SysPage] [varchar] (50),
		[UpdBy] [bigint] ,
		[UpdDT] [datetime2] ,
		RecordState VARCHAR(1)
    );

		

	CREATE TABLE #sPreferenceTranRID (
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

		INSERT INTO @vDataSet_SetPreferenceTran
		(
		    RowID,
		    RefTable,
		    RefRid,
		    PreferenceRID,
		    PreferenceType,
		    IsLike,
		    IsOther,
		    RecValue,
		    RecValueNum,
		    Remark,
		    RecStatus,
		    SysPage,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
	
		SELECT RowID,
               RefTable,
               RefRid,
               PreferenceRID,
               PreferenceType,
               IsLike,
               IsOther,
               RecValue,
               RecValueNum,
               Remark,
               RecStatus,
               SysPage,
               UpdBy,
               UpdDT,
               RecordState
		FROM OPENJSON(@pJSON)
			WITH
			(		
			[RowID] [bigint] '$.PreferenceTranRID',
			[RefTable] [varchar] (50) '$.RefTable',
			[RefRid] [bigint] '$.RefRid',
			[PreferenceRID] [bigint] '$.PreferenceRID',
			[PreferenceType] [varchar] (50)  '$.PreferenceType',
			[IsLike] [char] (1)  '$.IsLike',
			[IsOther] [char] (1) '$.IsOther',
			[RecValue] [nvarchar] (50) '$.RecValue',
			[RecValueNum] [numeric] (22, 6)'$.RecValueNum',
			[Remark] [nvarchar] (200)'$.Remark',
			[RecStatus] [char] (1)  '$.RecStatus',
			[SysPage] [varchar] (50)'$.SysPage',
			[UpdBy] [bigint] '$.UpdBy',
			[UpdDT] [datetime2] '$.UpdDT',
			RecordState VARCHAR(1) '$.RecordState'
			);


			INSERT INTO @vDataSet_SetPreferenceTran
			(
			    RowID,
			    RefTable,
			    RefRid,
			    PreferenceRID,
			    PreferenceType,
			    IsLike,
			    IsOther,
			    RecValue,
			    RecValueNum,
			    Remark,
			    RecStatus,
			    SysPage,
			    UpdBy,
			    UpdDT,
			    RecordState
			)			
			SELECT pt.RowID,
				   pt.RefTable,
				   pt.RefRid,
				   pt.PreferenceRID,
				   pt.PreferenceType,
				   pt.IsLike,
				   pt.IsOther,
				   pt.RecValue,
				   pt.RecValueNum,
				   pt.Remark,
				   pt.RecStatus,
				   pt.SysPage,
				   pt.UpdBy,
				   pt.UpdDT,
				   'D'RecordState
			FROM @vDataSet_SetPreferenceTran spt
			INNER JOIN dbo.PreferenceTran pt  ON pt.RefTable=spt.RefTable AND pt.RefRid=spt.RefRid AND pt.PreferenceRID=spt.PreferenceRID AND pt.PreferenceType=spt.PreferenceType
			WHERE (spt.IsLike !=pt.IsLike or 
			spt.IsOther!=pt.IsOther OR
			spt.RecValue!=pt.RecValue OR
			spt.RecValueNum!=spt.RecValueNum OR
			spt.Remark!=pt.Remark) AND
			pt.RecStatus='A'
			AND spt.RecordState='I'	
	END;



	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceTran p)	BEGIN
	--	SELECT MAX(RowNum) FROM #sDataSet_SetPreferenceScene

		 WHILE(@sLoopCount<= (SELECT MAX(RowNum) FROM @vDataSet_SetPreferenceTran)) BEGIN

			IF ( SELECT RecordState FROM @vDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='I' BEGIN
				PRINT 'Insert'
				
			    IF( SELECT COUNT(1) FROM   @vDataSet_SetPreferenceTran spt
		 			INNER JOIN dbo.PreferenceTran pt  ON pt.RefTable=spt.RefTable AND pt.RefRid=spt.RefRid AND pt.PreferenceRID=spt.PreferenceRID AND pt.PreferenceType=spt.PreferenceType
					WHERE (spt.IsLike =pt.IsLike AND 
					spt.IsOther=pt.IsOther AND
					spt.RecValue=pt.RecValue AND
					spt.RecValueNum=spt.RecValueNum AND
					spt.Remark=pt.Remark) AND 
					spt.RowNum=@sLoopCount AND pt.RecStatus='A')=0 BEGIN
		
					SET @sJson = ''
					 set @sJson =
					( SELECT  
							 ISNULL(RowID,0) AS  RowID,				
							 RefTable,
							 RefRid,
							 PreferenceRID,
							 PreferenceType,
							 IsLike,
							 IsOther,
							 RecValue,
							 RecValueNum,
							 Remark,
							 RecStatus,
							 SysPage,
							 ISNULL(UpdDT,@sNow) as UpdDT,
							 UpdBy,
							 RecordState                		
							  FROM @vDataSet_SetPreferenceTran 
							  WHERE RowNum=@sLoopCount
							  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

						   INSERT INTO #sPreferenceTranRID ( RowID )				
						   EXEC spa.SetPreferenceTran @pBaseJson =@pBaseJson,             -- nvarchar(max)
												 @pJson =@sJson,                 -- nvarchar(max)
												 @pMainCompNo = 0,             -- int
												 @pIsReturnRID = 'Y',           -- char(1)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				 END
			END 
			ELSE IF ( SELECT RecordState FROM @vDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='U' BEGIN
				PRINT 'Update'     
				
		SET @sJson = ''
		set @sJson =
		( SELECT  
                 ISNULL(RowID,0) AS  RowID,				
                 RefTable,
                 RefRid,
                 PreferenceRID,
                 PreferenceType,
                 IsLike,
                 IsOther,
                 RecValue,
                 RecValueNum,
                 Remark,
                 RecStatus,
                 SysPage,
                 ISNULL(UpdDT,@sNow) as UpdDT,
                 UpdBy,
                 RecordState                		
				  FROM @vDataSet_SetPreferenceTran 
				  WHERE RowNum=@sLoopCount
				  FOR JSON PATH, INCLUDE_NULL_VALUES);


			
		 INSERT INTO #sPreferenceTranRID ( RowID )		
		 EXEC spa.SetPreferenceTran @pBaseJson =@pBaseJson,             -- nvarchar(max)
		                             @pJson =@sJson,                 -- nvarchar(max)
		                             @pMainCompNo = 0,             -- int
		                             @pIsReturnRID = 'Y',           -- char(1)
		                             @pErrCode = @pErrCode OUTPUT, -- int
		                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		 
		
			END   
			ELSE IF ( SELECT RecordState FROM @vDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='D' BEGIN
				PRINT 'Term'

				SET @sJson = ''
				 set @sJson =
				( SELECT  
					 ISNULL(RowID,0) AS  RowID,				
					 RefTable,
					 RefRid,
					 PreferenceRID,
					 PreferenceType,
					 IsLike,
					 IsOther,
					 RecValue,
					 RecValueNum,
					 Remark,
					 RecStatus,
					 SysPage,
					 ISNULL(UpdDT,@sNow) as UpdDT,
					 UpdBy,
					 RecordState                		
					  FROM @vDataSet_SetPreferenceTran 
					  WHERE RowNum=@sLoopCount
					  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
				 
						
			    INSERT INTO #sPreferenceTranRID ( RowID )				
				EXEC spa.SetPreferenceTran @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                            @pJson = @sJson,                 -- nvarchar(max)
				                            @pMainCompNo = 0,             -- int
				                            @pIsReturnRID = 'Y',           -- char(1)
				                            @pErrCode = @pErrCode OUTPUT, -- int
				                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			


			END

			SET  @sLoopCount=@sLoopCount+1;

		 END         

		END

    	-- Return RowID affected
    	IF (@pIsReturnRID = 'Y') BEGIN			
			SELECT  RowID  FROM #sPreferenceTranRID 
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



	IF OBJECT_ID('tempdb..#sPreferenceTranRID') IS NOT NULL
        DROP TABLE #sPreferenceTranRID;
	IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceTran') IS NOT NULL
        DROP TABLE #sDataSet_SetPreferenceTran;


END
GO
