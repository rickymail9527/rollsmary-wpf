CREATE TABLE [dbo].[mOperateComp] (
    [RowID]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCName]                   NVARCHAR (50)   CONSTRAINT [DF__mOperateC__wCNam__58DE7F1A] DEFAULT ('') NOT NULL,
    [wStatus]                  CHAR (1)        CONSTRAINT [DF__mOperateC__wStat__59D2A353] DEFAULT ('A') NOT NULL,
    [wCreateDateTime]          DATETIME2 (7)   CONSTRAINT [DF__mOperateC__wCrea__5AC6C78C] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRemark]                  NVARCHAR (1000) NULL,
    [wTerminatedDateTime]      DATETIME2 (7)   NULL,
    [wMain]                    BIT             CONSTRAINT [DF__mOperateC__wMain__34D6F425] DEFAULT ((0)) NOT NULL,
    [wCompGrp]                 VARCHAR (15)    NULL,
    [wCompGrpMain]             BIT             CONSTRAINT [DF__mOperateC__wComp__06703FA0] DEFAULT ((0)) NULL,
    [wUpdBy]                   BIGINT          NULL,
    [wUpdDt]                   DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCommRate]                NUMERIC (18, 4) CONSTRAINT [DF__mOperateC__wComm__6F589B75] DEFAULT ((0)) NOT NULL,
    [wAppBidTakeRest]          CHAR (1)        CONSTRAINT [DF__mOperateC__wAppB__6A2A9D5B] DEFAULT ('Y') NOT NULL,
    [wIsOutside]               CHAR (1)        CONSTRAINT [DF__mOperateC__wIsOu__3A30A61F] DEFAULT ('N') NOT NULL,
    [wCredit]                  NUMERIC (18, 4) NULL,
    [wCompGroup]               VARCHAR (30)    CONSTRAINT [DF__mOperateC__wComp__067BF7EF] DEFAULT ('') NOT NULL,
    [wIsCheckCredit]           CHAR (1)        CONSTRAINT [DF_mOperateComp_wIsCheckCredit] DEFAULT ('N') NOT NULL,
    [wIsCheckCreditAddCapital] CHAR (1)        DEFAULT ('N') NOT NULL,
    [wCreditHoldMultiple]      NUMERIC (4, 2)  NULL,
    [wIsMainComp]              CHAR (1)        DEFAULT ('N') NULL,
    CONSTRAINT [mOperateComp_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO
