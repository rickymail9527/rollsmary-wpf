SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentFollowMovement]
    @pXMLAgentFollowMovementDtl  XML,
    @pUpdBy                     BIGINT, -- 經手人
    @pMainCompNo                INT,
    @pErrCode                   INT OUTPUT,
    @pErrMsg                    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        -------------------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(AgentFollowRid BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = NULL;

        DECLARE @sBeginTranCount INT = 0,
                @sXML            XML,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();
        
        DECLARE @sAgentFollowMovementRid BIGINT;

        -- XML傳入Record
        DECLARE @vAgentFollowMovement_DataSet TABLE(
            RowNum                  INT,
            AgentFollowMovementRid  BIGINT,
            AgentFollowDtlRid       BIGINT,
            AgentCodeIn             VARCHAR(14),
            DeptCode                VARCHAR(50),
            TeamRID_Old             BIGINT,
            TeamRID_New             BIGINT,
            UsrRID_Old              BIGINT,
            UsrRID_New              BIGINT,
            IsComm_Old              CHAR(1),
            IsComm_New              CHAR(1),
            IsMainInCharge_Old      CHAR(1),    -- 主/副跟進(現)
            IsMainInCharge_New      CHAR(1),    -- 主/副跟進(新)
            RecAction               CHAR(1),    -- I/U/D =改/新/刪
            ActionRemark            NVARCHAR(4000),
            CrtBy                   BIGINT,
            CrtDt                   DATETIME2(7),
            UpdBy                   BIGINT,
            UpdDt                   DATETIME2(7)    
        );

        -- Insert AgentFollowMovement
        DECLARE @vAgentFollowMovement TABLE(
            RowID               BIGINT,
            DeptRID             BIGINT,
            ExportPDFVersion    VARCHAR(20),
            ExportPDFDate       DATETIME2(7),
            ExportPDFBy         BIGINT,
            RecStatus           CHAR(1),
            ApproveStatus       CHAR(1),
            CrtBy               BIGINT,
            CrtDt               DATETIME2(7),
            UpdBy               BIGINT,
            UpdDt               DATETIME2(7),
            RecordState         CHAR(1)
        );

        -- SetAgentFollowMovement Result
        DECLARE @vSetAgentFollowMovement TABLE(
            RowID               BIGINT
        );

        -- Insert AgentFollowMovementDtl
        DECLARE @vAgentFollowMovementDtl TABLE (
            RowID                   BIGINT,
            AgentFollowMovementRid  BIGINT,
            RefOrgRID               BIGINT,
            RefRID                  BIGINT,
            AgentCodeIn             VARCHAR(14),
            TeamRID                 BIGINT,
            UsrRID                  BIGINT,
            IsMainInCharge          CHAR(1),
            IsComm                  CHAR(1),
            RecAction               CHAR(1),
            ActionRemark            NVARCHAR(4000),
            CrtBy                   BIGINT,
            CrtDt                   DATETIME2(7),
            UpdBy                   BIGINT,
            UpdDt                   DATETIME2(7),
            RecordState             CHAR(1)
        )

        -- spa.SetProcessAgentFollow Result
        DECLARE @vSetProcessAgentFollowResult TABLE(
            AgentFollowRid      BIGINT,
            AgentFollowDtlRid   BIGINT,
            RecAction           CHAR(1) -- I/U/D
        );

        -- Department in RollsMary
        -------------------------------------------------------------------------------------------------------------------
        DECLARE @vDept TABLE(
            RowID   BIGINT,
            Code    VARCHAR(30),
            PRIMARY KEY(RowID, Code)
        );
        INSERT INTO @vDept(RowID, Code)
        SELECT RowID, wCode FROM RollsMary.dbo.mDepartment WHERE NULLIF(wUserLineGrp, '') IS NULL AND wIsRealDept = 'Y';
        -------------------------------------------------------------------------------------------------------------------

        IF @pXMLAgentFollowMovementDtl IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollowMovement_DataSet(
                RowNum,
               --AgentFollowMovementRid,
                AgentFollowDtlRid,
                AgentCodeIn,
                DeptCode,
                TeamRID_Old,
                TeamRID_New,
                UsrRID_Old,
                UsrRID_New,
                IsComm_Old,
                IsComm_New,
                IsMainInCharge_Old,
                IsMainInCharge_New,
                RecAction,
                ActionRemark,
                CrtBy,
                CrtDt,
                UpdBy,
                UpdDt
            )
            SELECT RowNum                   = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@AgentFollowMovementRid', 'BIGINT')),
                   --AgentFollowMovementRid   = ISNULL(T.tmp.value('@AgentFollowMovementRid',    'BIGINT'), 0),
                   AgentFollowDtlRid        = ISNULL(T.tmp.value('@AgentFollowDtlRid',         'BIGINT'), 0),
                   AgentCodeIn              = T.tmp.value('@AgentCodeIn',           'VARCHAR(14)'),
                   DeptCode                 = T.tmp.value('@DeptCode',              'VARCHAR(50)'),
                   TeamRID_Old              = T.tmp.value('@TeamRID_Old',           'BIGINT'),
                   TeamRID_New              = T.tmp.value('@TeamRID_New',           'BIGINT'),
                   UsrRID_Old               = T.tmp.value('@UsrRID_Old',            'BIGINT'),
                   UsrRID_New               = T.tmp.value('@UsrRID_New',            'BIGINT'),
                   IsComm_Old               = T.tmp.value('@IsComm_Old',            'CHAR(1)'),
                   IsComm_New               = T.tmp.value('@IsComm_New',            'CHAR(1)'),
                   IsMainInCharge_Old       = T.tmp.value('@IsMainInCharge_Old',    'CHAR(1)'),
                   IsMainInCharge_New       = T.tmp.value('@IsMainInCharge_New',    'CHAR(1)'),
                   RecAction                = T.tmp.value('@RecAction',             'CHAR(1)'),
                   ActionRemark             = T.tmp.value('@ActionRemark',          'NVARCHAR(4000)'),
                   CrtBy                    = @pUpdBy,
                   CrtDt                    = @sNow,
                   UpdBy                    = @pUpdBy,
                   UpdDt                    = @sNow 
            FROM @pXMLAgentFollowMovementDtl.nodes('/DataSet/Record') T(tmp);
        END;

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE RecAction NOT IN ('I', 'U', 'D'))
            SET @pErrMsg = N'RecAction is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND (SELECT COUNT(DISTINCT DeptCode) FROM @vAgentFollowMovement_DataSet GROUP BY DeptCode) > 1
            SET @pErrMsg = N'每次只能設定一個部門的跟進人.';

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet)
        BEGIN
            SET @sBeginTranCount = @@trancount;

            BEGIN TRY
                IF @sBeginTranCount = 0 
                BEGIN
        	        BEGIN TRAN
                END

                -- 跟進人更新到AgentFollow、AgentFollowDtl
                ------------------------------------------------------------------------------------------------------------------------
                SET @sXML = (
                    SELECT AgentCodeIn, 
                           DeptCode, 
                           TeamRID = TeamRID_New, 
                           UsrRID = UsrRID_New, 
                           IsMainInCharge = IsMainInCharge_New,
                           IsComm = IsComm_New
                    FROM @vAgentFollowMovement_DataSet
                    FOR XML RAW('Record'), ROOT('DataSet'));
                    
                INSERT INTO @vSetProcessAgentFollowResult EXEC spa.SetProcessAgentFollow @sXML, @pUpdBy, @pMainCompNo, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                IF NULLIF(@pErrMsg, '') IS NOT NULL
                    THROW @pErrCode, @pErrMsg, 1;
                ------------------------------------------------------------------------------------------------------------------------
                
                -- 把AgentFollowMovementRid <= 0的記錄在AgentFollowMovement新起一條記錄
                -- 每個部門生成一條記錄（同部門全部Group埋一齊）
                IF EXISTS (SELECT 1 FROM @vAgentFollowMovement_DataSet WHERE ISNULL(AgentFollowMovementRid, 0) <= 0)
                BEGIN
                    INSERT INTO @vAgentFollowMovement(
                        RowID,
                        DeptRID,
                        ExportPDFVersion,
                        ExportPDFDate,
                        ExportPDFBy,
                        RecStatus,
                        ApproveStatus,
                        CrtBy,
                        CrtDt,
                        UpdBy,
                        UpdDt,
                        RecordState
                    )
                    SELECT RowID            = 0,
                           DeptRID          = md.RowID,
                           ExportPDFVersion = NULL,
                           ExportPDFDate    = NULL,
                           ExportPDFBy      = NULL,
                           RecStatus        = 'C', -- P --> 等待確認、C --> 完成
                           ApproveStatus    = 'S', -- S --> 批准、R --> 拒絕
                           CrtBy            = @pUpdBy,
                           CrtDt            = @sNow,
                           UpdBy            = @pUpdBy,
                           UpdDt            = @sNow,
                           RecordState      = 'I'
                    FROM @vAgentFollowMovement_DataSet vafm
                    INNER JOIN @vDept md ON md.Code = vafm.DeptCode
                    WHERE ISNULL(AgentFollowMovementRid, 0) <= 0
                    GROUP BY md.RowID;
                    
                    SET @sXML = (SELECT * FROM @vAgentFollowMovement FOR XML RAW('Record'), ROOT('DataSet'));
                    
                    INSERT INTO @vSetAgentFollowMovement EXEC spa.SetAgentFollowMovement @sXML, @pMainCompNo, 0, 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT;
                    
                    -- Get 新增AgentFollowMovement.RowID
                    UPDATE vafm
                    SET AgentFollowMovementRid = vafmr.RowID
                    FROM @vAgentFollowMovement_DataSet vafm
                    INNER JOIN @vDept md ON md.Code = vafm.DeptCode
                    INNER JOIN dbo.AgentFollowMovement afm ON afm.DeptRID = md.RowID
                    INNER JOIN @vSetAgentFollowMovement vafmr ON vafmr.RowID = afm.RowID
                    WHERE ISNULL(vafm.AgentFollowMovementRid, 0) <= 0;

                    SET @sAgentFollowMovementRid = (SELECT TOP(1) AgentFollowMovementRid FROM @vAgentFollowMovement_DataSet);

                    IF NULLIF(@pErrMsg, '') IS NOT NULL
                        THROW @pErrCode, @pErrMsg, 1;
                END;
                ------------------------------------------------------------------------------------------------------------------------
                
                INSERT INTO @vAgentFollowMovementDtl (
                    RowID,
                    AgentFollowMovementRid,
                    RefOrgRID,
                    RefRID,
                    AgentCodeIn,
                    TeamRID,
                    UsrRID,
                    IsMainInCharge,
                    IsComm,
                    RecAction,
                    ActionRemark,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    RecordState
                )
                SELECT RowID = 0,
                       AgentFollowMovementRid = ISNULL(vafm.AgentFollowMovementRid, @sAgentFollowMovementRid),
                       RefOrgRID = ISNULL(IIF(vafd.RecAction = 'D', afd.RowID, vafm.AgentFollowDtlRid), 0),
                       RefRID = afd.RowID,
                       AgentCodeIn = af.AgentCodeIn,
                       TeamRID  = af.TeamRid,
                       UsrRID = afd.UsrRid,
                       IsMainInCharge = afd.IsMainInCharge,
                       IsComm = afd.IsComm,
                       RecAction = vafd.RecAction,
                       ActionRemark = ISNULL(vafm.ActionRemark, ''),
                       CrtBy = @pUpdBy,
                       CrtDt = @sNow,
                       UpdBy = @pUpdBy,
                       UpdDt = @sNow,
                       RecordState = 'I'
                FROM @vSetProcessAgentFollowResult vafd
                INNER JOIN dbo.AgentFollow af ON af.RowID = vafd.AgentFollowRid
                INNER JOIN dbo.AgentFollowDtl afd ON afd.RowID = vafd.AgentFollowDtlRid
                INNER JOIN @vDept md ON md.RowID = af.DeptRid
                LEFT JOIN @vAgentFollowMovement_DataSet vafm ON vafm.AgentCodeIn = af.AgentCodeIn AND vafm.DeptCode = md.Code AND vafm.TeamRID_New = af.TeamRid AND vafm.UsrRID_New = afd.UsrRid
                
                SET @sXML = (SELECT * FROM @vAgentFollowMovementDtl FOR XML RAW('Record'), ROOT('DataSet'));
                
                EXEC spa.SetAgentFollowMovementDtl @sXML, @pMainCompNo, 0, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

                IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
            END TRY
            BEGIN CATCH
                DECLARE @sErrorNum          INT ,
                        @sCatchErrorMessage NVARCHAR(4000) ,
                        @xstate             INT ,
                        @sProcedureName     VARCHAR(100) ,
                        @sRtnCodeLog        INT ,
                        @sErrMessageLog     NVARCHAR(4000);
	        
                SELECT  @sErrorNum          = ERROR_NUMBER() ,
                        @sCatchErrorMessage = ERROR_MESSAGE() ,
                        @xstate             = XACT_STATE() ,
                        @sProcedureName     = OBJECT_NAME(@@PROCID);
			
                IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;
                
                IF NULLIF(@pErrMsg, '') IS NULL
                BEGIN
                    IF @sBeginTranCount = 0
                        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
                    ELSE
                        SET @pErrMsg = @sCatchErrorMessage;
			    END;
                
                IF @sBeginTranCount = 0 AND @xstate <> 0
                BEGIN
                    ROLLBACK;
                END;
	        
                EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END CATCH;
        END;
    END;
GO
