CREATE TABLE [dbo].[eOperateTranComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateCompRID] [bigint] NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wRati__300424B4] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eOperateT__wUpdB__30F848ED] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eOperateT__wUpdD__5BE2A6F2] DEFAULT ([dbo].[fnUTC8Now]()),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wComm__76F9BD3D] DEFAULT ((0)),
[wFromApp] [bit] NOT NULL CONSTRAINT [DF__eOperateT__wFrom__6471C405] DEFAULT ((0)),
[wAgentCodeInBid] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranComp_wLock] DEFAULT ('N'),
[wOperateTranDtlRID] [bigint] NOT NULL CONSTRAINT [DF__eOperateT__wOper__078C1F06] DEFAULT ((-1)),
[wSectionNo] [int] NOT NULL CONSTRAINT [DF_eOperateTranComp_wSectionNo] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[treOperateTranCompLog] ON [dbo].[eOperateTranComp]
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
        	SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[eOperateTranComp] ADD CONSTRAINT [eOperateTranComp_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranComp_02] ON [dbo].[eOperateTranComp] ([wOperateTranDtlRID], [wSectionNo]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eOperateTranComp_01] ON [dbo].[eOperateTranComp] ([wOperateTranRID], [wOperateTranDtlRID]) ON [OLTP_DFG]
GO
