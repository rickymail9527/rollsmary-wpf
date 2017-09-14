
CREATE PROCEDURE [spa].[SetStockSalesDtl]
    (
      @pXML XML ,
      @pMainCompNo INT ,
	  @pCompNo INT ,
	  --@pServiceCounterRid BIGINT,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		-- dbml
		--declare @sRtnList table (
		--	RowID bigint not null
		--)
		--Select * from @sRtnList
		--return

        DECLARE @sThisTableName VARCHAR(50) = 'eStockSalesDtl' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sNow DATETIME2 = dbo.fnUTC8Now() ,
            @sXMLeGift NVARCHAR(MAX) = '' ,
            @sCompNo INT,
			@sCageCodeIn VARCHAR(14);

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		
		SELECT @sCageCodeIn=wCageCodeIn FROM RollsMary.dbo.mCage WHERE wCompNo = @pCompNo

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetStockSalesDtl
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			 RowID BIGINT, wStockSalesRid BIGINT, wItemRid BIGINT, wTotalCostHKD NUMERIC(18,4), wTotalPriceHKD NUMERIC(18,4), 
			 wQty INT, wStatus CHAR(1), wCrtDt DATETIME2, wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT, RecordState VARCHAR(1));        
		 
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        	
            --SET @sCompNo = ( SELECT TOP 1
            --                        wRollexCompNo
            --                 FROM   dbo.mServiceCounter
            --                 WHERE  RowID = @pServiceCounterRid
            --               );

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetStockSalesDtl
                        WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetStockSalesDtl
                    SET     RowID = 0
                    WHERE   RecordState = 'I';
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetStockSalesDtl;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetStockSalesDtl
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spq.GetRowID @pMainCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetStockSalesDtl
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;	

                    INSERT  INTO [dbo].[eStockSalesDtl]
                            ( RowID ,
                              wStockSalesRid ,
                              wItemRid ,
                              wTotalCostHKD ,
                              wTotalPriceHKD ,
                              wQty ,
                              wStatus ,
                              wCrtDt ,
                              wCrtBy ,
                              wUpdDt ,
                              wUpdBy
                            )
                            SELECT  RowID ,
                                    wStockSalesRid ,
                                    wItemRid ,
                                    wTotalCostHKD ,
                                    wTotalPriceHKD ,
                                    wQty ,
                                    wStatus ,
                                    @sNow ,
                                    wCrtBy ,
                                    @sNow ,
                                    wUpdBy
                            FROM    #sDataSet_SetStockSalesDtl
                            WHERE   RecordState = 'I';
                  
				  --  SELECT  *
                   -- FROM    dbo.mWarehouse;

					--Add eGift record-----------------------
                    IF EXISTS ( SELECT  1
                                FROM    #sDataSet_SetStockSalesDtl tmp
                                        INNER JOIN dbo.eStockSales ss ON tmp.wStockSalesRid = ss.RowID
                                                              AND tmp.RecordState = 'I'
                                                              AND ss.wRecipientAgentCodeIn <> '' )
                        BEGIN					

                            SET @sXMLeGift = ( SELECT   @pCompNo AS wCompNo ,
                                                        @sCageCodeIn AS wCageCodeIn ,
                                                        ss.wSalesDeptCd  AS wDeptCd ,
                                                        ss.wSalesmanRid AS wStaffRid ,
                                                        ss.wRecipientAgentCodeIn AS wAgentCodeIn ,
                                                        GETDATE() AS wDate ,
                                                        a.wCName AS wRecipient ,
                                                        'HKD' AS wCurrCode ,
                                                        ss.wSalesTotalPrice AS wAmount,
                                                        'STOCK_SALES' AS wType,
                                                        '' AS wSubType ,
                                                        '' AS wRemark ,
                                                        0 AS wRefBookingRid ,
                                                        ss.RowID AS wRefStockSalesRid ,
                                                        'A' AS wStatus ,
                                                        @sNow AS wCrtDt ,
                                                        tmp.wCrtBy AS wCrtBy ,
                                                        @sNow AS wUpdDt ,
                                                        tmp.wUpdBy AS wUpdBy ,
                                                        'I' AS RecordState
                                               FROM     #sDataSet_SetStockSalesDtl tmp
                                                        INNER JOIN dbo.eStockSales ss ON tmp.wStockSalesRid = ss.RowID
                                                              AND tmp.RecordState = 'I'
                                                        INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = ss.wRecipientAgentCodeIn
                                             FOR
                                               XML RAW('Record') ,
                                                   ROOT('DataSet')
                                             );
					
                            EXEC spa.SetGift @sXMLeGift, -- xml
                                @pMainCompNo , -- int
                                @pTestMode = 0, -- int
                                @pNonceToken = '', -- varchar(64)
                                @pReturnResultSet = 'N', -- char(1)
                                @pErrCode = 0, -- int
                                @pErrMsg = N''; -- nvarchar(200)     
                        END;               
					----------------------------------
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetStockSalesDtl
                        WHERE   RecordState = 'U' )
                BEGIN
				--Add eGift record-----------------------
                    IF EXISTS ( SELECT  1
                                FROM    #sDataSet_SetStockSalesDtl tmp
                                        INNER JOIN dbo.eStockSales ss ON tmp.wStockSalesRid = ss.RowID
                                                              AND tmp.RecordState = 'U')
                        SET @sXMLeGift = ( SELECT   g.RowID ,
                                                    @pCompNo AS wCompNo ,
                                                    @sCageCodeIn AS wCageCodeIn ,
                                                    ss.wSalesDeptCd AS wDeptCd ,
                                                    ss.wSalesmanRid AS wStaffRid ,
                                                    ss.wRecipientAgentCodeIn AS wAgentCodeIn ,
                                                    GETDATE() AS wDate ,
                                                    a.wCName AS wRecipient ,
                                                    'HKD' AS wCurrCode ,
                                                    ss.wSalesTotalPrice
                                                    * CASE WHEN ssd.wStatus = 'A'
                                                              AND tmp.wStatus = 'T'
                                                           THEN -1
                                                           ELSE 1
                                                      END AS wAmount ,
                                                    'STOCK_SALES' AS wType ,
                                                    '' AS wSubType ,
                                                    '' AS wRemark ,
                                                    0 AS wRefBookingRid ,
                                                    ss.RowID AS wRefStockSalesRid ,
                                                    'A' AS wStatus ,
                                                    @sNow AS wCrtDt ,
                                                    tmp.wCrtBy AS wCrtBy ,
                                                    @sNow AS wUpdDt ,
                                                    tmp.wUpdBy AS wUpdBy ,
                                                    CASE WHEN ssd.wStatus = tmp.wStatus														 
                                                         THEN 'U'
                                                         ELSE 'I'
                                                    END AS RecordState
                                           FROM     #sDataSet_SetStockSalesDtl tmp
                                                    INNER JOIN dbo.eStockSales ss ON tmp.wStockSalesRid = ss.RowID
                                                              AND tmp.RecordState = 'U'
                                                    INNER JOIN dbo.eStockSalesDtl ssd ON ss.RowID = tmp.RowID
                                                    INNER JOIN eGift g ON g.wRefStockSalesRid = tmp.RowID
                                                              AND g.wStatus = 'A'
                                                    INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = ss.wRecipientAgentCodeIn
                                         FOR
                                           XML RAW('Record') ,
                                               ROOT('DataSet')
                                         );
					
                    EXEC spa.SetGift @sXMLeGift, -- xml
                        @pMainCompNo , -- int
                        @pTestMode = 0, -- int
                        @pNonceToken = '', -- varchar(64)
                        @pReturnResultSet = 'N', -- char(1)
                        @pErrCode = 0, -- int
                        @pErrMsg = N''; -- nvarchar(200)                    
					----------------------------------

                    UPDATE  ssd_t
                    SET     wStockSalesRid = tmp.wStockSalesRid ,
                            wItemRid = tmp.wItemRid ,
                            wTotalCostHKD = tmp.wTotalCostHKD ,
                            wTotalPriceHKD = tmp.wTotalPriceHKD ,
                            wQty = tmp.wQty ,
                            wStatus = tmp.wStatus ,
                            wUpdDt = @sNow ,
                            wUpdBy = tmp.wUpdBy
                    FROM    [dbo].[eStockSalesDtl] ssd_t
                            INNER JOIN #sDataSet_SetStockSalesDtl tmp ON ssd_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';		
					
					--Add eGift record-----------------------
                    SET @sXMLeGift = ( SELECT   @pCompNo AS wCompNo ,
                                                @sCageCodeIn AS wCageCodeIn ,
                                                ss.wSalesDeptCd AS wDeptCd ,
                                                ss.wSalesmanRid AS wStaffRid ,
                                                ss.wRecipientAgentCodeIn AS wAgentCodeIn ,
                                                GETDATE() AS wDate ,
                                                a.wCName AS wRecipient ,
                                                'HKD' AS wCurrCode ,
                                                ss.wSalesTotalPrice * -1 AS wAmount ,
                                                'STOCK_SALES'  AS wType ,
                                                '' AS wSubType ,
                                                '' AS wRemark ,
                                                0 AS wRefBookingRid ,
                                                ss.RowID AS wRefStockSalesRid ,
                                                'A' AS wStatus ,
                                                @sNow AS wCrtDt ,
                                                tmp.wCrtBy AS wCrtBy ,
                                                @sNow AS wUpdDt ,
                                                tmp.wUpdBy AS wUpdBy ,
                                                'I' AS RecordState
                                       FROM     #sDataSet_SetStockSalesDtl tmp
                                                INNER JOIN dbo.eStockSales ss ON tmp.wStockSalesRid = ss.RowID
                                                              AND tmp.RecordState = 'I'
                                                INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = ss.wRecipientAgentCodeIn
                                     FOR
                                       XML RAW('Record') ,
                                           ROOT('DataSet')
                                     );
					
                    EXEC spa.SetGift @sXMLeGift, -- xml
                        @pMainCompNo , -- int
                        @pTestMode = 0, -- int
                        @pNonceToken = '', -- varchar(64)
                        @pReturnResultSet = 'N', -- char(1)
                        @pErrCode = 0, -- int
                        @pErrMsg = N''; -- nvarchar(200)                    
					----------------------------------			
                END;


            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetStockSalesDtl
                        WHERE   RecordState = 'D' )
                BEGIN			
                    UPDATE  ssd_t
                    SET     wStatus = 'T' ,
                            wUpdDt = @sNow
                    FROM    [dbo].[eStockSalesDtl] ssd_t
                            INNER JOIN #sDataSet_SetStockSalesDtl tmp ON ssd_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;          

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
                        ROLLBACK;
                    ELSE
                        COMMIT;
                END;

			-- Return RowID List            
            SELECT  RowID
            FROM    #sDataSet_SetStockSalesDtl;	
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
            SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate != 0
                        ROLLBACK;

                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo,
                        @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                        @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sDataSet_SetStockSalesDtl') IS NOT NULL
            DROP TABLE #sDataSet_SetStockSalesDtl;
    END;