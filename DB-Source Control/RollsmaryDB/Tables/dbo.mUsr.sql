CREATE TABLE [dbo].[mUsr]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mUsr__wCompNo__26CFC035] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mUsr__wCageCodeI__27C3E46E] DEFAULT (''),
[wUsrId] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPass] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEmail] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLstLogin] [datetime2] NULL,
[wLstFailed] [datetime2] NULL,
[wFailCnt] [smallint] NOT NULL,
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__mUsr__wCrtDt__24D3FFD8] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mUsr__wUpdDt__25C82411] DEFAULT ([dbo].[fnUTC8Now]()),
[wTerminationDate] [date] NULL,
[wActionCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDept] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSysLang] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mUsr__wSysLang__0DF165D7] DEFAULT ('zh-TW'),
[wACExpiryDate] [date] NULL,
[wPwdExpiryDate] [date] NULL,
[wStaffSMS] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDomain] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mUsr_wNamespace] DEFAULT (''),
[wUserDefActionCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStaffCardActionCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCardActCodeCrtDt] [datetime2] NULL,
[wCheckActionMode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMSOption] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMSTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wSMSTelCountryCode] DEFAULT (''),
[wSMSTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wPrivateTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wPrivateTelCountryCode] DEFAULT (''),
[wPrivateTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wAutoCheck] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wAutoCheck] DEFAULT ('N'),
[wTelExt] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_mUsr_wTelExt] DEFAULT (''),
[wIDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wSex] DEFAULT (''),
[wADAccount] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wADAccount] DEFAULT (''),
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDeskTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wAutoCheck_SUNPPL] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsr_wAutoCheck_SUNPPL] DEFAULT ('N'),
[wIsLDAP] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mUsr_wIsLDAP] DEFAULT ('N')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmUsrLog] ON [dbo].[mUsr]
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
ALTER TABLE [dbo].[mUsr] ADD CONSTRAINT [mUsr_PK] PRIMARY KEY CLUSTERED ([RowID])
GO
ALTER TABLE [dbo].[mUsr] ADD CONSTRAINT [mUsr_uq] UNIQUE NONCLUSTERED ([wActionCode])
GO
CREATE NONCLUSTERED INDEX [PI_mUsr_02] ON [dbo].[mUsr] ([wLineGrp]) INCLUDE ([wActionCode], [wStaffCardActionCode])
GO
CREATE NONCLUSTERED INDEX [PI_mUsr_03] ON [dbo].[mUsr] ([wRoleCd], [wLineGrp]) INCLUDE ([RowID], [wACExpiryDate], [wActionCode], [wDomain], [wStaffCardActionCode], [wStatus], [wUsrId])
GO
CREATE NONCLUSTERED INDEX [PI_mUsr01] ON [dbo].[mUsr] ([wUsrId])
GO
