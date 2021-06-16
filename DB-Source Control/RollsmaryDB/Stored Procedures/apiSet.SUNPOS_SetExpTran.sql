SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNPOS_SetExpTran]
(
	/*	
		DECLARE @sErrCode_In INT,
				@sErrMsg_In NVARCHAR(200);
		EXEC apiSet.SUNPOS_SetExpTran @pAgentCodeIn = '1000010266',                  -- varchar(14)
									  @pRequestAgentCodeIn = '1000010266',           -- varchar(14)
									  @pExpType = 'I',                      -- varchar(50)
									  @pCurrCode = 'HKD',                     -- varchar(3)
									  @pAmount = 10,                     -- numeric(18, 4)
									  @pRemark = N'AppleStore Brian',                      -- nvarchar(500)
									  @pExpLocation = N'12',                 -- nvarchar(20)
									  @pCardNo = '',                       -- varchar(16)
									  @pAgentCodeIn_Auth = '',
									  @pLocation = 'macau',
									  @pErrCode_In = @sErrCode_In OUTPUT, -- int
									  @pErrMsg_In = @sErrMsg_In OUTPUT    -- nvarchar(200)

		SELECT @sErrCode_In, @sErrMsg_In

		--2020-08-10 OP#39218, 新會籍SunPos API修改
		--2021-02-26 OP#42671, 戶口卡消費及部門功能解除不活躍限制 
	*/
    @pAgentCodeIn VARCHAR(14),
    @pRequestAgentCodeIn VARCHAR(14),
    @pExpType VARCHAR(50),
    @pCurrCode VARCHAR(3),
    @pAmount NUMERIC(18, 4),
    @pRemark NVARCHAR(500),
    @pExpLocation NVARCHAR(20) = '',
    @pCardNo VARCHAR(16) = '',
	@pAgentCodeIn_Auth VARCHAR(14),
	@pLocation VARCHAR(50),
    @pErrCode_In INT = 0 OUTPUT,
    @pErrMsg_In NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'eExpTran';

    --for error logging
    DECLARE @sErrorNum INT,
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
            @sLogXML XML,
            @sErrMsg NVARCHAR(MAX);

    SET @sProcedureName = OBJECT_NAME(@@PROCID);
    SELECT @sLogXML =
    (
        SELECT pAgentCodeIn = @pAgentCodeIn,
               pRequestAgentCodeIn = @pRequestAgentCodeIn,
               pExpType = @pExpType,
               pCurrCode = @pCurrCode,
               pAmount = @pAmount,
               pRemark = @pRemark,
               pExpLocation = @pExpLocation,
               pCardNo = @pCardNo,
               pErrCode_In = @pErrCode_In,
               pErrMsg_In = @pErrMsg_In
        FOR XML RAW('Record'), ROOT('DataSet')
    );


    DECLARE @sXML XML,
            @sNonceToken VARCHAR(64) = '',
            @sCardCodeIn NVARCHAR(14),
            @sCompNo INT,
            @sShift CHAR(1),
            @sCageCodeIn VARCHAR(14),
            @sPeriodCodeIn VARCHAR(14),
            @sQuota NUMERIC(16, 4), --
            @sYear VARCHAR(4),
            @sMonth VARCHAR(2),
			@sYearMth VARCHAR(6),
            @sCreditAmt NUMERIC(18, 4),
            @sTempCreditAmt NUMERIC(18, 4),
            @sHoldCommAmt NUMERIC(18, 4),
            @sConvertedAmount NUMERIC(18, 4),
            @sPoint NUMERIC(18, 4);

    DECLARE @sReturn TABLE
    (
        RowID BIGINT
    );

    /* dbml */
	IF 1 = 0
	BEGIN
		SELECT * FROM @sReturn; RETURN 
	END;
    /* dbml end */

    --check if agent exists
    IF
    (
        SELECT COUNT(*)
        FROM dbo.mAgent
        WHERE wAgentCodeIn = @pAgentCodeIn
              AND wType IN ( 'AGENT' )
			  --2021-02-26 OP#42671, 戶口卡消費及部門功能解除不活躍限制 
              --AND wStatus = 'A'
			  AND (wStatus = 'A' OR wStatus = 'I')
    ) = 0
    BEGIN
        SET @pErrCode_In = 10019001;
        SET @pErrMsg_In = 'Agent number not exists';
        GOTO ERRHANDLE;
    END;

	IF ISNULL(@pAgentCodeIn_Auth,'') <> '' AND 
	   NOT EXISTS (SELECT RowID 
				   FROM dbo.mAgent ma WITH (NOLOCK) 
				   WHERE ma.wAgentCodeIn = @pAgentCodeIn_Auth AND 
						 --2021-02-26 OP#42671, 戶口卡消費及部門功能解除不活躍限制 
					     --ma.wStatus = 'A' AND 
						 (wStatus = 'A' OR wStatus = 'I') AND
						 ma.wType = 'AUTH')
	BEGIN
		SET @pErrCode_In = 10017003;
		SET @pErrMsg_In = N'Authorized Agent Not Found';
		GOTO ERRHANDLE;    
	END

	--check if agent cf inactive (合資不活躍)
	--IF
	--(
	--	SELECT COUNT(*)
	--	FROM RollsMary.dbo.mAgentIdentity mai 
	--	WHERE mai.wType =  'CF_INACTIVE' AND 
	--		mai.wValue = 'Y' AND
	--		(mai.wAgentCodeIn = @pAgentCodeIn_Auth OR mai.wAgentCodeIn = @pAgentCodeIn)
	--) = 0
	--BEGIN
	--	SET @pErrCode_In = 10019001;
	--	SET @pErrMsg_In = 'Agent or Auth inactive';
	--	GOTO ERRHANDLE;
	--END;

	IF ISNULL(@pAgentCodeIn_Auth,'') <> '' AND 
	   NOT EXISTS (SELECT ag.RowID 
				   FROM dbo.mAgent ag WITH (NOLOCK) 
				   INNER join dbo.mAgent auth WITH (NOLOCK) on auth.wUpLvlAgentCodeIn = ag.wAgentCodeIn
				   WHERE ag.wAgentCodeIn = @pAgentCodeIn AND 
						 ag.wType='AGENT' AND 
						 ag.wStatus='A' AND
					     auth.wAgentCodeIn = @pAgentCodeIn_Auth AND
						 auth.wType='AUTH' AND 
						 auth.wStatus='A')
	BEGIN
		SET @pErrCode_In = 10017004;
		SET @pErrMsg_In = N'No relation between Agent and Authorizer';
		GOTO ERRHANDLE;   
	END	

	IF ISNULL(@pLocation,'') = ''
	BEGIN
		SET @pErrCode_In = 30003010;
        SET @pErrMsg_In = 'ERR_LOCATION_MISSING';
        GOTO ERRHANDLE;
	END

	IF NOT EXISTS(SELECT 1 FROM dbo.mCompany WHERE wLocation = @pLocation AND wStatus = 'A')
	BEGIN
		SET @pErrCode_In = 30003011;
        SET @pErrMsg_In = 'ERR_LOCATION_NOT_FOUND';
        GOTO ERRHANDLE;
	END

	IF NOT EXISTS(SELECT 1 FROM dbo.mCompany WHERE wLocation = @pLocation AND wCurrCode = @pCurrCode AND wStatus = 'A')
	BEGIN
		SET @pErrCode_In = 30003012;
        SET @pErrMsg_In = 'ERR_LOCATION_AND_CURRCODE_NOT_MATCH';
        GOTO ERRHANDLE;
	END

    --check if the card exists
    --IF
    --(
    --    SELECT COUNT(*)
    --    FROM mAgentCard
    --    WHERE wAgentCodeIn = @pAgentCodeIn
    --          AND wCardNo = @pCardNo
    --          AND wStatus = 'A'
    --) = 0
    --BEGIN
    --    SET @pErrCode_In = 10019002;
    --    SET @pErrMsg_In = 'Invalid card';
    --    GOTO ERRHANDLE;
    --END;


    SELECT @sYear = FORMAT(SYSDATETIME(),'yyyy'),
           @sMonth = FORMAT(SYSDATETIME(),'MM');

    --SELECT @sCreditAmt = cd.wCreditAmt,
    --       @sTempCreditAmt = acct.wCreditAmt
    --FROM mAgentCard cd
    --    LEFT JOIN eAgentCardCreditTran acct
    --        ON acct.wCardCodeIn = cd.wCardCodeIn
    --           AND acct.wYear = @sYear
    --           AND acct.wMonth = @sMonth
    --WHERE cd.wAgentCodeIn = @pAgentCodeIn
    --      AND cd.wCardNo = @pCardNo;

    SELECT @sConvertedAmount = @pAmount * wFxRate
    FROM dbo.fnGetCurrListByDate(@pCurrCode, 'HKD', SYSDATETIME());

    SELECT @sHoldCommAmt = SUM(wAmountHKD)
    FROM dbo.mAgentIOU
    WHERE wRollSource = 'HOLD_COMM'
          AND wAgentCodeIn = @pAgentCodeIn;

    DECLARE @return_value INT,
            @pXML XML,
            @pRtnCode INT,
            @pErrMessage NVARCHAR(2000),
            @sDocHandle INT;

    SELECT @pXML = N'';
    SELECT @pRtnCode = 0;
    SELECT @pErrMessage = N'';
	SELECT @sYearMth=CONCAT(@sYear, @sMonth)

    EXEC @return_value = [spq].[GetAgentPointExpSummary] @pYearMth = @sYearMth ,
                                                         @pAgentCodeIn = @pAgentCodeIn,
                                                         @pLineGrp = N' ',
                                                         @pXML = @pXML OUTPUT,
                                                         @pRtnCode = @pRtnCode OUTPUT,
                                                         @pErrMessage = @pErrMessage OUTPUT;

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    ------------------------------------------- Get Data from XML--------------------------------------------------

    SELECT *
    INTO #GetAgentPointExp_V2Result
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wAgentCodeIn VARCHAR(14),
            wCurrCode VARCHAR(3),
            wPoint_Share DECIMAL(18, 4),
            wPoint_ShareHKD DECIMAL(18, 4),
            wPoint_NonShare DECIMAL(18, 4),
            wPoint_NonShareHKD DECIMAL(18, 4)
        );

    SELECT @sPoint = SUM(wPoint_ShareHKD) + SUM(wPoint_NonShareHKD)
    FROM #GetAgentPointExp_V2Result;

	--SELECT @sPoint;

    IF (UPPER(@pExpType) = 'I')
    BEGIN
        --卡內消費 : 積分餘額+佣金折算為港幣*0.9– hold佣出M – hold佣(其他情況) 
        SET @sQuota = ISNULL(@sPoint, 0)-ISNULL(@sHoldCommAmt, 0) 
    END;
    ELSE IF (UPPER(@pExpType) = 'O')
    BEGIN
        --卡外消費 ; 積分餘額*0.8+佣金折算為港幣*0.9– hold佣出M – hold佣(其他情況)
        SET @sQuota = ISNULL(@sPoint, 0)*0.8-ISNULL(@sHoldCommAmt, 0)
    END;
    ELSE
    BEGIN
        SET @pErrCode_In = 10019003;
        SET @pErrMsg_In = 'Invalid ExpType.';
        GOTO ERRHANDLE;
    END;

    IF (@sQuota < @sConvertedAmount)
    BEGIN
        SET @pErrCode_In = 10019004;
        SET @pErrMsg_In = N'Not enough credit';
        INSERT INTO @sReturn
        (
            RowID
        )
        VALUES
        (0  );
    END;
    ELSE
    BEGIN
        -- retrieve wCardCodeIn with CardNo
        SELECT @sCardCodeIn = wCardCodeIn
        FROM dbo.mAgentCard
        WHERE wCardNo = @pCardNo;

		SELECT TOP 1 @sCompNo = mc.wCompNo
		FROM dbo.mCompany mc
		WHERE mc.wLocation = @pLocation AND
			  mc.wCurrCode = @pCurrCode AND
		      mc.wStatus = 'A'

		SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn
		FROM dbo.mCage mc
		WHERE mc.wCompNo = @sCompNo

        SELECT @sShift = wShift
        FROM dbo.eCompShift
        WHERE wCompNo = @sCompNo
			  AND wCageCodeIn = @sCageCodeIn
              AND wComplete = 0;

        SELECT @sPeriodCodeIn = wPeriodCodeIn
        FROM dbo.mSettlePeriod
        WHERE wCompNo = @sCompNo
			  AND wCageCodeIn = @sCageCodeIn
              AND SYSDATETIME()
              BETWEEN wStartDateTime AND wEndDateTime;

        SELECT @sXML =
        (
            SELECT RowID = 0,
                   wCompNo = @sCompNo,             
                   wCageCodeIn = @sCageCodeIn,     
                   wTranNo = NULL,
                   wDate = dbo.fnUTC8Now(),
                   wCurDateTime = dbo.fnUTC8Now(), 
                   wShift = @sShift,
                   wAgentCodeIn = @pAgentCodeIn,
				   wAgentCodeIn_Auth = @pAgentCodeIn_Auth,
                   wRequestAgentCodeIn = @pRequestAgentCodeIn,
                   wCardCodeIn = @sCardCodeIn,
                   wCustName = '',
                   wShopName = '',
                   wExpTypeCode = 'OTHER',
                   wExpTargetCode = '',
                   wExpCode = '',
                   wExpSubCode1 = '',
                   wCurCode = @pCurrCode,
                   wRoomNo = '',
                   wRoomCfmCode = '',
                   wRoomBookDt = NULL,
                   wRoomCheckInDt = NULL,
                   wRoomDeptDt = NULL,
                   wNight = 0,
                   wUnit = 1,
                   wPrice = @pAmount,
                   wRoomExpAmt = 0,
                   wAmount = @pAmount,
                   wExpLocation = @pExpLocation,
                   wVoucherNo = NULL,
                   wVoucherDt = NULL,
                   wRemark = @pRemark,
                   wPeriodCodeIn = @sPeriodCodeIn,
                   wExpType = CASE
                                  WHEN UPPER(@pExpType) = 'O' THEN
                                      'E'
                                  ELSE
                                      UPPER(@pExpType)
                              END,
                   wExpGroup = 'SUNPOS',
                   wDedcutType = '',
                   wPrtPage = 0,
                   wPrtRow = 0,
                   wTotSetAmt = 0,
                   wUpdBy = 0,
                   wUpdDt = dbo.fnUTC8Now(),
                   wRefRid = 0,
                   wReferId = NULL,
                   wExpSite = '',
                   wReferUpdBy = '',
                   wEliteCodeIn = '',
                   wSettleInstantTranNo = '',
                   wIsAdj = 'N',
                   wDeductType = '',
                   wForeignTranRefNo = '',
                   wFxRateHKD = NULL,
                   wFxRateRMB = NULL,
                   wExpDesc = N'',                 
                   wExtUpdBy = '',
                   wAmountActual_CRM = NULL,
                   wInvoiceDateTime_CRM = NULL,
                   wCardNo_CRM = '',
                   wAuthorizer_CRM = '',
                   wExpCategory = 'OTHER',
                   wIsDeposit = 'N',
                   wIsDepositDone = 'N',
                   wProductCategory = '',
                   wProductDetail = '',
                   wBookingStatus = '',
                   wBookingRid = -1,
                   wBookingActionRid = -1,
                   wIsDepositExposed = 'N'
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        INSERT INTO @sReturn
        (
            RowID
        )
        EXEC [spa].[SetExpTran] @sXML,
                                'I',
                                10,
                                @sNonceToken,
                                @pErrCode_In OUTPUT,
                                @pErrMsg_In OUTPUT;
    END;

    SELECT *
    FROM @sReturn;

    IF OBJECT_ID('tempdb..#GetAgentPointExp_V2Result') IS NOT NULL
        DROP TABLE #GetAgentPointExp_V2Result;

    RETURN;

    ERRHANDLE:
    BEGIN
        SET @sErrMsg = CONVERT(NVARCHAR(MAX), @sLogXML);

        SET @sErrMsg
            = CONVERT(
                         NVARCHAR(MAX),
                         ('pErrCode_In=' + CAST(@pErrCode_In AS VARCHAR) + ', pErrMsg_In=' + @pErrMsg_In + ', '
                          + @sErrMsg
                         )
                     );
        -- Write Log
        EXEC spa.WriteErrorLog-1,
                              -1,
                              @sProcedureName,
                              @sErrMsg,
                              @sRtnCodeLog OUTPUT,
                              @sErrMessageLog OUTPUT;
        INSERT INTO @sReturn
        (
            RowID
        )
        VALUES
        (0  );

        SELECT *
        FROM @sReturn;

        IF OBJECT_ID('tempdb..#GetAgentPointExp_V2Result') IS NOT NULL
            DROP TABLE #GetAgentPointExp_V2Result;
    END;

END;



GO
