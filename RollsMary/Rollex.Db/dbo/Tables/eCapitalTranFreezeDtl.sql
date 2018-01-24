CREATE TABLE [dbo].[eCapitalTranFreezeDtl] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wIOUAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wIOURid]         BIGINT          NOT NULL,
    [wIOUType]        VARCHAR (10)    NOT NULL,
    [wIOURefNo]       VARCHAR (15)    NOT NULL,
    [wStartDate]      DATE            NULL,
    [wFreezeAmt]      NUMERIC (18, 6) DEFAULT ((0)) NULL,
    [wSettleAmt]      NUMERIC (18, 6) DEFAULT ((0)) NULL,
    [wEndDate]        DATE            NULL,
    [wCurrCode]       VARCHAR (3)     NULL,
    [wFxRate]         NUMERIC (12, 6) NULL,
    [wFreezeAmtHKD]   NUMERIC (18, 4) NULL,
    [wSettleAmtHKD]   NUMERIC (18, 4) NULL,
    [wOrgDate]        DATE            NULL,
    [wOrgRowID]       BIGINT          NULL,
    CONSTRAINT [eCapitalTranFreezeDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);




















GO



GO
CREATE NONCLUSTERED INDEX [PI_eCapitalTranFreezeDtl01]
    ON [dbo].[eCapitalTranFreezeDtl]([wIOUType] ASC, [wIOURefNo] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treCapitalTranFreezeDtlStaging] ON [dbo].[eCapitalTranFreezeDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	DECLARE @sContext_info varbinary(128)
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipRecalAgentIOU' BEGIN
		DECLARE 
			@sActionType	CHAR(1) = '',
			@sAgentCodeIn	VARCHAR(MAX) = ''
		
		IF EXISTS(SELECT 1 FROM inserted) BEGIN
			SET @sActionType = 'i';
		END
		
		IF EXISTS(SELECT 1 FROM deleted) BEGIN
			IF @sActionType = 'i' 
				SET @sActionType = 'u'
			ELSE
				SET @sActionType = 'd'
		END
		
		SELECT 
			@sAgentCodeIn = CONCAT(@sAgentCodeIn, wIOUAgentCodeIn, ',')
		FROM (
			SELECT wIOUAgentCodeIn FROM inserted GROUP BY wIOUAgentCodeIn
			UNION
			SELECT wIOUAgentCodeIn FROM deleted GROUP BY wIOUAgentCodeIn
		) tmp GROUP BY wIOUAgentCodeIn
		
		EXEC util.RecalAgentIOU @sAgentCodeIn
    END

END