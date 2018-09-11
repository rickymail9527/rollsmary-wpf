CREATE TABLE [dbo].[eUsrDepositWithdrawRequest] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    CONSTRAINT [DF_eUsrDepositWithdrawRequest_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCounter]     VARCHAR (2)     CONSTRAINT [DF_eUsrDepositWithdrawRequest_wCounter] DEFAULT ('1') NOT NULL,
    [wTranType]    VARCHAR (2)     CONSTRAINT [DF_eUsrDepositWithdrawRequest_wTranType] DEFAULT ('') NOT NULL,
    [wUsrRid]      BIGINT          NOT NULL,
    [wRefNo]       VARCHAR (200)   CONSTRAINT [DF_eUsrDepositWithdrawRequest_wRefNo] DEFAULT ('') NOT NULL,
    [wOrgDate]     DATETIME2 (7)   CONSTRAINT [DF_eUsrDepositWithdrawRequest_wOrgDate] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAmount]      NUMERIC (18, 4) NOT NULL,
    [wCurrCode]    VARCHAR (3)     CONSTRAINT [DF_eUsrDepositWithdrawRequest_wCurrCode] DEFAULT ('') NOT NULL,
    [wFxRate]      NUMERIC (12, 6) CONSTRAINT [DF_eUsrDepositWithdrawRequest_wFxRate] DEFAULT ((1)) NOT NULL,
    [wRemark]      NVARCHAR (1500) CONSTRAINT [DF_eUsrDepositWithdrawRequest_wRemark] DEFAULT ('') NOT NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF_eUsrDepositWithdrawRequest_wStatus_1] DEFAULT ('O') NOT NULL,
    [wIsVoid]      CHAR (1)        CONSTRAINT [DF_eUsrDepositWithdrawRequest_wStatus] DEFAULT ('N') NOT NULL,
    [wCurDateTime] DATETIME2 (7)   CONSTRAINT [DF_eUsrDepositWithdrawRequest_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]       BIGINT          CONSTRAINT [DF_eUsrDepositWithdrawRequest_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]       DATETIME2 (7)   CONSTRAINT [DF_eUsrDepositWithdrawRequest_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_eUsrDepositWithdrawRequest] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




GO
CREATE TRIGGER [dbo].[treUsrDepositWithdrawRequestLog] ON dbo.eUsrDepositWithdrawRequest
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
        	SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'MI單NO.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eUsrDepositWithdrawRequest', @level2type = N'COLUMN', @level2name = N'wRefNo';

