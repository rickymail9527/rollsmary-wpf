SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSMessageLang]
	@pRefRowID BIGINT,
    @pSource as varchar(30)=''
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wLang,wSource='RollsMary' from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wLang,wSource='RollsMary' from arch.vwSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, RefRowID AS wRefRowID, Lang AS wLang,wSource='SUNERP' from SUNERP.dbo.SMSDtl WITH (nolock)
	), cteAllSMSMessage AS (
		SELECT RowID, wRefRowID, wLang, wMessage,wSource='RollsMary' FROM dbo.eSMSMessage AS esms WITH (nolock)
		UNION ALL
		SELECT RowID, wRefRowID, wLang, wMessage,wSource='RollsMary' FROM arch.vwSMSMessage AS vsms WITH (nolock)
		UNION ALL
		SELECT RowID, RefRowID AS wRefRowID, Lang AS wLang, [Message] AS wMessage,wSource='SUNERP' FROM SUNERP.dbo.SMSMessage AS vsms WITH (nolock)
	),
	cteData AS
	(
		SELECT es.[RowID]
			,es.[wRefRowID]
			,es.[wLang]
			,es.[wMessage]
			,es.[wSource]
		FROM cteAllSMSMessage AS es
		LEFT JOIN cteAllSMSDtl AS el
			ON es.wRefRowID = el.wRefRowID AND
				es.wLang = el.wLang AND
				es.wSource = el.wSource
		WHERE es.wRefRowID = @pRefRowID AND
		      (es.wSource = @pSource OR @pSource='')
	),cteCnt AS(
		SELECT COUNT(*) AS wRecordCount FROM cteData
		)
	SELECT * FROM cteData,cteCnt
END

GO
