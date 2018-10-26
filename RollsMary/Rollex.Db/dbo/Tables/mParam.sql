CREATE TABLE [dbo].[mParam] (
    [RowID]            BIGINT        IDENTITY (1, 1) NOT NULL,
    [wFunctionCd]      VARCHAR (40)  NOT NULL,
    [wParamName]       VARCHAR (200) CONSTRAINT [DF__mParam__wParamNa__4FABB149] DEFAULT ('') NOT NULL,
    [wLabelName]       VARCHAR (50)  NOT NULL,
    [wParamType]       VARCHAR (10)  NOT NULL,
    [wDesc]            NVARCHAR (50) NULL,
    [wSourceType]      VARCHAR (10)  NULL,
    [wSource]          VARCHAR (100) NULL,
    [wInputValidation] VARCHAR (300) NULL,
    [wIsNull]          CHAR (1)      CONSTRAINT [DF__mParam__wIsNull__696B834C] DEFAULT ('Y') NOT NULL,
    [wInternalRemark]  NVARCHAR (30) NULL,
    [wHasAllOption]    CHAR (1)      CONSTRAINT [DF__mParam__wHasAllO__68775F13] DEFAULT ('N') NOT NULL,
    [wSort]            INT           NULL,
    CONSTRAINT [PK_mParam] PRIMARY KEY CLUSTERED ([RowID] ASC, [wFunctionCd] ASC)
);








GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'TEXT/COMBO/LIST/CHECK', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mParam', @level2type = N'COLUMN', @level2name = N'wParamType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Regular Expression', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mParam', @level2type = N'COLUMN', @level2name = N'wInputValidation';

