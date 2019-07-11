using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CRMBar {

    [DataContract]
    public class SUNCRM_GetAgentScheduleByDateRt : BaseRt {


        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

    }
}