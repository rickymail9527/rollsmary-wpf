SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerMemberClub]
    @pXML XML ,
    @pMainCompNo INT ,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64) ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'CustomerMemberClub' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();

        DECLARE @vDataSet_SetCustomerMemberClub TABLE
            (
				wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
              CustomerRID BIGINT ,
              MemberClubCode VARCHAR(30) ,
              MemberCodeID VARCHAR(50) ,
              RecStatus CHAR(1) ,
              UpdBy BIGINT ,
              UpdDT DATETIME2(7) ,
			  Remark NVARCHAR(2000),
              RecordState VARCHAR(1)
            );

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        INSERT  INTO @vDataSet_SetCustomerMemberClub
                ( CustomerRID,
                  MemberClubCode,
                  MemberCodeID,
                  RecStatus,
                  UpdBy,
                  UpdDT,
				  Remark,
                  RecordState
	            )
                SELECT  CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT') ,
                        MemberClubCode = T.tmp.value('@MemberClubCode', 'VARCHAR(30)') ,
                        MemberCodeID = T.tmp.value('@MemberCodeID', 'VARCHAR(50)') ,
                        RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)') ,
                        UpdBy = T.tmp.value('@UpdBy', 'BIGINT') ,
                        UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)') ,
						Remark = T.Tmp.value('@Remark','NVARCHAR(2000)'),
                        RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
                FROM    @pXML.nodes('/DataSet/Record') T ( tmp )
				WHERE T.tmp.value('@CustomerRID', 'BIGINT') IS NOT NULL
    
	
        BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
				        
            SET @sLoopStart = 1;
            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   @vDataSet_SetCustomerMemberClub
                                   ) )
                BEGIN

                    IF ( SELECT RecordState
                         FROM   @vDataSet_SetCustomerMemberClub
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
                            INSERT  INTO dbo.CustomerMemberClub
                                    ( CustomerRID,
                                      MemberClubCode,
									  MemberCodeID,
                                      RecStatus,
                                      UpdBy,
                                      UpdDT,
									  Remark
						            )
                                    SELECT  CustomerRID,
                                            MemberClubCode,
                                            MemberCodeID,
											RecStatus,
                                            UpdBy,
                                            UpdDT,
											Remark
                                    FROM    @vDataSet_SetCustomerMemberClub
                                    WHERE   wRowNum = @sLoopStart;

                        END;
                    ELSE
                        IF ( SELECT RecordState
                             FROM   @vDataSet_SetCustomerMemberClub
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN						

                                UPDATE  cmc
                                SET     
										MemberCodeID = tmp.MemberCodeID,
                                        RecStatus = tmp.RecStatus,
                                        UpdBy = tmp.UpdBy,
                                        UpdDt = tmp.UpdDT,
										Remark = tmp.Remark
                                FROM    dbo.CustomerMemberClub cmc
                                INNER JOIN @vDataSet_SetCustomerMemberClub tmp ON tmp.wRowNum = @sLoopStart
                                                        AND cmc.CustomerRID = tmp.CustomerRID
                                                        AND cmc.MemberClubCode = tmp.MemberClubCode

                            END;
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   @vDataSet_SetCustomerMemberClub
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN
											
                                   UPDATE   cmc
                                   SET      RecStatus = 'T' ,
                                            UpdBy = tmp.UpdBy ,
                                            UpdDt = @sUpdDt
                                   FROM     dbo.CustomerMemberClub cmc
                                            INNER JOIN @vDataSet_SetCustomerMemberClub tmp ON tmp.wRowNum = @sLoopStart
                                                              AND cmc.CustomerRID = tmp.CustomerRID
                                                              AND cmc.MemberClubCode = tmp.MemberClubCode
															  AND cmc.MemberCodeID = tmp.MemberCodeID;

                                END;

                    SET @sLoopStart = @sLoopStart + 1;
	
                END;
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;
		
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
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
						       
        -- Write Log
                  EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;

		   

    END;




GO
