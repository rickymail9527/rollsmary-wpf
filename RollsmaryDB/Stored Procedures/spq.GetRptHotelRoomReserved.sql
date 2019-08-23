SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptHotelRoomReserved]
(
	@pCompNo AS				INT,
    @pDate AS				DATETIME
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1);

		SET @sTable = 'eExpTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)


	;WITH cteAllExpTran AS (
			SELECT eet.wAmount, eet.wRoomNo, eet.wVoucherNo, eet.wRoomBookDt, eet.wRoomDeptDt, eet.wRemark, eet.wExpCode, eet.wUpdBy, eet.wAgentCodeIn, eet.wExpTypeCode,
			eet.wRoomCheckInDt, eet.wCompNo FROM dbo.eExpTran AS eet
			UNION ALL
			SELECT vet.wAmount, vet.wRoomNo, vet.wVoucherNo, vet.wRoomBookDt, vet.wRoomDeptDt, vet.wRemark, vet.wExpCode, vet.wUpdBy, vet.wAgentCodeIn, vet.wExpTypeCode,
			vet.wRoomCheckInDt, vet.wCompNo FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
	)
	SELECT
		et.wAmount, a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName, et.wRoomNo,
		et.wVoucherNo, e.wCName AS wRoomTypeCName, et.wRoomBookDt, et.wRoomDeptDt,
		et.wRemark, a.wCName AS wUpdByCName
	FROM
		cteAllExpTran et
	LEFT JOIN
		dbo.mExpense e ON e.wExpCode = et.wExpCode
	LEFT JOIN
		dbo.mUsr u ON et.wUpdBy = u.RowID
	LEFT JOIN
		dbo.mAgent a ON et.wAgentCodeIn = a.wAgentCodeIn
	WHERE
		e.wType = 'EXPITEM'
	AND
		et.wExpTypeCode = 'HOTEL'
	AND
		@pDate BETWEEN et.wRoomCheckInDt AND et.wRoomDeptDt
	AND
		et.wCompNo = @pCompNo
	ORDER BY
		a.wAgentCode
 
END
GO
