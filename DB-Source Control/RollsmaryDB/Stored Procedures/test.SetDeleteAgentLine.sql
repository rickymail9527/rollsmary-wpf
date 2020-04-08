SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	EXEC qa.SetDeleteAgentLine '#'
*/
CREATE  PROCEDURE [test].[SetDeleteAgentLine] (
	@pLineGrp NVARCHAR(10)='#'	
)
AS 
SET NOCOUNT ON;
SET XACT_ABORT ON  
	
BEGIN TRY
	DECLARE @sBeginTranCount		INT = @@trancount;
	DECLARE @sRtnCode INT;
	DECLARE @sRtnMessage NVARCHAR(2000);
	DECLARE @sProcedureName NVARCHAR(2000) = OBJECT_NAME(@@PROCID);

	DECLARE @sAgentCodeIn varchar(14)
	
	SELECT 
		wAgentCodeIn 
	INTO #ToDoList
	FROM dbo.mAgent WHERE wLineGrp=@pLineGrp;

	--SELECT * FROM #ToDoList;

	IF @sBeginTranCount = 0
       BEGIN
          BEGIN TRAN;
    END;
	
	DELETE FROM dbo.eRollingCentre WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.eRollingCentreDtl WHERE  wAgentCodeIn_Org IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.eRollTran WHERE  wAgentCodeIn  IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.eRollTranDtlRatio WHERE EXISTS (SELECT RowID FROM dbo.eRollTranDtl d  WHERE  d.RowID = wReferRID AND d.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #ToDoList));
	DELETE FROM dbo.eRollTranDtl WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.mAgentExt WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.mAgentLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #ToDoList);
	DELETE FROM dbo.mAgent WHERE wLineGrp=@pLineGrp;
	

	IF @sBeginTranCount = 0
           AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

	SELECT @sProcedureName, 0 AS wReturn , 'Successful' AS wMessage

	RETURN 0

END TRY
    BEGIN CATCH
		DECLARE            
            @xstate             INT,
			@sErrorNum          INT,
			@sCatchErrorMessage NVARCHAR(4000)
  
        SELECT
            @xstate             = XACT_STATE(),
            @sProcedureName     = OBJECT_NAME(@@PROCID),
			@sErrorNum          = ERROR_NUMBER(),
            @sCatchErrorMessage = ERROR_MESSAGE();

		 IF @sBeginTranCount = 0
           AND
               (
                   @xstate = 1
                   OR @xstate = -1
               )
            BEGIN
                -- transaction created within this sp
                ROLLBACK;
            END;
			SELECT @sProcedureName, @sErrorNum AS wReturn, @sCatchErrorMessage AS wMessage
		RETURN 1
    END CATCH;

    IF OBJECT_ID('#ToDoList') IS NOT NULL
        DROP TABLE #ToDoList;

GO
