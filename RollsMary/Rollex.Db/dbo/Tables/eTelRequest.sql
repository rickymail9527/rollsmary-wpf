CREATE TABLE [dbo].[eTelRequest] (
    [RowID]        BIGINT        IDENTITY (1, 1) NOT NULL,
    [wKey]         VARCHAR (200) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)  CONSTRAINT [DF_eTelRequest_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wType]        VARCHAR (50)  NOT NULL,
    [wTelExt_In]   VARCHAR (10)  CONSTRAINT [DF_eTelRequest_wTelExt_In] DEFAULT ('') NOT NULL,
    [wTelExt_Out]  VARCHAR (10)  CONSTRAINT [DF_eTelRequest_wTelExt_Out] DEFAULT ('') NOT NULL,
    [wTelNo]       VARCHAR (50)  NOT NULL,
    [wHasIVR]      CHAR (1)      NOT NULL,
    [wDuration]    INT           NOT NULL,
    [wStatus]      VARCHAR (20)  NOT NULL,
    [wCrtDt]       DATETIME2 (7) NOT NULL,
    [wUpdDt]       DATETIME2 (7) NOT NULL,
    CONSTRAINT [PK_eTelRequest] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);





