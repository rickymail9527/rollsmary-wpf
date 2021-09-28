CREATE TABLE [dbo].[ePushData]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTarget] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePushData_wKey] DEFAULT (''),
[wDetails] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePushData_wDetails] DEFAULT (''),
[wStatusCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePushData_wStatusCode] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trePushDataInsert] ON [dbo].[ePushData]
WITH EXECUTE AS CALLER
FOR INSERT
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE 
    	@sKey			VARCHAR(200),
		@sType			VARCHAR(50),
		@sStatusCode	VARCHAR(50),
		@sStartTime		DATETIME2,
		@sEndTime		DATETIME2

    SELECT @sKey=wKey, @sType=wType, @sStatusCode=wStatusCode, @sEndTime=wUpdDt from Inserted 

	-- 1000 客戶已掛線
	IF (@sType ='CISCO' AND @sStatusCode = '1000' AND ISNULL(@sKey, '')!='') BEGIN	

		-- Get Start Call Time
		SELECT @sStartTime=MIN(wUpdDt) FROM dbo.ePushData WITH (NOLOCK) WHERE wType = 'CISCO' AND wKey=@sKey AND wStatusCode = '1200'
		
		-- Update eTelRequest Duration
		IF (@sStartTime IS NOT NULL AND @sEndTime IS NOT NULL) BEGIN
			UPDATE tr SET tr.wDuration = DATEDIFF(SECOND, @sStartTime, @sEndTime)
				FROM dbo.eTelRequest tr
				WHERE wKey = @sKey
		END
	END
END

GO
ALTER TABLE [dbo].[ePushData] ADD CONSTRAINT [PK_ePushData] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_ePushData01] ON [dbo].[ePushData] ([wKey], [wStatusCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_ePushData02] ON [dbo].[ePushData] ([wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
