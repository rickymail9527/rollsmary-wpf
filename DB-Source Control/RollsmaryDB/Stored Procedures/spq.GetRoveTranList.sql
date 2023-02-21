SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoveTranList]
		@pAgentCodeIn varchar(14) = NULL,
		@pDateFrom		AS datetime,
		@pDateTo		AS datetime,
		@pCompNo		AS int,
		@pCustName		AS nvarchar(30),

		@pSort			AS varchar(20),
		@pPageNum		AS int,
		@pPageSize		AS int
AS
	SET NOCOUNT ON;

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pCustName = ISNULL(@pCustName,'');

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
			 
	;WITH tView AS(		
				SELECT	rt.RowID, 
						rt.wCompNo AS wCompNo,
						c.wCName AS wCompName,
						rt.wCurDateTime AS wCurDateTime,
						rt.wAgentCodeIn AS wAgentCodeIn,
						a.wAgentCode AS wAgentCode,
						a.wAgentCode_Display as wAgentCode_Display,
						rt.wCustomerRid AS wCustomerRid,
						mc.wCustCName AS wCustName, 
						rt.wType AS wType,
						rt.wAmount AS wAmount,
						rt.wStaffNo AS wStaffNo,
						rt.wVIPNo AS wVIPNo,
						rt.wRemark AS wRemark,
						rt.wStatus AS wStatus,
						rt.wCapital AS wCapital,
						rt.wStartDateTime AS wStartDateTime,
						rt.wEndDateTime AS wEndDateTime,
						rt.wWinLoss AS wWinLoss,
						rt.wIOUReturn AS wIOUReturn,
						rt.wCashChip AS wCashChip,
						rt.wCashOut AS wCashOut,
						rt.wCashChipOut AS wCashChipOut,
						rt.wUpdBy AS wUpdBy,
						rt.wUpdDt As wUpdDt,
						rt.wAuthBy AS wAuthBy,
						u.wCName AS wUpdByCName,
						a.wCLastName + a.wCFirstName AS wCName
				FROM    dbo.eRoveTran AS rt LEFT OUTER  JOIN
						(SELECT wAgentCodeIn,MIN(wAgentCode) AS wAgentCode,MIN(wAgentCode_Display) AS wAgentCode_Display,MIN(wCLastName) AS wCLastName,
							MIN(wCFirstName) AS wCFirstName FROM dbo.mAgentRove  WHERE wStatus = 'A'  GROUP BY wAgentCodeIn ) AS a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
						dbo.mCompany AS c ON rt.wCompNo = c.wCompNo LEFT OUTER JOIN
						dbo.mCustomer AS mc ON rt.wCustomerRid = mc.RowID  AND  mc.wStatus = 'A' LEFT OUTER JOIN
						dbo.mUsr AS u ON rt.wUpdBy = u.RowID
		),		
		 tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wAgentCode)
			ELSE
				ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC)
			END AS wRowNum, RowID, wCompNo, wCompName, wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCode_Display, wCustomerRid, wCustName, wType, wAmount, 
				wStaffNo, wVIPNo, wRemark, wStatus, wCapital, wStartDateTime, wEndDateTime, wWinLoss, wIOUReturn, wCashChip, wCashOut, wCashChipOut,
				wUpdBy, wUpdDt, wAuthBy, wUpdByCName, wCName
			FROM tView
			WHERE  wStatus = 'A' AND (@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn) AND  
				(@pDateFrom IS NULL OR wCurDateTime > = @pDateFrom) AND (@pDateTo IS NULL OR wCurDateTime < = @pDateTo) AND 
				(@pCompNo IS NULL OR wCompNo = @pCompNo) AND (@pCustName = '' OR wCustName LIKE '%' + @pCustName +'%')
			), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
		)	
		SELECT tResult.*, wRecordCount
			FROM tResult,tCount
			--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
			ORDER BY wRowNum
			OFFSET (@pPageNum-1)*@pPageSize ROWS
			FETCH NEXT @pPageSize ROWS ONLY;

RETURN 0
GO
