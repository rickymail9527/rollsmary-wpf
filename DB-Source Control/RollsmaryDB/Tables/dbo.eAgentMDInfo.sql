CREATE TABLE [dbo].[eAgentMDInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFeature] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPostCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountBook] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountBookRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCharacter] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentExperience] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_eAgentMDInfo_wCName] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eAgentMDInfo_wEName] DEFAULT (''),
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eAgentMDInfo_wNickName] DEFAULT (''),
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wSex] DEFAULT (''),
[wBirthDate] [date] NULL,
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wAgentType] DEFAULT (''),
[wAccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wAccountType] DEFAULT (''),
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wNationality] DEFAULT (''),
[wIDType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wIDType] DEFAULT (''),
[wIDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_eAgentMDInfo_wIDNo] DEFAULT (''),
[wPassptExpiry] [date] NULL,
[wLang1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wLang1] DEFAULT (''),
[wEmail] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wEmail] DEFAULT (''),
[wSMS_Remark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wSMS_Remark] DEFAULT (''),
[wQQ] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wQQ] DEFAULT (''),
[wWeChat] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wWeChat] DEFAULT (''),
[wWhatsapp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wWhatsapp] DEFAULT (''),
[wLine] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wLine] DEFAULT (''),
[wProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wProvinceCode] DEFAULT (''),
[wCityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wCityCode] DEFAULT (''),
[wCountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wCountyCode] DEFAULT (''),
[wLoyaltyRating] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wLoyaltyRating] DEFAULT (''),
[wFundSourceRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wFundSourceRemark] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treAgentMDInfoLog] ON [dbo].[eAgentMDInfo]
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
        	SELECT RowID,wAgentCodeIn FROM inserted 
            UNION
            (SELECT RowID,wAgentCodeIn FROM deleted 
			WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId,@sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eAgentMDInfo] ADD CONSTRAINT [PK_eAgentMDInfo] PRIMARY KEY CLUSTERED ([RowID])
GO
GRANT SELECT ([wAddress]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wEmail]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wSMS_Remark]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wQQ]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wWeChat]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wWhatsapp]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wLine]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wProvinceCode]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wCityCode]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wCountyCode]) ON [dbo].[eAgentMDInfo] TO [ITUser]
GO
GRANT SELECT ([wAddress]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wEmail]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wSMS_Remark]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wQQ]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wWeChat]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wWhatsapp]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wLine]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wProvinceCode]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wCityCode]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
GRANT SELECT ([wCountyCode]) ON [dbo].[eAgentMDInfo] TO [ITUserSU]
GO
DENY SELECT ([wAddress]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wEmail]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wQQ]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wWeChat]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wWhatsapp]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wLine]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDInfo] TO [MDReportViewer]
GO
DENY SELECT ([wAddress]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wEmail]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wQQ]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wWeChat]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wWhatsapp]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wLine]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDInfo] TO [VIPReportViewer]
GO
