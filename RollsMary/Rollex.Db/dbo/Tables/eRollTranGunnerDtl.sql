CREATE TABLE [dbo].[eRollTranGunnerDtl] (
    [RowID]     BIGINT          NOT NULL,
    [wTranNo]   VARCHAR (14)    NOT NULL,
    [wGunnerID] VARCHAR (30)    NOT NULL,
    [wRolling]  NUMERIC (18, 4) NOT NULL,
    [wUpdBy]    BIGINT          NOT NULL,
    [wUpdDt]    DATETIME2 (7)   NOT NULL,
    [wStatus]   CHAR (1)        NOT NULL,
    CONSTRAINT [PK_eRollTranGunnerRoll] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

