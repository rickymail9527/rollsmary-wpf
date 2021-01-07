SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetTelebetTranCheckOut] (@pSessionID BIGINT)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT ettco.RowID ,
           ettco.wCompNo ,
           ettco.wCageCodeIn ,
           ettco.wCurDateTime ,
           ettco.wSessionID ,
           ettco.wSeqNo ,
           ettco.wCapital ,
           ettco.wCapital_C ,
           ettco.wCapital_S ,
           ettco.wCapital_I ,
           ettco.wCapital_CI ,
           ettco.wCapital_MI ,
           ettco.wRolling ,
           ettco.wTableCheckOutAmt ,
           ettco.wWinLoss ,
           ettco.wTips ,
           ettco.wPropsChipRollTranRid ,
           ettco.wFundInAmt ,
           ettco.wWithdrawal_Capital ,
           ettco.wWithdrawal_Win,
		   ettco.wIsExit,
		   ettco.wType
	FROM dbo.eTelebetTranCheckOut ettco
	WHERE ettco.wSessionID = @pSessionID
END
GO
