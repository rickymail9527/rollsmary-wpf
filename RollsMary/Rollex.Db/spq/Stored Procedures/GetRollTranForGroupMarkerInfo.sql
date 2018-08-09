/*

*/
CREATE PROCEDURE [spq].[GetRollTranForGroupMarkerInfo] (
	 @pAgentCodeIn VARCHAR(14),
	 @pCompNo INT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		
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
			eRollTran rt ( NOLOCK )
			LEFT JOIN mAgent a WITH ( NOLOCK ) ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN eRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
										  AND rtd.wSeqNo = 1
		WHERE
			rt.wStatus = 'O'
			AND rt.wShowType = 'BG'
			AND rt.wAgentCodeIn = @pAgentCodeIn
			AND rt.wCompNo = @pCompNo;
			
	END;