SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentAccTypeSnapshot]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'AgentAccTypeSnapshot', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetAgentAccTypeSnapshot TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        AgentCodeIn			VARCHAR(14), 
		YearMth				VARCHAR(6), 
		AccountType			VARCHAR(5), 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetAgentAccTypeSnapshot
	(
	    AgentCodeIn,
	    YearMth,
	    AccountType,
	    UpdDT,
	    RecordState
	)
	SELECT
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'), 
		YearMth			= T.tmp.value('@YearMth',		'VARCHAR(6)'), 
		AccountType		= T.tmp.value('@AccountType',	'VARCHAR(5)'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

				IF (SELECT COUNT(*) FROM @vDataSet_SetAgentAccTypeSnapshot where RecordState = 'D') > 0 BEGIN											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				
				IF (SELECT COUNT(*) FROM @vDataSet_SetAgentAccTypeSnapshot WHERE RecordState = 'I') > 0 BEGIN
					INSERT INTO dbo.AgentAccTypeSnapshot
					(
						AgentCodeIn,
						YearMth,
						AccountType,
						UpdDT
					)
					SELECT
                        AgentCodeIn,
                        YearMth,
                        AccountType,
                        @sUpdDt
					FROM
						@vDataSet_SetAgentAccTypeSnapshot 
					WHERE 
						RecordState = 'I'

				END
				
				IF (SELECT COUNT(*) FROM @vDataSet_SetAgentAccTypeSnapshot where RecordState = 'U') > 0 BEGIN						
					UPDATE 
						aats
					SET
						AccountType = tmp.AccountType,
						UpdDt = @sUpdDt
					FROM dbo.AgentAccTypeSnapshot aats
					INNER JOIN @vDataSet_SetAgentAccTypeSnapshot tmp 
						ON RecordState = 'U'
						AND aats.AgentCodeIn = tmp.AgentCodeIn
						AND aats.YearMth = tmp.YearMth

				END
					
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
              IF @sBeginTranCount = 0 BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
						       
        -- Write Log
                   EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;

		   

END

GO
