CREATE TABLE [dbo].[eSettleItemSetLevel] (
    [RowID]           BIGINT       NOT NULL,
    [wAgentCodeIn]    VARCHAR (14) NOT NULL,
    [wLvlAgentCodeIn] VARCHAR (14) NOT NULL,
    [wAgentLevel]     INT          NOT NULL,
    [wType]           VARCHAR (6)  NULL,
    [wEffectYearMth]  VARCHAR (6)  NULL,
    [wExpireYearMth]  VARCHAR (6)  NULL,
    [wIsShareGrp]     CHAR (1)     NULL,
    [wShareLevel]     INT          NULL,
    CONSTRAINT [eSettleItemSetLevel_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);






GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel02]
    ON [dbo].[eSettleItemSetLevel]([wLvlAgentCodeIn] ASC, [wAgentCodeIn] ASC, [wEffectYearMth] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel01]
    ON [dbo].[eSettleItemSetLevel]([wAgentCodeIn] ASC, [wLvlAgentCodeIn] ASC, [wEffectYearMth] ASC) WITH (DATA_COMPRESSION = PAGE);

