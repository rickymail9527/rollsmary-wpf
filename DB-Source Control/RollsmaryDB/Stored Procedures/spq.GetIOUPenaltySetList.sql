SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenaltySetList]
(
	/*
		From  Wcf.Views.cs.GetVwIOUPenaltySet   &  IOUPenaltySetLst.xaml.cs
		版面: 罰息設定管理

		exec [spq].[GetIOUPenaltySetList] N'', N'', '', '', 'mac01', '','','','Y', 1, 99999
	*/	
	@pLineGrp			as NVARCHAR(10),
	@pShareGroup		AS nvarchar(10),
	@pAgentCodeIn_Share AS varchar(14),
	@pAgentCodeIn		AS varchar(14),
	@pCompLocationGrp	AS varchar(15),
	@pCurrCode			AS varchar(3),
	@pRollSource		AS varchar(15),
	@pSort				AS varchar(20),
	@pIncludeOutLineGrp As CHAR(1),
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
	


	--Get OutLine Group List------------------------------------------------------
	CREATE TABLE #tmpOutLineGroup
	(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO #tmpOutLineGroup        
	SELECT item FROM [dbo].[fnSplit]((Select wValue from mSysTable where wItemCode = 'IOU_PENALTY_OUTLINEGRP'), ',');

	---------------------------------------------------------------------------------------------------------------------

	WITH cteAllIOUPenaltySet AS (
		 SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share, wAgentCodeIn_Group,
		 wAgentCodeIn, wCreditDay, wPenaltyRate, wType, wStatus, wRemark, wUpdBy, wUpdDt, wCurrCode, wRollSource 
		 FROM dbo.eIOUPenaltySet AS eips WITH (nolock)
		 UNION ALL
		 SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share, wAgentCodeIn_Group,
		 wAgentCodeIn, wCreditDay, wPenaltyRate, wType, wStatus, wRemark, wUpdBy, wUpdDt, wCurrCode, wRollSource  
		 FROM arch.vwIOUPenaltySet AS vips WITH (nolock)
     ), cteVw AS (
		  SELECT 
				s.RowID, s.wCompNo, mc.wLocationGrp AS wCompLocationGrp,mc.wLocation AS wCompLocation, s.wCageCodeIn, s.wCurDateTime, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, 
				(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wCreditDay_Share END) as wCreditDay_Share, 
				(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wPenaltyRate_Share END) as wPenaltyRate_Share, 
				s.wAgentCodeIn, s.wCreditDay, s.wPenaltyRate, s.wType, s.wStatus, s.wRemark, s.wUpdBy, s.wUpdDt,
				a1.wAgentCode as wShareGroup, a1.wAgentCode_Old as wShareGroup_Old, a2.wAgentCode AS wShare, a2.wCName AS wShareCName, a2.wAgentCode AS wShareEName,
				a3.wAgentCode AS wAgentCode, a3.wCName AS wAgentCName, a3.wAgentCode AS wAgentEName, a3.wAgentCode_Display AS wAgentCode_Display, a3.wAgentCode_Old,
				u.wCName AS wUserCName, a1.wLineGrp, a1.wViewGrp, s.wCurrCode,
				s.wRollSource ,--2017-05-03  R#31024 加上wViewGrp處理
				a1.wShareGrp --for filter wShareGrp
			FROM
				cteAllIOUPenaltySet s
			Left JOIN
				mAgent a1 ON a1.wAgentCodeIn = s.wAgentCodeIn_Group
			Left JOIN
				mAgent a2 ON a2.wAgentCodeIn = s.wAgentCodeIn_Share
			Left JOIN
				mAgent a3 ON a3.wAgentCodeIn = s.wAgentCodeIn
			LEFT JOIN
				mUsr u ON u.RowID=s.wUpdBy 
			LEFT JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo
			LEFT JOIN dbo.mCage cg ON s.wCageCodeIn = cg.wCageCodeIn
	), cteData AS(
		SELECT q.RowID,
               q.wCompNo,
               q.wCompLocationGrp,
               q.wCompLocation,
               q.wCageCodeIn,
               q.wCurDateTime,
               q.wAgentCodeIn_Group,
               q.wAgentCodeIn_Share,
               q.wCreditDay_Share,
               q.wPenaltyRate_Share,
               q.wAgentCodeIn,
               q.wCreditDay,
               q.wPenaltyRate,
               q.wType,
               q.wStatus,
               q.wRemark,
               q.wUpdBy,
               q.wUpdDt,
               q.wShareGroup,
               q.wShareGroup_Old,
               q.wShare,
               q.wShareCName,
               q.wShareEName,
               q.wAgentCode,
               q.wAgentCName,
               q.wAgentEName,
               q.wAgentCode_Display,
               q.wAgentCode_Old,
               q.wUserCName,
               q.wLineGrp,
               q.wViewGrp,
               q.wCurrCode,
               q.wRollSource
		FROM cteVw AS q
		WHERE 
				(@pLineGrp = '' OR @pLineGrp IN (q.wLineGrp, q.wViewGrp)) --2017-05-03  R#31024 加上wViewGrp處理
			AND 
				(q.wStatus = 'O') 
			AND 
				(@pCompLocationGrp = '' OR wCompLocationGrp = @pCompLocationGrp) 
			AND 
				(@pShareGroup = '' OR q.wShareGroup = @pShareGroup OR q.wShareGroup_Old = @pShareGroup) 
			AND 
				(@pAgentCodeIn_Share = '' OR q.wAgentCodeIn_Share = @pAgentCodeIn_Share) 
			AND 
				(@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn)
			AND	
				(wCurrCode = @pCurrCode OR @pCurrCode = '')
			AND 
				(wRollSource = @pRollSource OR @pRollSource = '')
			AND 
				(@pIncludeOutLineGrp = 'Y' OR  (q.wLineGrp NOT IN (Select wLineGrp from #tmpOutLineGroup)  OR q.wShareGrp IN ('NNA','NNB','NNC','NND','NNE','NNF','NNG')))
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


GO
