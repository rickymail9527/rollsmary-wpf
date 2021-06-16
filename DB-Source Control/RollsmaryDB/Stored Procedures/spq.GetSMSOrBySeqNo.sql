SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSOrBySeqNo]
	@pTel			NVARCHAR(500),
	@pRoomId		INT,
	@pYear varchar(4),
	@pMonth varchar(2),
	@pSeqNo			INT,
	@pLineGrp nvarchar(10),
	@pSMSType		VARCHAR(12),
	@pType			VARCHAR(50),
	@pCompNo		INT,
	@pCageCodeIn varchar(14),
	@pSendGrp		VARCHAR(1000),
	@pFromDate		DATETIME2,
	@pToDate		DATETIME2,
	@pMessage		NVARCHAR(4000),
	@pStatus		VARCHAR(12),
	@pPageNum		INT=1,
	@pPageSize		INT=20
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sSMSPrefix VARCHAR(50),
			@sSeqNo		VARCHAR(50),
			@sRefRowID	BIGINT;
		
	SET @pTel = ISNULL(@pTel,'');
	SET @pRoomId = ISNULL(@pRoomId,0);
	SET @pYear = ISNULL(@pYear,'');
	SET @pMonth = ISNULL(@pMonth,'');
	SET @pSeqNo = ISNULL(@pSeqNo,0);
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pSMSType = ISNULL(@pSMSType,'');
	SET @pType = ISNULL(@pType,'');
	SET @pCompNo =ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pSendGrp = ISNULL(@pSendGrp,'');
	SET @pMessage = ISNULL(@pMessage,'');
	SET @pStatus = ISNULL(@pStatus,'');	

	IF @pSMSType ='operate'
	BEGIN
		SET @sSMSPrefix = 'SMS_OPERATE_';
	END
	ELSE IF @pSMSType='foreign'
	BEGIN
		SET @sSMSPrefix = 'SMS_FOREIGN_';
	END
	ELSE IF	@pSMSType= 'bplay'
	BEGIN
		SET @sSMSPrefix = 'SMS_BPLAY_';
	END
	ELSE IF @pSMSType = 'telb'
	BEGIN
		SET @sSMSPrefix = 'SMS_TELB_'
	END
	ELSE
	BEGIN
		SET @sSMSPrefix = '';
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(IIF(@pYear='' OR @pMonth='', '1900-01-01', CONCAT(@pYear, @pMonth, '01')))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSMS VARCHAR(1);

		SET @sTable = 'eSMS';
		SET @sDateTime = IIF(@pYear='' OR @pMonth='', '1900-01-01', CONCAT(@pYear, @pMonth, '01'));
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)
	
	IF @pTel != '' OR @pSeqNo != 0
	BEGIN	
		DECLARE @tempSMSDtl Table (
			wRefRowID BIGINT
		);
		SET @sSeqNo = CONVERT(VARCHAR(20),@pRoomId) + @pYear + @pMonth  +CONVERT(VARCHAR(20),@pSeqNo);

		IF	@pTel = ''
		BEGIN
			;With cteAllSMSDtl AS
			(
				Select wRefRowID, wSeqNo from eSMSDtl WITH (nolock)
				UNION ALL
				Select wRefRowID, wSeqNo from arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
			)
			INSERT @tempSMSDtl
			SELECT TOP 1 wRefRowID  FROM cteAllSMSDtl AS el WITH (nolock)
			WHERE el.wSeqNo LIKE '%'+@sSeqNo;
		END
		ELSE
		BEGIN
			;With cteAllSMSDtl AS
			(
				Select wRefRowID, wSeqNo , wTel from eSMSDtl WITH (nolock)
				UNION ALL
				Select wRefRowID, wSeqNo , wTel from arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
			)
			INSERT @tempSMSDtl
			SELECT TOP 1 wRefRowID  FROM cteAllSMSDtl AS el WITH (nolock)
			WHERE REPLACE(el.wTel,'-','') LIKE '%'+@pTel +'%' AND
			el.wSeqNo LIKE '%'+@sSeqNo;
		END
		SELECT TOP 1 @sRefRowID = wRefRowID FROM @tempSMSDtl
		SET @sRefRowID = ISNULL(@sRefRowID,-1);
	END
	SET @sRefRowID = ISNULL(@sRefRowID,0);
	;With cteAllSMS AS
	(
		Select RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, 
			wUpdBy, wUpdDt, wRelatedAgentCodeIn, wIsSentUpLvl, wAgentLevel, wBatchNo, wRoomId, wReferRid,
			wActionDt from eSMS WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, 
			wUpdBy, wUpdDt, wRelatedAgentCodeIn, wIsSentUpLvl, wAgentLevel, wBatchNo, wRoomId, wReferRid,
			wActionDt from arch.vwSMS WITH (nolock)
	)
	,cteAllSMSDtl AS
	(
		Select wRefRowID, wSeqNo, wStatus from eSMSDtl
		UNION ALL
		Select wRefRowID, wSeqNo, wStatus from arch.vwSMSDtl
	)
	,TempSMS AS
	(
		SELECT
			s.RowID, s.wCompNo, s.wCageCodeIn, s.wDate, s.wCurDateTime, s.wShift, s.wSendGrp, s.wMessage, s.wSendDateTime, s.wType, s.wLineGrp, s.wStatus, 
			s.wUpdBy, s.wUpdDt, s.wRelatedAgentCodeIn, s.wIsSentUpLvl, s.wAgentLevel, s.wBatchNo, s.wRoomId, s.wReferRid,
			s.wActionDt, 
			sd.wSuccessCnt, sd.wFailCnt, sd.wNotSendCnt, sd.wTranID, sd.wSeqNo,
			u.wCName AS wUpdByCName,
			a.wLineGrp AS wAgentLineGrp, a.wViewGrp AS wAgentViewGrp, a.wWrittenLang AS wSMSLang
		FROM 
			cteAllSMS s WITH (NOLOCK)
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON LEFT(s.wSendGrp, 10) = a.wAgentCodeIn
		LEFT JOIN
   			mUsr u ON s.wUpdBy = u.RowID
		Left join 
			(Select wRefRowID, wTranID = '', wSeqNo, [C1] as wSuccessCnt, [F] as wFailCnt, [O] as wNotSendCnt
				From (Select wRefRowID, wTranID = '', wSeqNo, wStatus From cteAllSMSDtl WITH (NOLOCK)) as p
				PIVOT (COUNT(wStatus) FOR wStatus IN ([C1], [F], [O])) as pvt) as sd
			on sd.wRefRowID = s.RowID	
	),tResult AS
		(
			SELECT DENSE_RANK() OVER(ORDER BY ts.RowID) AS wRowNum,* FROM TempSMS AS ts
			WHERE (@sRefRowID = 0 OR ts.RowID = @sRefRowID) AND
				  (@pLineGrp = '' OR ts.wAgentLineGrp = @pLineGrp OR ts.wLineGrp = @pLineGrp) AND
				  ((@sSMSPrefix = '' AND (ts.wType NOT LIKE 'SMS_OPERATE_%' AND	ts.wType NOT LIKE 'SMS_FOREIGN_%' AND
				  ts.wType NOT LIKE 'SMS_BPLAY_%' AND ts.wType NOT LIKE 'SMS_TELB_%')) OR
				  ts.wType LIKE @sSMSPrefix + '%') AND
				  (@pType = '' OR ts.wType = @pType) AND
				  (@pCompNo = 0 OR ts.wCompNo = @pCompNo) AND
				  (@pCageCodeIn = '' OR ts.wCageCodeIn = @pCageCodeIn) AND
				  (@pSendGrp = '' OR ts.wSendGrp = @pSendGrp) AND
				  (@pFromDate IS NULL OR ts.wCurDateTime > @pFromDate) AND
				  (@pToDate IS NULL OR ts.wCurDateTime < @pToDate) AND
				  (@pMessage = '' OR ts.wMessage LIKE '%'+ @pMessage+'%') AND
				  ((@pStatus = 'C1' AND ts.wSuccessCnt >0) OR 
				  (@pStatus = 'F' AND ts.wFailCnt >0) OR
				  (@pStatus = 'O' AND ts.wNotSendCnt >0) OR
				   @pStatus = '')
			
			),cteData as
				(
				SELECT COUNT(*) AS wRecordCount FROM tResult
				)
	SELECT * 
	FROM tResult,cteData 
	ORDER BY wCurDateTime DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY

END


GO
