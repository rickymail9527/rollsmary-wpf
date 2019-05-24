CREATE TABLE [dbo].[eShiftUser] (
    [RowID]               BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompNo]             INT           NOT NULL,
    [wDeptCode]           VARCHAR (30)  NOT NULL,
    [wCageCodeIn]         VARCHAR (14)  NOT NULL,
    [wLineGrp]            NVARCHAR (10) NULL,
    [wDutyCompNo]         INT           NOT NULL,
    [wDate]               DATE          NOT NULL,
    [wShift]              CHAR (1)      NOT NULL,
    [wUserRID]            BIGINT        NOT NULL,
    [wStartDt]            DATETIME2 (7) NULL,
    [wEndDt]              DATETIME2 (7) NULL,
    [wUpdBy]              BIGINT        NOT NULL,
    [wUpdDt]              DATETIME2 (7) CONSTRAINT [DF__eShiftUse__wUpdD__45E18496] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGuid]               VARCHAR (30)  CONSTRAINT [DF_eShiftUser_wGuid] DEFAULT ('') NOT NULL,
    [wType]               VARCHAR (15)  NULL,
    [wOperateLocationGrp] BIGINT        NULL,
    CONSTRAINT [PK__eShiftUser] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







