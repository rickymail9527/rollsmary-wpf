SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetEventsByGroup]
    (	@pGameType	VARCHAR(20),
		@pLangRID	BIGINT	
    )
AS 
BEGIN
	DECLARE @vDataSet_GetPokerTranLst  TABLE
    (	RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
        PokerTranRID		BIGINT ,
        RefNo				VARCHAR(20),
		PokaiAppRID			VARCHAR(36),
		GameType			VARCHAR(15),
        CompetitionRID		VARCHAR(36),
		CompNo				INT,
		CompCName			NVARCHAR(30),
		CompEName			NVARCHAR(40),
		CageCodeIn			VARCHAR(14),
        TableRID			BIGINT,
        TableCName			NVARCHAR(30),
        CurrCode			VARCHAR(3),
        PokerDate			DATE,
        StartDT				DATETIME2(7),
		EndDT				DATETIME2(7),
		BigBlind            NUMERIC(18,4),
		SmallBlind          NUMERIC(18,4),
        MinCapital			NUMERIC(18,4),
		EntryFee			NUMERIC(18,4),
		RecStage			VARCHAR(10),
		MinPlayer			INT,
		MaxPlayer			INT,
		PrivacyJoin			VARCHAR(10),
		PrivacyView			VARCHAR(10),
		Remark				NVARCHAR(200),
		CrtBy				BIGINT,
		CrtByCName			NVARCHAR(30),
		CrtTimestamp		DATETIME2(7),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		UpdByCName			NVARCHAR(30),
		wLocation			VARCHAR(50),
		Timezone			INT,
		AgentCodeIn			VARCHAR(14),
		AgentRecStage		VARCHAR(14),
		PokerTranAgentRollStatus	CHAR(1)
    );

	INSERT INTO @vDataSet_GetPokerTranLst
	EXEC spq.GetPokerTranLst	@AgentCodeIn ='',
								@TranAgentRecStatus ='',
								@CompNo =10,
								@StartDateTime = '2019-03-27',
								@EndDateTime ='2019-07-23',
								@CurrCode = '',	
								@RecStatus ='',
								@TableCodeIn = ''


	SELECT	*
	FROM @vDataSet_GetPokerTranLst activeGame

	DECLARE @sLoopCnt INT = 0

	WHILE @sLoopCnt < (SELECT COUNT(*) FROM @vDataSet_GetPokerTranLst)
	BEGIN
		SET @sLoopCnt = @sLoopCnt + 1;
	END;

	END
GO
