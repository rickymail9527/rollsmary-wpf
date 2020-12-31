SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIVRActionVerifyRequestDtl] (
	/*

			版面: 查數易 --> 認證 --> IVR認證
			Remark: 

			exec [spq].[GetIVRActionVerifyRequestDtl] -1,-1
	*/
	@pRowID BIGINT = - 1,
	@pIVRActionVerifyRequestRid BIGINT = - 1
	)
AS
BEGIN
	BEGIN
		SET NOCOUNT ON;

		SELECT iavrd.RowID,
			iavrd.wIVRActionVerifyRequestRid,
			iavrd.wSeqNo,
			iavrd.wAgentCodeIn AS wToAgentCodeIn,
			iavrd.wActionType,
			iavrd.wCurrCode,
			iavrd.wAmount,
			iavrd.wRatio,
			iavrd.wTranGuid,
			iavrd.wSourceCurrCode,
			iavrd.wSourceAmount,
			iavr.wAgentCodeIn AS wFrAgentCodeIn,
			iavr.wCurDateTime,
			iavr.wTelExt_In,
			iavr.wGuid,
			iavr.wLang,
			iavr.wIsTeleBet,
			iavr.wStatus,
			iavr.wUpdBy,
			iavr.wUpdDt,
			m.wAgentCode AS wFrAgentCode,
			m.wAgentCode_Old AS wFrAgentCode_Old,
			m.wCName AS wFrAgentCName,
			m.wAgentCode_Display AS wFrAgentCode_Display,
			ma.wAgentCode AS wToAgentCode,
			ma.wAgentCode_Old AS wToAgentCode_Old,
			ma.wCName AS wToAgentCName,
			ma.wAgentCode_Display AS wToAgentCode_Display,
			mu.wCName AS wUpdCName
		FROM dbo.eIVRActionVerifyRequest iavr
		INNER JOIN dbo.eIVRActionVerifyRequestDtl iavrd
			ON iavrd.wIVRActionVerifyRequestRid = iavr.RowID
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = iavr.wAgentCodeIn
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = iavrd.wAgentCodeIn
		LEFT JOIN dbo.mUsr mu
			ON mu.RowID = iavr.wUpdBy
		WHERE (
				iavrd.RowID = @pRowID
				OR ISNULL(@pRowID, - 1) <= 0
				)
			AND (
				iavrd.wIVRActionVerifyRequestRid = @pIVRActionVerifyRequestRid
				OR ISNULL(@pIVRActionVerifyRequestRid, - 1) <= 0
				)
	END;
END
GO
