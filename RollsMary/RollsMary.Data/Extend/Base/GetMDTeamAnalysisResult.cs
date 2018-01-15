using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetMDTeamAnalysisResult {

        [DataMember]
        public bool wIsMeetTotalRollingMarker { get { return wUsrRID == 0 ? false : wTotalRollingMarker < wTargetTotalRollingMarker; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingReturnM { get { return wUsrRID == 0 ? false : wTotalRollingReturnM < wTargetTotalRollingReturnM; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingOperate { get { return wUsrRID == 0 ? false : wTotalRollingOperate < wTargetTotalRollingOperate; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingCNY { get { return wUsrRID == 0 ? false : wTotalRollingCNY < wTargetTotalRollingCNY; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingCash { get { return wUsrRID == 0 ? false : wTotalRollingCash < wTargetTotalRollingCash; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingRatio { get { return wUsrRID == 0 ? false : wTotalRollingRatio < wTargetTotalRollingRatio; } set { } }
        [DataMember]
        public bool wIsMeetTotalOverSeaRolling { get { return wUsrRID == 0 ? false : wTotalOverSeaRolling < wTargetTotalOverSeaRolling; } set { } }
        [DataMember]
        public bool wIsMeetTotalForeignTourCnt { get { return wUsrRID == 0 ? false : wTotalForeignTourCnt < wTargetTotalForeignTourCnt; } set { } }
        [DataMember]
        public bool wIsMeetCurrentMonthNewAgentCnt { get { return wUsrRID == 0 ? false : wCurrentMonthNewAgentCnt < wTargetCurrentMonthNewAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetCurrentMonthNewAgentRolling { get { return wUsrRID == 0 ? false : wCurrentMonthNewAgentRolling < wTargetCurrentMonthNewAgentRolling; } set { } }
        [DataMember]
        public bool wIsMeetCurrentMonthNewMarkerAgentCnt { get { return wUsrRID == 0 ? false : wCurrentMonthNewMarkerAgentCnt < wTargetCurrentMonthNewMarkerAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetRetentionRatio { get { return wUsrRID == 0 ? false : wRetentionRatio < wTargetRetentionRatio; } set { } }
        [DataMember]
        public bool wIsMeetBookingAgentRatio { get { return wUsrRID == 0 ? false : wBookingAgentRatio < wTargetBookingAgentRatio; } set { } }
        [DataMember]
        public bool wIsMeetRollingAgentCnt { get { return wUsrRID == 0 ? false : wRollingAgentCnt < wTargetRollingAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetMarkerAgentCnt { get { return wUsrRID == 0 ? false : wMarkerAgentCnt < wTargetMarkerAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetOperateAgentCnt { get { return wUsrRID == 0 ? false : wOperateAgentCnt < wTargetOperateAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetCNYAgentCnt { get { return wUsrRID == 0 ? false : wCNYAgentCnt < wTargetCNYAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetAandBAgentCnt { get { return wUsrRID == 0 ? false : wAandBAgentCnt < wTargetAandBAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingTelAgentCnt { get { return wUsrRID == 0 ? false : wTotalRollingTelAgentCnt < wTargetTotalRollingTelAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetTotalTelebetAgentCnt { get { return wUsrRID == 0 ? false : wTotalTelebetAgentCnt < wTargetTotalTelebetAgentCnt; } set { } }
        [DataMember]
        public bool wIsMeetTotalRolling { get { return wUsrRID == 0 ? false : wTotalRolling < wTargetTotalRolling; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingTel { get { return wUsrRID == 0 ? false : wTotalRollingTel < wTargetTotalRollingTel; } set { } }
        [DataMember]
        public bool wIsMeetTotalRollingTelebet { get { return wUsrRID == 0 ? false : wTotalRollingTelebet < wTargetTotalRollingTelebet; } set { } }
        [DataMember]
        public bool wIsMeetAreaMacau { get { return wUsrRID == 0 ? false : wAreaMacau < wTargetAreaMacau; } set { } }
        [DataMember]
        public bool wIsMeetAreaPhilippines { get { return wUsrRID == 0 ? false : wAreaPhilippines < wTargetAreaPhilippines; } set { } }
        [DataMember]
        public bool wIsMeetAreaKorea { get { return wUsrRID == 0 ? false : wAreaKorea < wTargetAreaKorea; } set { } }
        [DataMember]
        public bool wIsMeetAreaVietnam { get { return wUsrRID == 0 ? false : wAreaVietnam < wTargetAreaVietnam; } set { } }
        [DataMember]
        public bool wIsMeetAreaAustralia { get { return wUsrRID == 0 ? false : wAreaAustralia < wTargetAreaAustralia; } set { } }

    }
}
