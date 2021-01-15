CREATE TABLE [dbo].[eChequeTran] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             CONSTRAINT [DF__eChequeTr__wComp__4F47C5E3] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    CONSTRAINT [DF__eChequeTr__wCage__503BEA1C] DEFAULT ('') NOT NULL,
    [wDate]        DATE            NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]       CHAR (1)        CONSTRAINT [DF__eChequeTr__wShif__531856C7] DEFAULT ('') NOT NULL,
    [wCounter]     VARCHAR (2)     CONSTRAINT [DF__eChequeTr__wCoun__540C7B00] DEFAULT ('') NOT NULL,
    [wTranType]    CHAR (2)        CONSTRAINT [DF__eChequeTr__wTran__55009F39] DEFAULT ('') NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eChequeTr__wAgen__55F4C372] DEFAULT ('') NOT NULL,
    [wBankCode]    VARCHAR (15)    CONSTRAINT [DF__eChequeTr__wBank__56E8E7AB] DEFAULT ('') NOT NULL,
    [wChqNo]       VARCHAR (15)    CONSTRAINT [DF__eChequeTr__wChqN__57DD0BE4] DEFAULT ('') NOT NULL,
    [wChqCodeIn]   VARCHAR (14)    CONSTRAINT [DF__eChequeTr__wChqC__58D1301D] DEFAULT ('') NOT NULL,
    [wChqDate]     DATE            NOT NULL,
    [wAmount]      NUMERIC (18, 4) CONSTRAINT [DF__eChequeTr__wAmou__5AB9788F] DEFAULT ((0)) NULL,
    [wRemark]      NVARCHAR (100)  CONSTRAINT [DF__eChequeTr__wRema__5BAD9CC8] DEFAULT ('') NOT NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__eChequeTran__4E53A1AA] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);











