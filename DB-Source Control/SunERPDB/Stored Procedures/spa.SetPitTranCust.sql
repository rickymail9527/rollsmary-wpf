SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranCust]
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
        @sThisTableName			VARCHAR(50) = 'PitTranCust', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranCust TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRID			BIGINT, 
		CustType			VARCHAR(10),
		ReferRID			BIGINT, 
		CustName			NVARCHAR(50), 
		NickName			NVARCHAR(50), 
		CustRemark			NVARCHAR(500),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsCust				CHAR(1),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranCust
	(
	    RowID,
	    PitTranRID,
		CustType,
	    ReferRID,
	    CustName,
		NickName,
		CustRemark,
	    UpdBy,
	    UpdDT,
		IsCust,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'), 
		CustType		= T.tmp.value('@CustType',		'VARCHAR(10)'), 
		ReferRID		= T.tmp.value('@ReferRID',		'BIGINT'), 
		CustName		= T.tmp.value('@CustName',		'NVARCHAR(50)'), 
		NickName		= T.tmp.value('@NickName',		'NVARCHAR(50)'), 
		CustRemark		= T.tmp.value('@CustRemark',	'NVARCHAR(500)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		IsCust			= T.tmp.value('@IsCust',		'CHAR(1)'), 
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	ORDER BY T.tmp.value('@RecordState',	'VARCHAR(1)') -- added 20211122, for perform delete action first. D>I>U
    

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranCust))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranCust WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranCust
					(
					    RowID,
					    PitTranRID,
					    CustType,
					    ReferRID,
					    CustName,
						NickName,
						CustRemark,
						IsCust,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        PitTranRID,
						CustType,
                        ReferRID,
                        CustName,
						NickName,
						CustRemark,
						IsCust,
                        UpdBy,
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranCust 
					WHERE 
						wRowNum = @sLoopStart

						UPDATE @vDataSet_SetPitTranCust SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranCust where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptc
					SET
						CustType = tmp.CustType,
						ReferRID = tmp.ReferRID,
						CustName = tmp.CustName,
						NickName = tmp.NickName,
						CustRemark	= tmp.CustRemark,
						IsCust = tmp.IsCust,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitTranCust ptc
					INNER JOIN @vDataSet_SetPitTranCust tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptc.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranCust where wRowNum = @sLoopStart) = 'D' BEGIN
											
					DELETE ptc					
					FROM dbo.PitTranCust ptc
					INNER JOIN @vDataSet_SetPitTranCust tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptc.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
		---- Return RowID affected
		--SELECT
  --      	RowID = RowID
  --      FROM @vDataSet_SetPitTranCust

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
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
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
		   

END



GO
