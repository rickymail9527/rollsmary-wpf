CREATE TABLE [dbo].[eRollTran] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             CONSTRAINT [DF__eRollTran__wComp__7B9B496D] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eRollTran__wCage__7041D2B6] DEFAULT ('') NOT NULL,
    [wTranNo]              VARCHAR (14)    CONSTRAINT [DF__eRollTran__wTran__6A88F960] DEFAULT ('') NOT NULL,
    [wDate]                DATE            NOT NULL,
    [wShift]               CHAR (1)        CONSTRAINT [DF__eRollTran__wShif__68A0B0EE] DEFAULT ('') NOT NULL,
    [wInDateTime]          DATETIME2 (7)   CONSTRAINT [DF__eRollTran__wInDa__7D6E8346] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wOutDateTime]         DATETIME2 (7)   NULL,
    [wCounter]             VARCHAR (2)     CONSTRAINT [DF__eRollTran__wCoun__6994D527] DEFAULT ('') NOT NULL,
    [wRollCount]           VARCHAR (2)     CONSTRAINT [DF__eRollTran__wRoll__6E598A44] DEFAULT ('') NOT NULL,
    [wChipCode]            VARCHAR (10)    CONSTRAINT [DF__eRollTran__wChip__6C7141D2] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]         VARCHAR (14)    CONSTRAINT [DF__eRollTran__wAgen__6D65660B] DEFAULT ('') NOT NULL,
    [wCurrCode]            VARCHAR (3)     CONSTRAINT [DF__eRollTran__wCurr__67AC8CB5] DEFAULT ('') NOT NULL,
    [wCardCode]            NVARCHAR (5)    NULL,
    [wRolling]             NUMERIC (22, 4) NOT NULL,
    [wRollingKey]          NUMERIC (22, 4) CONSTRAINT [DF__eRollTran__wRoll__04308F6E] DEFAULT ((0)) NULL,
    [wCustWinLoss]         NUMERIC (22, 4) NULL,
    [wStatus]              CHAR (1)        CONSTRAINT [DF__eRollTran__wStat__65C44443] DEFAULT ('O') NOT NULL,
    [wStatus_Place]        CHAR (1)        NULL,
    [wStatus_SMS]          CHAR (1)        NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eRollTran__wUpdD__7E62A77F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentStaffName]      NVARCHAR (50)   CONSTRAINT [DF__eRollTran__wAgen__0618D7E0] DEFAULT ('') NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wIsOperateTran]       CHAR (1)        CONSTRAINT [DF__eRollTran__wIsOp__070CFC19] DEFAULT ('N') NULL,
    [wIsGrpFirst]          CHAR (1)        CONSTRAINT [DF__eRollTran__wIsGr__2EBEF373] DEFAULT ('N') NULL,
    [wIsCageFirst]         CHAR (1)        CONSTRAINT [DF__eRollTran__wIsCa__2FB317AC] DEFAULT ('N') NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wIsPotentialAgent]    CHAR (1)        CONSTRAINT [DF__eRollTran__wIsPo__09E968C4] DEFAULT ('N') NULL,
    [wPotentialFollowUpBy] BIGINT          NULL,
    [wPotentialFollowUpDt] DATETIME2 (7)   NULL,
    [wTableType]           VARCHAR (10)    CONSTRAINT [DF__eRollTran__wTabl__0ADD8CFD] DEFAULT ('') NULL,
    [wRefNoOperate]        VARCHAR (200)   NULL,
    [wRefNoForeign]        VARCHAR (200)   NULL,
    [wRefNoBPlay]          VARCHAR (200)   NULL,
    [wShowType]            VARCHAR (3)     CONSTRAINT [DF_eRollTran_showType] DEFAULT (N'') NULL,
    [wTelbSessionID]       BIGINT          NULL,
    [wCustType]            CHAR (1)        CONSTRAINT [DF__eRollTran__wCust__0BD1B136] DEFAULT ('N') NULL,
    [wPlayType]            VARCHAR (10)    NULL,
    [wIsSCGunner]          CHAR (1)        CONSTRAINT [DF_eRollTran_wIsSCGunner] DEFAULT ('Y') NOT NULL,
    [wPointSettleType]     VARCHAR (10)    CONSTRAINT [DF_eRollTran_wSettlePointType] DEFAULT ('') NOT NULL,
    [wTableCheckOutAmt]    NUMERIC (22, 4) CONSTRAINT [DF_eRollTran_wTableCheckOutAmt] DEFAULT ('0') NOT NULL,
    [wTips]                NUMERIC (22, 4) CONSTRAINT [DF_eRollTran_wTips] DEFAULT ('0') NOT NULL,
    [wWinLoss]             NUMERIC (22, 4) CONSTRAINT [DF_eRollTran_wWinLoss] DEFAULT ('0') NOT NULL,
    [wGuid]                VARCHAR (30)    CONSTRAINT [DF_eRollTran_wGuid] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eRollTran] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'雙重身份,
