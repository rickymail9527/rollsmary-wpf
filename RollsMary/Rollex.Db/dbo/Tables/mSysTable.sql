CREATE TABLE [dbo].[mSysTable] (
    [RowID]         INT             IDENTITY (1, 1) NOT NULL,
    [wItemCode]     VARCHAR (50)    CONSTRAINT [DF__mSysTable__wItem__7A672E12] DEFAULT ('') NULL,
    [wDesc]         NVARCHAR (100)  CONSTRAINT [DF__mSysTable__wDesc__7B5B524B] DEFAULT ('') NULL,
    [wValue]        NVARCHAR (3000) CONSTRAINT [DF__mSysTable__wValu__7C4F7684] DEFAULT ('') NULL,
    [wType]         VARCHAR (10)    CONSTRAINT [DF__mSysTable__wType__09C96D33] DEFAULT ('') NULL,
    [wCompNo]       INT             CONSTRAINT [DF__mSysTable__wComp__4BCF6816] DEFAULT ((0)) NULL,
    [wIsEditByUser] SMALLINT        CONSTRAINT [DF__mSysTable__wIsEd__4ADB43DD] DEFAULT ((1)) NULL,
    [wLocationGrp]  VARCHAR (15)    CONSTRAINT [DF__mSysTable__wLoca__413CCB0A] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__mSysTable__797309D9] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO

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

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) = 'canUpdateSystemTable' BEGIN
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