CREATE TABLE [dbo].[AgentProfileCommSet]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_RowID] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_LvlAgentCodeIn] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CageMonth] DEFAULT (''),
[BaseLevel] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_BaseLevel] DEFAULT ((0)),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_RollTypeGroup] DEFAULT (''),
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_LocationGrp] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CageCodeIn] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CurrCode] DEFAULT (''),
[UseAdvanced] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UseAdvanced] DEFAULT (''),
[CommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommSet_CommRate] DEFAULT ((0)),
[HavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_HavePoint] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_RecStatus] DEFAULT ('A'),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileCommSet] ON [dbo].[AgentProfileCommSet]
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
        	SELECT RowID, AgentCodeIn, CompNo, CageCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, AgentCodeIn, CompNo, CageCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE RowID = @sRowID
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE RowID = @sRowID
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileCommSetLog] ON [dbo].[AgentProfileCommSet]
/*
  2019-06-30  用於 Log Hist, 上Live後可停用 [dbo].[AgentProfileCommSetHist]
*/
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
			@sRowID BIGINT, 
			@sCrtTimestamp DATETIME2(7), 
			@sAgentCodeIn VARCHAR(14), 
			@sProfileTranType VARCHAR(5), 
			@sBaseLevel INT,
			@sUseAdvanced VARCHAR(1), 
		    @sLocationGrp VARCHAR(15), 
			@sCompNo INT, 
			@sCageCodeIn VARCHAR(14), 
			@sCageYear VARCHAR(4), 
			@sCageMonth VARCHAR(4), 
			@sCurrCode VARCHAR(3), 
			@sRollTypeGroup VARCHAR(10), 
			@sCommRate NUMERIC, 
			@sHavePoint VARCHAR(1), 
			@sRecStatus CHAR(1), 
		    @sUpdDataSource VARCHAR(20), 
			@sUpdDataAction INT, 
			@sUpdUUID VARCHAR(30), 
		    @sUpdBy BIGINT, 
			@sUpdDT DATETIME2(7),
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
            	RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint,
				RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint,
							 RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowID, @sCrtTimestamp, @sAgentCodeIn, @sProfileTranType, @sBaseLevel, @sUseAdvanced, @sLocationGrp, @sCompNo, @sCageCodeIn, @sCageYear, @sCageMonth, @sCurrCode, @sRollTypeGroup, @sCommRate, @sHavePoint,
							 @sRecStatus, @sUpdDataSource, @sUpdDataAction, @sUpdUUID, @sUpdBy, @sUpdDT
        WHILE (@@FETCH_STATUS = 0) BEGIN
                INSERT  INTO [dbo].[AgentProfileCommSetHist]
                            ( OrigRowID,CrtTimestamp,OrigCrtTimestamp,AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint,
							 RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT)
						VALUES(@sRowID, @sNow, @sCrtTimestamp,@sAgentCodeIn, @sProfileTranType, @sBaseLevel, @sUseAdvanced, @sLocationGrp, @sCompNo, @sCageCodeIn, @sCageYear, @sCageMonth, @sCurrCode, @sRollTypeGroup, @sCommRate, @sHavePoint,
							 @sRecStatus, @sUpdDataSource, @sUpdDataAction, @sUpdUUID, @sUpdBy, @sUpdDT);
	        
            FETCH NEXT FROM curData INTO  @sRowID, @sCrtTimestamp, @sAgentCodeIn, @sProfileTranType, @sBaseLevel, @sUseAdvanced, @sLocationGrp, @sCompNo, @sCageCodeIn, @sCageYear, @sCageMonth, @sCurrCode, @sRollTypeGroup, @sCommRate, @sHavePoint,
							 @sRecStatus, @sUpdDataSource, @sUpdDataAction, @sUpdUUID, @sUpdBy, @sUpdDT
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentProfileCommSet] ADD CONSTRAINT [PK_AgentProfileCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_AgentProfileCommSet01] ON [dbo].[AgentProfileCommSet] ([AgentCodeIn], [ProfileTranType], [BaseLevel], [CageYear], [CageMonth], [RecStatus]) INCLUDE ([CageCodeIn], [CommRate], [CompNo], [CrtTimestamp], [CurrCode], [HavePoint], [LocationGrp], [RollTypeGroup], [UpdBy], [UpdDT], [UseAdvanced]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel:優先級, 1基本, 2地區, 3公司, 4貨幣', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'BaseLevel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CageCodeIn=''''', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CageMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'年份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CageYear'
GO
EXEC sp_addextendedproperty N'MS_Description', N'佣金(每10萬)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CommRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CompNo=0', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣,只有BaseLevel=4貨幣時,CurrCode 才有值', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'CurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否有積分Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'HavePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'LocationGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I 自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'每一行RecordRecKey都不同, 可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollTypeGroup: 股本CAPTITAL/現金CASH/簽碼CHIP', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'RollTypeGroup'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 按Save時, 如果沒有Record更新, 就會將對應的最大的一層Set這個
1直接更新,
2下一層關聯更新,
3上一層缺的補充.', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源
SC_API1/2/3/4,
ACTION_CONDSET,
IMPORT: 數據導入', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'UpdDT'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'UpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'N基本或Y進階', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSet', 'COLUMN', N'UseAdvanced'
GO
