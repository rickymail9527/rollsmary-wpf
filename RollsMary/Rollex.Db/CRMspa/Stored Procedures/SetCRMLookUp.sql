	

CREATE PROCEDURE [CRMspa].[SetCRMLookUp]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN

	
	/**
		Date: 2016-08-09
		版面: 關係類別管理、證件類別管理、供應商管理、菜式類型管理、
		場館日誌類別管理、接收訊息方式管理、賭場卡類別管理、關係類別管理
        積分類型管理、約會議題類型管理、約會類別管理、證件簽發地管理、喜好類別選項設定、
		廳團管理、直升機票訂票地點管理
	*/

        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'mCRMLookUp' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
	    
	    -- dbml
        --DECLARE @sReturnRowID TABLE
        --    (
        --      RowID BIGINT not null,
        --      wType VARCHAR(15) not null,
        --      wCode VARCHAR(36) not null,
        --      wSeqNo SMALLINT not null,
        --      wTitle NVARCHAR(50) not null,
        --      wDescr NVARCHAR(500) not null,
        --      wActive CHAR(1) not null,
        --      wUpdBy BIGINT not null,
        --      wUpdDt DATETIME2(7) not null,
        --      wUserLineGrp VARCHAR(10) not null,
        --      wParentCode VARCHAR(15) not null,
        --      wCanEdit CHAR(1) not null,
        --      wCanSelect CHAR(1) not null
        --    );   
        --SELECT  *
        --FROM    @sReturnRowID;
        --RETURN;
		

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCRMLookUp
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wType VARCHAR(15),wCode VARCHAR(36),wSeqNo SMALLINT,wTitle NVARCHAR(50),
	                    wDescr NVARCHAR(500), wActive CHAR(1),wUpdBy BIGINT,wUpdDt DATETIME2(7),wUserLineGrp VARCHAR(10),
	                    wParentCode VARCHAR(15), wCanEdit CHAR(1), wCanSelect CHAR(1)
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
                    BEGIN
                        DECLARE @pType VARCHAR(30);
                        SELECT TOP 1
                                @pType = wType
                        FROM    #sDataSet;


						

                        IF ( @pType IN ( 'PROVI' ) )		--wCode 跟 RowID value
                            BEGIN
                                UPDATE  #sDataSet
                                SET     RowID = ( SELECT    MAX(RowID) + 1
                                                  FROM      dbo.mCRMLookUp mclu
                                                ) ,
                                        wCode = CAST(( SELECT MAX(RowID) + 1
                                                       FROM   dbo.mCRMLookUp mclu
                                                     ) AS VARCHAR(36));
                            END;
                        ELSE
                            IF ( @pType IN ( 'HABIT_OPTION' ) )
                                BEGIN
                                    UPDATE  #sDataSet
                                    SET     RowID = ( SELECT  MAX(RowID) + 1
                                                      FROM    dbo.mCRMLookUp mclu
                                                    ) ,
                                            wCode = CAST(( SELECT
                                                              ISNULL(CAST(MAX(mclu2.wCode) AS INT),
                                                              0) + 1
                                                           FROM
                                                              dbo.mCRMLookUp mclu2
                                                           WHERE
                                                              mclu2.wType = 'HABIT_OPTION'
                                                         ) AS VARCHAR(36)) 
                                END;
                    END;


                    INSERT  INTO dbo.mCRMLookUp
                            ( wType ,
                              wCode ,
                              wSeqNo ,
                              wTitle ,
                              wDescr ,
                              wActive ,
                              wUpdBy ,
                              wUpdDt ,
                              wUserLineGrp ,
                              wParentCode ,
                              wCanEdit ,
                              wCanSelect
                            )
                            SELECT  dt.wType ,
                                    dt.wCode ,
                                    (SELECT CAST(ISNULL(MAX(wSeqNo)+1,1)AS SMALLINT) FROM dbo.mCRMLookUp AS mclu WHERE wType=@pType) ,
                                    dt.wTitle ,
                                    dt.wDescr ,
                                    dt.wActive ,
                                    dt.wUpdBy ,
                                    dbo.fnUTC8Now() AS wUpdDt ,
                                    dt.wUserLineGrp ,
                                    dt.wParentCode ,
                                    dt.wCanEdit ,
                                    dt.wCanSelect
                            FROM    #sDataSet dt;
							
                            
                            
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
                        UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mLookUp','','N','N','Y','tmp') to get below string
                                wType = tmp.wType ,
                                wCode = tmp.wCode ,
                                wTitle = tmp.wTitle ,
                                wDescr = tmp.wDescr ,
                                wActive = tmp.wActive ,
                                wUpdBy = tmp.wUpdBy ,
                                wUpdDt =  dbo.fnUTC8Now() ,
                                wUserLineGrp = tmp.wUserLineGrp ,
                                wParentCode = tmp.wParentCode ,
                                wCanEdit = tmp.wCanEdit ,
                                wCanSelect = tmp.wCanSelect
                        FROM    dbo.mCRMLookUp ct
                                INNER JOIN #sDataSet tmp ON ct.RowID = tmp.RowID
                        WHERE   ct.RowID = tmp.RowID;

                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DECLARE @sType VARCHAR(30);
                            SELECT TOP 1
                                    @sType = wType
                            FROM    #sDataSet;							

                            IF ( @sType IN ( 'RELATIONSHIP', 			--關係類別管理
                                             'PASSPORTTYPE',			--證件類別管理
                                             'SUPPLIER',				--供應商管理
                                             'CUISINE',					--菜式類型管理
                                             'COUNTERDAILY',			--場館日誌類別管理
                                             'MESSAGEMETHOD',			--接收訊息方式管理
                                             'CASINOCARD',				--賭場卡類別管理
                                             'RELATE',					--關係類別管理
                                             'POINTTYPE',				--積分類型管理
                                             'APPOINTISSUE',			--約會議題類型管理
                                             'APPOINTTYPE',				--約會類別管理
                                             'PROVI',					--證件簽發地管理
                                             'HABIT_OPTION',			--喜好類別選項設定
                                             'SHIP_TICKETTYPE',			--船票票類管理
											 'HELIBOOKINGLOC'		--直升機票訂票地點
											 ) )
                                BEGIN
                                    DELETE  [dbo].[mCRMLookUp]
                                    WHERE   RowID IN ( SELECT RowID
                                                       FROM   #sDataSet );
                                END;
                            
                            ELSE
                                BEGIN
					-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
                                    SET @pErrCode = 1;
                                    RAISERROR ('Deleted operation is not allowed', 16, 1);
                                END;
                        END;
	
			-- Return RowID affected
            SELECT  *
            FROM    #sDataSet; 
	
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
	
        EXEC sp_xml_removedocument @sDocHandle;
    END;