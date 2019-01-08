CREATE TABLE [dbo].[mAgentCard] (
    [RowID]            BIGINT          NOT NULL,
    [wCompNo]          INT             CONSTRAINT [DF_mAgentCard_wCompNo] DEFAULT ((0)) NULL,
    [wAgentCodeIn]     VARCHAR (14)    NOT NULL,
    [wMainCardCodeIn]  VARCHAR (14)    NULL,
    [wCardCodeIn]      VARCHAR (14)    NULL,
    [wCardNo]          VARCHAR (50)    CONSTRAINT [DF__mAgentCar__wCard__785593C5] DEFAULT ('') NOT NULL,
    [wCName_First]     NVARCHAR (20)   NULL,
    [wCName_Last]      NVARCHAR (20)   NULL,
    [wEName_First]     NVARCHAR (20)   NULL,
    [wEName_Last]      NVARCHAR (20)   NULL,
    [wBirthDay]        DATE            NULL,
    [wIdNo]            VARCHAR (20)    NULL,
    [wTelCountryCode]  VARCHAR (10)    NULL,
    [wTelNo]           VARCHAR (20)    NULL,
    [wShowIOU]         CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__6FA11D8A] DEFAULT ('N') NULL,
    [wShowIOU_DnLv]    CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__709541C3] DEFAULT ('N') NULL,
    [wShowDeposit]     CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__718965FC] DEFAULT ('N') NULL,
    [wShowDepositCard] CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__727D8A35] DEFAULT ('N') NULL,
    [wShowRoll]        CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__7371AE6E] DEFAULT ('N') NULL,
    [wShowRoll_DnLv]   CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__7465D2A7] DEFAULT ('N') NULL,
    [wShowExp]         CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__7559F6E0] DEFAULT ('N') NULL,
    [wShowComm]        CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__764E1B19] DEFAULT ('N') NULL,
    [wShowDrink]       CHAR (1)        CONSTRAINT [DF__mAgentCar__wShow__77423F52] DEFAULT ('N') NULL,
    [wCardPass]        VARCHAR (30)    CONSTRAINT [DF__mAgentCar__wCard__7836638B] DEFAULT ('') NULL,
    [wCreditType]      VARCHAR (10)    CONSTRAINT [DF__mAgentCar__wCred__792A87C4] DEFAULT ('') NULL,
    [wCreditAmt]       NUMERIC (18, 4) CONSTRAINT [DF__mAgentCar__wCred__7A1EABFD] DEFAULT ((0)) NULL,
    [wRemark]          NVARCHAR (100)  CONSTRAINT [DF__mAgentCar__wRema__7B12D036] DEFAULT ('') NULL,
    [wType]            VARCHAR (5)     CONSTRAINT [DF__mAgentCar__wType__7949B7FE] DEFAULT ('') NOT NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF_mAgentCard_wStatus] DEFAULT ('A') NULL,
    [wExpireDate]      DATE            NULL,
    [wUpdBy]           BIGINT          NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wIsReceive]       CHAR (1)        CONSTRAINT [DF_mAgentCard_wIsReceive] DEFAULT ('Y') NULL,
    [wCardGroup]       VARCHAR (10)    CONSTRAINT [DF_mAgentCard_wCardType] DEFAULT ('UO') NOT NULL,
    CONSTRAINT [PK_mAgentCard] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


















GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_mAgentCard01]
    ON [dbo].[mAgentCard]([wCardCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [missing_index_155270_155269_mAgentCard]
    ON [dbo].[mAgentCard]([wAgentCodeIn] ASC, [wType] ASC, [wStatus] ASC)
    INCLUDE([wCardNo]);


GO
CREATE TRIGGER [dbo].[trmAgentCardLog] ON [dbo].[mAgentCard]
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
            	RowID, wCompNo, NULL, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, NULL, wAgentCodeIn, wUpdBy, wUpdDt, 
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Card Type, UO & BNU = BTM Visa Card', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentCard', @level2type = N'COLUMN', @level2name = N'wCardGroup';

