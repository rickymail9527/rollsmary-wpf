CREATE TABLE [dbo].[mAgentBal] (
    [wAgentCodeIn]       VARCHAR (14)    CONSTRAINT [DF__mAgentBal__wAgen__5FA91635] DEFAULT ('') NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    CONSTRAINT [DF_mAgentBal_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCounter]           VARCHAR (2)     CONSTRAINT [DF_mAgentBal_wCounter] DEFAULT ('1') NOT NULL,
    [wCurrCode]          VARCHAR (3)     CONSTRAINT [DF_mAgentBal_wCurrCode] DEFAULT (N'HKD') NOT NULL,
    [wStoreCashChip]     NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wStor__61915EA7] DEFAULT ((0)) NOT NULL,
    [wMthInterestAmt]    NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wMthI__628582E0] DEFAULT ((0)) NULL,
    [wCapitalAmt]        NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wCapi__6379A719] DEFAULT ((0)) NULL,
    [wForeignCapitalAmt] NUMERIC (18, 4) CONSTRAINT [DF__mAgentBal__wFore__646DCB52] DEFAULT ((0)) NOT NULL,
    [wFreezeAmt]         NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wFree__6561EF8B] DEFAULT ((0)) NULL,
    [wYellowAmt]         NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wYell__665613C4] DEFAULT ((0)) NULL,
    [wOperateAmt]        NUMERIC (18, 4) CONSTRAINT [DF__mAgentBal__wOper__674A37FD] DEFAULT ((0)) NULL,
    [wHoldChipAmt]       NUMERIC (18, 4) CONSTRAINT [DF__mAgentBal__wHold__683E5C36] DEFAULT ((0)) NULL,
    [wStoreChip]         NUMERIC (18, 4) CONSTRAINT [DF__mAgentBal__wStor__6932806F] DEFAULT ((0)) NOT NULL,
    [wChip_Store]        NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wChip__202524AB] DEFAULT ((0)) NOT NULL,
    [wChip_Win]          NUMERIC (18, 6) CONSTRAINT [DF__mAgentBal__wChip__211948E4] DEFAULT ((0)) NOT NULL,
    [wLineGrp]           NVARCHAR (10)   CONSTRAINT [DF_mAgentBal_wLineGrp] DEFAULT ('') NOT NULL,
    [wGroupMarkerAmt]    NUMERIC (18, 4) CONSTRAINT [DF_mAgentBal_wGroupMarkerAmt] DEFAULT ('0') NOT NULL,
    CONSTRAINT [PK_mAgentBal_1] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC, [wCompNo] ASC, [wCageCodeIn] ASC, [wCounter] ASC, [wCurrCode] ASC, [wLineGrp] ASC) ON [PRIMARY]
);






























GO

GO



GO



GO



GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'存單總數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentBal', @level2type = N'COLUMN', @level2name = N'wStoreChip';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'存卡總數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentBal', @level2type = N'COLUMN', @level2name = N'wStoreCashChip';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'存卡 WIN總數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentBal', @level2type = N'COLUMN', @level2name = N'wChip_Win';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'存卡 Store總數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentBal', @level2type = N'COLUMN', @level2name = N'wChip_Store';


GO
CREATE TRIGGER [dbo].[trmAgentBalLog] ON dbo.mAgentBal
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
        	SELECT wCompNo, wAgentCodeIn FROM inserted
            UNION
            SELECT wCompNo, wAgentCodeIn FROM deleted WHERE @sEventType  = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sCompNo, @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE wCompNo = @sCompNo AND wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE wCompNo = @sCompNo AND wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, null, @sAgentCodeIn, null, @sTableName, @sContentOld, @sContentNew, @sEventType, null, @sNow
	        
            FETCH NEXT FROM curData INTO @sCompNo, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END