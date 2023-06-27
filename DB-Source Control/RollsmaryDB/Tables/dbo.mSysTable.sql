CREATE TABLE [dbo].[mSysTable]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wItemCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wItem__38BAFCF4] DEFAULT (''),
[wDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wDesc__39AF212D] DEFAULT (''),
[wValue] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wValu__3AA34566] DEFAULT (''),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wType__3B97699F] DEFAULT (''),
[wCompNo] [int] NULL CONSTRAINT [DF__mSysTable__wComp__3C8B8DD8] DEFAULT ((0)),
[wIsEditByUser] [smallint] NULL CONSTRAINT [DF__mSysTable__wIsEd__3D7FB211] DEFAULT ((1)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSysTable__wLoca__3E73D64A] DEFAULT ('')
) ON [OLTP_DFG]
GO
DENY SELECT ON  [dbo].[mSysTable] TO [ITUserSU]
GO
DENY VIEW DEFINITION ON  [dbo].[mSysTable] TO [ITUserSU]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmSysTableLog] ON [dbo].[mSysTable]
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
            	RowID, wCompNo, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, null, '', @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, 0, @sNow
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sContentNew, @sContentOld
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
-- =============================================
-- Author:	Marco
-- =============================================
CREATE TRIGGER [dbo].[trmSysTableUpdate]
   ON  [dbo].[mSysTable]
   Instead of Update
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128)        
	SET @sContext_info = CONTEXT_INFO()
	Declare @sItemCode varchar(40), @sValue nvarchar(3000)

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) = N'canUpdateSystemTable' BEGIN
		Update s Set 
			wItemCode = i.wItemCode,
			wDesc = i.wDesc,
			wValue = i.wValue,
			wType = i.wType,
			wCompNo = i.wCompNo,
			wIsEditByUser = i.wIsEditByUser,
			wLocationGrp = i.wLocationGrp
		From mSysTable s
		inner join inserted i on i.RowID=s.RowID	
	END	
	ELSE BEGIN
		-- Rollback, can't update
		Select @sItemCode=wItemCode, @sValue=wValue from inserted
		if isnull(@sItemCode, '') !='' begin
			declare @vLogInfo nvarchar(max), @vErrRowNo bigint, @vRtnCode int, @vProc varchar(50), @vErrMessage nvarchar(2000)
			Set @vProc = 'Update Trigger: mSystable'
			set @vLogInfo = 'Update record : ItemCode=' + @sItemCode +', Value='+ @sValue
 
			set @vRtnCode = -1
			exec spa.WriteErrorLog 10, 10, @vProc, @vLogInfo, @vRtnCode output, @vErrMessage output
		end	
	END
END
GO
DISABLE TRIGGER [dbo].[trmSysTableUpdate] ON [dbo].[mSysTable]
GO
ALTER TABLE [dbo].[mSysTable] ADD CONSTRAINT [PK__mSysTable__797309D9] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
