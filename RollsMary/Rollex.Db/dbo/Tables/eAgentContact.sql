CREATE TABLE [dbo].[eAgentContact] (
    [RowID]             BIGINT          NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   NOT NULL,
    [wDeptRid]          BIGINT          NOT NULL,
    [wTeamRid]          BIGINT          NOT NULL,
    [wContactMethod]    VARCHAR (10)    CONSTRAINT [DF_eAgentContact_wContactMethod] DEFAULT ('') NOT NULL,
    [wContactCategory]  VARCHAR (20)    CONSTRAINT [DF_eAgentContact_wContactCategory] DEFAULT ('') NOT NULL,
    [wContactPersonRid] BIGINT          NOT NULL,
    [wContactNumber]    VARCHAR (20)    CONSTRAINT [DF_eAgentContact_wContactNumber] DEFAULT ('') NOT NULL,
    [wContactLocation]  NVARCHAR (100)  CONSTRAINT [DF_eAgentContact_wContactLocation] DEFAULT ('') NOT NULL,
    [wContactDateTime]  DATETIME2 (7)   NOT NULL,
    [wContactContent]   NVARCHAR (2000) NOT NULL,
    [wCurrCode]         VARCHAR (3)     CONSTRAINT [DF_eAgentContact_wCurrCode] DEFAULT ('') NOT NULL,
    [wExpenseAmt]       DECIMAL (18, 4) CONSTRAINT [DF_eAgentContact_wExpenseAmt] DEFAULT ((0)) NOT NULL,
    [wTeamShare]        VARCHAR (200)   NOT NULL,
    [wDeptShare]        VARCHAR (200)   NOT NULL,
    [wRemark]           NVARCHAR (2000) CONSTRAINT [DF_eAgentContact_wRemark] DEFAULT ('') NOT NULL,
    [wStatus]           CHAR (1)        CONSTRAINT [DF_eAgentContact_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]            BIGINT          NOT NULL,
    [wUpdDt]            DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eAgentContact] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);







