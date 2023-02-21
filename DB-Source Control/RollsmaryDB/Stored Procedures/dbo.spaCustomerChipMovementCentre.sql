SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Batch submitted through debugger: SQLQuery20.sql|7|0|C:\Users\rickson\AppData\Local\Temp\~vsCD4F.sql

CREATE PROCEDURE [dbo].[spaCustomerChipMovementCentre] (
    @pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT,
    @pSessionInfo			NVARCHAR(255) = '',
    @pIsReturnUpdatedData	VARCHAR(1) = 'Y',
	@pMainCompNo			INT,
    @pCompNo				INT,
    @pCageCodeIn			varchar(14),			
    @pUserLineGrp			VARCHAR(5),
	@pXMLCustomerChipTran			XML
)
------------------------------------------------------------------------------
-- Created By:	Jay
-- Date: 		2013-08-16
-- Remark: 		All chip withdraw action, All data is new record
------------------------------------------------------------------------------
AS
BEGIN
	SET XACT_ABORT ON; 
	SET NOCOUNT ON;
    SELECT @pRtnCode = -1, @pErrMessage = 'INIT';
/*  
  -- VS EDMX  
    SELECT
	    RowID		= CAST(0 AS	BIGINT),
    	wTable		= CAST('' AS VARCHAR(50)),
        wInputRowID	= CAST(0 AS	BIGINT),
        wCageTotal	= CAST(0 AS	NUMERIC(18, 4)),
        wGrpTotal	= CAST(0 AS	NUMERIC(18, 4)),
        wGrpAllTotal= CAST(0 AS	NUMERIC(18, 4))
    
*/
    DECLARE 
    	@sDocHandleCustomerChipTran	INT,
		@sBeginTranCount			INT
        
        
    CREATE TABLE #rtn (
	    RowID			BIGINT,
    	wTable			VARCHAR(50),
        wInputRowID		BIGINT,
        wCageTotal		NUMERIC(18, 4),
        wGrpTotal		NUMERIC(18, 4),
        wGrpAllTotal	NUMERIC(18, 4)        
    )
	    
    BEGIN TRY

	-- Keep the Last Trancount
	set @sBeginTranCount=@@trancount

    EXEC sp_xml_preparedocument @sDocHandleCustomerChipTran OUTPUT, @pXMLCustomerChipTran

    SELECT
    	*
    INTO
    	#sCustomerChipTran
    FROM OPENXML (@sDocHandleCustomerChipTran, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn varchar(14), wDate DATE, 
        wCurDateTime DATETIME2(7), wShift VARCHAR(1), wOrgDate DATETIME, 
        wCounter VARCHAR(2), wTranType VARCHAR(2), wAgentCodeIn varchar(14), 
		wCurrCode varchar(3),wFxRate NUMERIC(12,6),
        wRefNo NVARCHAR(15), wChipCode varchar(10), 
        wCashChip NUMERIC(18, 4), wNNChip NUMERIC(18, 4), wCashChip_ToNew NUMERIC(18, 4), 
        wNNChip_ToNew NUMERIC(18, 4), wStoreType VARCHAR(10), wType VARCHAR(10), 
        wRemark NVARCHAR(500), wStatus VARCHAR(2), wLastSettleDate DATETIME, 
        wTotSetAmt_Cash NUMERIC(18, 4), wTotSetAmt_NN NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14), 
        wPrtPage INT, wPrtRow INT, wLinkRefNo VARCHAR(15),wMonthlyRowID BIGINT, wGuid VARCHAR(30), 
        wUpdBy BIGINT, wUpdDt DATETIME2(7), wGrpTotAmt_Cash NUMERIC(18, 4), 
        wIsInternal VARCHAR(1),wIsTransfer VARCHAR(1), wIsInterest VARCHAR(1), 
        wInterestYearMth VARCHAR(6), wAuthBy BIGINT, wIOURefNo VARCHAR(15), 
        wGuidType VARCHAR(15), wCustomerRid BIGINT, 
        wSettleInstantTranNo VARCHAR(20)
    )
    
   --For Update Field wDate DateTime Format to Date Format Example: 2014-12-19 10:23:52.500 To 2014-12-19 00:00:00.000(跟eCompShit For 保險用)
   UPDATE chip SET wDate = ecs.wDate
   FROM #sCustomerChipTran chip
   INNER JOIN eCompShift ecs  ON chip.wCompNo = ecs.wCompNo 
   WHERE 
		chip.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, chip.wDate))
	AND 
		chip.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE ecs.wEndDateTime END

    
    --If it is transfer, summation of amount have to be ZERO
    DECLARE	@sChipTranTotalAmount		NUMERIC(18,4)
   
    --Check Chip Balance
    DECLARE @sCntOverWithDraw			INT = 0
	DECLARE @sOverWithDrawAgent	nvarchar(30), @sOverWithDrawCompNo int
	DECLARE @sCashChip			numeric(18,4) =0
	DECLARE @sStoreCashChip		numeric(18,4) =0
	DECLARE @sLocationGrp varchar(15)
		SELECT TOP 1 @sLocationGrp = wLocationGrp FROM #sCustomerChipTran c INNER JOIN mCompany mc ON c.wCompNo  = mc.wCompNo

	-- SELECT * FROM #sChipTran
    ;WITH cteThisTranWithdraw AS (
	    SELECT
    		ct.wCompNo, ct.wCustomerRid, a.wAgentCode_Display,ct.wCurrCode, SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip) AS wCashChip
	    FROM
    		#sCustomerChipTran ct
		INNER JOIN
    		mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wType IN ('AGENT','STORE') AND a.wStoreNegative != 'Y'
		INNER JOIN
        	(SELECT wAgentCodeIn FROM #sCustomerChipTran WHERE wTranType = 'CR' GROUP BY wAgentCodeIn) AS aFil ON aFil.wAgentCodeIn = a.wAgentCodeIn
	    GROUP BY 
    		ct.wCompNo, ct.wCustomerRid, a.wAgentCode_Display, ct.wCurrCode
    )
    
    SELECT top 1
    	@sCntOverWithDraw = 1,
		@sOverWithDrawCompNo = cte.wCompNo,
		@sOverWithDrawAgent = cte.wAgentCode_Display ,
		@sCashChip = ISNULL(cte.wCashChip, 0),
		@sStoreCashChip = ISNULL(mcb.wTelBChip, 0)
    FROM
    	cteThisTranWithdraw cte
    LEFT JOIN
    	mCustomerBal mcb ON cte.wCustomerRid = mcb.wCustomerRID AND cte.wCompNo = mcb.wCompNo and cte.wCurrCode = mcb.wCurrCode
    WHERE
    	ISNULL(cte.wCashChip, 0) + ISNULL(mcb.wTelBChip, 0) < 0

	IF isnull(@sCntOverWithDraw,0) > 0 BEGIN
    	SET @pRtnCode = 4;
        SET @pErrMessage = 'OVER_WITHDRAW ' +convert(nvarchar(10), @sCntOverWithDraw) + ',CompNo:' +convert(nvarchar(5), @sOverWithDrawCompNo) + ','+ isnull(@sOverWithDrawAgent,'')
							+ N',提:'+convert(nvarchar(20), isnull(@sCashChip,0)) + N',存卡:'+convert(nvarchar(20), isnull(@sStoreCashChip,0));
        RAISERROR (@pErrMessage, 11, 1);
    END

	--Perform transaction Insert
	IF @sBeginTranCount = 0
    	BEGIN transaction chipMovement;
    ELSE
    	SAVE transaction chipMovement;
   		
    DECLARE 
       		@sRowID		BIGINT,
            @sNewRowID	BIGINT
        

		Declare @sYearMth varchar(6)
		SET @sYearMth = convert(nvarchar(6), getdate(), 112);
			----GET wFxRate 
			Select wCurr as wCurrCode,wFxRate 
			INTO #CurrPeriodSet
			from 
				dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
	

			-----------------------------
        -- ChipTran
        PRINT 'BEGIN eCustomerChipTran';
		IF (SELECT COUNT(*) FROM #sCustomerChipTran) > 0 BEGIN
        	                
			----UPDATE wFxRate And Amount
			
			UPDATE tChipTran SET wFxRate = cps.wFxRate
			FROM 
			#sCustomerChipTran tChipTran
				inner join 
			#CurrPeriodSet cps on tChipTran.wCurrCode=cps.wCurrCode

			-----------------------------

			DECLARE curTran CURSOR FOR 
				SELECT RowID FROM #sCustomerChipTran ORDER BY RowID
			OPEN curTran 
			FETCH NEXT FROM curTran INTO @sRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
	        	EXEC dbo.spaGetRowID @pMainCompNo, 'eCustomerChipTran', '1', @sNewRowID OUTPUT
				UPDATE #sCustomerChipTran SET RowID = @sNewRowID WHERE RowID = @sRowID
                INSERT INTO #rtn (RowID, wInputRowID, wTable) SELECT @sNewRowID, @sRowID, 'eCustomerChipTran'
    			FETCH NEXT FROM curTran INTO @sRowID
			END 
			CLOSE curTran
			DEALLOCATE curTran
    
			INSERT INTO
    	    	eCustomerChipTran (
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
                    wCounter, wTranType, wAgentCodeIn,wCurrCode,wFxRate,  wRefNo, wChipCode, 
                    wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
                    wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
                    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo,wMonthlyRowID, wGuid, wUpdBy, wUpdDt, 
                    wGrpTotAmt_Cash, wIsInternal,wIsTransfer, wIsInterest, wInterestYearMth, wAuthBy, 
                    wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
                )
        	SELECT 
                	RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, 
                    wCounter, wTranType, wAgentCodeIn, wCurrCode,wFxRate, wRefNo, wChipCode, 
                    wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
                    wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
                    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo,
					CASE WHEN wMonthlyRowID = 0 THEN NULL ELSE wMonthlyRowID END , 
					wGuid, wUpdBy, wUpdDt, 
                    wGrpTotAmt_Cash, wIsInternal,wIsTransfer, wIsInterest, wInterestYearMth, wAuthBy, 
                    wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo
            FROM 
				#sCustomerChipTran
                
            UPDATE
            	r
            SET
            	r.wCageTotal = ct.wTotSetAmt_Cash,
                r.wGrpTotal = ct.wGrpTotAmt_Cash,
                r.wGrpAllTotal = 0
            FROM
            	#rtn r
            INNER JOIN
            	eCustomerChipTran ct ON r.RowID = ct.RowID
            WHERE
            	wTable = 'eCustomerChipTran'            
	    END
		SELECT @pRtnCode = 0, @pErrMessage = '';
        IF @pIsReturnUpdatedData = 'Y' BEGIN
        	SELECT * FROM #rtn;
        END

	IF (@sBeginTranCount = 0)
		COMMIT
		--ROLLBACK

    EXEC sp_xml_removedocument @sDocHandleCustomerChipTran
    
    END TRY
    BEGIN CATCH
ERRORFIND:
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
        		ROLLBACK TRANSACTION chipMovement;
            END
           	RAISERROR (@message, 11, 1);
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @pRtnCode = -1
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
        
	    EXEC sp_xml_removedocument @sDocHandleCustomerChipTran

    END CATCH

	IF OBJECT_ID('tempdb..#rtn') IS NOT NULL
		DROP TABLE #rtn

END
GO
