CREATE TABLE [dbo].[eTransferCentre] (
    [wGuid]           VARCHAR (30)    NOT NULL,
    [wCompNo]         INT             NULL,
    [wCageCodeIn]     VARCHAR (14)    CONSTRAINT [DF_eTransferCentre_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCounter]        VARCHAR (2)     CONSTRAINT [DF_eTransferCentre_wCounter] DEFAULT ('1') NOT NULL,
    [wShiftDate]      DATE            CONSTRAINT [DF__eTransfer__wShif__72A93E15] DEFAULT (getdate()) NOT NULL,
    [wShift]          CHAR (1)        CONSTRAINT [DF__eTransfer__wShif__739D624E] DEFAULT ((0)) NOT NULL,
    [wUsrLineGrp]     NVARCHAR (MAX)  NULL,
    [wUpdBy]          BIGINT          NOT NULL,
    [wAuthBy]         BIGINT          NULL,
    [wUpdDt]          DATETIME2 (0)   NOT NULL,
    [wRemark]         NVARCHAR (500)  NULL,
    [wRollBackGuid]   VARCHAR (30)    NULL,
    [wRollBackUpdBy]  BIGINT          NULL,
    [wRollBackAuthBy] BIGINT          NULL,
    [wRollBackUpdDt]  DATETIME2 (0)   NULL,
    [wRollBackRemark] NVARCHAR (500)  NULL,
    [wSMSRemark]      NVARCHAR (1500) NULL,
    [wCanVoid]        CHAR (1)        CONSTRAINT [DF__eTransfer__wCanV__74918687] DEFAULT ('N') NOT NULL,
    [wType]           VARCHAR (10)    CONSTRAINT [DF_eTransferCentre_wType] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eTransfe__E9433AAA3D76647B] PRIMARY KEY CLUSTERED ([wGuid] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];












GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'綜合產生記錄先會為Y,
如果月結B數等會為N,控制權交由其他TABLE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eTransferCentre', @level2type = N'COLUMN', @level2name = N'wCanVoid';

