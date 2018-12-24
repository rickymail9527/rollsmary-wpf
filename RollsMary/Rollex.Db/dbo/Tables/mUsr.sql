CREATE TABLE [dbo].[mUsr] (
    [RowID]                  BIGINT         NOT NULL,
    [wCompNo]                INT            CONSTRAINT [DF__mUsr__wCompNo__26CFC035] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]            VARCHAR (14)   CONSTRAINT [DF__mUsr__wCageCodeI__27C3E46E] DEFAULT ('') NOT NULL,
    [wUsrId]                 VARCHAR (15)   NOT NULL,
    [wPass]                  VARCHAR (64)   NOT NULL,
    [wRoleCd]                VARCHAR (15)   NOT NULL,
    [wTitle]                 NVARCHAR (50)  NULL,
    [wCName]                 NVARCHAR (30)  NULL,
    [wName]                  NVARCHAR (40)  NULL,
    [wEmail]                 NVARCHAR (100) NULL,
    [wLineGrp]               NVARCHAR (10)  NULL,
    [wStatus]                VARCHAR (10)   NULL,
    [wLstLogin]              DATETIME2 (7)  NULL,
    [wLstFailed]             DATETIME2 (7)  NULL,
    [wFailCnt]               SMALLINT       NOT NULL,
    [wCrtBy]                 BIGINT         NULL,
    [wCrtDt]                 DATETIME2 (7)  CONSTRAINT [DF__mUsr__wCrtDt__24D3FFD8] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wUpdBy]                 BIGINT         NULL,
    [wUpdDt]                 DATETIME2 (7)  CONSTRAINT [DF__mUsr__wUpdDt__25C82411] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wTerminationDate]       DATE           NULL,
    [wActionCode]            VARCHAR (64)   NULL,
    [wDept]                  VARCHAR (15)   NULL,
    [wSysLang]               VARCHAR (20)   CONSTRAINT [DF__mUsr__wSysLang__0DF165D7] DEFAULT ('zh-TW') NULL,
    [wACExpiryDate]          DATE           NULL,
    [wPwdExpiryDate]         DATE           NULL,
    [wStaffSMS]              VARCHAR (15)   NULL,
    [wDomain]                VARCHAR (50)   CONSTRAINT [DF_mUsr_wNamespace] DEFAULT ('') NULL,
    [wUserDefActionCode]     VARCHAR (64)   NULL,
    [wStaffCardActionCode]   VARCHAR (64)   NULL,
    [wCardActCodeCrtDt]      DATETIME2 (7)  NULL,
    [wCheckActionMode]       CHAR (1)       NULL,
    [wSMSOption]             CHAR (1)       NULL,
    [wSMSTelCountryCode]     VARCHAR (10)   CONSTRAINT [DF_mUsr_wSMSTelCountryCode] DEFAULT ('') NOT NULL,
    [wSMSTel]                VARCHAR (20)   NULL,
    [wPrivateTelCountryCode] VARCHAR (10)   CONSTRAINT [DF_mUsr_wPrivateTelCountryCode] DEFAULT ('') NOT NULL,
    [wPrivateTel]            VARCHAR (20)   NULL,
    [wAutoCheck]             CHAR (1)       CONSTRAINT [DF_mUsr_wAutoCheck] DEFAULT ('N') NOT NULL,
    [wTelExt]                VARCHAR (10)   CONSTRAINT [DF_mUsr_wTelExt] DEFAULT ('') NOT NULL,
    [wIDNo]                  VARCHAR (50)   NULL,
    [wSex]                   CHAR (1)       CONSTRAINT [DF_mUsr_wSex] DEFAULT ('') NOT NULL,
    [wADAccount]             VARCHAR (40)   CONSTRAINT [DF_mUsr_wADAccount] DEFAULT ('') NOT NULL,
    CONSTRAINT [mUsr_PK] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY],
    CONSTRAINT [mUsr_uq] UNIQUE NONCLUSTERED ([wActionCode] ASC) ON [PRIMARY]
);
































GO



GO

GO

CREATE TRIGGER dbo.trmUsrLog ON dbo.mUsr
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
        	SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'EMI用', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mUsr', @level2type = N'COLUMN', @level2name = N'wPrivateTel';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Suncity AD & SunPeople ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mUsr', @level2type = N'COLUMN', @level2name = N'wADAccount';

