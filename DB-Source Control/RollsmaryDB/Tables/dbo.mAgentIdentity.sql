CREATE TABLE [dbo].[mAgentIdentity]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIdentity_wValue] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_mAgentIdentity_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mAgentIdentity_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentIdentity_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentIdentity_Label] ON [dbo].[mAgentIdentity]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = ma.wCompNo,
		@sUpdBy = i.wUpdBy
		FROM Inserted i
		INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = i.wAgentCodeIn


		IF @sAgentCodeIn <> '' BEGIN
			SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
							',@pIsUpdate = ''Y''' +
							',@pErrCode=@pErrCode OUTPUT' + 
							',@pErrMsg=@pErrMsg OUTPUT' 
			
			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_IDENTITY',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_IDENTITY',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )
			
		END
		
	END
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmAgentIdentityLog]
ON [dbo].[mAgentIdentity]
WITH EXECUTE
AS
CALLER
FOR INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sNow DATETIME = GETDATE();
    DECLARE @sContext_info VARBINARY(128);

    SET @sContext_info = CONTEXT_INFO();

    IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog'
    BEGIN
	   DECLARE
		  @sTableName	 VARCHAR(50)	= '',
		  @sEventType	 VARCHAR(1),
		  @sCompNo	 INT,
		  @sCageCodeIn	 VARCHAR(14),
		  @sAgentCodeIn VARCHAR(14),
		  @sRowId		 BIGINT,
		  @sContentOld	 NVARCHAR(MAX) = '',
		  @sContentNew	 NVARCHAR(MAX) = '',
		  @sUpdBy		 BIGINT,
		  @sUpdDt		 DATETIME2(6),
		  @sRtnCode	 INT,
		  @pErrMsg	 NVARCHAR(2000);

	   SELECT @sTableName = OBJECT_NAME(parent_id)FROM sys.triggers WHERE object_id = @@PROCID;

	   IF EXISTS (SELECT * FROM inserted)
		  IF EXISTS (SELECT * FROM deleted)
			 SELECT @sEventType = 'u';
		  ELSE
			 SELECT @sEventType = 'i';
	   ELSE IF EXISTS (SELECT * FROM deleted)
			  SELECT @sEventType = 'd';
	   ELSE
		  SELECT @sEventType = '-';

	   DECLARE curData CURSOR
	   FOR
	   SELECT
		  RowID,
		  0,
		  '',
		  wAgentCodeIn,
		  wUpdBy,
		  wUpdDt,
		  (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
		  (SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
	   FROM inserted i
	   UNION
	   SELECT
		  RowID,
		  0,
		  '',
		  wAgentCodeIn,
		  wUpdBy,
		  wUpdDt,
		  '' AS wContentNew,
		  (SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
	   FROM deleted d
	   WHERE @sEventType = 'd';
	   OPEN curData;
	   FETCH NEXT FROM curData
	   INTO
		  @sRowId,
		  @sCompNo,
		  @sCageCodeIn,
		  @sAgentCodeIn,
		  @sUpdBy,
		  @sUpdDt,
		  @sContentNew,
		  @sContentOld;
	   WHILE (@@FETCH_STATUS = 0)
	   BEGIN
		  EXEC spa.WriteTableLog
			 @sCompNo,
			 @sCageCodeIn,
			 @sAgentCodeIn,
			 @sRowId,
			 @sTableName,
			 @sContentOld,
			 @sContentNew,
			 @sEventType,
			 @sUpdBy,
			 @sUpdDt;

		  FETCH NEXT FROM curData
		  INTO
			 @sRowId,
			 @sCompNo,
			 @sCageCodeIn,
			 @sAgentCodeIn,
			 @sUpdBy,
			 @sUpdDt,
			 @sContentNew,
			 @sContentOld;
	   END;

	   CLOSE curData;
	   DEALLOCATE curData;
    END;
END;
GO
ALTER TABLE [dbo].[mAgentIdentity] ADD CONSTRAINT [PK_mAgentIdentity] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentIdentity] ADD CONSTRAINT [IX_mAgentIdentity] UNIQUE NONCLUSTERED  ([wAgentCodeIn], [wDeptRid], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentIdentity_01] ON [dbo].[mAgentIdentity] ([wType], [wValue]) INCLUDE ([wAgentCodeIn], [wDeptRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
