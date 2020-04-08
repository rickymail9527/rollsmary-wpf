CREATE TABLE [dbo].[mCompany]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mCompany__wCompN__6FE99F9F] DEFAULT ((0)),
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompany__wCName__70DDC3D8] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompany__wEName__71D1E811] DEFAULT (''),
[wShortName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompany__wShort__72C60C4A] DEFAULT (''),
[wSortSeq] [int] NOT NULL CONSTRAINT [DF__mCompany__wSortS__73BA3083] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompany__wCurrC__74AE54BC] DEFAULT (''),
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCompany__wLocat__75A278F5] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompany__wStatu__76969D2E] DEFAULT (''),
[wTerminateDate] [date] NULL,
[wCageCount] [int] NULL,
[wDrinkGrp] [int] NULL CONSTRAINT [DF_mCompany_wSettleGrp] DEFAULT ((0)),
[wMapCompNo] [int] NULL,
[wMain] [smallint] NULL CONSTRAINT [DF__mCompany__wMain__0C1D60A7] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCompany__wUpdDt__4E498009] DEFAULT ([dbo].[fnUTC8Now]()),
[wLastUpDt] [datetime2] NULL,
[wLastDownDt] [datetime2] NULL,
[wLastDownRowID] [bigint] NULL,
[wUserGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCompany__wUserG__7896563E] DEFAULT (''),
[wSmsStaff] [varchar] (800) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRoomId] [smallint] NULL,
[wTel] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHaveStaff] [smallint] NOT NULL CONSTRAINT [DF__mCompany__wHaveS__3C574F05] DEFAULT ((1)),
[wNotForRolling] [smallint] NULL,
[wRollingSeq] [int] NULL,
[wHavePlaceStaff] [smallint] NULL CONSTRAINT [Const_Num1] DEFAULT ((1)),
[wLocationCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTimeZoneId] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSmsStaffCage] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEmail] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCodeAvailable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEmailMemberDept] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCity] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompany_wCity] DEFAULT (''),
[wPitTel] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompany_wPitTel] DEFAULT ('')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:	Clifford
-- =============================================
CREATE TRIGGER [dbo].[trmCompanyDelete]
   ON  [dbo].[mCompany]
   Instead of DELETE
AS 
BEGIN
	
	SET NOCOUNT ON;
	declare @sCompNo int, @sSeqNo bigint
	set @sCompNo = (select wCompNo from deleted)
	if @sCompNo is not null begin
		--exec dbo.spaNextSeq @sCompNo, 'eErrorLog', @sSeqNo output
		--insert into eErrorLog (RowID, wMainCompNo, wCompNo, wCurDateTime, wFormID, wError)
		--select @sSeqNo, wCompNo, wCompNo, getdate(), 'Delete Trigger: mCompany', 'Someone try to delete mCompany record'
		--from deleted 

		declare @vLogInfo nvarchar(max), @vErrRowNo bigint, @vRtnCode int, @vProc varchar(50), @vErrMessage nvarchar(2000)
		declare @vCompNo int
		Select @vCompNo = wCompNo from deleted
		Set @vProc = 'Delete Trigger: mCompany'
		set @vLogInfo = 'Someone try to delete mCompany record :' + CAST(@vCompNo as varchar)
 
		set @vRtnCode = -1
		exec spa.WriteErrorLog 10, 10, @vProc, @vLogInfo, @vRtnCode output, @vErrMessage output
	end

END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmCompanyLog] ON [dbo].[mCompany]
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
            	RowID, wCompNo, NULL, '', wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, NULL, '', wUpdBy, wUpdDt, 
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
GO
ALTER TABLE [dbo].[mCompany] ADD CONSTRAINT [PK_mCompany] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'場面座枱電話', 'SCHEMA', N'dbo', 'TABLE', N'mCompany', 'COLUMN', N'wPitTel'
GO
