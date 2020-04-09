SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[ActionHierarchyGroupTeam]
    @pXML           XML,
    @pMainCompNo    INT,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @vXML               XML,
                @sUpdBy             BIGINT, -- 經手人
                @sBeginTranCount    INT = 0 ,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        -- 組別層級關係Mapping
        CREATE TABLE #vGroupTeamLevel_DataSet (
            TeamRID         BIGINT,
            UpLvlTeamRID    BIGINT,
            [Level]         INT,
            GroupRID        BIGINT,
            RecordState    CHAR(1) -- I/D
        );

        CREATE TABLE #vGroupTeamResult (RowID BIGINT);

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            -- 經手人
            SELECT @sUpdBy = T.tmp.value('@UpdBy', 'BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp);

            -- Delete Group Team Level Mapping While Update Or Delete（自己 + 子組別）
            ----------------------------------------------------------------------------------
            INSERT INTO #vGroupTeamResult (RowID)
            SELECT tmp.RowID FROM (
                SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
                       RecordState = T.tmp.value('@RecordState', 'CHAR(1)')
                FROM @pXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE tmp.RowID > 0 AND tmp.RecordState IN ('U', 'D') GROUP BY tmp.RowID;

            ;WITH tUpLvlGroupTeam AS ( -- 父組別下的所有子組別
                SELECT gt.RowID
                FROM dbo.HierarchyGroupTeam gt WITH(NOLOCK)
                INNER JOIN #vGroupTeamResult tmp ON tmp.RowID = gt.RowID AND gt.RecStatus = 'A'
                UNION ALL
                SELECT gt.RowID
                FROM tUpLvlGroupTeam gt_lvl -- 父組別
                INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.UpLvlTeamRID = gt_lvl.RowID AND gt.RecStatus = 'A' -- 子組別
            )

            INSERT INTO #vGroupTeamLevel_DataSet (
                TeamRID,
                UpLvlTeamRID,
                [Level],
                GroupRID,
                RecordState
            )
            SELECT  gtl.TeamRID, 
                    gtl.UpLvlTeamRID, 
                    gtl.[Level], 
                    gtl.GroupRID ,
                    RecordState = 'D'
            FROM dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK)
            INNER JOIN tUpLvlGroupTeam gt ON gt.RowID = gtl.TeamRID
            WHERE gtl.RecStatus = 'A'
            GROUP BY gtl.TeamRID, gtl.UpLvlTeamRID, gtl.[Level], gtl.GroupRID;
            ----------------------------------------------------------------------------------
           
            -- EXEC Team
            ----------------------------------------------------------------------------------
            DELETE FROM #vGroupTeamResult;

            INSERT INTO #vGroupTeamResult
            EXEC spa.SetHierarchyGroupTeam  @pXML          = @pXML,
                                            @pMainCompNo   = @pMainCompNo,
                                            @pReturnResult = 'Y',
                                            @pTestMode     = @pTestMode,
                                            @pErrCode      = @sErrCode OUTPUT,
                                            @pErrMsg       = @sErrMsg OUTPUT;
            
            -- Insert New Group Team Level Mapping While Insert Or Update（自己 + 子組別）
            ----------------------------------------------------------------------------------
            ;WITH tUpLvlGroupTeam AS ( -- 父組別下的所有子組別
                SELECT gt.RowID
                FROM dbo.HierarchyGroupTeam gt WITH(NOLOCK)
                INNER JOIN #vGroupTeamResult tmp ON tmp.RowID = gt.RowID AND gt.RecStatus = 'A' -- RecStatus <> 'T', No Need Mapping
                UNION ALL
                SELECT gt.RowID
                FROM tUpLvlGroupTeam gt_lvl -- 父組別
                INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.UpLvlTeamRID = gt_lvl.RowID AND gt.RecStatus = 'A' -- 子組別
            ),
            tGroupTeam AS ( -- Mapping子組別的所有父組別
                SELECT CurLvlTeamRID = gt.RowID, gt.UpLvlTeamRID, gt.RowID, gt.[Level], gt.GroupRID
                FROM dbo.HierarchyGroupTeam gt WITH(NOLOCK) -- 子組別
                INNER JOIN tUpLvlGroupTeam tmp ON tmp.RowID = gt.RowID
                UNION ALL
                SELECT gt.CurLvlTeamRID, gt_lvl.UpLvlTeamRID, gt_lvl.RowID, gt.[Level], gt.GroupRID
                FROM tGroupTeam gt
                INNER JOIN dbo.HierarchyGroupTeam gt_lvl WITH(NOLOCK) ON gt_lvl.RowID = gt.UpLvlTeamRID AND gt_lvl.RecStatus = 'A' -- 父組別
            )

            INSERT INTO #vGroupTeamLevel_DataSet (
                TeamRID,
                UpLvlTeamRID,
                [Level],
                GroupRID,
                RecordState
            )
            SELECT  TeamRID = CurLvlTeamRID, 
                    UpLvlTeamRID = RowID, 
                    [Level],
                    GroupRID,
                    RecordState = 'I'
            FROM tGroupTeam
            GROUP BY CurLvlTeamRID, RowID, [Level], GroupRID;
            ----------------------------------------------------------------------------------

            -- Write Group Team Level Mapping
            ----------------------------------------------------------------------------------
            SET @vXML = (
                SELECT  TeamRID, 
                        UpLvlTeamRID, 
                        [Level], 
                        GroupRID, 
                        RecordState, 
                        UpdBy = @sUpdBy 
                FROM #vGroupTeamLevel_DataSet
                FOR XML RAW('Record'), ROOT('DataSet')
            );
            
            EXEC spa.SetHierarchyGroupTeamLevel  @pXML            = @vXML,
                                                 @pMainCompNo     = @pMainCompNo,
                                                 @pReturnResult   = 'N',
                                                 @pTestMode       = @pTestMode,
                                                 @pErrCode        = @pErrCode OUTPUT,
                                                 @pErrMsg         = @pErrMsg OUTPUT;

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN;
                ELSE
                    COMMIT TRAN;
            END;

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vGroupTeamResult;
            ----------------------------------------------------------------------------------
        END TRY
        BEGIN CATCH
            DECLARE @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sCatchErrorCode    INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, 'DB', 'ERROR', @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH

        IF OBJECT_ID('tempdb..#vGroupTeamLevel_DataSet') IS NOT NULL
            DROP TABLE #vGroupTeamLevel_DataSet;

        IF OBJECT_ID('tempdb..#vGroupTeamResult') IS NOT NULL
            DROP TABLE #vGroupTeamResult;
    END
GO
