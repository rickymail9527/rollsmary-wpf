using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.Chart;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.Helpers {
    public class ChartDbUtil {


        public static MDTopAccountModel GetMDTopAccountData(List<GetMD_AgentDataAnalysisResult> pDataList) {
            MDTopAccountModel _accountData = new MDTopAccountModel();

            _accountData.UserName = GetGroupAgentName(pDataList, MDTopAccountType.UserName);
            _accountData.LeaderName = GetGroupAgentName(pDataList, MDTopAccountType.LeaderName);
            _accountData.TotalAchieveTeamRank = GetGroupAgentName(pDataList, MDTopAccountType.TotalAchieveTeamRank);
            _accountData.TotalAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalAgentCnt);
            _accountData.tmpNewAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.NewAgentCnt);
            _accountData.NewRemoveAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.NewRemoveAgentCnt);
            _accountData.TotalRollingMarker = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRollingMarker);
            _accountData.TotalRollingCash = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRollingCash);
            _accountData.TotalRollingCNY = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRollingCNY);
            _accountData.TotalRollingOperate = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRollingOperate);
            _accountData.TotalOverSeaRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalOverSeaRolling);
            _accountData.TotalForeignTourCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.TotalForeignTourCnt);
            _accountData.CurrentMonthNewAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.CurrentMonthNewAgentCnt);
            _accountData.tmpRollingMultiple = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRollingRatio);
            _accountData.CurrentMonthNewMarkerAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.CurrentMonthNewMarkerAgentCnt);
            _accountData.TotalAchieve = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalAchieve);
            _accountData.PlaceInAgentCustCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.PlaceInAgentCustCnt);
            _accountData.PlaceInAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.PlaceInAgentCnt);
            _accountData.PlaceInRate = GetGroupAgentCnt(pDataList, MDTopAccountType.PlaceInRate);
            _accountData.tmpCRMContactCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.ContactCnt);
            _accountData.tmpCRMUnContactAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.NoContactAgentCnt);
            _accountData.tmpCRMUnHanderDemandCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.TotalAdviceOpenCnt);
            _accountData.tmpCRMUnHanderComplaintCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.TotalComplaintOpenCnt);
            _accountData.tmpTotalAgentMarker = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalMarkerAmtHKD);
            _accountData.tmpTotalAgentMarkerExpired = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalOverdueMarkerAmtHKD);
            _accountData.tmpTotalAgentMarkerRate = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalMarkerRatio);
            _accountData.TotalCreditAmtHKD = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalCreditAmtHKD);
            _accountData.TargetRollingCash = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetRollingCash);
            _accountData.TargetRollingCNY = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetRollingCNY);
            _accountData.TargetRollingMarker = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetRollingMarker); // 代理組 : 已回M轉碼數(億), TOTAL_ROLLING_RETURNM; 玩家組 : 總轉碼數(億) M+現, TOTAL_ROLLING_MARKER;
            _accountData.TargetRollingOperate = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetRollingOperate);
            _accountData.Role = GetGroupCode(pDataList, MDTopAccountType.Role);
            _accountData.CurrentMonthNewAgentRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.CurrentMonthNewAgentRolling);
            _accountData.RetentionRatio = GetGroupAgentCnt(pDataList, MDTopAccountType.RetentionRatio);
            _accountData.BookingAgentRatio = GetGroupAgentCnt(pDataList, MDTopAccountType.BookingAgentRatio);
            _accountData.TargetRollingMultiple = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetRollingMultiple);
            _accountData.TargetTotalOverseaRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetTotalOverseaRolling);
            _accountData.TargetTotalForeignTourCnt = GetGroupOtherCnt(pDataList, MDTopAccountType.TargetTotalForeignTourCnt);
            _accountData.TargetCurrentMonthNewAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetCurrentMonthNewAgentCnt);
            _accountData.TargetCurrentMonthNewAgentRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetCurrentMonthNewAgentRolling);
            _accountData.TargetCurrentMonthNewMarkerAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetCurrentMonthNewMarkerAgentCnt);
            _accountData.TargetRetentionRatio = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetRetentionRatio);
            _accountData.TargetBookingAgentRatio = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetBookingAgentRatio);

            _accountData.GroupTotalRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetCurrentMonthNewAgentRolling);
            _accountData.TotalMarkerAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalMarkerAgentCnt);
            _accountData.TotalRolling_AandBAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalRolling_AandBAgentCnt);
            _accountData.TotalRolling_TelebetCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalRolling_TelebetCnt);
            _accountData.GroupTotalRollingCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.GroupTotalRollingCnt);
            _accountData.TotalRollingOperateCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalRollingOperateCnt);
            _accountData.TotalRollingCNYCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TotalRollingCNYCnt);
            _accountData.TotalRolling_Telebet = GetGroupAmtHKD(pDataList, MDTopAccountType.TotalRolling_Telebet);
            _accountData.Product_Rolling_TelCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Product_Rolling_TelCnt);
            _accountData.Product_Rolling_Tel = GetGroupAmtHKD_Achieve(pDataList, MDTopAccountType.Product_Rolling_Tel);
            _accountData.Area_MacauCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Area_MacauCnt);
            _accountData.Area_KoreaCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Area_KoreaCnt);
            _accountData.Area_AustraliaCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Area_AustraliaCnt);
            _accountData.Area_PhilippinesCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Area_PhilippinesCnt);
            _accountData.Area_VietnamCnt = GetGroupAgentCnt_Achieve(pDataList, MDTopAccountType.Area_VietnamCnt);

            _accountData.TargetRollingAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetRollingAgentCnt);
            _accountData.TargetMarkerAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetMarkerAgentCnt);
            _accountData.TargetOperateAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetOperateAgentCnt);
            _accountData.TargetCNYAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetCNYAgentCnt);
            _accountData.TargetAandBAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAandBAgentCnt);
            _accountData.TargetTotalRollingTelAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetTotalRollingTelAgentCnt);
            _accountData.TargetTotalTelebetAgentCnt = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetTotalTelebetAgentCnt);
            _accountData.TargetTotalRolling = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetTotalRolling);
            _accountData.TargetTotalRollingTel = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetTotalRollingTel);
            _accountData.TargetTotalRollingTelebet = GetGroupAmtHKD(pDataList, MDTopAccountType.TargetTotalRollingTelebet);
            _accountData.TargetAreaMacau = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAreaMacau);
            _accountData.TargetAreaPhilippines = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAreaPhilippines);
            _accountData.TargetAreaKorea = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAreaKorea);
            _accountData.TargetAreaVietnam = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAreaVietnam);
            _accountData.TargetAreaAustralia = GetGroupAgentCnt(pDataList, MDTopAccountType.TargetAreaAustralia);

            return _accountData;
        }
        private static string GetGroupAgentName(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            if (pFieldType == MDTopAccountType.TotalAchieveTeamRank) {
                return (_data == null) ? "1/0" : string.Format("{0}/{1}", _data.wGroupAgentCnt, _data.wGroupOtherCnt);
            }
            return (_data == null) ? "" : _data.wGroupName;
        }

        private static int GetGroupAgentCnt(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            return (_data == null) ? 0 : _data.wGroupAgentCnt ?? 0;
        }

        private static int GetGroupOtherCnt(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            return (_data == null) ? 0 : _data.wGroupOtherCnt ?? 0;
        }

        private static decimal GetGroupAmtHKD(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            /* 直接用Converter轉
             *  switch (pFieldType) {
                  //STR_AMT_FORMAT100M  億
                  case MDTopAccountType.TotalRollingMarker:
                  case MDTopAccountType.TotalRollingCash:
                  case MDTopAccountType.TotalRollingCNY:
                  case MDTopAccountType.TotalRollingOperate:
                      if (_data == null || _data.wGroupAmtHKD == null) {
                          return 0;
                      }
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 100000000);

                  //萬
                  case MDTopAccountType.TotalAchieve:
                  case MDTopAccountType.tmpTotalAgentMarker:
                  case MDTopAccountType.tmpTotalAgentMarkerExpired:
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 10000);

              }
              */
            return (_data == null) ? 0 : _data.wGroupAmtHKD ?? 0;
        }


        private static decimal GetGroupOtherAmtHKD(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            /* 直接用Converter轉
             *  switch (pFieldType) {
                  //STR_AMT_FORMAT100M  億
                  case MDTopAccountType.TotalRollingMarker:
                  case MDTopAccountType.TotalRollingCash:
                  case MDTopAccountType.TotalRollingCNY:
                  case MDTopAccountType.TotalRollingOperate:
                      if (_data == null || _data.wGroupAmtHKD == null) {
                          return 0;
                      }
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 100000000);

                  //萬
                  case MDTopAccountType.TotalAchieve:
                  case MDTopAccountType.tmpTotalAgentMarker:
                  case MDTopAccountType.tmpTotalAgentMarkerExpired:
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 10000);

              }
              */
            return (_data == null) ? 0 : _data.wGroupOtherAmtHKD ?? 0;
        }

        private static int GetGroupAgentCnt_Achieve(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Achieve").FirstOrDefault();
            return (_data == null) ? 0 : _data.wGroupAgentCnt ?? 0;
        }

        private static int GetGroupOtherCnt_Achieve(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Achieve").FirstOrDefault();
            return (_data == null) ? 0 : _data.wGroupOtherCnt ?? 0;
        }

        private static decimal GetGroupAmtHKD_Achieve(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Achieve").FirstOrDefault();
            /* 直接用Converter轉
             *  switch (pFieldType) {
                  //STR_AMT_FORMAT100M  億
                  case MDTopAccountType.TotalRollingMarker:
                  case MDTopAccountType.TotalRollingCash:
                  case MDTopAccountType.TotalRollingCNY:
                  case MDTopAccountType.TotalRollingOperate:
                      if (_data == null || _data.wGroupAmtHKD == null) {
                          return 0;
                      }
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 100000000);

                  //萬
                  case MDTopAccountType.TotalAchieve:
                  case MDTopAccountType.tmpTotalAgentMarker:
                  case MDTopAccountType.tmpTotalAgentMarkerExpired:
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 10000);

              }
              */
            return (_data == null) ? 0 : _data.wGroupAmtHKD ?? 0;
        }


        private static decimal GetGroupOtherAmtHKD_Achieve(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Achieve").FirstOrDefault();
            /* 直接用Converter轉
             *  switch (pFieldType) {
                  //STR_AMT_FORMAT100M  億
                  case MDTopAccountType.TotalRollingMarker:
                  case MDTopAccountType.TotalRollingCash:
                  case MDTopAccountType.TotalRollingCNY:
                  case MDTopAccountType.TotalRollingOperate:
                      if (_data == null || _data.wGroupAmtHKD == null) {
                          return 0;
                      }
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 100000000);

                  //萬
                  case MDTopAccountType.TotalAchieve:
                  case MDTopAccountType.tmpTotalAgentMarker:
                  case MDTopAccountType.tmpTotalAgentMarkerExpired:
                      return Func.GetValueByBase(_data.wGroupAmtHKD, 10000);

              }
              */
            return (_data == null) ? 0 : _data.wGroupOtherAmtHKD ?? 0;
        }

        private static string GetGroupCode(List<GetMD_AgentDataAnalysisResult> pDataList, MDTopAccountType pFieldType) {
            GetMD_AgentDataAnalysisResult _data = pDataList.Where(s => s.wGroupType == pFieldType.ToString() && s.wTabType == "Top").FirstOrDefault();
            return _data.wGroupCode;
            //return "";
        }


    }
}
