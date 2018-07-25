SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetTelebetTranInfo_EasyBet] (@pSessionID BIGINT)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ettieb.RowID ,
           ettieb.wCompNo ,
           ettieb.wCageCodeIn ,
           ettieb.wCurDateTime ,
		   ettieb.wType,
           ettieb.wDate ,
           ettieb.wYearMth ,
           ettieb.wSessionID ,
           ettieb.wSeqNo ,
           ettieb.wCapital ,
           ettieb.wCapital_C ,
           ettieb.wCapital_S ,
           ettieb.wCapital_I ,
           ettieb.wCapital_CI ,
           ettieb.wCapital_MI ,
           ettieb.wRolling ,
           ettieb.wTableCheckOutAmt ,
           ettieb.wWinLoss ,
           ettieb.wHasBet ,
           ettieb.wHasFundIn ,
           ettieb.wTips ,
           ettieb.wPropsChipRollTranRid ,
		   ettieb.wWithdrawal_Capital,
		   ettieb.wWithdrawal_Win
	FROM dbo.eTelebetTranInfo_EasyBet ettieb
	WHERE ettieb.wSessionID = @pSessionID

END
GO
