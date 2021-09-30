CREATE TABLE [dbo].[mCustomerTelebetLog] (
    [RowID]           BIGINT          NOT NULL,
    [wDate]           DATE            NULL,
    [wShift]          CHAR (1)        NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn]    VARCHAR (14)    NULL,
    [wCustomerID]     VARCHAR (25)    NOT NULL,
    [wSessionID]      BIGINT          NULL,
    [wRollTranID]     BIGINT          NULL,
    [wType]           VARCHAR (20)    NOT NULL,
    [wRequestStatus]  CHAR (1)        NULL,
    [wRollingStatus]  CHAR (1)        NULL,
    [wResponse]       NVARCHAR (MAX)  NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wRolling]        NUMERIC (18, 4) NULL,
    [wExtNo]          VARCHAR (10)    NULL,
    [wCompNo]         INT             DEFAULT ((0)) NULL,
    [wOperateType]    VARCHAR (10)    NULL,
    [wCallBackStatus] CHAR (1)        DEFAULT ('O') NULL,
    [wCreditType]     VARCHAR (10)    NULL,
    [wCustomerRid]    BIGINT          NULL,
    [wTelSMS]         VARCHAR (200)   NULL,
    [wCurrCode]       VARCHAR (3)     NULL,
    [wUpdby]          BIGINT          NULL,
    [wInProgress]     CHAR (1)        CONSTRAINT [DF_mCustomerTelebetLog_wInProgress] DEFAULT ('N') NULL,
    [wActivationDt]   DATETIME2 (7)   NULL,
    [wReservationRid] BIGINT          NULL,
    [wCageCodeIn]     VARCHAR (14)    NULL,
    [wReservedBy]     BIGINT          CONSTRAINT [DF_mCustomerTelebetLog_wReservedBy] DEFAULT ((0)) NULL,
    CONSTRAINT [mCustomerTelebetLog_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];
































GO

GO



GO



GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0: 已入場, 1: 已買碼, 2: 己離場, 3:已買碼但未入場, 5:買碼確認中, 9: Invalid。
長期買碼 入場 0; 買碼成功 0->1; 離場 1->2。
一次性買碼 要求買碼5;  買碼成功 5 ->3; 入場 3->1; 離場 1->2。', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCustomerTelebetLog', @level2type = N'COLUMN', @level2name = N'wRollingStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'I: Init, S: success, F:Fail', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCustomerTelebetLog', @level2type = N'COLUMN', @level2name = N'wRequestStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Status of calling back to TelebetAPI. O:open, C:Closed(success)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCustomerTelebetLog', @level2type = N'COLUMN', @level2name = N'wCallBackStatus';


GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog03]
    ON [dbo].[mCustomerTelebetLog]([wRequestStatus] ASC, [wCompNo] ASC, [wOperateType] ASC, [wType] ASC)
    INCLUDE([wCurDateTime]);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog02]
    ON [dbo].[mCustomerTelebetLog]([wCompNo] ASC, [wRequestStatus] ASC, [wOperateType] ASC, [wType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog01]
    ON [dbo].[mCustomerTelebetLog]([wUpdDt] ASC);


GO
CREATE TRIGGER [dbo].[trmCustomerTelebetLog] ON [dbo].[mCustomerTelebetLog]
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
        	SELECT RowID, wCompNo, wCageCodeIn = 0, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn = 0, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
CREATE NONCLUSTERED INDEX [PI_mCustomerTelebetLog04 ]
    ON [dbo].[mCustomerTelebetLog]([wType] ASC)
    ON [PRIMARY];

