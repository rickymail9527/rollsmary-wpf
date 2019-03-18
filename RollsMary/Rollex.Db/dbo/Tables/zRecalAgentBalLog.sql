CREATE TABLE [dbo].[zRecalAgentBalLog] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCurDateTime]       DATETIME2 (7)   NULL,
    [wIsUpdate]          VARCHAR (1)     NULL,
    [wAgentCodeIn]       VARCHAR (14)    CONSTRAINT [DF__zRecalAge__wAgen__6B7230A1] DEFAULT ('') NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    CONSTRAINT [DF_zRecalAgentBalLog_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCounter]           VARCHAR (2)     CONSTRAINT [DF_zRecalAgentBalLog_wCounter] DEFAULT ('1') NOT NULL,
    [wCurrCode]          VARCHAR (3)     CONSTRAINT [DF__zRecalAge__wCurr__6C6654DA] DEFAULT (N'HKD') NOT NULL,
    [wStoreCashChip]     NUMERIC (18, 6) CONSTRAINT [DF__zRecalAge__wStor__6D5A7913] DEFAULT ((0)) NOT NULL,
    [wMthInterestAmt]    NUMERIC (18, 6) CONSTRAINT [DF__zRecalAge__wMthI__6E4E9D4C] DEFAULT ((0)) NULL,
    [wCapitalAmt]        NUMERIC (18, 6) CONSTRAINT [DF__zRecalAge__wCapi__6F42C185] DEFAULT ((0)) NULL,
    [wForeignCapitalAmt] NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wFore__7036E5BE] DEFAULT ((0)) NOT NULL,
    [wFreezeAmt]         NUMERIC (18, 6) CONSTRAINT [DF__zRecalAge__wFree__712B09F7] DEFAULT ((0)) NULL,
    [wYellowAmt]         NUMERIC (18, 6) CONSTRAINT [DF__zRecalAge__wYell__721F2E30] DEFAULT ((0)) NULL,
    [wOperateAmt]        NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wOper__73135269] DEFAULT ((0)) NULL,
    [wHoldChipAmt]       NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wHold__740776A2] DEFAULT ((0)) NULL,
    [wStoreChip]         NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wStor__74FB9ADB] DEFAULT ((0)) NOT NULL,
    [wChip_Store]        NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wChip__75EFBF14] DEFAULT ((0)) NOT NULL,
    [wChip_Win]          NUMERIC (18, 4) CONSTRAINT [DF__zRecalAge__wChip__76E3E34D] DEFAULT ((0)) NOT NULL,
    [wLineGrp]           NVARCHAR (10)   NULL,
    [wGroupMarkerAmt]    NUMERIC (18, 4) CONSTRAINT [DF_zRecalAgentBalLog_wGroupMarkerAmt] DEFAULT ('0') NULL,
    CONSTRAINT [PK_zRecalAgentBalLog] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);