如果係Y 海外廳唔比佣金', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTran', @level2type = N'COLUMN', @level2name = N'wCustType';


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran07]
    ON [dbo].[eRollTran]([wUpdDt] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran06]
    ON [dbo].[eRollTran]([wCompNo] ASC)
    INCLUDE([wAgentCodeIn], [wChipCode], [wCurrCode], [wCustType], [wPlayType], [wShowType], [wTranNo]);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran05]
    ON [dbo].[eRollTran]([wCompNo] ASC)
    INCLUDE([wAgentCodeIn], [wTranNo]);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran04]
    ON [dbo].[eRollTran]([wCageCodeIn] ASC, [wStatus_SMS] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wAgentStaffName], [wCardCode], [wChipCode], [wCompNo], [wCounter], [wCurrCode], [wCustWinLoss], [wDate], [wInDateTime], [wIsCageFirst], [wIsGrpFirst], [wIsOperateTran], [wOutDateTime], [wPeriodCodeIn], [wRollCount], [wRolling], [wRollingKey], [wShift], [wStatus], [wStatus_Place], [wTranNo], [wUpdBy], [wUpdDt]);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran03]
    ON [dbo].[eRollTran]([wCompNo] ASC, [wStatus] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran02]
    ON [dbo].[eRollTran]([wAgentCodeIn] ASC, [wCardCode] ASC, [wDate] ASC);


GO
CREATE CLUSTERED INDEX [PI_eRollTran01]
    ON [dbo].[eRollTran]([wTranNo] ASC);


