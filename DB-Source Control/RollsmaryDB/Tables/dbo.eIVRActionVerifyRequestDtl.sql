CREATE TABLE [dbo].[eIVRActionVerifyRequestDtl]
(
[RowID] [bigint] NOT NULL,
[wIVRActionVerifyRequestRid] [bigint] NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wIVRActionVerifyRequestRid] DEFAULT ((0)),
[wSeqNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wAgentCodeIn] DEFAULT (''),
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wActionType] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wAmount] DEFAULT ((0)),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wRatio] DEFAULT ((0)),
[wTranGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wTranGuid] DEFAULT (''),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wSourceCurrCode] DEFAULT (''),
[wSourceAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eIVRActionVerifyRequestDtl_wSourceAmount] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treIVRActionVerifyRequestDtlLog] ON [dbo].[eIVRActionVerifyRequestDtl]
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
        	SELECT RowID, wAgentCodeIn FROM inserted
            UNION
            (SELECT RowID, wAgentCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, NULL, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, NULL, @sNow
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eIVRActionVerifyRequestDtl] ADD CONSTRAINT [PK_eIVRActionVerifyRequestDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
