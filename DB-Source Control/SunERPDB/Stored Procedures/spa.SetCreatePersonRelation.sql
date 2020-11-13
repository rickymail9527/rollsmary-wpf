SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreatePersonRelation]
	/*
		Remark: OP#17630 ??dataset:dating_dataset 20180330 branch: UAT_MDV2
		EXEC [apiGet].[SUNCRM_GetAgentActivityList] '1000010317',NULL, NULL, 7, 3
	*/
	@pRefTable VARCHAR(20),
	@pRefRid BIGINT,
	@pMainCompNo INT,
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount		INT = 0
	DECLARE @sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()
	DECLARE @sRelationJson NVARCHAR(max), 
			@sRelationDtlJson NVARCHAR(max),
			@sPersonProfileJson NVARCHAR(max),
			@sBaseJson NVARCHAR(max)
	
	SET @sBaseJson = (SELECT '0' AS TestMode, 
							 '' AS NonceToken
					FOR JSON PATH)

	CREATE TABLE #sDataSet_PersonProfile
	(
	    RowID BIGINT,
	    CName NVARCHAR(50),
	    NickName NVARCHAR(50),
	    Sex CHAR(1),
	    BloodType VARCHAR(50),
	    Marriage NVARCHAR(100),
	    Mainhand VARCHAR(5),
	    PreferenceContact NVARCHAR(200),
	    Height INT,
	    Weight INT,
	    ShoeSize INT,
	    ClotherSize VARCHAR(30),
	    Measurements NVARCHAR(200),
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7),
	    CrtBy BIGINT,
	    CrtTimestamp DATETIME2(7),
	    BirthDate DATE,
	    Nationality VARCHAR(3),
	    Education NVARCHAR(50),
		RelationRID BIGINT,
		RecordState VARCHAR(1)
	);
	
	CREATE TABLE #sDataSet_Relation
	(
	    RowID BIGINT,
	    PreferenceRefTable VARCHAR(20),
	    PreferenceRefRid BIGINT,
	    Relation VARCHAR(14),
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7),
	    CrtBy BIGINT,
	    CrtTimestamp DATETIME2(7),
	    RecordState VARCHAR(1),
	    PersonProfileRID BIGINT
	);

	CREATE TABLE #sDataSet_RelationDtl
        (
            RowID BIGINT,
            RelationRid BIGINT,
            RefTable VARCHAR(20),
            RefRid BIGINT,
            RecStatus CHAR(1),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
            CrtBy BIGINT,
            CrtTimestamp DATETIME2(7),
			RecordState VARCHAR(1)
	);

	;WITH cteAllAgentCust
	AS (SELECT 'mAgent' AS RefTable,
           agent.RowID AS RefRid,
		   agent.wUpdBy AS UpdBy
    FROM RollsMary.dbo.mAgent agent
    WHERE agent.wType = 'AUTH'
          AND agent.wStatus <> 'T'
		  AND @pRefTable = 'mAgent' AND agent.RowID = @pRefRid 
          --AND agent.wAuthIdentity IN ( 'OWNER', 'BOSS', 'AUTH' )
    UNION
    SELECT 'Customer' AS RefTable,
           cust.RowID AS RefRid,
		   cust.UpdBy
    FROM dbo.Customer cust
    WHERE cust.RecStatus <> 'T'
		AND @pRefTable = 'Customer' AND cust.RowID = @pRefRid 
	), cteInsertedAgentCust
	AS (SELECT rd.RefTable,
	           rd.RefRid
	    FROM dbo.RelationDtl rd
	        INNER JOIN dbo.Relation r
	            ON r.RowID = rd.RelationRid AND r.RecStatus <> 'T' AND r.Relation = 'SELF'
	    WHERE rd.RecStatus <> 'T' AND rd.RefTable = @pRefTable AND rd.RefRid = @pRefRid)
	INSERT INTO #sDataSet_Relation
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
	    RecordState,
	    PersonProfileRID
	)
	SELECT
	       0,
	       allAgent.RefTable,
	       allAgent.RefRid,
	       'SELF',
	       'A',
	       allAgent.UpdBy,
	       @sUpdDt,
	       allAgent.UpdBy,
	       @sUpdDt,
	       'I',
	       0
	FROM cteAllAgentCust AS allAgent
	    LEFT JOIN cteInsertedAgentCust AS related
	        ON related.RefRid = allAgent.RefRid
	           AND related.RefTable = allAgent.RefTable
	WHERE related.RefTable IS NULL
	      OR related.RefRid IS NULL;

	INSERT INTO #sDataSet_PersonProfile
	(
	    RowID,
	    CName,
	    NickName,
	    Sex,
	    BloodType,
	    Marriage,
	    Mainhand,
	    PreferenceContact,
	    Height,
	    Weight,
	    ShoeSize,
	    ClotherSize,
	    Measurements,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    CrtBy,
	    CrtTimestamp,
	    BirthDate,
	    Nationality,
	    Education,
	    RelationRID,
		RecordState
	)
	SELECT 0,
		 CASE
		    WHEN sdsr.PreferenceRefTable = 'mAgent' THEN
		        ISNULL(agent.wCName, N'')
		    ELSE
		        cust.CustName
		END,
		CASE
		    WHEN sdsr.PreferenceRefTable = 'mAgent' THEN
		        ISNULL(agent.wNickName, N'')
		    ELSE
		        cust.NickName
		END,
		CASE
		    WHEN sdsr.PreferenceRefTable = 'mAgent' THEN
		        agent.wSex
		    ELSE
		        cust.Sex
		END,
		'',
		N'',
		'',
		N'',
		0,
		0,
		0,
		'',
		N'',
		'A',
		sdsr.UpdBy,
		@sUpdDt,
		sdsr.CrtBy,
		@sUpdDt,
		CASE
		    WHEN sdsr.PreferenceRefTable = 'mAgent' THEN
		        ISNULL(agent.wBirthDate, '')
		    ELSE
		        ISNULL(cust.BirthDate, '')
		END,
		CASE
		    WHEN sdsr.PreferenceRefTable = 'mAgent' THEN
		        ISNULL(agent.wNationality, '')
		    ELSE
		        ISNULL(cust.Nationality, '')
		END,
		N'',
		0,
		'I'
	FROM #sDataSet_Relation AS sdsr
	LEFT JOIN RollsMary.dbo.mAgent agent
        ON sdsr.PreferenceRefTable = 'mAgent'
           AND sdsr.PreferenceRefRid = agent.RowID
    LEFT JOIN dbo.Customer cust
        ON sdsr.PreferenceRefTable = 'Customer'
           AND sdsr.PreferenceRefRid = cust.RowID;

	INSERT INTO #sDataSet_RelationDtl
	(
	    RowID,
	    RelationRid,
	    RefTable,
	    RefRid,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    CrtBy,
	    CrtTimestamp,
		RecordState
	)
	SELECT 0 AS RowID,
	       RelationRid = dsr.RowID,
	       RefTable = dsr.PreferenceRefTable,
	       RefRid = dsr.PreferenceRefRid,
	       RecStatus = 'A',
	       dsr.UpdBy,
	       @sUpdDt,
	       dsr.CrtBy,
	       @sUpdDt,
		   'I'
	FROM #sDataSet_Relation dsr

	DECLARE @sPersonProfileRID BIGINT, @sRelationRID BIGINT


	SET @sBeginTranCount = @@trancount;
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
    
		EXEC spa.GetRowID @pMainCompNo, 'PersonProfile', @sPersonProfileRID OUTPUT;
		EXEC spa.GetRowID @pMainCompNo, 'Relation', @sRelationRID OUTPUT;

		UPDATE #sDataSet_Relation SET RowID = @sRelationRID, PersonProfileRID = @sPersonProfileRID

		UPDATE #sDataSet_PersonProfile SET RowID = @sPersonProfileRID, RelationRID = @sRelationRID

		UPDATE #sDataSet_RelationDtl SET RelationRid = @sRelationRID

		SET @sPersonProfileJson = (
			SELECT sdspp.RowID AS RowID,
				sdspp.CName AS CName,
				sdspp.NickName AS NickName,
				sdspp.Sex AS Sex,
				sdspp.BloodType AS BloodType,
				sdspp.Marriage AS Marriage,
				sdspp.Mainhand AS Mainhand,
				sdspp.PreferenceContact AS PreferenceContact,
				sdspp.Height AS Height,
				sdspp.Weight AS Weight,
				sdspp.ShoeSize AS ShoeSize,
				sdspp.ClotherSize AS ClotherSize,
				sdspp.Measurements AS Measurements,
				sdspp.RecStatus AS RecStatus,
				sdspp.UpdBy AS UpdBy,
				sdspp.UpdDT AS UpdDT,
				sdspp.CrtBy AS CrtBy,
				sdspp.CrtTimestamp AS CrtTimestamp,
				sdspp.BirthDate AS BirthDate,
				sdspp.Nationality as Nationality,
				sdspp.Education AS Education,
				sdspp.RecordState AS RecordState
			FROM #sDataSet_PersonProfile AS sdspp
			FOR JSON PATH
		)

		EXEC sunerp.spa.SetPersonProfile @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                                 @pJson = @sPersonProfileJson,                 -- nvarchar(max)
		                                 @pMainCompNo = @pMainCompNo,             -- int
		                                 @pIsReturnRID = 'N',           -- char(1)
		                                 @pErrCode = @pErrCode OUTPUT, -- int
		                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SET @sRelationJson = (
			SELECT 
				sdsr.RowID AS RowID,
				sdsr.PreferenceRefTable AS PreferenceRefTable,
				sdsr.PreferenceRefRid AS PreferenceRefRid,
				sdsr.Relation AS Relation,
				sdsr.RecStatus AS RecStatus,
				sdsr.UpdBy AS UpdBy,
				sdsr.UpdDT AS UpdDT,
				sdsr.CrtBy AS CrtBy,
				sdsr.CrtTimestamp AS CrtTimestamp,
				sdsr.PersonProfileRID AS PersonProfileRID,
				sdsr.RecordState AS RecordState
			FROM #sDataSet_Relation AS sdsr
			FOR JSON PATH
		)

		EXEC sunerp.spa.SetRelation @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                            @pJson = @sRelationJson,                 -- nvarchar(max)
		                            @pMainCompNo = @pMainCompNo,             -- int
		                            @pIsReturnRID = 'N',           -- char(1)
		                            @pErrCode = @pErrCode OUTPUT, -- int
		                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		SET @sRelationDtlJson = (
			SELECT 
				0 AS RowID,
				sdsrd.RelationRid AS RelationRid,
				sdsrd.RefTable AS RefTable,
				sdsrd.RefRid AS RefRid,
				sdsrd.RecStatus AS RecStatus,
				sdsrd.UpdBy AS UpdBy,
				sdsrd.UpdDT AS UpdDT,
				sdsrd.CrtBy AS CrtBy,
				sdsrd.CrtTimestamp AS CrtTimestamp,
				sdsrd.RecordState AS RecordState
			FROM #sDataSet_RelationDtl AS sdsrd
			FOR JSON PATH
		)

		--		SELECT * FROM #sDataSet_PersonProfile AS sdspp
		--SELECT * FROM #sDataSet_Relation AS sdsr
		--SELECT * FROM #sDataSet_RelationDtl AS sdsrd

		EXEC sunerp.spa.SetRelationDtl @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                               @pJson = @sRelationDtlJson,                 -- nvarchar(max)
		                               @pMainCompNo = @pMainCompNo,             -- int
		                               @pIsReturnRID = 'N',           -- char(1)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC SUNERP.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF object_id('tempdb..#sDataSet_Relation') IS NOT NULL
		DROP TABLE #sDataSet_Relation;
	IF object_id('tempdb..#sDataSet_RelationDtl') IS NOT NULL
		DROP TABLE #sDataSet_RelationDtl;
	IF object_id('tempdb..#sDataSet_PersonProfile') IS NOT NULL
		DROP TABLE #sDataSet_PersonProfile;
END
GO
