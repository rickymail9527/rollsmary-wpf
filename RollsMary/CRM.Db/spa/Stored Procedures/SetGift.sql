
CREATE PROCEDURE [spa].[SetGift]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pNonceToken VARCHAR(64) = '' ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
/*
-- Test Call
DECLARE @pErrCode INT ,
    @pErrMsg NVARCHAR(200);
EXEC spa.SetGift @pXML = 
	N'<DataSet><Record RowID="0" wCompNo="10" wCageCodeIn="1000000001" wDeptCd="SEC" wStaffRid="1" wAgentCodeIn="1000010180" wDate="2017-05-01 00:00:00.000000" wRecipient="測試" wCurrCode="HKD" wAmount="23" wType="01" wSubType="0104" wRemark="測試" wRefBookingRid="0" wRefStockSalesRid="0" wStatus="A" wCrtDt="2017-05-29 16:28:13.681430" wCrtBy="1000002505" wUpdDt="2017-05-29 16:28:13.682430" wUpdBy="1000002505" wBookingRefNo=""/></DataSet>', -- xml
    @pMainCompNo = 10, -- int
    @pTestMode = 0, -- int
    @pNonceToken = '', -- varchar(64)
    @pReturnResultSet = 'Y', -- char(1)
    @pErrCode = @pErrCode OUTPUT, -- int
    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
SELECT @pErrCode, @pErrMsg
--
*/
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		-- FOR DBML
		--SELECT  
		--	RowID = CAST(0 AS BIGINT)
		--RETURN;
		-- 

        DECLARE @sThisTableName VARCHAR(50) = 'eGift' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sNow DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetGift
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
         RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDeptCd VARCHAR(30), wStaffRid BIGINT, 
		 wAgentCodeIn VARCHAR(14), wDate DATE, wRecipient NVARCHAR(50), wCurrCode VARCHAR(6), 
		 wAmount NUMERIC(18, 4), wType VARCHAR(30), wSubType VARCHAR(30), wRemark NVARCHAR(500), 
		 wRefBookingRid BIGINT, wRefStockSalesRid BIGINT, wStatus CHAR(1), wCrtDt DATETIME2, 
		 wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT, RecordState VARCHAR(1),

		 wBookingRefNo VARCHAR(30)
	); 
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			-- Validate BookingRefNo
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGift tmp
                                LEFT JOIN dbo.eBooking b ON tmp.wBookingRefNo = b.wRefNo
                        WHERE   tmp.wBookingRefNo != ''
                                AND b.RowID IS NULL )
                BEGIN
                    THROW 50001, 'Booking reference number not exists', 1;
                END;

			-- Update RefBookingRid
            UPDATE  tmp
            SET     wRefBookingRid = b.RowID
            FROM    #sDataSet_SetGift tmp
                    INNER JOIN dbo.eBooking b ON tmp.wBookingRefNo = b.wRefNo;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGift
                        WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetGift
                    SET     RowID = 0
                    WHERE   RecordState = 'I';
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetGift;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetGift
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spq.GetRowID @pMainCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetGift
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;	

                    INSERT  INTO [dbo].[eGift]
                            ( RowID ,
                              wCompNo ,
                              wCageCodeIn ,
                              wDeptCd ,
                              wStaffRid ,
                              wAgentCodeIn ,
                              wDate ,
                              wRecipient ,
                              wCurrCode ,
                              wAmount ,
                              wType ,
                              wSubType ,
                              wRemark ,
                              wRefBookingRid ,
                              wRefStockSalesRid ,
                              wStatus ,
                              wCrtDt ,
                              wCrtBy ,
                              wUpdDt ,
                              wUpdBy
                            )
                            SELECT  RowID ,
                                    wCompNo ,
                                    wCageCodeIn ,
                                    wDeptCd ,
                                    wStaffRid ,
                                    wAgentCodeIn ,
                                    wDate ,
                                    wRecipient ,
                                    wCurrCode ,
                                    wAmount ,
                                    wType ,
                                    wSubType ,
                                    wRemark ,
                                    wRefBookingRid ,
                                    wRefStockSalesRid ,
                                    wStatus ,
                                    wCrtDt ,
                                    wCrtBy ,
                                    wUpdDt ,
                                    wUpdBy
                            FROM    #sDataSet_SetGift
                            WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGift
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  g_t
                    SET     wCompNo = tmp.wCompNo ,
                            wCageCodeIn = tmp.wCageCodeIn ,
                            wDeptCd = tmp.wDeptCd ,
                            wStaffRid = tmp.wStaffRid ,
                            wAgentCodeIn = tmp.wAgentCodeIn ,
                            wDate = tmp.wDate ,
                            wRecipient = tmp.wRecipient ,
                            wCurrCode = tmp.wCurrCode ,
                            wAmount = tmp.wAmount ,
                            wType = tmp.wType ,
                            wSubType = tmp.wSubType ,
                            wRemark = tmp.wRemark ,
                            wRefBookingRid = tmp.wRefBookingRid ,
                            wRefStockSalesRid = tmp.wRefStockSalesRid ,
                            wStatus = tmp.wStatus ,
                            wCrtDt = tmp.wCrtDt ,
                            wCrtBy = tmp.wCrtBy ,
                            wUpdDt = @sNow ,
                            wUpdBy = tmp.wUpdBy
                    FROM    [dbo].[eGift] g_t
                            INNER JOIN #sDataSet_SetGift tmp ON g_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGift
                        WHERE   RecordState = 'D' )
                BEGIN			
                    UPDATE  g
                    SET     g.wStatus = 'T' ,
                            g.wUpdDt = @sNow ,
                            g.wUpdBy = tmp.wUpdBy
                    FROM    dbo.eGift g
                            INNER JOIN #sDataSet_SetGift tmp ON g.RowID = tmp.RowID;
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
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #sDataSet_SetGift;

        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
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
        IF OBJECT_ID('tempdb..#sDataSet_SetGift') IS NOT NULL
            DROP TABLE #sDataSet_SetGift;
    END;