GO
CREATE TRIGGER [dbo].[treRollTranStaging] ON [dbo].[eRollTran]
WITH EXECUTE AS CALLER
FOR UPDATE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = dbo.fnUTC8Now();
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipStaging' BEGIN
		IF ( (
			SELECT COUNT(*)
			FROM inserted i
			INNER JOIN deleted d
				ON i.RowID = d.RowID
			WHERE isnull(i.wShowType,'') != isnull(d.wShowType,'')
			)> 0 ) 
		BEGIN
			-- Recal All for BPlay Update
			DECLARE	@sAgentBalRollingMth_BPlay TABLE (
				wYearMth VARCHAR(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode VARCHAR(3),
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
				wYearMth VARCHAR(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode VARCHAR(3),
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

			DECLARE @pAgentCodeIn VARCHAR(14),
				@pYear VARCHAR(4),
				@pMonth VARCHAR (2),
				@pCompNo int,
				@pCurrCode VARCHAR(3),
				@pTranNo VARCHAR(14),
				@pCageCodeIn VARCHAR(14)

			IF EXISTS(SELECT * FROM inserted) 
			BEGIN
				SELECT 				
					@pTranNo = rt.wTranNo
				FROM
					inserted rt

				SELECT
					@pYear = rtdI.wYear,
					@pMonth = rtdI.wMonth,
					@pAgentCodeIn = rtdI.wAgentCodeIn, 
					@pCompNo = rt.wCompNo,
					@pCurrCode = rt.wCurrCode,
					@pCageCodeIn = rtdI.wCageCodeIn
				FROM
					inserted rt
				LEFT JOIN
					eRollTranDtl rtdI ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rt.wCompNo, rt.wCurrCode, rtdI.wCageCodeIn

				-----------------------------------------------------------------

				INSERT INTO @sAgentBalRollingMth_BPlay 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rt.wCompNo,
					rt.wCurrCode,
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
					inserted rt
				INNER JOIN
					eRollTranDtl rtdI ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rt.wCompNo, rt.wCurrCode, rtdI.wCageCodeIn

				INSERT INTO @sAgentBalRollingMth_BPlay 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rt.wCompNo,
					rt.wCurrCode,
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
					eRollTran rt
				INNER JOIN
					eRollTranDtl rtdI ON rtdI.wTranNo = rt.wTranNo
				WHERE rtdI.wAgentCodeIn = @pAgentCodeIn 
					AND rt.wCompNo = @pCompNo
					AND rtdI.wYear = @pYear
					AND rtdI.wMonth = @pMonth
					AND rt.wTranNo != @pTranNo
					AND rtdI.wCageCodeIn = @pCageCodeIn
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rt.wCompNo, rt.wCurrCode, rtdI.wCageCodeIn
			END

			--Sum Result
			INSERT INTO
				@sAgentBalRollingMthSum 
				(wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
				wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, 
				wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
			SELECT
				 wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				 SUM(wRolling), SUM(wRollingHKD), SUM(wRollingKey), SUM(wRollingKeyHKD), SUM(wRollingClosed), SUM(wRollingClosedHKD),
				 SUM(wRollingInstantSettled), SUM(wRollingInstantSettledHKD), SUM(wRollingBPlay), SUM(wRollingBPlayHKD),
				 SUM(wRollingInstantSettledBPlay), SUM(wRollingInstantSettledBPlayHKD), wCageCodeIn
			FROM
				@sAgentBalRollingMth_BPlay
			GROUP BY
				wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wCageCodeIn
				
			-- UPDATE mAgentBalRollingMth value
			IF EXISTS(
				SELECT 1 FROM @sAgentBalRollingMth_BPlay 
				WHERE 
					wRolling != 0 OR wRollingHKD != 0 OR wRollingKey != 0 OR wRollingKeyHKD != 0 OR 
					wRollingClosed != 0 OR wRollingClosedHKD != 0 OR wRollingInstantSettled != 0 OR wRollingInstantSettledHKD != 0 OR 
					wRollingBPlay != 0 OR wRollingBPlayHKD != 0 OR wRollingInstantSettledBPlay != 0 OR wRollingInstantSettledBPlayHKD != 0) 
			BEGIN
				UPDATE
					abrm
				SET
					wRolling = tmp.wRolling,
					wRollingHKD = tmp.wRollingHKD, 
					wRollingKey = tmp.wRollingKey, 
					wRollingKeyHKD = tmp.wRollingKeyHKD, 
					wRollingClosed = tmp.wRollingClosed, 
					wRollingClosedHKD = tmp.wRollingClosedHKD,
					wRollingInstantSettled = tmp.wRollingInstantSettled, 
					wRollingInstantSettledHKD = tmp.wRollingInstantSettledHKD, 
					wRollingBPlay = tmp.wRollingBPlay, 
					wRollingBPlayHKD = tmp.wRollingBPlayHKD,
					wRollingInstantSettledBPlay = tmp.wRollingInstantSettledBPlay, 
					wRollingInstantSettledBPlayHKD = tmp.wRollingInstantSettledBPlayHKD, 
					wUpdDT = dbo.fnUTC8Now()
				FROM
					mAgentBalRollingMth abrm
				INNER JOIN
					@sAgentBalRollingMthSum tmp ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND tmp.wCageCodeIn = abrm.wCageCodeIn 
			END
		END
		ELSE
		BEGIN
			-- ONLY HANDLE Status Changes
			DECLARE	@sAgentBalRollingMth TABLE (
				wYearMth varchar(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode varchar(3), 
				wRollingClosed numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosedHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wCageCodeIn VARCHAR(14) NOT NULL
			)
			
			INSERT INTO
				@sAgentBalRollingMth (wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRollingClosed, wRollingClosedHKD, wCageCodeIn)
			SELECT 
				wYearMth = CONCAT(rtd.wYear, rtd.wMonth),
				rtd.wAgentCodeIn,
				i.wCompNo,
				i.wCurrCode,
				wRollingClosed = SUM(CASE WHEN i.wStatus = 'C' THEN 1 ELSE -1 END * rtd.wRolling),
				wRollingClosedHKD = SUM(CASE WHEN i.wStatus = 'C' THEN 1 ELSE -1 END * rtd.wRolling * rtd.wFxRate), 
				rtd.wCageCodeIn
			FROM
				inserted i
			INNER  JOIN
				deleted d ON i.RowID = d.RowID
			INNER JOIN
				eRollTranDtl rtd WITH (NOLOCK) ON i.wTranNo = rtd.wTranNo
			WHERE
				i.wStatus != d.wStatus
			GROUP BY
				rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, i.wCompNo, i.wCurrCode, rtd.wCageCodeIn

			-- Ensure mAgentBalRollingMth has all records before update
			INSERT INTO
				mAgentBalRollingMth (wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wCageCodeIn)
			SELECT
				tmp.wYearMth, tmp.wAgentCodeIn, tmp.wCompNo, tmp.wCurrCode, tmp.wCageCodeIn
			FROM
				@sAgentBalRollingMth tmp
			LEFT JOIN
				mAgentBalRollingMth abrm ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND abrm.wCageCodeIn = tmp.wCageCodeIn
			WHERE
				abrm.wYearMth IS NULL
			
			-- UPDATE mAgentBalRollingMth value
			IF EXISTS(SELECT 1 FROM @sAgentBalRollingMth WHERE wRollingClosed != 0 OR wRollingClosedHKD != 0) BEGIN
				UPDATE
					abrm
				SET
					wRollingClosed = abrm.wRollingClosed + tmp.wRollingClosed, 
					wRollingClosedHKD = abrm.wRollingClosedHKD + tmp.wRollingClosedHKD,
					wUpdDT = DATEADD(HOUR, 8, GETUTCDATE())
				FROM
					mAgentBalRollingMth abrm
				INNER JOIN
					@sAgentBalRollingMth tmp ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND abrm.wCageCodeIn = tmp.wCageCodeIn
			END            
		END
	END
END
GO
DISABLE TRIGGER [dbo].[treRollTranStaging]
    ON [dbo].[eRollTran];


GO
CREATE TRIGGER [dbo].[treRollTranLog] ON dbo.eRollTran
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
DISABLE TRIGGER [dbo].[treRollTranLog]
    ON [dbo].[eRollTran];


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Type - '''', ''NONE''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTran', @level2type = N'COLUMN', @level2name = N'wPointSettleType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'上下數 = 離枱-本金+水錢', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTran', @level2type = N'COLUMN', @level2name = N'wWinLoss';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'水錢', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTran', @level2type = N'COLUMN', @level2name = N'wTips';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'離枱數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRollTran', @level2type = N'COLUMN', @level2name = N'wTableCheckOutAmt';


GO
CREATE NONCLUSTERED INDEX [PI_eRollTran08]
    ON [dbo].[eRollTran]([wTranNo] ASC, [wAgentCodeIn] ASC, [wCurrCode] ASC, [wShowType] ASC)
    ON [PRIMARY];

