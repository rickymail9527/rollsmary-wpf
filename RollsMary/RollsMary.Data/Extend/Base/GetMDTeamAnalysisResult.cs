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


    }
}
