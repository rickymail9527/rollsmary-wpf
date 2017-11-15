CREATE TABLE [dbo].[eContactTran] (
    [RowID]              BIGINT          NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wContactType]       VARCHAR (30)    NOT NULL,
    [wRefNo]             VARCHAR (30)    NOT NULL,
    [wLocation]          NVARCHAR (50)   CONSTRAINT [DF_eContactTran_wLocation] DEFAULT (N'') NOT NULL,
    [wDeptCd]            VARCHAR (30)    CONSTRAINT [DF_eContactTran_wDeptCd] DEFAULT ('') NOT NULL,
    [wCategoryCd]        VARCHAR (30)    NOT NULL,
    [wExpAmount]         NUMERIC (18, 4) CONSTRAINT [DF_eContactTran_wExpAmount] DEFAULT ((0)) NOT NULL,
    [wExpAmountCurrCode] VARCHAR (3)     NOT NULL,
    [wDateFrom]          DATETIME2 (7)   NOT NULL,
    [wDateTo]            DATETIME2 (7)   NOT NULL,
    [wIsFullDay]         CHAR (1)        CONSTRAINT [DF_eContactTran_wIsFullDay] DEFAULT ('N') NOT NULL,
    [wContent]           NVARCHAR (200)  CONSTRAINT [DF_eContactTran_wContent] DEFAULT (N'') NOT NULL,
    [wContactStatus]     VARCHAR (20)    NOT NULL,
    [wCancelRemark]      NVARCHAR (500)  CONSTRAINT [DF_eContactTran_wCancelRemark] DEFAULT ('') NOT NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF_eContactTran_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]             DATETIME2 (7)   NOT NULL,
    [wCrtBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wContactTypeName]   NVARCHAR (100)  CONSTRAINT [DF_eContactTran_wContactTypeName] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eContactTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO


