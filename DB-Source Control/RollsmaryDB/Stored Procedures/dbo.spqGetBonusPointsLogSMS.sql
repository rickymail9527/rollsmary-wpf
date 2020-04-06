SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetBonusPointsLogSMS] @pRowID AS BIGINT
AS
BEGIN
		;

	WITH cteMsg --Sub Level Message
	AS (
		SELECT bp.RowID
			,dbo.fnReplaceTagString(dbo.fnReplaceTagString(sms.wMessage, '<wAgentCode>', fbp.wAgentCode), '<wPoints>', Format(fbp.wPoints / (CASE WHEN isnull(bp.wWrittenLang, 'HKG') = 'HKG' or isnull(bp.wWrittenLang, 'HKG') = 'CHN' then 10000 else 1000000 END), '##,##0.####')) AS wMessage
		FROM (
			SELECT *
			FROM vwBonusPointsLog
			WHERE RowID = @pRowID
			) AS bp
		INNER JOIN mAgentLevel AS lv
			ON bp.wAgentCodeIn = lv.wLvlAgentCodeIn
				AND bp.wYearMth >= lv.wEffectYearMth
				AND bp.wYearMth <= CASE WHEN lv.wExpireYearMth = '' THEN convert(NVARCHAR(6), dateadd(hour, 8, getutcdate()), 112) ELSE lv.wExpireYearMth END
		INNER JOIN vwBonusPoints AS fbp
			ON lv.wAgentCodeIn = fbp.wAgentCodeIn
				AND fbp.wYearMth = bp.wYearMth
				AND bp.wAgentCodeIn != fbp.wAgentCodeIn
				AND fbp.wLineRolling > 0
				,mSMSLanguage AS sms
		WHERE sms.wItemCode = 'tagBonusPointsSubMsg'
			AND sms.wLangCode = isnull(bp.wWrittenLang, 'HKG')
		)
	--Main Record
	SELECT REPLACE(REPLACE(STUFF((
				SELECT ',' + wMessage
				FROM cteMsg msg
				WHERE bp.RowID = msg.RowID
				FOR XML PATH('')
				), 1, 1, ''),'&lt;','<'),'&gt;','>')   AS wSubMessage
		,bp.*
	FROM vwBonusPointsLog AS bp
	WHERE bp.RowID = @pRowID
END



GO
