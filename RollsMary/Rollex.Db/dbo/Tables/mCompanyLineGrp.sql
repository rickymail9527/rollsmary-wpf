CREATE TABLE [dbo].[mCompanyLineGrp] (
    [RowID]                  INT             IDENTITY (1, 1) NOT NULL,
    [wCompNo]                INT             NOT NULL,
    [wCageCodeIn]            VARCHAR (14)    CONSTRAINT [DF_mCompanyLineGrp_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wLineGrp]               NVARCHAR (10)   NULL,
    [wEffectYearMth]         VARCHAR (6)     NULL,
    [wExpireYearMth]         VARCHAR (6)     NULL,
    [wSettleExcludeLineGrp]  NVARCHAR (40)   NULL,
    [wSettleSetCopyTo]       VARCHAR (100)   NULL,
    [wInstantComm]           NUMERIC (18, 4) CONSTRAINT [DF__mCompanyL__wInst__0] DEFAULT ((0)) NULL,
    [wHaveCounter]           SMALLINT        CONSTRAINT [DF__mCompanyL__wHave__0] DEFAULT ((0)) NULL,
    [wCounterExcludeLineGrp] NVARCHAR (20)   NULL,
    [wSwitchSiteTo]          VARCHAR (40)    NULL,
    [wLineGrpCompCName]      NVARCHAR (40)   NULL,
    [wPlaceExcludeLineGrp]   NVARCHAR (20)   NULL,
    [wLineGrpCompEName]      NVARCHAR (50)   NULL,
    [wIsTelbSite]            CHAR (1)        NOT NULL,
    [wCompCName_IOU]         NVARCHAR (40)   CONSTRAINT [DF_mCompanyLineGrp_wCompCName_IOU] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__mCompanyLineGrp] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
















GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'[1] - Have Counter, 
[-1] - No Counter but need to login and check agent info, 
[0] - No Counter And no need to login [use to copy 佣金設定Setting],
[-2] - No Counter but belong to other line group', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCompanyLineGrp', @level2type = N'COLUMN', @level2name = N'wHaveCounter';


GO
CREATE NONCLUSTERED INDEX [PI_mCompanyLineGrp01]
    ON [dbo].[mCompanyLineGrp]([wLineGrp] ASC, [wCompNo] ASC, [wCageCodeIn] ASC)
    ON [PRIMARY];

