SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaOperateTranBid]
@pAgentCodeInBid varchar(14), @pOperateCompRID bigint, @pOperateTranRID bigint, @pBidRatio numeric(18, 4), @pOperateCompPwd varchar(500), @pRtnCode int = 0 OUTPUT, @pErrMessage nvarchar(200) = '' OUTPUT
WITH EXEC AS CALLER
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
    @sBeginTranCount		INT,
    @sSettingTakeRest		VARCHAR = 'Y',
    @sMultiplyPercentage	NUMERIC(18, 4),
    @sIsOperateCompValid	INT = 0,
    @sRatioOccupied			NUMERIC(18, 4) = 0,
    @sRatioLeft				NUMERIC(18, 4) = 0,
    @sFinalTotalOccupied	NUMERIC(18, 4) = 0,
    @sFinalBidRatio			NUMERIC(18, 4) = 0,
    @sOriginalBidRatio		NUMERIC(18, 4) = -1,
    @sCreditLeft			NUMERIC(18, 4) = 0,
    @sOperateBidPwd			VARCHAR(64),
    
    @sNow					DATETIME2,
    @sCompNo				INT,
    @sOperateRefNo			VARCHAR(20),
    @sCreditRemark			NVARCHAR(500),
    @sOperateCompCreditRID	BIGINT = 0,
    @sPeriodCodeIn			VARCHAR(14),
    @sDate					DATE,
    @sShift					CHAR(1),
    @sCredit				NUMERIC(18, 4),
    @sCreditBal				NUMERIC(18, 4),
	@sCompCredit			numeric(18, 4),
    
    @sIsCheckCredit			CHAR(1) = 'N',
    @sCreditHoldMultiple	NUMERIC(4,2) = 1,

	@sCurrCode				varchar(3),
	@sFxRate				NUMERIC(12, 6)
    
    SELECT @sCompNo = wCompNo FROM eOperateTran WHERE RowID = @pOperateTranRID;
	SELECT @sIsCheckCredit = wValue FROM mSysTable WHERE wItemCode = 'IS_OPERATE_CHECK_CREDIT';
    SELECT @pRtnCode = 0, @pErrMessage = 'OK', @sNow = dbo.fnUTC8Now();

	SELECT 
    	@sIsCheckCredit = CASE WHEN @sIsCheckCredit = 'Y' THEN wIsCheckCredit ELSE @sIsCheckCredit END,
        @sCreditHoldMultiple = moc.wCreditHoldMultiple
	FROM 
    	dbo.mOperateComp moc
	WHERE 
    	moc.RowID = @pOperateCompRID;

    SET @sBeginTranCount = @@TRANCOUNT;

	--SELECT @sCurrCode = eotd.wCapitalCurrCode, @sFxRate = mcp.wFxRate
	--FROM dbo.eOperateTran eot
	--LEFT JOIN dbo.eOperateTranDtl eotd
	--	ON eot.RowID = eotd.wOperateTranRID
	--		AND eot.wLastSeqNo = eotd.wSeqNo
	--		AND eotd.wStatusOperate NOT IN ('4', '9')
	--LEFT JOIN (
	--		SELECT *
	--		FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
	--		) mcp
	--		ON eotd.wCapitalCurrCode = mcp.wCurr
	--WHERE eot.RowID = @pOperateTranRID

    BEGIN TRY
        SELECT
               @sIsOperateCompValid = COUNT(*)
        FROM mOperateComp oc
        WHERE oc.RowID = @pOperateCompRID
          AND oc.wStatus = 'O'
        IF @sIsOperateCompValid = 0
            BEGIN
                SET @pRtnCode = 1
                SET @pErrMessage = N'營運公司不存在'
                RAISERROR (@pErrMessage, 11, 1)
            END

        SELECT
               @sMultiplyPercentage = wMutiplyPercentage
        FROM eOperateTran
        WHERE RowID = @pOperateTranRID
          AND wStatus = '1'
          AND (wIsAllowSubmitRatio = 'Y' OR ISNULL(wRefNoOutside, '') != '')
        
        IF @sMultiplyPercentage IS NULL
            BEGIN
                SET @pRtnCode = 2
                SET @pErrMessage = N'營運編號不存在'
                RAISERROR (@pErrMessage, 11, 1)
            END
	   --SELECT
    --           @sOperateBidPwd = wOperateBidPwd
    --    FROM mAgent 
    --    WHERE wType = 'AGENT' AND wStatus = 'A' and wagentcodeIn = @pAgentCodeInBid

    --    IF @sOperateBidPwd <> @pOperateCompPwd
    --        BEGIN
    --            SET @pRtnCode = 3
    --            SET @pErrMessage = N'掛貨密碼不正確'
    --            RAISERROR (@pErrMessage, 11, 1)
    --        END

        SELECT
               @sSettingTakeRest = oc.wAppBidTakeRest
        FROM mOperateComp oc
        WHERE RowID = @pOperateCompRID

        BEGIN TRAN
        -- 扣減自己以外食左既貨
        SELECT
               @sRatioOccupied = SUM(wRatio)
        FROM eOperateTranComp
        WHERE wOperateTranRID = @pOperateTranRID
          AND (wOperateCompRID != @pOperateCompRID OR wFromApp != 1)
        SET @sRatioLeft = @sMultiplyPercentage - @sRatioOccupied;

        -- 唔夠貨
        IF @sRatioLeft < @pBidRatio
            BEGIN
                IF @sSettingTakeRest = 'Y'
                    BEGIN
                        -- 要餘下 -> @sRatioLeft
                        SET @sFinalBidRatio = @sRatioLeft;
                    END
                ELSE
                    BEGIN
                        -- 唔要餘下 -> 0
                        SET @sFinalBidRatio = 0;
                    END
            END
        ELSE
            BEGIN
                SET @sFinalBidRatio = @pBidRatio;
            END

        IF @sFinalBidRatio >= 0
            BEGIN
            	SELECT @sDate = wDate, @sShift = wShift FROM eCompShift cs WHERE wCompNo = @sCompNo AND cs.wComplete = 0
            	SELECT @sPeriodCodeIn = wPeriodCodeIn FROM mSettlePeriod sp WHERE sp.wCompNo = @sCompNo AND @sDate BETWEEN sp.wStartDate AND sp.wEndDate
            
                SELECT
                	@sOriginalBidRatio = wRatio
                FROM eOperateTranComp
                WHERE wOperateTranRID = @pOperateTranRID
                  AND wOperateCompRID = @pOperateCompRID
				  AND wFromApp = 1
                IF @sOriginalBidRatio != -1 BEGIN
                	-- UPDATE
                    UPDATE eOperateTranComp
                       SET
                            wRatio = @sFinalBidRatio,
                            wAgentCodeInBid = @pAgentCodeInBid,
                            wFromApp = 1,
                            wUpdDt = @sNow
                        WHERE
                              wOperateTranRID = @pOperateTranRID
                          AND wOperateCompRID = @pOperateCompRID
                          AND wFromApp = 1
				END
                ELSE
                    BEGIN
                        -- INSERT
                        INSERT INTO eOperateTranComp (
                                    wOperateTranRID,
                                    wOperateCompRID,
                                    wAgentCodeInBid,
                                    wRatio,
                                    wCommRate,
                                    wFromApp,
                                    wUpdBy,
                                    wUpdDt)
                        VALUES (@pOperateTranRID, @pOperateCompRID, @pAgentCodeInBid, @sFinalBidRatio, 2.4, 1, 0, @sNow)
                        
                        -- COMP CREDIT
                        SET @sOriginalBidRatio = 0;                       
                    END
                
    			-- COMP CREDIT ------------------------------------------------------------------------------- 
				SELECT 
                	@sOperateRefNo = wRefNo, 
                    @sCredit = -1 * ((@sFinalBidRatio - @sOriginalBidRatio) / 100) * op.wCapitalHKD * @sCreditHoldMultiple
                FROM 
                	eOperateTran op WHERE op.RowID = @pOperateTranRID
                    
				SET @sCreditBal = @sCredit + ISNULL((SELECT TOP 1 wCreditBal FROM eOperateCompCredit WHERE wOperateCompRID = @pOperateCompRID AND wSTatus = 'O'), 0)
				SET @sCompCredit = (SELECT TOP 1 wCredit FROM mOperateComp WHERE RowID = @pOperateCompRID) --營運公司保証金
                
				IF @sIsCheckCredit = 'Y' AND (@sCreditBal + @sCompCredit) < 0 BEGIN
	                SET @pRtnCode = 4
    	            SET @pErrMessage = N'信用額不足'
        	        RAISERROR (@pErrMessage, 11, 1)
        		END
                
				SET @sCreditRemark = CONCAT(N'應用程式投注 ', @sOperateRefNo, N', 由', FORMAT(@sOriginalBidRatio, '0'), N'% 改為 ' , FORMAT(@sFinalBidRatio, '0'), '%');
				UPDATE eOperateCompCredit SET wStatus = 'C' WHERE wOperateCompRID = @pOperateCompRID AND wStatus = 'O'
				EXEC spaGetRowID @sCompNo, 'eOperateCompCredit', 1, @sOperateCompCreditRID OUTPUT;
                
                INSERT INTO 
					eOperateCompCredit(RowID, wOperateTranRID, wOperateCompRID, wPeriodCodeIn, wDate, wCurDateTime, wCredit, wCreditBal, wStatus, wCurrCode, wFxRate, wCreditHKD, wCreditBalHKD, wUpdBy, wUpdDt, wRemark)
				VALUES
					(@sOperateCompCreditRID, @pOperateTranRID, @pOperateCompRID, @sPeriodCodeIn, @sDate, @sNow, @sCredit, @sCreditBal, 'O', 'HKD', '1', @sCredit, @sCreditBal, 0, @sNow, @sCreditRemark);
                    
				SELECT
                	@sCreditLeft = oc.wCredit + @sCreditBal
                FROM
                	mOperateComp oc 
                WHERE
                	RowID = @pOperateCompRID
    			-- END COMP CREDIT ---------------------------------------------------------------------------


                SELECT
                       @sFinalTotalOccupied = SUM(wRatio)
                FROM eOperateTranComp
                WHERE wOperateTranRID = @pOperateTranRID
                UPDATE eOperateTran
                SET
                    wOccupiedPercentage = @sFinalTotalOccupied,
                    wLastSubmitRatioDt = GETDATE(),
                    wUpdDt = GETDATE()
                WHERE
                      RowID = @pOperateTranRID
            END
        COMMIT
    END TRY
    BEGIN CATCH
        DECLARE @error INT, @message NVARCHAR(4000), @xstate INT;
        SELECT
               @error = ERROR_NUMBER(),
               @message = ERROR_MESSAGE(),
               @xstate = XACT_STATE();

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate = 1
                OR @xstate = -1
                    BEGIN
                        ROLLBACK;
                    END
                ELSE
                    BEGIN
                        RAISERROR (@message, 11, 1);
                    END
            END
        ELSE
            BEGIN
                RAISERROR (@message, 11, 1);
            END

        DECLARE
        @vLogInfo 			NVARCHAR(MAX),
        @vProc				NVARCHAR(200),
        @vApiRtnCode		INT,
        @vApiLogRtnErrMsg	NVARCHAR(MAX)

        --set @vLogInfo = CAST(@pVwRollTranDtlXML AS NVARCHAR(MAX));
        SELECT
               @vProc = OBJECT_NAME(@@procid)
        SET @pRtnCode = ISNULL(@pRtnCode, -1);
        EXEC spa.WriteErrorLog 0, 0, @vProc, @vLogInfo, @vApiRtnCode OUTPUT, @vApiLogRtnErrMsg OUTPUT
        
        SET @sFinalBidRatio = ISNULL((
		SELECT 
        	wRatio
		FROM 
        	dbo.eOperateTranComp
		WHERE 
        	wOperateTranRID = @pOperateTranRID
		AND 
        	wOperateCompRID = @pOperateCompRID
		AND 
        	wFromApp = 1
        ), 0)
    END CATCH
    
    SELECT
		wFinalBidRatio = @sFinalBidRatio,
		wRatioLeft = @sRatioLeft - @sFinalBidRatio,
		wCreditLeft = @sCreditLeft
END
GO
