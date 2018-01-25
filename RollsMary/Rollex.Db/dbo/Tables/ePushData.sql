CREATE TABLE [dbo].[ePushData] (
    [RowID]       BIGINT          IDENTITY (1, 1) NOT NULL,
    [wTarget]     VARCHAR (50)    NOT NULL,
    [wKey]        VARCHAR (200)   CONSTRAINT [DF_ePushData_wKey] DEFAULT ('') NOT NULL,
    [wValue]      NVARCHAR (2000) NOT NULL,
    [wType]       VARCHAR (50)    NOT NULL,
    [wDetails]    NVARCHAR (MAX)  CONSTRAINT [DF_ePushData_wDetails] DEFAULT ('') NOT NULL,
    [wStatusCode] VARCHAR (50)    CONSTRAINT [DF_ePushData_wStatusCode] DEFAULT ('') NOT NULL,
    [wUpdDt]      DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_ePushData] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];






GO
CREATE NONCLUSTERED INDEX [PI_ePushData02]
    ON [dbo].[ePushData]([wUpdDt] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_ePushData01]
    ON [dbo].[ePushData]([wKey] ASC, [wStatusCode] ASC)
    ON [PRIMARY];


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