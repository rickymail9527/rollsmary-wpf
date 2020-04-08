CREATE TABLE [dbo].[mCustomerPhoto]
(
[RowID] [bigint] NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wIDCopy] [varbinary] (max) NULL,
[wPassport] [varbinary] (max) NULL,
[wAppForm] [varbinary] (max) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__7192BC46] DEFAULT ([dbo].[fnUTC8Now]()),
[wPhotoDt] [datetime2] NULL,
[wIDCopyDt] [datetime2] NULL,
[wPassportDt] [datetime2] NULL,
[wAppFormDt] [datetime2] NULL,
[wImportRid] [bigint] NULL
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCustomerPhotoInsert] ON [dbo].[mCustomerPhoto]
WITH EXECUTE AS CALLER
INSTEAD OF INSERT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
    	@sRefRid bigint, 
        @sCnt BIGINT,
		@sHasPhoto varchar(1),
		@sHasIDCopy varchar(1),
		@sHasPassport varchar(1),
		@sHasAppForm varchar(1)
	DECLARE @vLogInfo NVARCHAR(4000), @sProc VARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(4000)	
	-------

	select @sRefRid = wRefRid, 
		   @sHasPhoto = (CASE WHEN wPhoto is not null THEN 'Y' ELSE 'N' END),
		   @sHasIDCopy = (CASE WHEN wIDCopy is not null THEN 'Y' ELSE 'N' END),
		   @sHasPassport = (CASE WHEN wPassport is not null THEN 'Y' ELSE 'N' END),
		   @sHasAppForm = (CASE WHEN wAppForm is not null THEN 'Y' ELSE 'N' END)
		From inserted
    select @sCnt = COUNT(*) From inserted

   	IF @sCnt > 1 BEGIN
		SET @vLogInfo = 
					'<COUNT:' + fns.ToString(@sCnt) + '>'
					+ '<Error:'+ 'Duplicate RefRid' +'>' --isnull(cast(ERROR_NUMBER() as nvarchar),'') +':'+ isnull(ERROR_MESSAGE(),'') +'>'	
			SELECT @sProc = OBJECT_NAME(@@PROCID)
			exec spa.WriteErrorLog 10, 10, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT   
    END

	IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN mCustomerPhoto cp ON i.wRefRID = cp.wRefRid WHERE cp.RowID IS NOT NULL) BEGIN	
		set @vLogInfo = 
					'<RefRid:' + fns.ToString(@sRefRid) 					
					+ ', HasPhoto:' + fns.ToString(@sHasPhoto) + 
					+ ', HasIDCopy:' + fns.ToString(@sHasIDCopy) +
					+ ', HasPassport:' + fns.ToString(@sHasPassport) +
					+ ', HasAppForm:' + fns.ToString(@sHasAppForm) +
					+ ', COUNT:' + fns.ToString(@sCnt) + '>' + 
					+ '<Error:'+ 'Duplicate RefRid' +'>' --isnull(cast(ERROR_NUMBER() as nvarchar),'') +':'+ isnull(ERROR_MESSAGE(),'') +'>'	
			SELECT @sProc = OBJECT_NAME(@@PROCID)
			exec spa.WriteErrorLog 10, 10, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END
	ELSE BEGIN
		insert into 
        	mCustomerPhoto (RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid) 
        select 
        	RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid
        from 
        	inserted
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
CREATE TRIGGER [dbo].[treCustomerPhotoUpdate]
   ON  [dbo].[mCustomerPhoto]
   Instead of Update
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRid bigint, @sOrgRefRid bigint, @sNewRefRid bigint
	DECLARE @sHasPhoto varchar(1),
			@sHasIDCopy varchar(1),
			@sHasPassport varchar(1),
			@sHasAppForm varchar(1)
	DECLARE @vLogInfo NVARCHAR(4000), @sProc VARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(4000)	

	select Top 1
		   @sRid = RowID, 
		   @sNewRefRid = wRefRid,
		   @sHasPhoto = (CASE WHEN wPhoto is not null THEN 'Y' ELSE 'N' END),
		   @sHasIDCopy = (CASE WHEN wIDCopy is not null THEN 'Y' ELSE 'N' END),
		   @sHasPassport = (CASE WHEN wPassport is not null THEN 'Y' ELSE 'N' END),
		   @sHasAppForm = (CASE WHEN wAppForm is not null THEN 'Y' ELSE 'N' END)
		From inserted

	SET @sOrgRefRid = (SELECT wRefRid FROM mCustomerPhoto Where RowID = @sRid)
	IF (@sOrgRefRid != @sNewRefRid) BEGIN
		-- write log and correct RefRid
		set @vLogInfo = 
					'<RowID:' + fns.ToString(@sRid) + '>' + 
					'<RefRid:' + fns.ToString(@sOrgRefRid) + ' To ' + fns.ToString(@sNewRefRid)  
					+ ', HasPhoto:' + fns.ToString(@sHasPhoto) + 
					+ ', HasIDCopy:' + fns.ToString(@sHasIDCopy) +
					+ ', HasPassport:' + fns.ToString(@sHasPassport) +
					+ ', HasAppForm:' + fns.ToString(@sHasAppForm) + '>' + 
					+ '<Error:'+ 'RefRid MissMatch' +'>'
		SELECT @sProc = OBJECT_NAME(@@PROCID)
		exec spa.WriteErrorLog 10, 10, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END
	--------- 
	-- no need to update refRid
	UPDATE cp
		SET wPhoto = i.wPhoto
			,wIDCopy = i.wIDCopy
			,wPassport = i.wPassport
			,wAppForm = i.wAppForm
			,wUpdBy = i.wUpdBy
			,wUpdDt = i.wUpdDt
			,wPhotoDt = i.wPhotoDt
			,wIDCopyDt = i.wIDCopyDt
			,wPassportDt = i.wPassportDt
			,wAppFormDt = i.wAppFormDt
			,wImportRid = i.wImportRid
	From mCustomerPhoto cp
	inner join inserted i on i.RowID=cp.RowID		
END

GO
ALTER TABLE [dbo].[mCustomerPhoto] ADD CONSTRAINT [PK__mCustomerPhoto__3864608B] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET ANSI_PADDING ON
GO
SET ANSI_WARNINGS ON
GO
SET ARITHABORT ON
GO
SET CONCAT_NULL_YIELDS_NULL ON
GO
SET NUMERIC_ROUNDABORT OFF
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UQ_mCustomerPhoto_wImportRid] ON [dbo].[mCustomerPhoto] ([wImportRid]) WHERE ([wImportRid] IS NOT NULL) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomerPhoto01] ON [dbo].[mCustomerPhoto] ([wRefRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
