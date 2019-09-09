CREATE TABLE [dbo].[eCreditMarker] (
    [RowID]            BIGINT          IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    NOT NULL,
    [wDate]            DATE            NOT NULL,
    [wCreditAmt]       NUMERIC (18, 4) NOT NULL,
    [wMarkerAmt]       NUMERIC (18, 4) NOT NULL,
    [wMarkerExpireAmt] NUMERIC (18, 4) NOT NULL,
    [wCheckedAmt]      NUMERIC (18, 4) NOT NULL,
    CONSTRAINT [PK_eCreditMarker] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

