CREATE TABLE [dbo].[mCustomer] (
    [RowID]              BIGINT          NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)    NOT NULL,
    [wCustCName]         NVARCHAR (30)   NULL,
    [wCustEName]         NVARCHAR (40)   NULL,
    [wNickName]          NVARCHAR (40)   NULL,
    [wFeatureRemark]     NVARCHAR (200)  NULL,
    [wLikeRemark]        NVARCHAR (200)  NULL,
    [wAddress]           NVARCHAR (200)  CONSTRAINT [DF__mCustomer_wAddress__257187C8] DEFAULT ('') NULL,
    [wOccupation]        NVARCHAR (50)   NULL,
    [wPost]              NVARCHAR (50)   NULL,
    [wSex]               CHAR (1)        CONSTRAINT [DF__mCustomer__wSex__245D69DE] DEFAULT ('') NULL,
    [wBirthDate]         DATE            NULL,
    [wBirthNationality]  NVARCHAR (30)   CONSTRAINT [DF__mCustomer__wBirthNationa__2CF2ADDF] DEFAULT ('') NULL,
    [wIDType]            VARCHAR (10)    CONSTRAINT [DF__mCustomer__wIDType__33BFA6FG] DEFAULT ('') NULL,
    [wIDNationality]     NVARCHAR (30)   CONSTRAINT [DF__mCustomer__wNationa__2CF3ADDG] DEFAULT ('') NULL,
    [wStatus]            CHAR (1)        NOT NULL,
    [wType]              VARCHAR (10)    NULL,
    [wUpdBy]             BIGINT          NULL,
    [wUpdDt]             DATETIME2 (7)   CONSTRAINT [DF__mCustomer__wUpdD__6BD9E2F0] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wIDNo]              VARCHAR (30)    NULL,
    [wEliteCodeIn]       VARCHAR (14)    NULL,
    [wGroup]             VARCHAR (10)    NULL,
    [wImportRid]         BIGINT          NULL,
    [wIsTelbet]          CHAR (1)        CONSTRAINT [DF__mCustomer__wIsTe__6CCE0729] DEFAULT ('N') NOT NULL,
    [wTelbCustomerID]    VARCHAR (30)    NULL,
    [wTelbPw]            VARCHAR (64)    NULL,
    [wTelbSMS]           VARCHAR (200)   NULL,
    [wTelbCreditType]    VARCHAR (10)    NULL,
    [wTelbCredit]        NUMERIC (18, 4) NULL,
    [wTelbExpireDate]    DATE            NULL,
    [wTelbCurrCode]      VARCHAR (3)     NULL,
    [wTelbWrittenLang]   VARCHAR (10)    NULL,
    [wGameOpUserId]      VARCHAR (30)    NULL,
    [wTelbBPlayRatio]    NUMERIC (18, 4) CONSTRAINT [DF__mCustomer__wTelb__4D41E3E5] DEFAULT ((0)) NOT NULL,
    [wTelbCustomerNumID] VARCHAR (30)    NULL,
    [wTelbShadowLoginID] VARCHAR (30)    NULL,
    [wTelbShadowLoginPw] VARCHAR (30)    NULL,
    [wCreateDateTime]    DATETIME2 (7)   NULL,
    [wTelbNotifyAgent]   VARCHAR (10)    NULL,
    [wIsSysTelbPw]       CHAR (1)        CONSTRAINT [DF_mCustomer_wIsSysTelbPw] DEFAULT ('Y') NULL,
    [wToUpdateRID]       BIGINT          CONSTRAINT [DF_mCustomer_wToUpdateRID] DEFAULT (NULL) NULL,
    [wRemark]            NVARCHAR (200)  CONSTRAINT [DF_mCustomer_wRemark] DEFAULT ('') NULL,
    [wIsTelbPremiumAcc]  CHAR (1)        CONSTRAINT [DF_mCustomer_wIsTelbPremiumAcc] DEFAULT ('N') NOT NULL,
    [wUpLvlCustomerRid]  BIGINT          CONSTRAINT [DF_mCustomer_wUpLvlCustomerRid] DEFAULT ((0)) NOT NULL,
    [wTelbAcctVer]       INT             CONSTRAINT [DF_mCustomer_wTelbAccVer] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mCustomer] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (ALLOW_PAGE_LOCKS = OFF) ON [PRIMARY]
);
































GO



GO



GO



GO

GO



GO
CREATE UNIQUE NONCLUSTERED INDEX [UQ_mCustomer_wImportRid]
    ON [dbo].[mCustomer]([wImportRid] ASC) WHERE ([wImportRid] IS NOT NULL);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomer05]
    ON [dbo].[mCustomer]([wCustCName] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomer03]
    ON [dbo].[mCustomer]([wAgentCodeIn] ASC, [wTelbCustomerID] ASC, [wCustCName] ASC, [wStatus] ASC, [wUpdDt] ASC, [wIsTelbet] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomer02]
    ON [dbo].[mCustomer]([wStatus] ASC)
    INCLUDE([RowID], [wCustCName]);


GO
CREATE NONCLUSTERED INDEX [PI_mCustomer01]
    ON [dbo].[mCustomer]([wAgentCodeIn] ASC);


GO
CREATE TRIGGER [dbo].[trmCustomerLog] ON [dbo].[mCustomer]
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