SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentFollow]
    @pXML           XML,
    @pUpdBy         BIGINT, -- 經手人
    @pMainCompNo    INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        -------------------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(AgentFollowRid BIGINT NOT NULL, AgentFollowDtlRid BIGINT NOT NULL, RecAction CHAR(1) NOT NULL);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = NULL;

        DECLARE @sBeginTranCount INT = 0,
                @sXML            XML,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now();

        -- XML傳入Record
        DECLARE @vAgentFollow_DataSet TABLE(
            AgentCodeIn     VARCHAR(14),
            DeptCode        VARCHAR(50),
            TeamRID         BIGINT,
            UsrRID          BIGINT,
            IsMainInCharge  CHAR(1),
            IsComm          CHAr(1)
        );

        -- Insert/Update AgentFollow
        DECLARE @vAgentFollow TABLE(
            RowID           BIGINT,
            CurDateTime     DATETIME2(7),
            AgentCodeIn     VARCHAR(14),
            DeptRid         BIGINT,
            TeamRid         BIGINT,
            OrgRID          BIGINT,
            YearMth         VARCHAR(6),
            CrtBy           BIGINT,
            CrtDt           DATETIME2(7),
            UpdBy           BIGINT,
            UpdDt           DATETIME2(7),
            RecordState     CHAR(1)
        );

        -- Insert/Delete AgentFollowDtl
        DECLARE @vAgentFollowDtl TABLE(
            RowID           BIGINT,
            AgentFollowRid  BIGINT,
            UsrRid          BIGINT,
            OrgRID          BIGINT,
            IsComm          CHAR(1),
            IsMainInCharge  CHAR(1),
            YearMth         VARCHAR(6),
            CurDateTime     DATETIME2(7),
            CrtBy           BIGINT,
            CrtDt           DATETIME2(7),
            UpdBy           BIGINT,
            UpdDt           DATETIME2(7),
            RecordState     CHAR(1)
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

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentFollow_DataSet(
                AgentCodeIn,
                DeptCode,
                TeamRID,
                UsrRID,
                IsMainInCharge,
                IsComm
            )
            SELECT AgentCodeIn      = NULLIF(T.tmp.value('@AgentCodeIn',    'VARCHAR(14)'), ''),
                   DeptCode         = NULLIF(T.tmp.value('@DeptCode',       'VARCHAR(50)'), ''),
                   TeamRID          = ISNULL(T.tmp.value('@TeamRID',        'BIGINT'),       0),
                   UsrRID           = ISNULL(T.tmp.value('@UsrRID',         'BIGINT'),       -1),
                   IsMainInCharge   = ISNULL(T.tmp.value('@IsMainInCharge', 'CHAR(1)'),    'N'),
                   IsComm           = ISNULL(T.tmp.value('@IsComm',         'CHAR(1)'),    'N')
            FROM @pXML.nodes('/DataSet/Record') T(tmp);
        END;
        
        -- Checking
        -------------------------------------------------------------------------------------------------------------------
        IF NULLIF(@pErrMsg, '') IS NULL AND ISNULL(@pUpdBy, 0) <= 0
            SET @pErrMsg = N'UpdBy is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE AgentCodeIn IS NULL)
            SET @pErrMsg = N'AgentCodeIn is invalid.';

        -- 跟進部門不允許為空，即使UsrRID = 0（刪除原來的部門跟進人）也一樣，要知道刪除的是哪個部門的跟進人
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE DeptCode IS NULL)
            SET @pErrMsg = N'DeptCode is invalid.';

        -- UsrRID不能為空或者小於0
        -- UsrRID = 0, 刪除原來的部門跟進人
        -- UsrRID > 0，刪除原來的部門跟進人，再添加新的部門跟進人
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet WHERE UsrRID < 0)
            SET @pErrMsg = N'UsrRID is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet vaf LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = vaf.AgentCodeIn WHERE ma.RowID IS NULL)
            SET @pErrMsg = N'AgentCodeIn is not exists.';

        -- 跟進部門不允許為空，即使UsrRID = 0（刪除原來的部門跟進人）也一樣，要知道刪除的是哪個部門的跟進人
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet vaf LEFT JOIN @vDept md ON md.Code = vaf.DeptCode WHERE md.RowID IS NULL)
            SET @pErrMsg = N'Department is not exists.';

        -- UsrID > 0，要判斷Usr是否存在
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentFollow_DataSet vaf LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = vaf.UsrRID WHERE vaf.UsrRID > 0 AND mu.RowID IS NULL)
            SET @pErrMsg = N'UsrID is not exists.';

        -- 同一個戶口，同一跟進人只可以設置一個
        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS(SELECT 1 FROM @vAgentFollow_DataSet WHERE UsrRID > 0 GROUP BY AgentCodeIn, UsrRID HAVING COUNT(1) > 1)
            SET @pErrMsg = N'Duplicate UsrID.';
        -------------------------------------------------------------------------------------------------------------------
       
        IF NULLIF(@pErrMsg, '') IS NOT NULL
        BEGIN
            SET @pErrCode = 50001;
        END
        ELSE IF EXISTS(SELECT 1 FROM @vAgentFollow_DataSet)
        BEGIN
            SET @sBeginTranCount = @@trancount;

            BEGIN TRY
                IF @sBeginTranCount = 0 
                BEGIN
        	        BEGIN TRAN
                END

                -- 刪除戶口舊跟進人，再Insert新跟進人
                -------------------------------------------------------------------------------------------------------------------
                -- AgentFollow
                INSERT INTO @vAgentFollow(
                    RowID,
                    CurDateTime,
                    AgentCodeIn,
                    DeptRid,
                    TeamRid,
                    OrgRID,
                    YearMth,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    RecordState
                )
                SELECT ISNULL(af.RowID, 0),
                       ISNULL(af.CurDateTime, @sNow),
                       ISNULL(af.AgentCodeIn, vaf.AgentCodeIn),
                       ISNULL(af.DeptRid, md.RowID),
                       ISNULL(af.TeamRid, vaf.TeamRID),
                       ISNULL(af.OrgRID, 0),
                       ISNULL(af.YearMth, ''),
                       ISNULL(af.CrtBy, @pUpdBy),
                       ISNULL(af.CrtDt, @sNow),
                       @pUpdBy,
                       @sNow,
                       RecordState = IIF(af.RowID IS NULL, 'I', 'U')
                FROM ( SELECT DISTINCT AgentCodeIn, DeptCode, TeamRID FROM @vAgentFollow_DataSet WHERE UsrRID > 0 ) vaf -- 同戶口、部門、組別，只生成一條AgentFollow記錄
                INNER JOIN @vDept md ON md.Code = vaf.DeptCode 
                LEFT JOIN dbo.AgentFollow af ON af.AgentCodeIn = vaf.AgentCodeIn AND af.DeptRid = md.RowID AND af.TeamRid = vaf.TeamRID AND af.[Status] = 'A' AND af.YearMth = '';

                -- 把舊跟進不符合跟進部門、組別的記錄刪掉
                INSERT INTO @vAgentFollow(
                    RowID,
                    CurDateTime,
                    AgentCodeIn,
                    DeptRid,
                    TeamRid,
                    OrgRID,
                    YearMth,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    RecordState
                )
                SELECT af.RowID,
                       af.CurDateTime,
                       af.AgentCodeIn,
                       af.DeptRid,
                       af.TeamRid,
                       af.OrgRID,
                       af.YearMth,
                       af.CrtBy,
                       af.CrtDt,
                       @pUpdBy,
                       @sNow,
                       RecordState = 'D'
                FROM dbo.AgentFollow af
                INNER JOIN ( SELECT DISTINCT AgentCodeIn FROM @vAgentFollow_DataSet ) taf ON taf.AgentCodeIn = af.AgentCodeIn
                LEFT JOIN @vAgentFollow vaf ON vaf.RowID = af.RowID
                WHERE af.[Status] = 'A' AND af.YearMth = '' AND vaf.RowID IS NULL;
                
                SET @sXML = (SELECT * FROM @vAgentFollow FOR XML RAW('Record'), ROOT('DataSet'));

                EXEC spa.SetAgentFollow @sXML, @pMainCompNo, 0, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
                -- Get 新增AgentFollow.RowID
                UPDATE vaf
                SET RowID = af.RowID
                FROM @vAgentFollow vaf
                INNER JOIN dbo.AgentFollow af ON af.AgentCodeIn = vaf.AgentCodeIn AND af.DeptRid = vaf.DeptRid AND af.TeamRid = vaf.TeamRID AND af.[Status] = 'A' AND af.YearMth = ''
                WHERE vaf.RecordState = 'I';
                
                IF NULLIF(@pErrMsg, '') IS NOT NULL
                    THROW @pErrCode, @pErrMsg, 1;
                -------------------------------------------------------------------------------------------------------------------

                -- AgentFollowDtl，需要先把舊的跟進人刪除，再添加新的跟進人，只有Insert/Delete，沒有Update
                -- Delete
                INSERT INTO @vAgentFollowDtl(
                    RowID,
                    AgentFollowRid,
                    UsrRid,
                    OrgRID,
                    IsComm,
                    IsMainInCharge,
                    YearMth,
                    CurDateTime,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    RecordState
                )
                SELECT RowID          = afd.RowID,
                       AgentFollowRid = afd.AgentFollowRid,
                       UsrRid         = afd.UsrRid,
                       OrgRID         = afd.OrgRID,
                       IsComm         = afd.IsComm,
                       IsMainInCharge = afd.IsMainInCharge,
                       YearMth        = afd.YearMth,
                       CurDateTime    = afd.CurDateTime,
                       CrtBy          = afd.CrtBy,
                       CrtDt          = afd.CrtDt,
                       UpdBy          = afd.UpdBy,
                       UpdDt          = afd.UpdDt,
                       RecordState    = 'D'
                FROM dbo.AgentFollowDtl afd
                INNER JOIN @vAgentFollow vaf ON vaf.RowID = afd.AgentFollowRid
                WHERE afd.[Status] = 'A' AND afd.YearMth = '';

                -- Insert
                INSERT INTO @vAgentFollowDtl(
                    RowID,
                    AgentFollowRid,
                    UsrRid,
                    OrgRID,
                    IsComm,
                    IsMainInCharge,
                    YearMth,
                    CurDateTime,
                    CrtBy,
                    CrtDt,
                    UpdBy,
                    UpdDt,
                    RecordState
                )
                SELECT RowID            = 0,
                       AgentFollowRid   = vaf.RowID,
                       UsrRid           = vafd.UsrRID,
                       OrgRID           = 0,
                       IsComm           = vafd.IsComm,
                       IsMainInCharge   = vafd.IsMainInCharge,
                       YearMth          = '',
                       CurDateTime      = @sNow,
                       CrtBy            = @pUpdBy,
                       CrtDt            = @sNow,
                       UpdBy            = @pUpdBy,
                       UpdDt            = @sNow,
                       RecordState      = 'I'
                FROM @vAgentFollow_DataSet vafd
                INNER JOIN @vDept md ON md.Code = vafd.DeptCode
                INNER JOIN @vAgentFollow vaf ON vaf.AgentCodeIn = vafd.AgentCodeIn AND vaf.DeptRid = md.RowID AND vaf.TeamRid = vafd.TeamRID
                WHERE vafd.UsrRID > 0;
                
                SET @sXML = (SELECT * FROM @vAgentFollowDtl FOR XML RAW('Record'), ROOT('DataSet'));

                EXEC spa.SetAgentFollowDtl @sXML, @pMainCompNo, 0, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

                -- Get 新增AgentFollowDtl.RowID
                UPDATE vafd
                SET RowID = afd.RowID
                FROM @vAgentFollowDtl vafd
                INNER JOIN dbo.AgentFollowDtl afd ON afd.AgentFollowRid = vafd.AgentFollowRid AND afd.UsrRid = vafd.UsrRid AND afd.[Status] = 'A' AND afd.YearMth = ''
                WHERE vafd.RecordState = 'I';
                -------------------------------------------------------------------------------------------------------------------

                IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

                SELECT AgentFollowRid, AgentFollowDtlRid = RowID, RecAction = RecordState FROM @vAgentFollowDtl;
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
