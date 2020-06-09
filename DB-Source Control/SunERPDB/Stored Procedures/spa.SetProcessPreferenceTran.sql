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
		@sBatchGuid VARCHAR(30)= RollsMary.dbo.fnGetGuid(@pMainCompNo,'PRE'),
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
		[PreferenceName] [nvarchar] (50) ,
		[Remark] [nvarchar] (200) ,
		[RecStatus] [char] (1) ,
		[SysPage] [varchar] (50),
		[UpdBy] [bigint] ,
		[UpdDT] [DATETIME2],
		DeptCode VARCHAR(20)
    );

		
	DECLARE @sDataSet_SetPreferenceTran  TABLE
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
		DeptCode VARCHAR(20),		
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
		    PreferenceName,
		    Remark,
		    RecStatus,
		    SysPage,
		    UpdBy,
		    UpdDT,
			DeptCode
		)	
		SELECT RowID,
               RefTable,
               RefRid,
               PreferenceRID,
               PreferenceType,
               IsLike,
                CASE WHEN ISNULL(IsOther,'')='' THEN 'N' ELSE IsOther END IsOther,
               PreferenceName,           
               Remark,
               RecStatus,
               SysPage,
               UpdBy,
               UpdDT,
			   ISNULL(DeptCode,'') DeptCode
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
			PreferenceName [nvarchar] (50) '$.PreferenceName',
			[Remark] [nvarchar] (200)'$.Remark',
			[RecStatus] [char] (1)  '$.RecStatus',
			[SysPage] [varchar] (50)'$.SysPage',
			[UpdBy] [bigint] '$.UpdBy',
			[UpdDT] [datetime2] '$.UpdDT',
			DeptCode Varchar(20) '$.DeptCode'
			);
				
			WITH cteResult AS (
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
				   pt.DeptCode,
				   'D'RecordState
			FROM @vDataSet_SetPreferenceTran spt
			INNER JOIN dbo.PreferenceTran pt  ON pt.RefRid=spt.RefRid AND pt.RefTable=spt.RefTable AND pt.PreferenceRID=spt.PreferenceRID  AND (pt.RecValue=spt.PreferenceName OR ISNULL(spt.IsOther,'N')='N') AND pt.RecStatus='A'
			WHERE (spt.IsLike !=pt.IsLike or 
			spt.IsOther!=pt.IsOther OR
			(spt.preferenceName!=pt.RecValue AND spt.IsOther='Y') OR
		--	spt.RecValueNum!=spt.RecValueNum OR
			spt.Remark!=pt.Remark) 

			UNION ALL
			SELECT 0,
				   pt.RefTable,
				   pt.RefRid,
				   pt.PreferenceRID,
				   pt.PreferenceType,
				   spt.IsLike,
				   CASE WHEN ISNULL(spt.IsOther,'')='' THEN 'N' ELSE spt.IsOther END IsOther,
				   CASE WHEN spt.IsOther='Y' THEN spt.preferenceName ELSE ''  END RecValue,
				   pt.RecValueNum,
				   spt.Remark,
				   pt.RecStatus,
				   pt.SysPage,
				   pt.UpdBy,
				   pt.UpdDT,
				   pt.DeptCode,
				   'I'RecordState
			FROM @vDataSet_SetPreferenceTran spt
			INNER JOIN dbo.PreferenceTran pt  ON pt.RefTable=spt.RefTable AND pt.RefRid=spt.RefRid AND pt.PreferenceRID=spt.PreferenceRID AND pt.PreferenceType=spt.PreferenceType  AND pt.RecStatus='A'
			WHERE (spt.IsLike !=pt.IsLike or 
			spt.IsOther!=pt.IsOther OR
			(spt.preferenceName!=pt.RecValue AND spt.IsOther='Y') OR
		--	spt.RecValueNum!=spt.RecValueNum OR
			spt.Remark!=pt.Remark) AND
			pt.RecStatus='A'	  AND spt.IsLike!=''	
			UNION ALL
			SELECT 0,
				   spt.RefTable,
				   spt.RefRid,
				   spt.PreferenceRID,
				   ps.PreferenceType,
				   spt.IsLike,
				   CASE WHEN ISNULL(spt.IsOther,'')='' THEN 'N' ELSE spt.IsOther END IsOther,
				   CASE WHEN spt.IsOther='Y' THEN spt.preferenceName ELSE ''  END RecValue,
				   0 AS RecValueNum,
				   spt.Remark,
				   'A' RecStatus,
				   spt.SysPage,
				   spt.UpdBy,
				   spt.UpdDT,
				   spt.DeptCode,
				   'I'RecordState
			FROM @vDataSet_SetPreferenceTran spt
			left JOIN dbo.PreferenceTran pt  ON pt.RefTable=spt.RefTable AND pt.RefRid=spt.RefRid AND pt.PreferenceRID=spt.PreferenceRID AND pt.PreferenceType=spt.PreferenceType AND pt.RecStatus='A'
			INNER JOIN dbo.PreferenceSetting ps ON ps.RowID=spt.PreferenceRID
			WHERE 	pt.RowID IS NULL  AND spt.IsLike!=''
			)
			INSERT INTO @sDataSet_SetPreferenceTran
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
				DeptCode,
			    RecordState
			)	
			SELECT cteResult.RowID,
                   cteResult.RefTable,
                   cteResult.RefRid,
                   cteResult.PreferenceRID,
                   cteResult.PreferenceType,
                   cteResult.IsLike,
                   cteResult.IsOther,
                   cteResult.RecValue,
                   cteResult.RecValueNum,
                   cteResult.Remark,
                   cteResult.RecStatus,
                   cteResult.SysPage,
                   cteResult.UpdBy,
                   cteResult.UpdDT,
				   cteResult.DeptCode,
                   cteResult.RecordState FROM cteResult


	END;



	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM @sDataSet_SetPreferenceTran p)	BEGIN
	--	SELECT MAX(RowNum) FROM #sDataSet_SetPreferenceScene

		 WHILE(@sLoopCount<= (SELECT MAX(RowNum) FROM @sDataSet_SetPreferenceTran)) BEGIN

			IF ( SELECT RecordState FROM @sDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='I' BEGIN
				PRINT 'Insert'
				
			    IF( SELECT COUNT(1) FROM   @sDataSet_SetPreferenceTran spt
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
							 @sNow as UpdDT,
							 UpdBy,
							 @sBatchGuid AS UUID,
							 DeptCode,
							 RecordState                		
							  FROM @sDataSet_SetPreferenceTran 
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
			ELSE IF ( SELECT RecordState FROM @sDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='U' BEGIN
				PRINT 'Update'     
				
		/*SET @sJson = ''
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
		 
		*/
			END   
			ELSE IF ( SELECT RecordState FROM @sDataSet_SetPreferenceTran WHERE RowNum=@sLoopCount)='D' BEGIN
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
					 '' AS UUID,
					 DeptCode,
					 RecordState                		
					  FROM @sDataSet_SetPreferenceTran 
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


END
GO
ErrMsg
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


END
GO
