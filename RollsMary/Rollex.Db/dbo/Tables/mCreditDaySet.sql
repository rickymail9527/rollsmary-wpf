CREATE TABLE [dbo].[mCreditDaySet] (
    [wLocation]   VARCHAR (50) NOT NULL,
    [wAgentType]  VARCHAR (20) NOT NULL,
    [wCurrCode]   VARCHAR (3)  NOT NULL,
    [wRollSource] VARCHAR (15) NOT NULL,
    [wCreditDay]  INT          NOT NULL,
    [wIsDefault]  CHAR (1)     CONSTRAINT [DF_mCreditDaySet_wIsDefault] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK_mCreditDaySet] PRIMARY KEY CLUSTERED ([wLocation] ASC, [wAgentType] ASC, [wCurrCode] ASC, [wRollSource] ASC)
);

