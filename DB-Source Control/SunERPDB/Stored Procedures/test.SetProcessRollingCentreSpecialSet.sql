SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetProcessRollingCentreSpecialSet](
/*
	 版面： 系統-->[一條龍]一條龍後特別轉碼設定 -->Save
	 Remark: OP#25772 Feature 
	 DECLARE @pErrCode INT = 0,
			 @pErrMsg NVARCHAR(200)
	   exec [SUNERP].[test].[SetProcessRollingCentreSpecialSet]  N'<DataSet>
			<Record RowID="0" CrtTimestamp="2019-03-11 18:39:43.798765" AgentCodeIn="1000000000" IncludeType="EXCLUDE_AGENT" 
			RecStatus="A" UpdBy="1000001432" UpdDT="2019-03-11 18:39:43.798765" AgentCode_Display="(AA) 001組 7" AgentCName="戶口姓名AA7" RecordState="I" />
			</DataSet>',10,0,'','Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode, @pErrMsg
	 2019-03-11 未完成，要參考[spa].[SetAgentMD] 加上一些Check
*/

      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET @pErrCode = 0;
    SET @pErrMsg  = NULL;

    DECLARE @sThisTableName VARCHAR(50) = 'RollingCentreSpecialSet',-- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sLoopStart INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT

	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	--select * from @sReturnRowID

	SET @sBeginTranCount = @@TRANCOUNT

	SELECT @pErrCode = 0,
		@pErrMsg = '';
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT RowNum = ROW_NUMBER() OVER (
			ORDER BY RecordState
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			AgentCodeIn VARCHAR(14),
			CrtTimestamp DATETIME2(7),
			RecStatus CHAR(1),
      		UpdBy BIGINT,
			UpdDT DATETIME2(7),
			IncludeType VARCHAR(20),
			RecordState VARCHAR(1)
			)

	SELECT * FROM #sDataSet


    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN
        END

		SET @sLoopStart = 1
		WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
		BEGIN
			IF(SELECT RecordState FROM #sDataSet WHERE RowNum = @sLoopStart) = 'I'
			------------insert begin--------------------------------------------
			BEGIN
			-------------Validation---------------------------------------
			IF(SELECT COUNT(1) FROM #sDataSet s INNER JOIN RollingCentreSpecialSet rs
							ON rs.AgentCodeIn = s.AgentCodeIn
							AND s.RowNum = @sLoopStart) > 0
				BEGIN
					SET @pErrCode = 1
					SET @pErrMsg = N'紀錄重覆,請檢查'
					RAISERROR (@pErrMsg,16,1);
				END
			
			---------------------------------------------------------
			EXEC spa.GetRowId @pMainCompNo,@sThisTableName,@sRowID OUTPUT
			-- MAIN Logic here, example here is inserting dataset to RollingCentreSpecialSet
			INSERT INTO dbo.RollingCentreSpecialSet(
				RowID,
				CrtTimestamp,
				AgentCodeIn,
				IncludeType,
				RecStatus,
				UpdBy,
				UpdDT
			)SELECT @sRowID,
					CrtTimestamp,
					AgentCodeIn,
					IncludeType,
					RecStatus,
					UpdBy
					,UpdDT 
					FROM #sDataSet
					WHERE RowNum = @sLoopStart
		
			END
		--------------------insert end-------------------------------------
		--------------------update start-----------------------------------
		ELSE IF(SELECT RecordState FROM #sDataSet WHERE RowNum = @sLoopStart) = 'U'
			BEGIN
				UPDATE rs
					SET rs.IncludeType = tmp.IncludeType,
						rs.RecStatus = tmp.RecStatus,
						rs.UpdBy = tmp.UpdBy,
						rs.UpdDT = tmp.UpdDT
						FROM dbo.RollingCentreSpecialSet rs 
						INNER JOIN #sDataSet tmp ON rs.RowID = tmp.RowID AND RowNum = @sLoopStart
			END
		--------------------update end-------------------------------------
		SET @sLoopStart = @sLoopStart + 1
		END
		

		--EXEC [spa].[SetRollingCentreSpecialSet] @pXML, @pMainCompNo, @pTestMode,@pNonceToken, @pReturnResultSet ,@pErrCode OUTPUT,@pErrMsg OUTPUT;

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
GO
