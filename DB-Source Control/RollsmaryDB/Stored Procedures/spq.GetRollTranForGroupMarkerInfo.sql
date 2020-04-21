SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*

*/
CREATE PROCEDURE [spq].[GetRollTranForGroupMarkerInfo] (
	 @pAgentCodeIn VARCHAR(14),
	 @pCompNo INT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		
		;With cteAllRollTran AS
		(
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wAgentCodeIn, wCurrCode, wCardCode,
			wRolling, wRollingKey, wChipCode, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wTableType,
			wShowType, wPlayType, wStatus
			from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wAgentCodeIn, wCurrCode, wCardCode,
			wRolling, wRollingKey, wChipCode, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wTableType,
			wShowType, wPlayType, wStatus 
			from dbo.eRollTran WITH (nolock)
		)
		SELECT
			rt.RowID,
			rt.wCompNo,
			rt.wCageCodeIn,
			rt.wTranNo,
			rt.wDate,
			rt.wAgentCodeIn,
			rt.wCurrCode,
			rt.wCardCode,
			rt.wRolling,
			rt.wRollingKey,
			rt.wChipCode,
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			rt.wTableType,
			rt.wShowType,
			wPlayType,
			a.wAgentCode,
			a.wCName,
			a.wAgentCode_Display,
			wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N')
		FROM
			cteAllRollTran rt ( NOLOCK )
			LEFT JOIN mAgent a WITH ( NOLOCK ) ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN eRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
										  AND rtd.wSeqNo = 1
		WHERE
			rt.wStatus = 'O'
			AND rt.wShowType = 'BG'
			AND rt.wAgentCodeIn = @pAgentCodeIn
			AND rt.wCompNo = @pCompNo;
			
	END;

GO
