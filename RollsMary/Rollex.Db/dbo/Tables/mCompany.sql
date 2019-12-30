CREATE TABLE [dbo].[mCompany] (
    [RowID]              BIGINT         NOT NULL,
    [wCompNo]            INT            CONSTRAINT [DF__mCompany__wCompN__6FE99F9F] DEFAULT ((0)) NOT NULL,
    [wCName]             NVARCHAR (30)  CONSTRAINT [DF__mCompany__wCName__70DDC3D8] DEFAULT ('') NOT NULL,
    [wEName]             NVARCHAR (40)  CONSTRAINT [DF__mCompany__wEName__71D1E811] DEFAULT ('') NOT NULL,
    [wShortName]         NVARCHAR (10)  CONSTRAINT [DF__mCompany__wShort__72C60C4A] DEFAULT ('') NOT NULL,
    [wSortSeq]           INT            CONSTRAINT [DF__mCompany__wSortS__73BA3083] DEFAULT ((0)) NOT NULL,
    [wCurrCode]          VARCHAR (3)    CONSTRAINT [DF__mCompany__wCurrC__74AE54BC] DEFAULT ('') NOT NULL,
    [wLocation]          VARCHAR (50)   CONSTRAINT [DF__mCompany__wLocat__75A278F5] DEFAULT ('') NULL,
    [wStatus]            CHAR (1)       CONSTRAINT [DF__mCompany__wStatu__76969D2E] DEFAULT ('') NOT NULL,
    [wTerminateDate]     DATE           NULL,
    [wCageCount]         INT            NULL,
    [wDrinkGrp]          INT            CONSTRAINT [DF_mCompany_wSettleGrp] DEFAULT ((0)) NULL,
    [wMapCompNo]         INT            NULL,
    [wMain]              SMALLINT       CONSTRAINT [DF__mCompany__wMain__0C1D60A7] DEFAULT ((0)) NULL,
    [wUpdBy]             BIGINT         NULL,
    [wUpdDt]             DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wLastUpDt]          DATETIME2 (7)  NULL,
    [wLastDownDt]        DATETIME2 (7)  NULL,
    [wLastDownRowID]     BIGINT         NULL,
    [wUserGrp]           VARCHAR (50)   CONSTRAINT [DF__mCompany__wUserG__7896563E] DEFAULT ('') NULL,
    [wSmsStaff]          VARCHAR (800)  NULL,
    [wRoomId]            SMALLINT       NULL,
    [wTel]               VARCHAR (30)   NULL,
    [wHaveStaff]         SMALLINT       CONSTRAINT [DF__mCompany__wHaveS__3C574F05] DEFAULT ((1)) NOT NULL,
    [wNotForRolling]     SMALLINT       NULL,
    [wRollingSeq]        INT            NULL,
    [wHavePlaceStaff]    SMALLINT       CONSTRAINT [Const_Num1] DEFAULT ((1)) NULL,
    [wLocationCode]      VARCHAR (5)    NULL,
    [wLocationGrp]       VARCHAR (15)   NULL,
    [wTimeZoneId]        VARCHAR (50)   NULL,
    [wSmsStaffCage]      VARCHAR (500)  NULL,
    [wEmail]             NVARCHAR (300) NULL,
    [wCurrCodeAvailable] VARCHAR (50)   NULL,
    [wEmailMemberDept]   VARCHAR (100)  NULL,
    CONSTRAINT [PK_mCompany] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


















GO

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