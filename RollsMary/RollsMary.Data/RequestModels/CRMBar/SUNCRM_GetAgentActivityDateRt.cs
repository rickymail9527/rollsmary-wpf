
using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CRMBar {

    [DataContract]
    public class SUNCRM_GetAgentActivityDateRt : BaseRt {


        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }



    }
}
