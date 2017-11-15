CREATE TABLE [test].[mCustomer] (
    [RowID]          BIGINT         NOT NULL,
    [wCompNo]        INT            NOT NULL,
    [wCageCodeIn]    NVARCHAR (10)  NOT NULL,
    [wAgentCodeIn]   NVARCHAR (18)  NOT NULL,
    [wCustCName]     NVARCHAR (30)  NULL,
    [wCustEName]     NVARCHAR (40)  NULL,
    [wNickName]      NVARCHAR (40)  NULL,
    [wFeatureRemark] NVARCHAR (200) NULL,
    [wLikeRemark]    NVARCHAR (200) NULL,
    [wStatus]        NVARCHAR (2)   NOT NULL,
    [wType]          NVARCHAR (10)  NULL,
    [wUpdBy]         BIGINT         NULL,
    [wUpdDt]         DATETIME       NULL,
    [wIDNo]          VARCHAR (30)   NULL,
    [wEliteCodeIn]   NVARCHAR (18)  NULL,
    CONSTRAINT [PK_mCustomer] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO


