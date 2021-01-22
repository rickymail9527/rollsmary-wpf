SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetOperateTranDtlPhoto]
    (
      /*

	版面:	營運管理Dtl
	Remark:  路址上傳		@SavePhotoFile   function

[spa].[SetOperateTranDtlPhoto] '<DataSet>
			<Record RowID="97" wOperateTranDtlRID="100" wSeqNo="2" wStatus="O" wUpdBy="1000000124" wUpdDt="2016-08-17 18:09:54.902034" wGameSet="1" wTableName="1" />
			<Record RowID="98" wOperateTranDtlRID="100" wSeqNo="3" wStatus="O" wUpdBy="1000000124" wUpdDt="2016-08-17 18:09:54.902034" wGameSet="2" wTableName="2" />
			<Record RowID="99" wOperateTranDtlRID="100" wSeqNo="0" wStatus="O" wUpdBy="1000000124" wUpdDt="2016-08-17 18:09:54.902034" wGameSet="3" wTableName="3" wCnt="2" />
			<Record RowID="100" wOperateTranDtlRID="100" wSeqNo="1" wStatus="O" wUpdBy="1000000124" wUpdDt="2016-08-17 18:09:54.902034" wGameSet="4" wTableName="4" wCnt="2" />
			</DataSet>','u',10,'I','',''
*/    @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
			
        DECLARE @sThisTableName VARCHAR(50) = 'eOperateTranDtlPhoto' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sDocHandle INT;
        DECLARE @sOperateTranDtlRID BIGINT;

        DECLARE @sReturnRowID TABLE
            (
              RowID BIGINT ,
              wSeqNo INT
            );
    
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
			
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  eOperateTranDtlPhoto
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sPhotoDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wOperateTranDtlRID BIGINT,wSeqNo INT,wStatus CHAR(1),
	                    wUpdBy BIGINT,wUpdDt DATETIME2(7),wImportRID BIGINT,wGameSet INT,wTableName NVARCHAR(50)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
			                   
            SELECT TOP 1
                    @sOperateTranDtlRID = wOperateTranDtlRID
            FROM    #sPhotoDataSet;

            IF @pActionType = 'I'
                BEGIN
				                
                    UPDATE  #sPhotoDataSet
                    SET     RowID = 0;

                    --SELECT  RowID ,
                    --        wSeqNo = 0
                    --INTO    #DataSet_Old
                    --FROM    dbo.eOperateTranDtlPhoto
                    --WHERE   wOperateTranDtlRID = @sOperateTranDtlRID
                    --        AND wStatus = 'O';

                    INSERT  INTO @sReturnRowID
                            ( RowID ,
                              wSeqNo
                            )
                            ( SELECT    RowID ,
                                        -1
                              FROM      dbo.eOperateTranDtlPhoto
                              WHERE     wOperateTranDtlRID = @sOperateTranDtlRID
                                        AND wStatus = 'O'
                            );


                    UPDATE  dbo.eOperateTranDtlPhoto
                    SET     wStatus = 'C'
                    WHERE   wOperateTranDtlRID = @sOperateTranDtlRID  AND wStatus = 'O';
                    
				
                    INSERT  INTO [dbo].[eOperateTranDtlPhoto]
                            ( wOperateTranDtlRID ,
                              wSeqNo ,
                              wStatus ,
                              wUpdBy ,
                              wUpdDt ,
                              wImportRID ,
                              wGameSet ,
                              wTableName
                            )
                            SELECT  wOperateTranDtlRID ,
                                    wSeqNo ,
                                    wStatus ,
                                    wUpdBy ,
                                    wUpdDt ,
                                    wImportRID ,
                                    wGameSet ,
                                    wTableName
                            FROM    #sPhotoDataSet; 	  

                    INSERT  INTO @sReturnRowID
                            ( RowID ,
                              wSeqNo
                            )
                            ( SELECT    RowID ,
                                        wSeqNo
                              FROM      dbo.eOperateTranDtlPhoto
                              WHERE     wOperateTranDtlRID = @sOperateTranDtlRID
                                        AND wStatus = 'O'
                            );
                  
                END;

            IF @pActionType = 'U'
                BEGIN
                    DECLARE @count BIGINT;
                    WITH    updTB
                              AS ( SELECT   A.RowID ,
                                            B.RowID AS RowID_Old ,
                                            A.wOperateTranDtlRID ,
                                            B.wOperateTranDtlRID AS wOperateTranDtlRID_Old ,
                                            A.wSeqNo ,
                                            B.wSeqNo AS wSeqNo_Old ,
                                            A.wStatus ,
                                            B.wStatus AS wStatus_Old ,
                                            A.wUpdBy ,
                                            B.wUpdBy AS wUpdBy_Old ,
                                            A.wUpdDt ,
                                            B.wUpdDt AS wUpdDt_Old ,
                                            A.wImportRID ,
                                            B.wImportRID AS wImportRID_Old ,
                                            A.wGameSet ,
                                            B.wGameSet AS wGameSet_Old ,
                                            A.wTableName ,
                                            B.wTableName AS wTableName_Old
                                   FROM     #sPhotoDataSet AS A
                                            FULL OUTER JOIN dbo.eOperateTranDtlPhoto
                                            AS B ON A.RowID = B.RowID
                                 )
                        SELECT  @count = COUNT(0)
                        FROM    updTB
                        WHERE   wSeqNo <> wSeqNo_Old
                                OR wStatus <> wStatus_Old
                                OR wGameSet <> wGameSet_Old
                                OR wTableName <> wTableName_Old;

                    IF ( @count ) > 0
                        BEGIN
							-- PRINT '( @count ) > 0 '
							--PRINT @count;                          
                            UPDATE  A
                            SET     A.wOperateTranDtlRID = B.wOperateTranDtlRID ,
                                    A.wSeqNo = B.wSeqNo ,
                                    A.wStatus = B.wStatus ,
                                    A.wUpdBy = B.wUpdBy ,
                                    A.wUpdDt = B.wUpdDt ,
                                    A.wImportRID = B.wImportRID ,
                                    A.wGameSet = B.wGameSet ,
                                    A.wTableName = B.wTableName
                            FROM    dbo.eOperateTranDtlPhoto AS A
                                    INNER JOIN #sPhotoDataSet AS B ON A.RowID = B.RowID; 
                        END;
                END;
                      
            IF @pActionType = 'D'
                BEGIN
                    INSERT  INTO @sReturnRowID
                            ( RowID ,
                              wSeqNo
                            )
                            ( SELECT    RowID ,
                                        wSeqNo
                              FROM      dbo.eOperateTranDtlPhoto
                              WHERE     wOperateTranDtlRID = @sOperateTranDtlRID
                                        AND wStatus = 'O'
                            );
                    UPDATE  dbo.eOperateTranDtlPhoto
                    SET     wStatus = 'C'
                    WHERE   wOperateTranDtlRID = @sOperateTranDtlRID;

                END;
                    


            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    @sReturnRowID;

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
	
        EXEC sp_xml_removedocument @sDocHandle;
		

        IF OBJECT_ID('tempdb..#sPhotoDataSet') IS NOT NULL
            DROP TABLE #sPhotoDataSet;
    END;



GO
