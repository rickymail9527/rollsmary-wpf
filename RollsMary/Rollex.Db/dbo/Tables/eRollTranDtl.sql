CREATE TABLE [dbo].[eRollTranDtl] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    DEFAULT ('') NOT NULL,
    [wTranNo]              VARCHAR (14)    DEFAULT ('') NOT NULL,
    [wSeqNo]               INT             DEFAULT ((1)) NOT NULL,
    [wDate]                DATE            NULL,
    [wShift]               CHAR (1)        DEFAULT ('') NOT NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wRollDateTime]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCashType]            VARCHAR (5)     DEFAULT ('') NOT NULL,
    [wRolling]             NUMERIC (22, 4) NOT NULL,
    [wDailyBal]            NUMERIC (22, 4) NOT NULL,
    [wMthBal]              NUMERIC (22, 4) NOT NULL,
    [wRemark]              NVARCHAR (100)  DEFAULT ('') NULL,
    [wSetType]             VARCHAR (5)     NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPrtPage]             INT             DEFAULT ((0)) NULL,
    [wPrtRow]              INT             DEFAULT ((0)) NULL,
    [wRollTranBal]         NUMERIC (22, 4) NULL,
    [wIOURefNo]            VARCHAR (50)    NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wYear]                VARCHAR (4)     NULL,
    [wMonth]               VARCHAR (2)     NULL,
    [wAgentCodeIn]         VARCHAR (14)    NULL,
    [wCageDailyBal]        NUMERIC (22, 4) NULL,
    [wCageMthBal]          NUMERIC (22, 4) NULL,
    [wCurrCode]            VARCHAR (3)     CONSTRAINT [DF__eRollTran__wCurr__6FE114AC] DEFAULT ('HKD') NOT NULL,
    [wFxRate]              NUMERIC (12, 6) DEFAULT ((1)) NOT NULL,
    [wIsMthInterestRoll]   CHAR (1)        NULL,
    [wIsLocalCapital]      CHAR (1)        NULL,
    [wAuthBy]              BIGINT          NULL,
    [wFxRateChip]          NUMERIC (12, 6) DEFAULT ((1)) NOT NULL,
    [wRollingHKD]          NUMERIC (22, 4) DEFAULT ((0)) NOT NULL,
    [wTelbSessionID]       VARCHAR (35)    NULL,
    [wRollSource]          VARCHAR (15)    CONSTRAINT [DF_eRollTranDtl_wRollSource] DEFAULT ('') NOT NULL,
    [wGuid]                VARCHAR (30)    DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eRollTranDtl_1] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
);





































GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl13]
    ON [dbo].[eRollTranDtl]([wGuid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl12]
    ON [dbo].[eRollTranDtl]([wAgentCodeIn] ASC)
    INCLUDE([wCompNo], [wDate], [wMonth], [wRolling], [wYear]) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl11]
    ON [dbo].[eRollTranDtl]([wAgentCodeIn] ASC, [wSettleInstantTranNo] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl09]
    ON [dbo].[eRollTranDtl]([wCompNo] ASC, [wSetType] ASC, [wUpdDt] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl06]
    ON [dbo].[eRollTranDtl]([wDate] ASC)
    INCLUDE([RowID], [wCompNo], [wTranNo], [wFxRate], [wFxRateChip]);


