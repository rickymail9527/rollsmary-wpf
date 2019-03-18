SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****43- mCurrency ****/
CREATE PROCEDURE [spa].[SetCompWinLossComp]
    (
      @pXML XML,
      @pActionType CHAR(1), -- I/U/D
      @pMainCompNo INT,
      @pNonceToken VARCHAR(64),
      @pErrCode INT = 0 OUTPUT,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'mLookUp', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT;
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

		--SET FMTONLY OFF;

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCurrency
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                *
        INTO    #sDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID	BIGINT , 
			wType	VARCHAR (15), 
			wCode	VARCHAR (30), 
			wSeqNo	SMALLINT, 
			wTitle	NVARCHAR (50), 
			wDescr	NVARCHAR (500), 
			wActive	CHAR (1), 
			wUpdBy	BIGINT , 
			wUpdDt	DATETIME2 , 
			wUserLineGrp	NVARCHAR (10), 
			wParentCode	VARCHAR (15), 
			wCanEdit	CHAR (1), 
			wCanSelect	CHAR (1)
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
	        
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END
                				
				-- MAIN Logic here, example here is inserting dataset to mCurrency
                    INSERT  INTO [dbo].mLookUp
                            ( wType,
                              wCode,
                              wSeqNo,
                              wTitle,
                              wDescr,
                              wActive,
                              wUpdBy,
                              wUpdDt,
                              wUserLineGrp,
                              wParentCode,
                              wCanEdit,
                              wCanSelect
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','N','') to get below string
                                    wType = 'ACCT_WL_COMP',
                                    wCode,
                                    wSeqNo,
                                    wTitle,
                                    ISNULL(wDescr, ''),
                                    wActive,
                                    wUpdBy,
                                    wUpdDt,
                                    ISNULL(wUserLineGrp, ''),
                                    wParentCode,
                                    wCanEdit,
                                    wCanSelect
                            FROM    #sDataSet;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
                        UPDATE  mlu
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
                                wType = tmp.wType,
                                wCode = tmp.wCode,
                                wSeqNo = tmp.wSeqNo,
                                wTitle = tmp.wTitle,
                                wDescr = tmp.wDescr,
                                wActive = tmp.wActive,
                                wUpdBy = tmp.wUpdBy,
                                wUpdDt = tmp.wUpdDt,
                                wUserLineGrp = tmp.wUserLineGrp,
                                wParentCode = tmp.wParentCode,
                                wCanEdit = tmp.wCanEdit,
                                wCanSelect = tmp.wCanSelect
                        FROM    [dbo].mLookUp AS mlu
                                INNER JOIN #sDataSet tmp ON mlu.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
	        	--DELETE [dbo].[mLookUp] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
                            SET @pErrCode = 1;
                            RAISERROR ('Deleted operation is not allowed', 16, 1);
                        END;
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER(),
                    @sCatchErrorMessage = ERROR_MESSAGE(),
                    @xstate = XACT_STATE(),
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
    END;

GO
