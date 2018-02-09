CREATE TABLE [dbo].[zImportBFTran] (
    [wAgentCode]    NVARCHAR (20)  CONSTRAINT [DF_zImportBFTran_wAgentCode] DEFAULT ('') NULL,
    [wAgentName]    NVARCHAR (50)  CONSTRAINT [DF_zImportBFTran_wAgentName] DEFAULT ('') NULL,
    [wPeriodDesc]   NVARCHAR (20)  CONSTRAINT [DF_zImportBFTran_wPeriodDesc] DEFAULT ('') NULL,
    [wStar]         FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wStar] DEFAULT ((0)) NULL,
    [wNL]           FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wNL] DEFAULT ((0)) NULL,
    [wVen]          FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wVen] DEFAULT ((0)) NULL,
    [wCOD]          FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wCOD] DEFAULT ((0)) NULL,
    [wMGM]          FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wMGM] DEFAULT ((0)) NULL,
    [wWynn1]        FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wWynn1] DEFAULT ((0)) NULL,
    [wWynn2]        FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wWynn2] DEFAULT ((0)) NULL,
    [wWynn3]        FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wWynn3] DEFAULT ((0)) NULL,
    [wLKF]          FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wLKF] DEFAULT ((0)) NULL,
    [wTotal]        FLOAT (53)     CONSTRAINT [DF_zImportBFTran_wTotal] DEFAULT ((0)) NULL,
    [wRemark]       NVARCHAR (150) CONSTRAINT [DF_zImportBFTran_wRemark] DEFAULT ('') NULL,
    [wItemGrp]      NVARCHAR (10)  CONSTRAINT [DF_zImportBFTran_wItemGrp] DEFAULT ('') NULL,
    [wYearMth]      NVARCHAR (6)   NULL,
    [wAgentCodeIn]  NVARCHAR (20)  CONSTRAINT [DF_zImportBFTran_wAgentCodeIn] DEFAULT ('') NULL,
    [wPeriodCodeIn] NVARCHAR (20)  CONSTRAINT [DF_zImportBFTran_wPeriodCodeIn] DEFAULT ('') NULL,
    [wLineGrp]      NVARCHAR (10)  NULL
)
WITH (DATA_COMPRESSION = PAGE);





