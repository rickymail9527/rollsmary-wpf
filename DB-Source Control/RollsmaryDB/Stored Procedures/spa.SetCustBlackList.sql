SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****40- mCustBlackList ****/
CREATE PROCEDURE [spa].[SetCustBlackList]
    (
      @pXML XML,
      @pActionType CHAR(1), -- I/U/D
      @pMainCompNo INT,
      @pNonceToken VARCHAR(64),
      @pErrCode INT = 0 OUTPUT,
      @pErrMsg NVARCHAR(200) OUTPUT,
      @pReturnRID BIGINT OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
		SET FMTONLY OFF;

        DECLARE @sThisTableName VARCHAR(50) = 'mCustBlackList', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sNow DATETIME2(7) = dbo.fnUTC8Now();
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCustBlackList
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                *
        INTO    #sDataSet_SetCustBlackList
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID	BIGINT, 
			wCompNo	INT, 
			wCustCName	NVARCHAR (30), 
			wCustEName	NVARCHAR (40), 
			wSex	CHAR (1), 
			wBirthDate	DATE, 
			wIDType	VARCHAR (10), 
			wIDNo	VARCHAR (30), 
			wIsDICJBlackList VARCHAR(1),   --DICJ黑名單
			wIsCompBlackList VARCHAR(1),   --賭場黑名單
			wCompBlackList VARCHAR(1000),   --多選不同賭場
			wIsGroupBlackList VARCHAR(1),  --集團黑名單
			wRemark	NVARCHAR (200), 
			wStatus	CHAR (1), 
			wCurDateTime	DATETIME2 (7), 
			wUpdBy	BIGINT, 
			wUpdDt	DATETIME2 (7)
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
                    UPDATE  #sDataSet_SetCustBlackList
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetCustBlackList;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetCustBlackList
                            SET     RowID = @sRowID,
                                    wCurDateTime = @sNow,
                                    wUpdDt = @sNow
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to mCustBlackList
				--SET IDENTITY_INSERT [dbo].[mCustBlackList] ON;
                    INSERT  INTO [dbo].[mCustBlackList]
                            ( [RowID],
                              [wCompNo],
                              [wCustCName],
                              [wCustEName],
                              [wSex],
                              [wBirthDate],
                              [wIDType],
                              [wIDNo],
							  [wIsDICJBlackList],
							  [wIsCompBlackList],
							  [wCompBlackList],
							  [wIsGroupBlackList],
                              [wRemark],
                              [wStatus],
                              [wCurDateTime],
                              [wUpdBy],
                              [wUpdDt]
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCustBlackList','','N','N','N','') to get below string
                                    [RowID],
                                    [wCompNo],
                                    [wCustCName],
                                    [wCustEName],
                                    [wSex],
                                    [wBirthDate],
                                    [wIDType],
                                    [wIDNo],
									[wIsDICJBlackList],
									[wIsCompBlackList],
									[wCompBlackList],
									[wIsGroupBlackList],
                                    [wRemark],
                                    [wStatus],
                                    [wCurDateTime],
                                    [wUpdBy],
                                    [wUpdDt]
                            FROM    #sDataSet_SetCustBlackList;
				--SET IDENTITY_INSERT [dbo].[mCustBlackList] OFF;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
                        UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mCustBlackList','','N','N','Y','tmp') to get below string
                                [wCustCName] = tmp.[wCustCName],
                                [wCustEName] = tmp.[wCustEName],
                                [wSex] = tmp.[wSex],
                                [wBirthDate] = tmp.[wBirthDate],
                                [wIDType] = tmp.[wIDType],
                                [wIDNo] = tmp.[wIDNo],
								[wIsDICJBlackList] = tmp.[wIsDICJBlackList],
							    [wIsCompBlackList] = tmp.[wIsCompBlackList],
								[wCompBlackList] = tmp.[wCompBlackList],
								[wIsGroupBlackList] = tmp.[wIsGroupBlackList],
                                [wRemark] = tmp.[wRemark],
                                [wStatus] = tmp.[wStatus],
                                [wUpdBy] = tmp.[wUpdBy],
                                [wUpdDt] = tmp.[wUpdDt]
                        FROM    [dbo].[mCustBlackList] ct
                                INNER JOIN #sDataSet_SetCustBlackList tmp ON ct.RowID = tmp.RowID;
                    END;
    --            ELSE
    --                IF @pActionType = 'D'
    --                    BEGIN
    --                        DELETE  [dbo].[mCustBlackList]
    --                        WHERE   RowID IN ( SELECT   RowID
    --                                           FROM     #sDataSet_SetCustBlackList );
	   --     	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   ----         SET @pErrCode = 1;
				----RAISERROR ('Deleted operation is not allowed', 16, 1);
    --                    END;
	
			-- Return RowID affected
            SELECT TOP 1
                    @pReturnRID = RowID
            FROM    #sDataSet_SetCustBlackList;
            SELECT  RowID = RowID
            FROM    #sDataSet_SetCustBlackList;
	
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
