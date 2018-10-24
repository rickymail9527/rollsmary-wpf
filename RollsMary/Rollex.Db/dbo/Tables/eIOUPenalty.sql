CREATE TABLE [dbo].[eIOUPenalty] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    NOT NULL,
    [wDate]                DATE            NULL,
    [wShift]               CHAR (1)        NULL,
    [wCurDateTime]         DATETIME2 (7)   CONSTRAINT [DF__eIOUPenal__wCurD__64A2D57C] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wTranNo]              VARCHAR (14)    NULL,
    [wAgentCodeIn]         VARCHAR (14)    NOT NULL,
    [wInAmt]               NUMERIC (18, 4) NULL,
    [wOutAmt]              NUMERIC (18, 4) NULL,
    [wSettleTranNo]        VARCHAR (14)    NULL,
    [wTotSettleAmt]        NUMERIC (18, 4) CONSTRAINT [DF_eIOUPenalty_wTotSettleAmt] DEFAULT ((0)) NULL,
    [wItemType]            VARCHAR (15)    NULL,
    [wRemark]              NVARCHAR (500)  NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eIOUPenal__wUpdD__6596F9B5] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wRefNo]               VARCHAR (15)    CONSTRAINT [DF__eIOUPenal__wRefN__391002AF] DEFAULT ('') NULL,
    [wIOURid]              BIGINT          NULL,
    [wCreateDate]          DATE            NULL,
    [wAmount]              NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wAmou__776D27DB] DEFAULT ((0)) NULL,
    [wCreditDays]          INT             CONSTRAINT [DF__eIOUPenal__wCred__78614C14] DEFAULT ((0)) NULL,
    [wPenaltyStartDate]    DATE            NULL,
    [wBFRemain]            NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wBFRe__7A499486] DEFAULT ((0)) NULL,
    [wRtnAmt]              NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wRtnA__7B3DB8BF] DEFAULT ((0)) NULL,
    [wRtnDate]             DATE            NULL,
    [wPenaltyDays]         INT             CONSTRAINT [DF__eIOUPenal__wPena__7C31DCF8] DEFAULT ((0)) NULL,
    [wPenaltyRate]         NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wPena__7D260131] DEFAULT ((0)) NULL,
    [wCurPenalty]          NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wCurP__7E1A256A] DEFAULT ((0)) NULL,
    [wRemainAmt]           NUMERIC (18, 4) CONSTRAINT [DF__eIOUPenal__wRema__7F0E49A3] DEFAULT ((0)) NULL,
    [wDisable_Permanent]   SMALLINT        NULL,
    [wDisable_Current]     SMALLINT        NULL,
    [wStatus]              CHAR (1)        NULL,
    [wActionType]          VARCHAR (10)    NULL,
    [wLastSettleDate]      DATE            NULL,
    [wPenaltyRID]          BIGINT          NULL,
    [wSystem]              VARCHAR (1)     NULL,
    [wYearMth]             VARCHAR (6)     NULL,
    [wLastGenDate]         DATE            NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wMType]               VARCHAR (5)     NULL,
    [wSettleType]          VARCHAR (10)    CONSTRAINT [DF__eIOUPenal__wSett__4E81B78F] DEFAULT (NULL) NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wInAmtHKD]            NUMERIC (18, 4) NULL,
    [wOutAmtHKD]           NUMERIC (18, 4) NULL,
    [wTotSettleAmtHKD]     NUMERIC (18, 4) NULL,
    [wAmountHKD]           NUMERIC (18, 4) NULL,
    [wBFRemainHKD]         NUMERIC (18, 4) NULL,
    [wRtnAmtHKD]           NUMERIC (18, 4) NULL,
    [wCurPenaltyHKD]       NUMERIC (18, 4) NULL,
    [wRemainAmtHKD]        NUMERIC (18, 4) NULL,
    [wGuid]                VARCHAR (30)    NULL,
    [wDisable_Penalty]     SMALLINT        NULL,
    CONSTRAINT [PK_eIOUPenalty] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
























GO





GO





GO





GO





GO

GO
CREATE NONCLUSTERED INDEX [PK_eIOUPenalty_IOURID]
    ON [dbo].[eIOUPenalty]([wIOURid] ASC, [wYearMth] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty04]
    ON [dbo].[eIOUPenalty]([wActionType] ASC, [wCurrCode] ASC, [wCompNo] ASC, [wRefNo] ASC, [wCageCodeIn] ASC)
    INCLUDE([RowID], [wRemainAmtHKD], [wGuid], [wOutAmtHKD], [wTotSettleAmtHKD], [wAmountHKD], [wBFRemainHKD], [wRtnAmtHKD], [wCurPenaltyHKD], [wPenaltyRID], [wSystem], [wMType], [wSettleType], [wFxRate], [wInAmtHKD], [wCurPenalty], [wRemainAmt], [wDisable_Permanent], [wDisable_Current], [wStatus], [wLastSettleDate], [wPenaltyStartDate], [wBFRemain], [wRtnAmt], [wRtnDate], [wPenaltyDays], [wPenaltyRate], [wUpdBy], [wUpdDt], [wIOURid], [wCreateDate], [wAmount], [wCreditDays], [wInAmt], [wOutAmt], [wSettleTranNo], [wTotSettleAmt], [wItemType], [wRemark], [wDate], [wShift], [wCurDateTime], [wPeriodCodeIn], [wTranNo], [wAgentCodeIn]);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty03]
    ON [dbo].[eIOUPenalty]([wAgentCodeIn] ASC, [wStatus] ASC, [wActionType] ASC, [wDisable_Permanent] ASC, [wDisable_Current] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty02]
    ON [dbo].[eIOUPenalty]([wActionType] ASC, [wMType] ASC, [wDisable_Permanent] ASC, [wDisable_Current] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wCompNo], [wCurPenalty], [wLastSettleDate], [wPeriodCodeIn], [wStatus]);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty01]
    ON [dbo].[eIOUPenalty]([wMType] ASC, [wActionType] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wCurDateTime], [wIOURid], [wLastGenDate], [wPeriodCodeIn], [wRemark]);


GO
CREATE TRIGGER [dbo].[treIOUPenaltyLog] ON dbo.eIOUPenalty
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
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty05]
    ON [dbo].[eIOUPenalty]([wPeriodCodeIn] ASC)
    ON [PRIMARY];

