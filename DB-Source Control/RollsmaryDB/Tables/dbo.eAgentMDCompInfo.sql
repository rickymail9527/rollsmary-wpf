CREATE TABLE [dbo].[eAgentMDCompInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wWorkInfo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPosition] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsListed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wListedNo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompScale] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEstablishment] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBusiness] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompAsset] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHasAssetCert] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStreetCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHouse] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBuilding] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFloor] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBlock] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPostCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBusinessType] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBusinessCategory] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wCountryCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRegisteredFund] [numeric] (18, 4) NULL CONSTRAINT [DF_SomeName] DEFAULT ((0)),
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eAgentMDCompInfo_wRemark] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentMDCompInfoLog] ON [dbo].[eAgentMDCompInfo]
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
        	SELECT RowID FROM inserted 
            UNION
            (SELECT RowID FROM deleted 
			WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eAgentMDCompInfo] ADD CONSTRAINT [PK_eAgentMDCompInfo] PRIMARY KEY CLUSTERED ([RowID])
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wStreetCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wHouse]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wBuilding]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wFloor]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wBlock]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wPostCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUser]
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wStreetCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wHouse]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wBuilding]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wFloor]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wBlock]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wPostCode]) ON [dbo].[eAgentMDCompInfo] TO [ITUserSU]
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wStreetCode]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wHouse]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wBuilding]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wFloor]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wBlock]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wPostCode]) ON [dbo].[eAgentMDCompInfo] TO [MDReportViewer]
GO
DENY SELECT ([wProvinceCode]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wCityCode]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wCountyCode]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wStreetCode]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wHouse]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wBuilding]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wFloor]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wBlock]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
DENY SELECT ([wPostCode]) ON [dbo].[eAgentMDCompInfo] TO [VIPReportViewer]
GO
