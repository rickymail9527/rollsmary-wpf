SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTeamTargetSet]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        SET FMTONLY OFF;

        DECLARE @sThisTableName VARCHAR(50) = 'eTeamTarget' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();

        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	
        EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetTeamTargetSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wDeptRid BIGINT,
			wTeamRid BIGINT,
			wYearMth VARCHAR(6),
			wGroupID VARCHAR(10),
			wType VARCHAR(50),
			wTarget DECIMAL(18, 4),
			wPoint INT,
			wStatus	CHAR(1),
			wUpdBy BIGINT,
			--wUpdDt DATETIME2(7),
			wKPIType VARCHAR(15),
			RecordState VARCHAR(1)
			);

        BEGIN TRY
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            SET @sLoopStart = 1;
            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sDataSet_SetTeamTargetSet
                                   ) )
                BEGIN
                    IF ( SELECT RecordState
                         FROM   #sDataSet_SetTeamTargetSet
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
					   --IF EXISTS ( SELECT  1
        --                                    FROM    #sDataSet_SetTeamTargetSet tmp
        --                                    WHERE   tmp.wRowNum = @sLoopStart 
								--		  AND tmp.wYearMth < ( CAST(DATEPART(YEAR,
        --                                                      GETDATE()) AS VARCHAR(4))
        --                                                      + FORMAT(GETDATE(), 'MM') ) )
        --                            BEGIN
        --            ;
        --                                THROW 50001, 'Target is already activated.', 1;
        --                            END;

					   IF EXISTS ( SELECT  1
                                            FROM    #sDataSet_SetTeamTargetSet tmp
								    INNER JOIN dbo.eTeamTarget AS ett ON 
										  tmp.wYearMth = ett.wYearMth
										  AND tmp.wTeamRid = ett.wTeamRid
										  AND tmp.wType = ett.wType
										  AND ett.wGroupID = tmp.wGroupID
										  AND ett.wKPIType = tmp.wKPIType
										  AND ett.wTarget = tmp.wTarget
                                            WHERE   tmp.wRowNum = @sLoopStart 
										  AND ett.wStatus = 'A' /*AND ett.wKPIType <> 'RollComm_MD'*/)
                                    BEGIN
                    ;
                                        THROW 50001, 'This type can only add once in the same year month and same team.', 1;
                                    END;

                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,@sRowID OUTPUT;
							UPDATE #sDataSet_SetTeamTargetSet SET RowID = @sRowID WHERE wRowNum = @sLoopStart;

				--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
                            INSERT  INTO [dbo].[eTeamTarget]
                                    ( RowID ,
                                      wCurDateTime ,
                                      wDeptRid ,
                                      wTeamRid ,
                                      wYearMth ,
									  wGroupID,
                                      wType ,
                                      wTarget ,
									  wPoint,
                                      wStatus ,
                                      wUpdBy ,
                                      wUpdDt,
									  wKPIType
					           )
                                    SELECT  RowID ,
                                            dbo.fnUTC8Now() ,
                                            wDeptRid ,
                                            wTeamRid ,
                                            wYearMth ,
											wGroupID ,
                                            wType ,
                                            wTarget ,
											wPoint,
                                            wStatus ,
                                            wUpdBy ,
                                            @sUpdDt,
											wKPIType
                                    FROM    #sDataSet_SetTeamTargetSet
                                    WHERE   wRowNum = @sLoopStart;
                        END;
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet_SetTeamTargetSet
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN
                                IF EXISTS ( SELECT  1
                                            FROM    [dbo].[eTeamTarget] ct
                                                    INNER JOIN #sDataSet_SetTeamTargetSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ct.RowID = tmp.RowID
                                            WHERE   ct.wYearMth < ( CAST(DATEPART(YEAR,
                                                              GETDATE()) AS VARCHAR(4))
                                                              + FORMAT(GETDATE(), 'MM') ) )
                                    BEGIN
                    ;
                                        THROW 50001, 'Target is already activated.', 1;
                                    END;

						  IF EXISTS ( SELECT  1
                                            FROM    #sDataSet_SetTeamTargetSet tmp
								    INNER JOIN dbo.eTeamTarget AS ett ON 
										  tmp.wYearMth = ett.wYearMth
										  AND tmp.wTeamRid = ett.wTeamRid
										  AND tmp.wType = ett.wType
                                            WHERE   tmp.wRowNum = @sLoopStart 
										  AND ett.wStatus = 'A' AND tmp.RowID <> ett.RowID  AND ett.wKPIType <> 'RollComm_MD')
                                    BEGIN
                    ;
                                        THROW 50001, 'This type can only add once in the same year month and same team.', 1;
                                    END;

                                UPDATE  ct
                                SET     ct.wType = tmp.wType ,
                                        ct.wTarget = tmp.wTarget ,
								ct.wPoint = tmp.wPoint,
                                        ct.wUpdBy = tmp.wUpdBy ,
                                        ct.wUpdDt = dbo.fnUTC8Now()
                                FROM    [dbo].[eTeamTarget] ct
                                        INNER JOIN #sDataSet_SetTeamTargetSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ct.RowID = tmp.RowID;

                            END;
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet_SetTeamTargetSet
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN
				-- DELETE = Set wStatus to 'T'

                                    UPDATE  ct
                                    SET     ct.wStatus = 'T' ,
                                            ct.wUpdBy = tmp.wUpdBy ,
                                            ct.wUpdDt = dbo.fnUTC8Now()
                                    FROM    [dbo].[eTeamTarget] ct
                                            INNER JOIN #sDataSet_SetTeamTargetSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ct.RowID = tmp.RowID;

                                END;

                    SET @sLoopStart = @sLoopStart + 1;
                END;

		-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sDataSet_SetTeamTargetSet;
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
		
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
		
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;
		
		-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sys.sp_xml_removedocument @sDocHandle;
    END;






GO