GO
CREATE CLUSTERED INDEX [PI_eRollTranDtl05]
    ON [dbo].[eRollTranDtl]([wTranNo] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl04]
    ON [dbo].[eRollTranDtl]([wPeriodCodeIn] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl03]
    ON [dbo].[eRollTranDtl]([wDate] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl02]
    ON [dbo].[eRollTranDtl]([wCompNo] ASC, [wPeriodCodeIn] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl01]
    ON [dbo].[eRollTranDtl]([wCompNo] ASC, [wDate] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treRollTranDtlStaging] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = dbo.fnUTC8Now();
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipStaging' BEGIN
		BEGIN TRY
        	-- In case header missing when delete records --------------
            IF EXISTS(SELECT 1 FROM deleted d LEFT JOIN eRollTran rt ON d.wTranNo = rt.wTranNo WHERE rt.RowID IS NULL) BEGIN
            	-- Use Recal 
                DECLARE @sRecalAgentCodeIn VARCHAR(14) = ''
                DECLARE @sRecalYearMth CHAR(6) = ''
                DECLARE @sRecalCompNo int = 0
                DECLARE @sRecalCageCodeIn VARCHAR(14) = ''
                DECLARE @sCntAgentCodeIn INT, @sCntYearMth INT, @sCntCompNo INT, @sCntCageCodeIn INT
                
				SELECT 
                	@sCntAgentCodeIn = COUNT(DISTINCT wAgentCodeIn),
                    @sCntYearMth = COUNT(DISTINCT CONCAT(wYear, wMonth)),
                    @sCntCompNo = COUNT(DISTINCT wCompNo),
                    @sCntCageCodeIn = COUNT(DISTINCT wCageCodeIn)
                FROM
    	        	deleted
                    
                IF @sCntAgentCodeIn = 1
                	SELECT @sRecalAgentCodeIn = wAgentCodeIn FROM deleted
                IF @sCntYearMth = 1
                	SELECT @sRecalYearMth = CONCAT(wYear, wMonth) FROM deleted
                IF @sCntCompNo = 1
                	SELECT @sRecalCompNo = wCompNo FROM deleted
                IF @sCntCageCodeIn = 1
                	SELECT @sRecalCageCodeIn = wCageCodeIn FROM deleted
                
				EXEC util.RecalAgentBalRollingMth 
					@pAgentCodeIn = @sRecalAgentCodeIn,
					@pYearMth = @sRecalYearMth,
					@pCompNo = @sRecalCompNo,
					@pCageCodeIn = @sRecalCageCodeIn,
					@pUpdate = 'Y',
					@pReturnDiffRecord = 'N'

                RETURN;
            END            
            -- END In case header missing when delete records --------------
        
			DECLARE	@sAgentBalRollingMth TABLE (
				wYearMth varchar(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode varchar(3),
				wRolling numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKey numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKeyHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosed numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosedHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettled numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wCageCodeIn VARCHAR(14)
			)
			
			DECLARE	@sAgentBalRollingMthSum TABLE (
				wYearMth varchar(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode varchar(3),
				wRolling numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKey numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKeyHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosed numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosedHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettled numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wCageCodeIn VARCHAR(14)
			)
			
			DECLARE 
				@sActionType		CHAR(1),
				@sRowID				BIGINT = 0,
				@sTranNo			VARCHAR(14),
				@sTotRollingAmt		DECIMAL(18, 4)
					
			IF EXISTS(SELECT * FROM inserted) BEGIN
				SET @sActionType = 'i';

				
				INSERT INTO @sAgentBalRollingMth 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rtdI.wCompNo,
					rtdI.wCurrCode,
					wRolling = ISNULL(SUM(rtdI.wRolling), 0),
					wRollingHKD = ISNULL(SUM(rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip), 0),
					wRollingKey = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingKeyHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingClosed = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingClosedHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettled = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledHKD = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingBPlay = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingBPlayHKD = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettledBPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					rtdI.wCageCodeIn
				FROM
					inserted rtdI 
				LEFT JOIN
					eRollTran rt ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rtdI.wCompNo, rtdI.wCurrCode, rtdI.wCageCodeIn

				----------------------------------------
				--Start update Telebet point settle type OP#4626
				SELECT 
					@sTranNo = rtd.wTranNo,
					@sTotRollingAmt = SUM(rtd.wRolling)
				FROM
					inserted i
				INNER JOIN
					eRollTranDtl rtd WITH (NOLOCK) ON i.wTranNo = rtd.wTranNo
				GROUP BY
					rtd.wTranNo

				UPDATE ert
				SET ert.wPointSettleType = (CASE WHEN ert.wShowType = '' AND (ISNULL(ert.wTelbSessionID, 0) <> 0) AND ert.wIsSCGunner = 'Y' AND @sTotRollingAmt BETWEEN 0 AND 200000 THEN 'NONE' ELSE '' END)
				FROM dbo.eRollTran ert
				WHERE wTranNo = @sTranNo
			END
			
			IF EXISTS(SELECT * FROM deleted) BEGIN
				IF @sActionType = 'i'
					SET @sActionType = 'u'
				ELSE
					SET @sActionType = 'd'
					
				INSERT INTO @sAgentBalRollingMth 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rt.wCompNo,
					rt.wCurrCode,
					wRolling = -1 * ISNULL(SUM(rtdI.wRolling), 0),
					wRollingHKD = -1 * ISNULL(SUM(rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip), 0),
					wRollingKey = -1 * ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingKeyHKD = -1 * ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingClosed = -1 * ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingClosedHKD = -1 * ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettled = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledHKD = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingBPlay = -1 * ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingBPlayHKD = -1 * ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettledBPlay = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledBPlayHKD = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					rtdI.wCageCodeIn
				FROM
					deleted rtdI 
				LEFT JOIN
					eRollTran rt ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rt.wCompNo, rt.wCurrCode, rtdI.wCageCodeIn
			END
			
			INSERT INTO
				@sAgentBalRollingMthSum 
				(wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, 
                wRollingClosed, wRollingClosedHKD, wRollingInstantSettled, wRollingInstantSettledHKD, 
                wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
			SELECT
				 wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				 SUM(ISNULL(wRolling, 0)), SUM(ISNULL(wRollingHKD, 0)), SUM(ISNULL(wRollingKey, 0)), SUM(ISNULL(wRollingKeyHKD, 0)), 
                 SUM(ISNULL(wRollingClosed, 0)), SUM(ISNULL(wRollingClosedHKD, 0)), SUM(ISNULL(wRollingInstantSettled, 0)), SUM(ISNULL(wRollingInstantSettledHKD, 0)), 
                 SUM(ISNULL(wRollingBPlay, 0)), SUM(ISNULL(wRollingBPlayHKD, 0)), SUM(ISNULL(wRollingInstantSettledBPlay, 0)), SUM(ISNULL(wRollingInstantSettledBPlayHKD, 0)), wCageCodeIn
			FROM
				@sAgentBalRollingMth
			GROUP BY
				wAgentCodeIn, wYearMth, wCompNo, wCurrCode, wCageCodeIn

			

			-- Ensure mAgentBalRollingMth has all records before update
			INSERT INTO
				mAgentBalRollingMth (wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wCageCodeIn)
			SELECT
				tmp.wYearMth, tmp.wAgentCodeIn, tmp.wCompNo, tmp.wCurrCode, tmp.wCageCodeIn
			FROM
				@sAgentBalRollingMthSum tmp
			LEFT JOIN
				mAgentBalRollingMth abrm ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND abrm.wCageCodeIn = tmp.wCageCodeIn
			WHERE
				abrm.wYearMth IS NULL
				
			-- UPDATE mAgentBalRollingMth value
			IF EXISTS(
				SELECT 1 FROM @sAgentBalRollingMthSum 
				WHERE 
					wRolling != 0 OR wRollingHKD != 0 OR wRollingKey != 0 OR wRollingKeyHKD != 0 OR 
					wRollingClosed != 0 OR wRollingClosedHKD != 0 OR wRollingInstantSettled != 0 OR wRollingInstantSettledHKD != 0 OR 
					wRollingBPlay != 0 OR wRollingBPlayHKD != 0 OR wRollingInstantSettledBPlay != 0 OR wRollingInstantSettledBPlayHKD != 0) BEGIN
				UPDATE
					abrm
				SET
					wRolling = abrm.wRolling + tmp.wRolling, 
					wRollingHKD = abrm.wRollingHKD + tmp.wRollingHKD, 
					wRollingKey = abrm.wRollingKey + tmp.wRollingKey, 
					wRollingKeyHKD = abrm.wRollingKeyHKD + tmp.wRollingKeyHKD, 
					wRollingClosed = abrm.wRollingClosed + tmp.wRollingClosed, 
					wRollingClosedHKD = abrm.wRollingClosedHKD + tmp.wRollingClosedHKD,
					wRollingInstantSettled = abrm.wRollingInstantSettled + tmp.wRollingInstantSettled, 
					wRollingInstantSettledHKD = abrm.wRollingInstantSettledHKD + tmp.wRollingInstantSettledHKD, 
					wRollingBPlay = abrm.wRollingBPlay + tmp.wRollingBPlay, 
					wRollingBPlayHKD = abrm.wRollingBPlayHKD + tmp.wRollingBPlayHKD,
					wRollingInstantSettledBPlay = abrm.wRollingInstantSettledBPlay + tmp.wRollingInstantSettledBPlay, 
					wRollingInstantSettledBPlayHKD = abrm.wRollingInstantSettledBPlayHKD + tmp.wRollingInstantSettledBPlayHKD, 
					wUpdDT = @sNow
				FROM
					mAgentBalRollingMth abrm
				INNER JOIN
					@sAgentBalRollingMthSum tmp ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND tmp.wCageCodeIn = abrm.wCageCodeIn
				END
		END TRY
		BEGIN CATCH
				DECLARE 
					@sErrorNum INT, 
					@sCatchErrorMessage NVARCHAR(4000), 
					@xstate INT,
					@sProcedureName VARCHAR(100),
					@sRtnCodeLog INT,
					@sErrMessageLog NVARCHAR(4000)
				
				SELECT 
					@sErrorNum = ERROR_NUMBER(), 
					@sCatchErrorMessage = ERROR_MESSAGE(), 
					@xstate = XACT_STATE(), 
					@sProcedureName = 'treRollTranDtlStaging'
				
				-- Write Log
				EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
	END
END
GO

CREATE TRIGGER [dbo].[treRollTranDtlLog] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = dbo.fnUTC8Now();
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END