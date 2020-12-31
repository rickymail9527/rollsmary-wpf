using System;

namespace RollsMary.Data.FlowTests.Models {
    public class TestSetKeyModel_Poker {
        public string AgentCodeIn { get; set; }
        public long PokerTranRID { get; set; }
        public string RefNo { get; set; }
        public long CentreApprRID { get; set; }
        public string PokaiAppRID { get; set; }
        public long TableRID { get; set; }
        public long PokerTranAgentRollRID { get; set; }
        public long PokerAgentRollRID { get; set; }
        public string RollTranNo { get; set; }
        public string RollingCentreBatchGuid { get; set; }
        public string RollingCentreRefNo { get; set; }
        public string RollingGuid { get; set; }
        public long RollingRID { get; set; }
        public long RefRID { get; set; }
        public string CentreGuid { get; set; }
        public DateTime TestStartDatetime { get; set; }
    }
}