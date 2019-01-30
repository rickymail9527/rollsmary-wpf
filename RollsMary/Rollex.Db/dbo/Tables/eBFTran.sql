CREATE TABLE [dbo].[eBFTran] (
    [RowID]                 BIGINT          NOT NULL,
    [wCompNo]               INT             CONSTRAINT [DF__eSettleBF__wComp__68D28DBC] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]           VARCHAR (14)    CONSTRAINT [DF__eSettleBF__wCage__69C6B1F5] DEFAULT ('') NOT NULL,
    [wPeriodCodeIn]         VARCHAR (14)    NOT NULL,
    [wDate]                 DATE            NULL,
    [wShift]                CHAR (1)        NULL,
    [wCurDateTime]          DATETIME2 (7)   CONSTRAINT [DF__eBFTran__wCurDat__1C281490] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wTranNo]               VARCHAR (14)    CONSTRAINT [DF__eSettleBF__wTran__6ABAD62E] DEFAULT ('') NULL,
    [wAgentCodeIn]          VARCHAR (14)    CONSTRAINT [DF__eSettleBF__wAgen__6CA31EA0] DEFAULT ('') NOT NULL,
    [wFrAgentCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eSettleBF__wFrAg__6D9742D9] DEFAULT ('') NULL,
    [wCurrCode]             VARCHAR (3)     CONSTRAINT [DF__eSettleBF__wCurrCode] DEFAULT ('') NULL,
    [wInAmt]                NUMERIC (18, 4) CONSTRAINT [DF__eSettleBF__wInAm__6F7F8B4B] DEFAULT ((0)) NULL,
    [wOutAmt]               NUMERIC (18, 4) CONSTRAINT [DF__eSettleBF__wOutA__7073AF84] DEFAULT ((0)) NULL,
    [wExpirePeriod]         VARCHAR (6)     CONSTRAINT [DF__eSettleBF__wExpi__725BF7F6] DEFAULT ('') NULL,
    [wActionType]           VARCHAR (5)     CONSTRAINT [DF__eSettleBF__wType__7167D3BD] DEFAULT ('') NULL,
    [wItemGrp]              VARCHAR (15)    CONSTRAINT [DF__eSettleBF__wItem__6BAEFA67] DEFAULT ('') NULL,
    [wRemark]               NVARCHAR (150)  NULL,
    [wTotSetAmt]            NUMERIC (18, 4) CONSTRAINT [DF_eBFTran_wTotUsed] DEFAULT ((0)) NULL,
    [wLastSettleDate]       DATE            NULL,
    [wStatus]               CHAR (1)        CONSTRAINT [DF__eBFTran__wStatus__46136164] DEFAULT ('O') NOT NULL,
    [wUpdBy]                BIGINT          NULL,
    [wUpdDt]                DATETIME2 (7)   CONSTRAINT [DF__eBFTran__wUpdDt__1D1C38C9] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wSettleTranNo]         VARCHAR (15)    NULL,
    [wPeriodCodeIn_Process] VARCHAR (14)    NULL,
    [wBFRID]                BIGINT          NULL,
    [wSettleInstantTranNo]  VARCHAR (20)    NULL,
    [wFxRate]               NUMERIC (12, 6) NULL,
    [wInAmtHKD]             NUMERIC (18, 4) NULL,
    [wOutAmtHKD]            NUMERIC (18, 4) NULL,
    [wTotSetAmtHKD]         NUMERIC (18, 4) NULL,
    [wExpGroup]             VARCHAR (10)    NULL,
    [wGuid]                 VARCHAR (30)    NULL,
    [wPointType]            VARCHAR (20)    NULL,
    [wMonthlyInterestRID]   BIGINT          NULL,
    [wIsTransfer]           CHAR (1)        CONSTRAINT [DF_eBFTran_wIsTransfer] DEFAULT ('N') NULL,
    CONSTRAINT [PK__eSettleBFTran__67DE6983] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO

GO

GO

GO

GO

GO
CREATE NONCLUSTERED INDEX [IdxNC05_eBFTran_wCompNo_2]
    ON [dbo].[eBFTran]([wCompNo] ASC, [wItemGrp] ASC)
    INCLUDE([wActionType], [wAgentCodeIn], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]);


GO
CREATE NONCLUSTERED INDEX [IdxNC04_eBFTran_wCompNo_1]
    ON [dbo].[eBFTran]([wCompNo] ASC, [wActionType] ASC, [wItemGrp] ASC, [wExpirePeriod] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wInAmt], [wPeriodCodeIn_Process]);


GO
CREATE NONCLUSTERED INDEX [IdxNC03_eBFTran_wAgentCodeIn]
    ON [dbo].[eBFTran]([wAgentCodeIn] ASC, [wItemGrp] ASC)
    INCLUDE([RowID], [wActionType], [wCompNo], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]);


GO
CREATE NONCLUSTERED INDEX [IdxNC02_eBFTran_wItemGrp]
    ON [dbo].[eBFTran]([wItemGrp] ASC)
    INCLUDE([wActionType], [wAgentCodeIn], [wCompNo], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]);


GO
CREATE NONCLUSTERED INDEX [IdxNC01_eBFTran_wActionType]
    ON [dbo].[eBFTran]([wActionType] ASC, [wItemGrp] ASC, [wExpirePeriod] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wCompNo], [wInAmt], [wPeriodCodeIn_Process]);


GO


CREATE TRIGGER [dbo].[treBFTranLog] ON [dbo].[eBFTran]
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