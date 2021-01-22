CREATE PROCEDURE [spq].[GetIOUPenaltySetList]
(
	/*
		From  Wcf.Views.cs.GetVwIOUPenaltySet   &  IOUPenaltySetLst.xaml.cs
		版面: 罰息設定管理

		exec [spq].[GetIOUPenaltySetList] N'', N'QQ', '', '', 'mac01', null, 1, 99999
	*/	
	@pLineGrp			as NVARCHAR(10),
	@pShareGroup		AS nvarchar(10) ,
	@pAgentCodeIn_Share AS varchar(14),
	@pAgentCodeIn		AS varchar(14),
	@pCompLocationGrp	AS varchar(15),
	@pCurrCode			AS varchar(3),
	@pRollSource		AS varchar(15),
	@pSort				AS varchar(20),
	@pPageNum			AS int,
	@pPageSize			AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pShareGroup = ISNULL(@pShareGroup, '');
	SET @pAgentCodeIn_Share = ISNULL(@pAgentCodeIn_Share,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pCompLocationGrp = ISNULL(@pCompLocationGrp, '');

	WITH cteVw AS (
		  SELECT 
				s.RowID, s.wCompNo,mc.wLocationGrp AS wCompLocationGrp,mc.wLocation AS wCompLocation, s.wCageCodeIn, s.wCurDateTime, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, 
				(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wCreditDay_Share END) as wCreditDay_Share, 
				(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wPenaltyRate_Share END) as wPenaltyRate_Share, 
				s.wAgentCodeIn, s.wCreditDay, s.wPenaltyRate, s.wType, s.wStatus, s.wRemark, s.wUpdBy, s.wUpdDt,
				a1.wAgentCode as wShareGroup, a1.wAgentCode_Old as wShareGroup_Old, a2.wAgentCode AS wShare, a2.wCName AS wShareCName, a2.wAgentCode AS wShareEName,
				a3.wAgentCode AS wAgentCode, a3.wCName AS wAgentCName, a3.wAgentCode AS wAgentEName, a3.wAgentCode_Display AS wAgentCode_Display,
				u.wCName AS wUserCName, a1.wLineGrp, a1.wViewGrp, s.wCurrCode, s.wRollSource --2017-05-03  R#31024 加上wViewGrp處理
			FROM
				eIOUPenaltySet s
			Left JOIN
				mAgent a1 ON a1.wAgentCodeIn = s.wAgentCodeIn_Group
			Left JOIN
				mAgent a2 ON a2.wAgentCodeIn = s.wAgentCodeIn_Share
			Left JOIN
				mAgent a3 ON a3.wAgentCodeIn = s.wAgentCodeIn
			LEFT JOIN
				mUsr u ON u.RowID=s.wUpdBy 
			LEFT JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo
	), cteData AS(
		SELECT * FROM cteVw AS q
		WHERE (@pLineGrp = '' OR @pLineGrp IN (q.wLineGrp,q.wViewGrp)) AND (q.wStatus = 'O') AND (@pCompLocationGrp = '' OR wCompLocationGrp = @pCompLocationGrp) AND --2017-05-03  R#31024 加上wViewGrp處理
			(@pShareGroup = '' OR q.wShareGroup = @pShareGroup OR q.wShareGroup_Old = @pShareGroup) AND (@pAgentCodeIn_Share = '' OR q.wAgentCodeIn_Share = @pAgentCodeIn_Share) AND (@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn)
		AND	
			(wCurrCode = @pCurrCode OR @pCurrCode = '')
		AND 
			(wRollSource = @pRollSource OR @pRollSource = '')
	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
		FROM cteData cd,
			cteCnt cc
			ORDER BY wShareGroup ,
				wType, wShare, wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

			FETCH NEXT @pPageSize ROWS ONLY;
END