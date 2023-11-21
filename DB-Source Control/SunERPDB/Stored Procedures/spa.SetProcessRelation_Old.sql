SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRelation_Old]
/*
*/
(
    @pBaseJson		    NVARCHAR(MAX),
	@pJson	            NVARCHAR(MAX),
    @pMainCompNo	    INT,
	@pIsReturnRID	    CHAR(1) = 'Y',
    @pErrCode		    INT = 0 OUTPUT,
    @pErrMsg		    NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'RelationDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sJsonRelationDtl	    NVARCHAR(MAX),
		@sJsonRelation          NVARCHAR(MAX),
	    @sRelationRid           BIGINT = 0,
		@sNow				    DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		        INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	    @sNonceToken            VARCHAR(64); 

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetRelationDtl Table(
			RowID BIGINT, 
			RelationRid BIGINT, 
			Relation VARCHAR(14),
			RefTable VARCHAR(20), 
			RefRid BIGINT,
			RecStatus CHAR(1),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			CrtBy  BIGINT,
			CrtTimestamp DATETIME2(7),
			IsMaster  CHAR(1),
			RecordState VARCHAR(1)
	)

	DECLARE @vDataSet_SetRelation Table(
			RowID BIGINT, 
			PreferenceRefTable VARCHAR(20),
			PreferenceRefRid BIGINT,
			Relation VARCHAR(14),
			RecStatus CHAR(1),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			CrtBy BIGINT,
			CrtTimestamp DATETIME2(7),
			RecordState VARCHAR(1)
	)

	CREATE TABLE #sRtnSetRelation (
		RowID BIGINT,
		Relation VARCHAR(14)
	)

    CREATE TABLE #sRtn (
		RowID BIGINT
	)

	CREATE TABLE #sMasterRelation (
		RelationRID BIGINT,
		Relation VARCHAR(14),
		RefTable VARCHAR(20), 
	    RefRid BIGINT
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

	IF @pJson <>''
	BEGIN
		INSERT INTO @vDataSet_SetRelationDtl
		(
			RowID, 
			RelationRid, 
			Relation,
			RefTable, 
			RefRid,
			RecStatus,
			UpdBy,
			UpdDT,
			CrtBy,
			CrtTimestamp,
			IsMaster,
			RecordState
		)   
		SELECT RowID, 
			   RelationRid, 
			   Relation,
			   RefTable, 
			   RefRid,
		       RecStatus,
			   UpdBy,
		       UpdDT,
			   CrtBy,
			   CrtTimestamp,
			   IsMaster,
		       RecordState
		FROM OPENJSON(@pJson) WITH
			(
			RowID			BIGINT '$.RowID',
			RelationRid     BIGINT '$.RelationRid',
			Relation        VARCHAR(14) '$.Relation',
			RefTable        VARCHAR(20) '$.RefTable',
			RefRid	        BIGINT '$.RefRid',
			RecStatus		CHAR(1) '$.RecStatus', 
			CrtTimestamp    DATETIME2(7) '$.CrtTimestamp',
			UpdDT			DATETIME2(7) '$.UpdDT',
			UpdBy			BIGINT '$.UpdBy',
			CrtBy			BIGINT '$.CrtBy',
			IsMaster        CHAR(1) '$.IsMaster',         
			RecordState		VARCHAR(1) '$.RecordState'
			);

        INSERT INTO #sMasterRelation
        SELECT 
		ISNULL(vdssrd.RelationRid,0),
		vdssrd.Relation,
		vdssrd.RefTable,
		vdssrd.RefRid
		FROM @vDataSet_SetRelationDtl AS vdssrd
		WHERE vdssrd.IsMaster = 'Y' 
		GROUP BY vdssrd.RelationRid,vdssrd.Relation,vdssrd.RefTable,vdssrd.RefRid

		--只有當Relation有，先可以拎來用(NOTSELF)
		UPDATE mr
		SET mr.RelationRID = r.RowID
		FROM #sMasterRelation AS mr
		INNER JOIN dbo.Relation AS r ON mr.RefTable = r.PreferenceRefTable AND mr.RefRid = r.PreferenceRefRid AND mr.Relation = r.Relation
		WHERE r.RecStatus = 'A' 
		AND mr.Relation = 'NOTSELF' AND r.PreferenceRefTable <>'' AND ISNULL(r.PreferenceRefRid,0)<>0


		--當RelationDtl 有SELF record,就可以拎來用(SELF)
		;WITH cteRelationDtl AS (
		SELECT 
		rd.*,
		r.Relation
		FROM dbo.RelationDtl AS rd
		INNER JOIN dbo.Relation AS r ON rd.RelationRid = r.RowID 
		WHERE rd.RecStatus = 'A' 
		)
		UPDATE mr
		SET mr.RelationRID = crd.RelationRid
		FROM #sMasterRelation AS mr
		INNER JOIN cteRelationDtl AS crd ON mr.RefTable = crd.RefTable AND mr.RefRid = crd.RefRid AND mr.Relation = crd.Relation
		WHERE mr.Relation = 'SELF'

		--RelationDtl搵唔到，搵埋Relation
		IF EXISTS (SELECT 1 FROM #sMasterRelation mr WHERE mr.Relation='SELF'AND mr.RelationRID=0)
		BEGIN
		   UPDATE mr
			SET mr.RelationRID = r.RowID
			FROM #sMasterRelation AS mr
			INNER JOIN dbo.Relation AS r ON mr.RefTable = r.PreferenceRefTable AND mr.RefRid = r.PreferenceRefRid AND mr.Relation = r.Relation
			WHERE r.RecStatus = 'A' 
			AND mr.Relation = 'SELF' AND r.PreferenceRefTable <>'' AND ISNULL(r.PreferenceRefRid,0)<>0
		END
		--filter SELF already in RelationDtl
		;WITH cteRelationDtl AS (
		SELECT 
		rd.*,
		r.Relation
		FROM dbo.RelationDtl AS rd
		INNER JOIN dbo.Relation AS r ON rd.RelationRid = r.RowID 
		WHERE rd.RecStatus = 'A' 
		)
		UPDATE vdssrd
		SET vdssrd.RelationRid = crd.RelationRid
		FROM @vDataSet_SetRelationDtl AS vdssrd 
		INNER JOIN cteRelationDtl AS crd ON vdssrd.RefRid = crd.RefRid AND vdssrd.RefTable = crd.RefTable AND vdssrd.Relation = crd.Relation
		WHERE vdssrd.Relation = 'SELF' AND vdssrd.RecordState = 'I' 

		--filter NOTSELF in RelationDtl 
		;WITH cteRelationDtl AS (
		SELECT r.RowID
		FROM dbo.Relation AS r
		INNER JOIN #sMasterRelation AS smr ON r.PreferenceRefRid = smr.RefRid AND r.PreferenceRefTable = smr.RefTable AND r.Relation = smr.Relation
		WHERE r.RecStatus = 'A' AND smr.Relation = 'NOTSELF' 
		)
		UPDATE dssrd
		SET
        dssrd.RelationRid = crd.RowID
		FROM @vDataSet_SetRelationDtl AS dssrd
		INNER JOIN dbo.RelationDtl AS rd ON dssrd.RefRid = rd.RefRid AND dssrd.RefTable = rd.RefTable
		INNER JOIN cteRelationDtl AS crd ON crd.RowID = rd.RelationRid
		WHERE dssrd.RecordState = 'I'AND rd.RecStatus = 'A' AND dssrd.Relation = 'NOTSELF'

		IF EXISTS(SELECT 1 FROM #sMasterRelation mr WHERE mr.RelationRID <> 0)
		BEGIN
		DELETE FROM @vDataSet_SetRelationDtl WHERE RecordState = 'I' AND ISNULL(RelationRid,0)<>0
		End
	END;

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		IF EXISTS(SELECT 1 FROM #sMasterRelation AS smr  WHERE smr.RelationRID = 0)
		BEGIN

		DECLARE @sUpdBy AS BIGINT = (SELECT TOP(1)UpdBy FROM  @vDataSet_SetRelationDtl);
		    INSERT INTO @vDataSet_SetRelation
		(
			RowID, 
			PreferenceRefTable,
			PreferenceRefRid,
			Relation,
			RecStatus,
			UpdBy,
			UpdDT,
			CrtBy,
			CrtTimestamp,
			RecordState
		)   
		SELECT 0 AS RowID, 
			   mr.RefTable AS PreferenceRefTable,
			   mr.RefRid AS PreferenceRefRid,
			   mr.Relation AS Relation,
			   'A' AS RecStatus,
			   @sUpdBy AS UpdBy,
			   dbo.fnUTC8Now() AS UpdDT,
			   @sUpdBy AS CrtBy,
			   dbo.fnUTC8Now() AS CrtTimestamp,
			   'I' AS RecordState
		FROM #sMasterRelation AS mr
		WHERE mr.RelationRID = 0

			SET @sJsonRelation = ''
		 SELECT @sJsonRelation =
		( SELECT  RowID, 
			      PreferenceRefTable,
			      PreferenceRefRid,
			      Relation,
			      RecStatus,
			      UpdBy,
			      UpdDT,
			      CrtBy,
			      CrtTimestamp,
			      RecordState
				  FROM @vDataSet_SetRelation
				  FOR JSON PATH, INCLUDE_NULL_VALUES)

                INSERT INTO #sRtnSetRelation
				EXEC spa.SetRelation     @pBaseJson = @pBaseJson,         -- nvarchar(max)
				                         @pJSON = @sJsonRelation,                 -- nvarchar(max)
									     @pMainCompNo = @pMainCompNo,             -- int
									     @pIsReturnRID = 'Y',           -- char(1)
									     @pErrCode = @pErrCode OUTPUT, -- int
									     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
		END


		IF EXISTS(SELECT 1 FROM @vDataSet_SetRelationDtl dssrd)
		BEGIN
			SET @sJsonRelationDtl = ''
		 SELECT @sJsonRelationDtl =
		( SELECT  dssrd.RowID, 
				  CASE WHEN ISNULL(smr.RelationRID,0)<>0 THEN smr.RelationRID ELSE ISNULL(srsr.RowID,0) END AS RelationRid, 
				  dssrd.RefTable, 
				  dssrd.RefRid,
			      dssrd.RecStatus,
				  dssrd.UpdBy,
				  dssrd.UpdDT,
				  dssrd.CrtBy,
				  dssrd.CrtTimestamp,
				  dssrd.RecordState
				  FROM @vDataSet_SetRelationDtl dssrd
				  LEFT JOIN #sMasterRelation AS smr ON dssrd.Relation = smr.Relation AND ISNULL(smr.RelationRID,0)<>0
				  LEFT JOIN #sRtnSetRelation AS srsr ON dssrd.Relation = srsr.Relation
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
                INSERT INTO #sRtn ( RowID )
				EXEC spa.SetRelationDtl       @pBaseJson = @pBaseJson,         -- nvarchar(max)
				                              @pJSON = @sJsonRelationDtl,                 -- nvarchar(max)
									          @pMainCompNo = @pMainCompNo,             -- int
									          @pIsReturnRID = 'Y',           -- char(1)
									          @pErrCode = @pErrCode OUTPUT, -- int
									          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
		END

		
    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
		   
			SELECT TOP 1 (RowID) AS RowID  FROM #sRtn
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


	IF OBJECT_ID('tempdb..#sRelationRID') IS NOT NULL
        DROP TABLE #sRelationRID;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

	IF OBJECT_ID('tempdb..#sMasterRelation') IS NOT NULL
        DROP TABLE #sMasterRelation;



END
GO
