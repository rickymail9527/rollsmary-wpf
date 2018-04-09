CREATE PROCEDURE [util].[RecalStgBookingMisc]
	@pItemCd	VARCHAR(20) -- CUST_NAME
AS
BEGIN
	IF @pItemCd = 'CUST_NAME' BEGIN
		DELETE stg.eBookingMisc WHERE wItemCd = @pItemCd;
			
		INSERT INTO 
			[stg].[eBookingMisc] (wBookingRid, wLangCd, wItemCd, wValue)
		SELECT
			pdOut.wBookingRid, l.wLangCd, 
			wItem = @pItemCd, wValue = ISNULL(
			substring(
					(
						Select 
							',' + CASE WHEN l.wLangCd = 'zh-TW' THEN p.wCName ELSE p.wEName END
						From 
							ePassengerDetails pd
						INNER JOIN
							mPerson p ON pd.wPersonRid = p.RowID AND pd.wStatus = 'A'
						WHERE
							pd.wBookingRid = pdOut.wBookingRid
						ORDER BY pd.wUpdDt
						For XML PATH ('')
					), 2, 1000), '')
		FROM
			ePassengerDetails pdOut
		CROSS JOIN
			(SELECT wLangCd = 'en-GB' UNION SELECT 'zh-TW') AS l
		GROUP BY
			pdOut.wBookingRid, l.wLangCd
	END
END