using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;

namespace RollsMary.Base.Model {

    public class AgentRelatedOutstandingLogModel {

        public GetAgentRelatedOutstandingRp GetAgentRelatedOutstandingData { get; set; }
        public List<Tuple<string, GetSMSAgentOutstandingRp>> GetSMSAgentOutstandingData { get; set; }
        public GetRecentPitTranDataRp GetRecentPitTranData { get; set; }
        public List<Tuple<string, GetSMSAgentCreditLabelRp>>  GetSMSAgentCreditLabelData { get; set; }

        public long wUpdBy { get; set; }
        public long wAuthBy { get; set; }

        public string bPageActionType { get; set; }

    }
}