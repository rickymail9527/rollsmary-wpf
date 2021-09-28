CREATE TABLE [dbo].[eRoveTran] (
    [RowID]                 BIGINT         NOT NULL,
    [wCompNo]               INT            NOT NULL,
    [wAgentCodeIn]          VARCHAR (14)   NOT NULL,
    [wTranNo]               VARCHAR (14)   CONSTRAINT [DF_eRoveTran_wTranNo] DEFAULT ((0)) NOT NULL,
    [wCustomerRid]          BIGINT         NULL,
    [wCurDateTime]          DATETIME2 (7)  NOT NULL,
    [wUpdBy]                BIGINT         NOT NULL,
    [wUpdDt]                DATETIME2 (7)  NOT NULL,
    [wAuthBy]               BIGINT         NULL,
    [wStatus]               CHAR (1)       CONSTRAINT [DF_eRoveTran_wStatus] DEFAULT ('O') NOT NULL,
    [wIsVoid]               CHAR (1)       CONSTRAINT [DF_eRoveTran_wIsVoid] DEFAULT ('N') NOT NULL,
    [wIsBlacklist]          CHAR (1)       CONSTRAINT [DF_eRoveTran_wIsBlacklist] DEFAULT ('N') NOT NULL,
    [wDate]                 DATE           NOT NULL,
    [wCompName]             NVARCHAR (50)  NOT NULL,
    [wRoomName]             NVARCHAR (50)  NOT NULL,
    [wMembershipNo]         VARCHAR (50)   NOT NULL,
    [wAgentCName]           NVARCHAR (30)  NOT NULL,
    [wAgentEName]           NVARCHAR (40)  NOT NULL,
    [wAgentLastName]        NVARCHAR (30)  NOT NULL,
    [wAgentFirstName]       NVARCHAR (30)  NOT NULL,
    [wAgentIDNo]            VARCHAR (50)   NOT NULL,
    [wAgentLicenseNo]       VARCHAR (50)   NOT NULL,
    [wGender]               CHAR (1)       NOT NULL,
    [wCustCName]            NVARCHAR (30)  NOT NULL,
    [wCustEName]            NVARCHAR (40)  NOT NULL,
    [wCustLastName]         NVARCHAR (30)  NOT NULL,
    [wCustFirstName]        NVARCHAR (30)  NOT NULL,
    [wCustIDType]           VARCHAR (10)   NOT NULL,
    [wCustIDNationality]    VARCHAR (30)   NOT NULL,
    [wCustIDExpiryDate]     DATE           NULL,
    [wCustIDNo]             VARCHAR (30)   NOT NULL,
    [wOccupation]           NVARCHAR (30)  NOT NULL,
    [wAddress]              NVARCHAR (200) NOT NULL,
    [wCountry]              NVARCHAR (20)  NOT NULL,
    [wSourceOfFund]         VARCHAR (50)   NOT NULL,
    [wOtherSourceOfFund]    NVARCHAR (50)  NOT NULL,
    [wBirthDate]            DATE           NULL,
    [wBirthPlace]           NVARCHAR (20)  NOT NULL,
    [wRemark]               NVARCHAR (200) NOT NULL,
    [wStaffNo]              VARCHAR (30)   NOT NULL,
    [wReviewedBy]           NVARCHAR (40)  NULL,
    [wReviewedByStaffNo]    VARCHAR (30)   NOT NULL,
    [wReviewedByStaffTitle] NVARCHAR (40)  NOT NULL,
    [wReviewDate]           DATE           NULL,
    [wReportNo]             VARCHAR (30)   NOT NULL,
    [wIsSamePerson]         CHAR (1)       CONSTRAINT [DF_eRoveTran_wIsSamePerson] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK_eRoveTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO
CREATE TRIGGER [dbo].[treRoveTranLog] ON dbo.eRoveTran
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
        	SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, '', wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'TBC', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTran', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'M, F', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTran', @level2type = N'COLUMN', @level2name = N'wGender';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Transaction Date', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTran', @level2type = N'COLUMN', @level2name = N'wDate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Using Counrty Code', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eRoveTran', @level2type = N'COLUMN', @level2name = N'wBirthPlace';

